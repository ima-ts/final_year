"""
Eye Disease Detection
=====================
Paths set cheytu  python detect.py  run cheyyuka — athu mathram.
"""

import numpy as np
from PIL import Image
import torch
import torch.nn as nn
from torchvision import transforms
from torchvision.models import efficientnet_b3

# ============================================================
#  ✏️  ITHIL MATHRAM MAATTUKA
# ============================================================
MODEL_PATH = r"best_efficientnetb3_eye.pth"  # model file path
LEFT_IMAGE = r"preprocessed_images/2_left.jpg"  # left  eye image path
RIGHT_IMAGE = r"preprocessed_images/2_right.jpg"  # right eye image path
# ============================================================


# ── Constants ────────────────────────────────────────────────
CLASSES = ["N", "D", "G", "C", "A", "H", "M", "O"]
CLASS_NAMES = {
    "N": "Normal Retina",
    "D": "Diabetic Retinopathy",
    "G": "Glaucoma",
    "C": "Cataract",
    "A": "Age-related Macular Degeneration (AMD)",
    "H": "Hypertensive Retinopathy",
    "M": "Myopia",
    "O": "Other Condition",
}
THRESHOLD = 0.5
IMG_SIZE = 300
MEAN = [0.485, 0.456, 0.406]
STD = [0.229, 0.224, 0.225]


# ── Model ────────────────────────────────────────────────────
class EfficientNetB3DualEye(nn.Module):
    def __init__(self):
        super().__init__()
        backbone = efficientnet_b3(weights=None)
        feat_dim = backbone.classifier[1].in_features  # 1536
        backbone.classifier = nn.Identity()
        self.backbone = backbone
        self.attention = nn.Sequential(
            nn.Linear(feat_dim, feat_dim // 4),
            nn.ReLU(inplace=True),
            nn.Linear(feat_dim // 4, feat_dim),
            nn.Sigmoid(),
        )
        self.classifier = nn.Sequential(
            nn.Dropout(0.4),
            nn.Linear(feat_dim * 2, 512),
            nn.BatchNorm1d(512),
            nn.ReLU(inplace=True),
            nn.Dropout(0.2),
            nn.Linear(512, 128),
            nn.BatchNorm1d(128),
            nn.ReLU(inplace=True),
            nn.Linear(128, 8),
        )

    def forward(self, left, right):
        fl = self.backbone(left)
        fl = fl * self.attention(fl)
        fr = self.backbone(right)
        fr = fr * self.attention(fr)
        return self.classifier(torch.cat([fl, fr], dim=1))


# ── Helpers ──────────────────────────────────────────────────
transform = transforms.Compose(
    [
        transforms.Resize((IMG_SIZE, IMG_SIZE)),
        transforms.ToTensor(),
        transforms.Normalize(mean=MEAN, std=STD),
    ]
)


def load_img(path, device):
    return transform(Image.open(path).convert("RGB")).unsqueeze(0).to(device)


def load_model(path, device):
    ckpt = torch.load(path, map_location=device)
    model = EfficientNetB3DualEye()
    state = ckpt.get("model_state", ckpt)
    model.load_state_dict({k.replace("module.", ""): v for k, v in state.items()})
    model.to(device).eval()
    return model


def prob_bar(p, width=25):
    f = int(p * width)
    return "█" * f + "░" * (width - f)


# ── Run ──────────────────────────────────────────────────────
device = "cuda" if torch.cuda.is_available() else "cpu"
model = load_model(MODEL_PATH, device)
limg = load_img(LEFT_IMAGE, device)
rimg = load_img(RIGHT_IMAGE, device)
blank = torch.zeros_like(limg)

with torch.no_grad():
    both_p = torch.sigmoid(model(limg, rimg)).cpu().numpy()[0]
    left_p = torch.sigmoid(model(limg, blank)).cpu().numpy()[0]
    right_p = torch.sigmoid(model(blank, rimg)).cpu().numpy()[0]

# Sort by probability high → low
order = np.argsort(both_p)[::-1]

# Detected diseases (above threshold, not Normal)
left_diseases = [
    CLASS_NAMES[CLASSES[i]]
    for i in range(8)
    if left_p[i] > THRESHOLD and CLASSES[i] != "N"
]
right_diseases = [
    CLASS_NAMES[CLASSES[i]]
    for i in range(8)
    if right_p[i] > THRESHOLD and CLASSES[i] != "N"
]
any_disease = any(both_p[i] > THRESHOLD and CLASSES[i] != "N" for i in range(8))

# Affected eye
lmax = max(left_p[i] for i in range(8) if CLASSES[i] != "N")
rmax = max(right_p[i] for i in range(8) if CLASSES[i] != "N")
if not any_disease:
    affected = "None  —  Both eyes appear Normal ✅"
elif abs(lmax - rmax) < 0.1:
    affected = "Both Eyes"
elif lmax > rmax:
    affected = "Left Eye"
else:
    affected = "Right Eye"

# Primary diagnosis
pi = order[0]
name = CLASS_NAMES[CLASSES[pi]]
conf = both_p[pi]

# ── Print ─────────────────────────────────────────────────────
W = 67
PAD = W - 22  # fixed padding width


def row(label, value):
    v = str(value)
    return f"║  {label:<15}: {v:<{PAD}}║"


print()
print("╔" + "═" * (W - 2) + "╗")
print("║" + "  👁️   EYE DISEASE DETECTION RESULT  👁️".center(W - 2) + "║")
print("╠" + "═" * (W - 2) + "╣")
print(row("Diagnosis", name))
print(row("Confidence", f"{conf:.1%}"))
print(row("Disease Found", "YES  ⚠️" if any_disease else "NO   ✅"))
print(row("Affected Eye", affected))
print("╠" + "═" * (W - 2) + "╣")

ld = ", ".join(left_diseases) if left_diseases else "Normal ✅"
rd = ", ".join(right_diseases) if right_diseases else "Normal ✅"
print(row("Left  Eye", ld))
print(row("Right Eye", rd))

print("╠" + "═" * (W - 2) + "╣")
print("║" + "  DISEASE PROBABILITIES  (High → Low)".center(W - 2) + "║")
print("╠" + "═" * (W - 2) + "╣")
print(f'║  {"Code":<5}{"Disease":<43}{"Both":>6}{"Left":>6}{"Right":>6}  ║')
print("║  " + "─" * (W - 4) + "  ║")
for i in order:
    code = CLASSES[i]
    bp, lp, rp = both_p[i], left_p[i], right_p[i]
    flag = (
        "  ◀ DETECTED"
        if bp > THRESHOLD and code != "N"
        else ("  ✅ NORMAL" if code == "N" else "            ")
    )
    print(
        f"║  {code:<5}{CLASS_NAMES[code]:<43}{bp:>5.1%}{lp:>6.1%}{rp:>6.1%}{flag:<14}║"
    )

print("╠" + "═" * (W - 2) + "╣")
print("║" + "  PROBABILITY BAR CHART".center(W - 2) + "║")
print("╠" + "═" * (W - 2) + "╣")
for i in order:
    code = CLASSES[i]
    bp = both_p[i]
    flag = " ◀" if bp > THRESHOLD and code != "N" else "  "
    print(
        f"║  {code}  {CLASS_NAMES[code][:18]:<18}  {prob_bar(bp)}  {bp:>5.1%}{flag}  ║"
    )
print("╚" + "═" * (W - 2) + "╝")
print()
