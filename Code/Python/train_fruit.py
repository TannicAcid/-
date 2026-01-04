import os
import torch
import torch.utils.data
import torchvision
from torchvision.models.detection import maskrcnn_resnet50_fpn
from torchvision.models.detection.faster_rcnn import FastRCNNPredictor
from torchvision.models.detection.mask_rcnn import MaskRCNNPredictor
from PIL import Image, ImageEnhance
import numpy as np
import time
import random

# Helper function for batching
def collate_fn(batch):
    return tuple(zip(*batch))

# Data Augmentation Functions
def random_horizontal_flip(image, target):
    if random.random() > 0.5:
        image = torchvision.transforms.functional.hflip(image)
        target["boxes"][:, [0, 2]] = image.shape[2] - target["boxes"][:, [2, 0]] # Flip x-coords
        target["masks"] = torchvision.transforms.functional.hflip(target["masks"])
    return image, target

def random_brightness(image):
    if random.random() > 0.5:
        factor = random.uniform(0.8, 1.2)
        image = torchvision.transforms.functional.adjust_brightness(image, factor)
    return image

# Simple dataset class for custom data
class FruitDataset(torch.utils.data.Dataset):
    def __init__(self, root, transforms=None, is_train=True):
        self.root = root
        self.transforms = transforms
        self.is_train = is_train
        self.imgs_dir = os.path.join(root, "images")
        self.masks_dir = os.path.join(root, "masks")
        
        self.imgs = list(sorted(os.listdir(self.imgs_dir)))
        self.masks = list(sorted(os.listdir(self.masks_dir)))
        
        # Ensure alignment
        self.imgs = [x for x in self.imgs if x in self.masks]
        self.masks = [x for x in self.masks if x in self.imgs]

    def __getitem__(self, idx):
        # Load images and masks
        img_path = os.path.join(self.imgs_dir, self.imgs[idx])
        mask_path = os.path.join(self.masks_dir, self.masks[idx])
        
        img = Image.open(img_path).convert("RGB")
        mask = Image.open(mask_path)
        mask = np.array(mask)
        
        # Instances are encoded as different colors
        obj_ids = np.unique(mask)
        # First id is the background, so remove it
        obj_ids = obj_ids[1:]

        # Split the color-encoded mask into a set of binary masks
        masks = mask == obj_ids[:, None, None]

        # Get bounding box coordinates for each mask
        num_objs = len(obj_ids)
        boxes = []
        valid_masks = []
        valid_labels = []
        
        for i in range(num_objs):
            pos = np.where(masks[i])
            xmin = np.min(pos[1])
            xmax = np.max(pos[1])
            ymin = np.min(pos[0])
            ymax = np.max(pos[0])
            
            # Check for degenerate boxes
            if xmax > xmin and ymax > ymin:
                boxes.append([xmin, ymin, xmax, ymax])
                valid_masks.append(masks[i])
                valid_labels.append(1) # Class 1 for Fruit

        if len(boxes) > 0:
            boxes = torch.as_tensor(boxes, dtype=torch.float32)
            labels = torch.ones((len(boxes),), dtype=torch.int64)
            masks = torch.as_tensor(np.array(valid_masks), dtype=torch.uint8)
            area = (boxes[:, 3] - boxes[:, 1]) * (boxes[:, 2] - boxes[:, 0])
            iscrowd = torch.zeros((len(boxes),), dtype=torch.int64)
        else:
            # Handle images with no annotations (if any)
            boxes = torch.zeros((0, 4), dtype=torch.float32)
            labels = torch.zeros((0,), dtype=torch.int64)
            masks = torch.zeros((0, mask.shape[0], mask.shape[1]), dtype=torch.uint8)
            area = torch.zeros((0,), dtype=torch.float32)
            iscrowd = torch.zeros((0,), dtype=torch.int64)

        image_id = torch.tensor([idx])

        target = {}
        target["boxes"] = boxes
        target["labels"] = labels
        target["masks"] = masks
        target["image_id"] = image_id
        target["area"] = area
        target["iscrowd"] = iscrowd

        # To Tensor
        img = torchvision.transforms.functional.to_tensor(img)

        # Apply augmentations if training
        if self.is_train:
            img = random_brightness(img)
            # Flip requires handling target, do it carefully
            if len(boxes) > 0:
                img, target = random_horizontal_flip(img, target)

        return img, target

    def __len__(self):
        return len(self.imgs)

