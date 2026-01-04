
import json

with open(r"F:\数字图像大作业\minne-apple-segmentation\train\train.json", 'r') as f:
    data = json.load(f)

print("Keys:", data.keys())
if "annotations" in data:
    print("Number of annotations:", len(data["annotations"]))
    print("First annotation:", data["annotations"][0])
