import os
import torch
import torch.nn as nn
from torchvision import transforms
from torchvision.models import efficientnet_b3
from PIL import Image
import numpy as np

# Constants
CLASSES = ['N', 'D', 'G', 'C', 'A', 'H', 'M', 'O']
CLASS_NAMES = {
    'N': 'Normal Retina',
    'D': 'Diabetic Retinopathy',
    'G': 'Glaucoma',
    'C': 'Cataract',
    'A': 'Age-related Macular Degeneration (AMD)',
    'H': 'Hypertensive Retinopathy',
    'M': 'Myopia',
    'O': 'Other Condition',
}
THRESHOLD = 0.5
IMG_SIZE = 300
MEAN = [0.485, 0.456, 0.406]
STD = [0.229, 0.224, 0.225]

class EfficientNetB3DualEye(nn.Module):
    def __init__(self):
        super().__init__()
        backbone = efficientnet_b3(weights=None)
        feat_dim = backbone.classifier[1].in_features  # 1536
        backbone.classifier = nn.Identity()
        self.backbone = backbone
        self.attention = nn.Sequential(
            nn.Linear(feat_dim, feat_dim // 4), nn.ReLU(inplace=True),
            nn.Linear(feat_dim // 4, feat_dim), nn.Sigmoid()
        )
        self.classifier = nn.Sequential(
            nn.Dropout(0.4),
            nn.Linear(feat_dim * 2, 512), nn.BatchNorm1d(512), nn.ReLU(inplace=True),
            nn.Dropout(0.2),
            nn.Linear(512, 128), nn.BatchNorm1d(128), nn.ReLU(inplace=True),
            nn.Linear(128, 8)
        )

    def forward(self, left, right):
        fl = self.backbone(left);  fl = fl * self.attention(fl)
        fr = self.backbone(right); fr = fr * self.attention(fr)
        return self.classifier(torch.cat([fl, fr], dim=1))

# Global model instance
_model = None
_device = 'cuda' if torch.cuda.is_available() else 'cpu'

def get_transform():
    return transforms.Compose([
        transforms.Resize((IMG_SIZE, IMG_SIZE)),
        transforms.ToTensor(),
        transforms.Normalize(mean=MEAN, std=STD),
    ])

def load_img(path_or_file):
    img = Image.open(path_or_file).convert('RGB')
    return get_transform()(img).unsqueeze(0).to(_device)

def get_model():
    global _model
    if _model is None:
        model_path = os.path.join(os.path.dirname(os.path.dirname(__file__)), 'best_efficientnetb3_eye.pth')
        _model = EfficientNetB3DualEye()
        ckpt = torch.load(model_path, map_location=_device)
        state = ckpt.get('model_state', ckpt)
        _model.load_state_dict({k.replace('module.', ''): v for k, v in state.items()})
        _model.to(_device).eval()
    return _model

def predict(left_path_or_file, right_path_or_file):
    model = get_model()
    limg = load_img(left_path_or_file)
    rimg = load_img(right_path_or_file)
    blank = torch.zeros_like(limg)

    with torch.no_grad():
        both_p = torch.sigmoid(model(limg, rimg)).cpu().numpy()[0]
        left_p = torch.sigmoid(model(limg, blank)).cpu().numpy()[0]
        right_p = torch.sigmoid(model(blank, rimg)).cpu().numpy()[0]

    return both_p, left_p, right_p

def get_affected_eye(both_p, left_p, right_p):
    left_diseases = [CLASS_NAMES[CLASSES[i]] for i in range(8) if left_p[i] > THRESHOLD and CLASSES[i] != 'N']
    right_diseases = [CLASS_NAMES[CLASSES[i]] for i in range(8) if right_p[i] > THRESHOLD and CLASSES[i] != 'N']
    any_disease = any(both_p[i] > THRESHOLD and CLASSES[i] != 'N' for i in range(8))

    lmax = max(left_p[i] for i in range(8) if CLASSES[i] != 'N')
    rmax = max(right_p[i] for i in range(8) if CLASSES[i] != 'N')
    
    if not any_disease:
        affected = 'Both eyes appear Normal'
    elif abs(lmax - rmax) < 0.1:
        affected = 'Both Eyes'
    elif lmax > rmax:
        affected = 'Left Eye'
    else:
        affected = 'Right Eye'
        
    return affected, left_diseases, right_diseases, any_disease
