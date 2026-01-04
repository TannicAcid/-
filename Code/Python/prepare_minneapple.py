import json
import os
import shutil
import numpy as np
import cv2
from PIL import Image
from tqdm import tqdm

def create_masks(json_path, source_img_dir, dest_root):
    # Setup directories
    dest_img_dir = os.path.join(dest_root, "images")
    dest_mask_dir = os.path.join(dest_root, "masks")
    os.makedirs(dest_img_dir, exist_ok=True)
    os.makedirs(dest_mask_dir, exist_ok=True)

    print(f"Loading annotations from {json_path}...")
    with open(json_path, 'r') as f:
        coco = json.load(f)

    # Map image_id to file_name
    images = {img['id']: img for img in coco['images']}
    
    # Map image_id to annotations
    img_to_anns = {img['id']: [] for img in coco['images']}
    if 'annotations' in coco:
        for ann in coco['annotations']:
            img_to_anns[ann['image_id']].append(ann)
    
    print(f"Processing {len(images)} images...")
    
    for img_id, img_info in tqdm(images.items()):
        file_name = img_info['file_name']
        src_img_path = os.path.join(source_img_dir, file_name)
        
        if not os.path.exists(src_img_path):
            print(f"Warning: Image {file_name} not found at {src_img_path}")
            continue
            
        # 1. Copy Image
        dest_img_path = os.path.join(dest_img_dir, file_name)
        if not os.path.exists(dest_img_path):
            shutil.copy2(src_img_path, dest_img_path)
            
        # 2. Create Mask
        # MinneApple images are typically 1280x720, but use info from JSON
        h = img_info['height']
        w = img_info['width']
        
        # Initialize mask with 0 (background)
        # We use uint16 to support > 255 instances if necessary, though uint8 usually suffices
        mask = np.zeros((h, w), dtype=np.uint8)
        
        anns = img_to_anns.get(img_id, [])
        instance_id = 1
        
        for ann in anns:
            if 'segmentation' not in ann:
                continue
            
            # MinneApple uses polygon segmentation
            for seg in ann['segmentation']:
                # seg is a list of [x1, y1, x2, y2, ...]
                poly = np.array(seg).reshape((-1, 2)).astype(np.int32)
                cv2.fillPoly(mask, [poly], instance_id)
            
            instance_id += 1
            if instance_id > 255:
                print(f"Warning: Too many instances in {file_name}, some might be merged if using uint8")
                
        # Save Mask
        # mask file name should match image file name (e.g. image1.png -> image1.png in masks folder)
        dest_mask_path = os.path.join(dest_mask_dir, file_name)
        
        # Save using PIL to ensure no compression artifacts change values
        Image.fromarray(mask).save(dest_mask_path)

if __name__ == "__main__":
    # Define paths
    # Assuming the script is run from project root
    base_dir = r"f:\数字图像大作业"
    
    # Train Set
    train_json = os.path.join(base_dir, r"minne-apple-segmentation\train\train.json")
    train_img_dir = os.path.join(base_dir, r"minne-apple-segmentation\train\images")
    train_dest = os.path.join(base_dir, r"Code\Data\train")
    
    if os.path.exists(train_json):
        print("Preparing Training Data...")
        create_masks(train_json, train_img_dir, train_dest)
    else:
        print(f"Error: {train_json} not found.")

    # Test Set (Optional, but good for validation if we had labels, but MinneApple test usually has no public labels)
    # If test.json exists and has annotations, we can do it.
    # Usually competitions don't provide test labels.
    # Let's check if test.json has annotations.
    
    # We will stick to training data for now.
