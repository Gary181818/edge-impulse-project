#!/usr/bin/env python3
import os
from pathlib import Path
import cv2
from edge_impulse_linux.runner import ImpulseRunner

MODEL_PATH = "./models/model.eim"
DATA_DIR = Path("./data/local-inference")

def main():
    print(f"Loading model: {MODEL_PATH}")
    print(f"Loading image dir: {DATA_DIR}")

    runner = ImpulseRunner(MODEL_PATH)

    try:
        model_info = runner.init()
        labels = model_info["model_parameters"]["labels"]
        print(f"Model labels: {labels}")

        for label_dir in DATA_DIR.iterdir():
            if not label_dir.is_dir():
                continue

            true_label = label_dir.name

            for image_path in label_dir.iterdir():
                if image_path.suffix.lower() not in [".jpg", ".jpeg", ".png"]:
                    continue

                img = cv2.imread(str(image_path))
                if img is None:
                    continue

                # OpenCV BGR → RGB
                img_rgb = cv2.cvtColor(img, cv2.COLOR_BGR2RGB)

                # ❗直接丟 image，不要自己 resize / flatten
                _, result = runner.classify(img_rgb)

                classification = result["classification"]
                pred_label, confidence = max(
                    classification.items(),
                    key=lambda x: x[1]
                )

                print(
                    f"[{true_label}] {image_path.name} → "
                    f"{pred_label} ({confidence:.3f})"
                )

    finally:
        runner.stop()

if __name__ == "__main__":
    main()