#!/usr/bin/env bash
set -e

MODEL="./model.eim"
IMAGE_DIR="./data/local-inference"
RESULT_DIR="./results"
OUTPUT_DIR="./output"

# 基本檢查
[ -x "$MODEL" ] || { echo "Model not executable"; exit 1; }
command -v python3 >/dev/null || { echo "python3 not found"; exit 1; }

mkdir -p "$RESULT_DIR" "$OUTPUT_DIR"

for img in "$IMAGE_DIR"/*.{jpg,png}; do
    [ -f "$img" ] || continue

    name=$(basename "$img")
    base="${name%.*}"

    json="$RESULT_DIR/$base.json"
    out_img="$OUTPUT_DIR/${base}_out.jpg"

    echo "================================="
    echo "Processing image: $name"

    # 1. Inference
    if "$MODEL" \
        --input "$img" \
        --output-format json \
        > "$json"; then
        echo "Inference done"
    else
        echo "Inference failed: $name"
        continue
    fi

    # 2. Draw bounding boxes
    python3 - <<EOF
from draw_bbox import draw
draw("$img", "$json", "$out_img")
EOF

    echo "Output saved: $out_img"
done

echo "All images processed."