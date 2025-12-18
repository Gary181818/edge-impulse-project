#!/usr/bin/env python3

import sys
import os
from edge_impulse_linux.image import ImageImpulseRunner


MODEL_PATH = "../models/model.eim"

def infer_image(runner, image_path):
    """對單張圖片做分類"""
    features, result = runner.classify(image_path)

    if "classification" not in result["result"]:
        raise RuntimeError("No classification result returned")

    return result["result"]["classification"]


def run_single_image(runner, image_path):
    print(f"\n[INFO] Inferencing image: {image_path}")

    classification = infer_image(runner, image_path)

    # 依 confidence 排序
    sorted_result = sorted(
        classification.items(),
        key=lambda x: x[1],
        reverse=True
    )

    for label, score in sorted_result:
        print(f"  {label:15s}: {score:.4f}")


def run_directory(runner, directory):
    images = [
        os.path.join(directory, f)
        for f in os.listdir(directory)
        if f.lower().endswith((".jpg", ".png", ".jpeg"))
    ]

    if not images:
        raise RuntimeError("No images found in directory")

    for img in images:
        run_single_image(runner, img)


def main():
    if len(sys.argv) != 2:
        print("Usage:")
        print("  python classification.py <image|directory>")
        sys.exit(1)

    input_path = sys.argv[1]

    if not os.path.exists(input_path):
        print(f"Path not found: {input_path}")
        sys.exit(1)

    print("[INFO] Loading Edge Impulse model...")
    with ImageImpulseRunner(MODEL_PATH) as runner:

        if os.path.isfile(input_path):
            run_single_image(runner, input_path)
        else:
            run_directory(runner, input_path)


if __name__ == "__main__":
    main()
