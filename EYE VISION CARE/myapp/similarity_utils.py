import os
import torch
import torch.nn.functional as F
from torchvision.models import resnet18, ResNet18_Weights
from torchvision import transforms
from PIL import Image

# Load model once
model = resnet18(weights=ResNet18_Weights.DEFAULT)
model.fc = torch.nn.Identity()
model.eval()

# Transform
transform = transforms.Compose([
    transforms.Resize((224, 224)),
    transforms.ToTensor()
])

# Dataset path
DATASET_PATH = r"D:\Riss_Projects_2025-26\Vidya\EYE VISION CARE\retinal_images"

# 🔥 GLOBAL CACHE
DATASET_EMBEDDINGS = []


def get_embedding(img_path):
    img = Image.open(img_path).convert("RGB")
    img = transform(img).unsqueeze(0)

    with torch.no_grad():
        emb = model(img)

    return emb


# 🔥 LOAD ONLY ONCE
def load_embeddings():
    global DATASET_EMBEDDINGS

    if DATASET_EMBEDDINGS:
        return  # already loaded

    print("Loading dataset embeddings...")

    for file in os.listdir(DATASET_PATH):
        path = os.path.join(DATASET_PATH, file)

        try:
            emb = get_embedding(path)
            DATASET_EMBEDDINGS.append(emb)
        except:
            continue

    print("Embeddings loaded:", len(DATASET_EMBEDDINGS))


def is_similar_to_retina(uploaded_file, threshold=0.7):

    load_embeddings()  # 🔥 only runs once

    img = Image.open(uploaded_file).convert("RGB")
    img = transform(img).unsqueeze(0)

    with torch.no_grad():
        emb = model(img)

    for ref_emb in DATASET_EMBEDDINGS:
        sim = F.cosine_similarity(emb, ref_emb).item()

        if sim > threshold:
            return True

    return False