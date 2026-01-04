import argparse
import torch
import torchvision
from torchvision.models.detection import maskrcnn_resnet50_fpn
from torchvision.models.detection.faster_rcnn import FastRCNNPredictor
from torchvision.models.detection.mask_rcnn import MaskRCNNPredictor
import cv2
import numpy as np
import os

def get_fruit_model(num_classes):
    model = maskrcnn_resnet50_fpn(pretrained=False) # Load structure only, weights will be loaded
    in_features = model.roi_heads.box_predictor.cls_score.in_features
    model.roi_heads.box_predictor = FastRCNNPredictor(in_features, num_classes)
    in_features_mask = model.roi_heads.mask_predictor.conv5_mask.in_channels
    hidden_layer = 256
    model.roi_heads.mask_predictor = MaskRCNNPredictor(in_features_mask, hidden_layer, num_classes)
    return model

def imread_unicode(path):
    """
    OpenCV imread does not support non-ASCII paths on Windows directly.
    We need to use numpy fromfile workaround.
    """
    try:
        img = cv2.imdecode(np.fromfile(path, dtype=np.uint8), cv2.IMREAD_COLOR)
        return img
    except Exception as e:
        print(f"Error reading image: {e}")
        return None

def imwrite_unicode(path, img):
    """
    OpenCV imwrite does not support non-ASCII paths on Windows directly.
    """
    try:
        is_success, im_buf_arr = cv2.imencode(".png", img)
        im_buf_arr.tofile(path)
        return True
    except Exception as e:
        print(f"Error writing image: {e}")
        return False

def main():
    parser = argparse.ArgumentParser(description="Fruit Detection Inference")
    parser.add_argument("--image", required=True, help="Path to input image")
    parser.add_argument("--model", required=True, help="Path to .pth model file")
    parser.add_argument("--output", required=True, help="Path to save output image")
    parser.add_argument("--threshold", type=float, default=0.5, help="Confidence threshold")
    args = parser.parse_args()

    device = torch.device('cuda') if torch.cuda.is_available() else torch.device('cpu')
    
    # Initialize model
    num_classes = 2 # Background + Fruit
    model = get_fruit_model(num_classes)
    
    # Load weights
    if os.path.exists(args.model):
        checkpoint = torch.load(args.model, map_location=device)
        # Check if the file is a full checkpoint or just state_dict
        if isinstance(checkpoint, dict) and 'model' in checkpoint:
            model.load_state_dict(checkpoint['model'])
        else:
            model.load_state_dict(checkpoint)
    else:
        print(f"Error: Model file {args.model} not found.")
        # For demo purposes, if model missing, use pretrained COCO (might detect apples/oranges)
        print("Falling back to pretrained COCO model for demonstration...")
        model = maskrcnn_resnet50_fpn(pretrained=True)
    
    model.to(device)
    model.eval()

    # Read image (Use unicode safe reader)
    img = imread_unicode(args.image)
    if img is None:
        print(f"Error: Could not read image from {args.image}")
        return

    img_rgb = cv2.cvtColor(img, cv2.COLOR_BGR2RGB)
    img_tensor = torchvision.transforms.functional.to_tensor(img_rgb).to(device)

    # Inference
    with torch.no_grad():
        prediction = model([img_tensor])[0]

    scores = prediction['scores'].cpu().numpy()
    masks = prediction['masks'].cpu().numpy()
    boxes = prediction['boxes'].cpu().numpy()
    
    # Filter
    valid_indices = np.where(scores > args.threshold)[0]
    fruit_count = len(valid_indices)
    
    print(f"COUNT:{fruit_count}") # Print count for MATLAB to capture

    # Visualize
    res_img = img.copy()
    for idx in valid_indices:
        # Box
        box = boxes[idx].astype(int)
        cv2.rectangle(res_img, (box[0], box[1]), (box[2], box[3]), (0, 255, 0), 2)
        
        # Mask
        mask = masks[idx, 0]
        mask_thresholded = mask > 0.5
        
        # Overlay Red
        roi = res_img[mask_thresholded]
        # BGR: Red is (0, 0, 255)
        # Blend: 0.5 * original + 0.5 * red
        red_layer = np.zeros_like(roi)
        red_layer[:] = [0, 0, 255] 
        res_img[mask_thresholded] = cv2.addWeighted(roi, 0.5, red_layer, 0.5, 0)

    # Add text
    cv2.putText(res_img, f"Count: {fruit_count}", (10, 30), 
                cv2.FONT_HERSHEY_SIMPLEX, 1, (0, 255, 255), 2)

    # Save output (Use unicode safe writer)
    if imwrite_unicode(args.output, res_img):
        print(f"Output saved to {args.output}")
    else:
        print(f"Error saving output to {args.output}")

if __name__ == "__main__":
    main()
