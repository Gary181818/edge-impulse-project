#!/bin/bash
# source "$(dirname "$0")/config.env

if ! command -v edge-impulse-uploader &> /dev/null; then
    echo "not fund edge-impulse-uploader, please install CLI"
    exit 1
fi

if [ ! -d "$DATA_DIR" ]; then
    echo "not fund directory: $DATA_DIR"
    exit 1
fi

echo "Directory Scanning..."
echo "------------------------------------"

for LABEL_DIR in "$DATA_DIR"/*; do
    if[ -d "$LABEL_DIR" ]; then
        LABEL_NAME=$(basename "$LABEL_DIR")

        echo "upload label: $LABEL_NAME"
        echo "dir source: $LABEL_DIR"

        edge-impulse-uploader \
            --directory "$LABEL_DIR" \
            --category split \
            --label "$LABEL_NAME"

        if []


