import argparse
import os
import time
import torch
import torch.utils.data
from torchvision.models.detection import maskrcnn_resnet50_fpn
from torchvision.models.detection.faster_rcnn import FastRCNNPredictor
from torchvision.models.detection.mask_rcnn import MaskRCNNPredictor

from data.apple_dataset import AppleDataset
from utility.engine import evaluate
import utility.utils as utils
import utility.transforms as T

def get_transform(train):
    transforms = []
    transforms.append(T.ToTensor())
    if train:
        transforms.append(T.RandomHorizontalFlip(0.5))
    return T.Compose(transforms)

def get_maskrcnn_model_instance(num_classes):
    # load an instance segmentation model pre-trained pre-trained on COCO
    model = maskrcnn_resnet50_fpn(pretrained=False) # Weights will be loaded from checkpoint

    # get number of input features for the classifier
    in_features = model.roi_heads.box_predictor.cls_score.in_features
    # replace the pre-trained head with a new one
    model.roi_heads.box_predictor = FastRCNNPredictor(in_features, num_classes)

    # now get the number of input features for the mask classifier
    in_features_mask = model.roi_heads.mask_predictor.conv5_mask.in_channels
    hidden_layer = 256
    # and replace the mask predictor with a new one
    model.roi_heads.mask_predictor = MaskRCNNPredictor(in_features_mask, hidden_layer, num_classes)
    return model

def main(args):
    device = torch.device('cuda') if torch.cuda.is_available() else torch.device('cpu')
    print(f"Using device: {device}")

    # Data loading
    print("Loading test data...")
    dataset_test = AppleDataset(args.data_path, get_transform(train=False))
    
    # Use num_workers=0 to avoid Windows multiprocessing issues
    data_loader_test = torch.utils.data.DataLoader(
        dataset_test, batch_size=1,
        shuffle=False, num_workers=0,
        collate_fn=utils.collate_fn
    )

    print(f"Test dataset size: {len(dataset_test)}")

    # Model setup
    num_classes = 2 # Background + Apple
    model = get_maskrcnn_model_instance(num_classes)
    model.to(device)

    # Load checkpoint
    if os.path.exists(args.model):
        print(f"Loading model from {args.model}...")
        checkpoint = torch.load(args.model, map_location=device)
        if isinstance(checkpoint, dict) and 'model' in checkpoint:
            model.load_state_dict(checkpoint['model'])
        else:
            model.load_state_dict(checkpoint)
    else:
        print(f"Error: Model file {args.model} not found.")
        return

    # Evaluate
    print("Starting evaluation...")
    evaluate(model, data_loader_test, device=device)

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description='Evaluate Mask R-CNN model')
    parser.add_argument('--data_path', default='Code/Data/test', help='path to test dataset')
    parser.add_argument('--model', default='Code/DeepLearning/fruit_maskrcnn.pth', help='path to model checkpoint')
    args = parser.parse_args()
    
    main(args)
