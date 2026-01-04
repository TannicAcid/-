
import json
import os
import numpy as np
from PIL import Image, ImageDraw

def convert_coco_to_masks(json_path, images_dir, masks_dir):
    print(f"Loading annotations from {json_path}...")
    with open(json_path, 'r') as f:
        data = json.load(f)
    
    # Create masks directory if not exists
    if not os.path.exists(masks_dir):
        os.makedirs(masks_dir)
        print(f"Created directory: {masks_dir}")
    
    # Map image_id to annotations
    img_to_anns = {}
    for ann in data['annotations']:
        img_id = ann['image_id']
        if img_id not in img_to_anns:
            img_to_anns[img_id] = []
        img_to_anns[img_id].append(ann)
    
    # Process each image
    print(f"Processing {len(data['images'])} images...")
    for img_info in data['images']:
        img_id = img_info['id']
        file_name = img_info['file_name']
        width = img_info['width']
        height = img_info['height']
        
        # Create blank mask (L mode for 8-bit pixels)
        mask = Image.new('L', (width, height), 0)
        draw = ImageDraw.Draw(mask)
        
        anns = img_to_anns.get(img_id, [])
        
        # Draw each annotation with a unique ID
        # IDs start from 1. 0 is background.
        for i, ann in enumerate(anns):
            obj_id = i + 1
            if 'segmentation' in ann:
                # Handle polygon
                for seg in ann['segmentation']:
                    # seg is a list of coordinates [x1, y1, x2, y2, ...]
                    poly = [(seg[j], seg[j+1]) for j in range(0, len(seg), 2)]
                    draw.polygon(poly, fill=obj_id)
        
        # Save mask
        mask_path = os.path.join(masks_dir, file_name)
        mask.save(mask_path)
        
    print("Conversion complete!")

if __name__ == "__main__":
    json_path = r"F:\数字图像大作业\minne-apple-segmentation\train\train.json"
    images_dir = r"F:\数字图像大作业\minne-apple-segmentation\train\images"
    masks_dir = r"F:\数字图像大作业\minne-apple-segmentation\train\masks"
    
    convert_coco_to_masks(json_path, images_dir, masks_dir)