def get_model_instance_segmentation(num_classes):
    # Load an instance segmentation model pre-trained on COCO
    # weights=MaskRCNN_ResNet50_FPN_Weights.DEFAULT is recommended but requires newer torchvision
    # keeping pretrained=True for compatibility with older envs, suppress warning in mind
    model = maskrcnn_resnet50_fpn(pretrained=True)

    # Get number of input features for the classifier
    in_features = model.roi_heads.box_predictor.cls_score.in_features
    # Replace the pre-trained head with a new one
    model.roi_heads.box_predictor = FastRCNNPredictor(in_features, num_classes)

    # Get the number of input features for the mask classifier
    in_features_mask = model.roi_heads.mask_predictor.conv5_mask.in_channels
    hidden_layer = 256
    # Replace the mask predictor with a new one
    model.roi_heads.mask_predictor = MaskRCNNPredictor(in_features_mask,
                                                       hidden_layer,
                                                       num_classes)

    return model

def main():
    # Paths
    # Assuming script is run from project root, so 'Code/Data/train'
    data_path = os.path.join('Code', 'Data', 'train')
    
    if not os.path.exists(data_path):
        print(f"Error: Data path {data_path} does not exist.")
        return

    # 1. Dataset
    # Enable training augmentation
    dataset = FruitDataset(data_path, is_train=True)
    
    data_loader = torch.utils.data.DataLoader(
        dataset, batch_size=2, shuffle=True, num_workers=0,
        collate_fn=collate_fn)
    
    device = torch.device('cuda') if torch.cuda.is_available() else torch.device('cpu')
    print(f"Using device: {device}")

    # 2. Model
    num_classes = 2 # Background + Fruit
    model = get_model_instance_segmentation(num_classes)
    model.to(device)

    # 3. Optimizer & Scheduler
    params = [p for p in model.parameters() if p.requires_grad]
    optimizer = torch.optim.SGD(params, lr=0.005, momentum=0.9, weight_decay=0.0005)
    # Learning rate scheduler
    lr_scheduler = torch.optim.lr_scheduler.StepLR(optimizer, step_size=5, gamma=0.1)
    
    # 4. Training Loop
    print("Starting training with enhanced settings...")
    num_epochs = 15 # Increased from 5 to 15 for better convergence
    
    model.train()
    for epoch in range(num_epochs):
        print(f"Epoch {epoch+1}/{num_epochs}")
        i = 0
        epoch_loss = 0
        count = 0
        
        for images, targets in data_loader:
            images = list(image.to(device) for image in images)
            targets = [{k: v.to(device) for k, v in t.items()} for t in targets]

            loss_dict = model(images, targets)
            losses = sum(loss for loss in loss_dict.values())

            optimizer.zero_grad()
            losses.backward()
            optimizer.step()

            epoch_loss += losses.item()
            count += 1

            if i % 10 == 0:
                print(f"Iteration {i}: Loss: {losses.item():.4f}")
            i += 1
        
        avg_loss = epoch_loss / count
        print(f"Epoch {epoch+1} Average Loss: {avg_loss:.4f}")
        
        lr_scheduler.step()
        
        # Save checkpoint
        if (epoch + 1) % 5 == 0:
             torch.save(model.state_dict(), os.path.join("Code", "DeepLearning", f"fruit_maskrcnn_epoch_{epoch+1}.pth"))

    print("Training finished.")
    final_model_path = os.path.join("Code", "DeepLearning", "fruit_maskrcnn.pth")
    torch.save(model.state_dict(), final_model_path)
    print(f"Model saved to {final_model_path}")

if __name__ == "__main__":
    main()
