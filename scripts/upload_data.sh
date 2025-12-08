#!/bin/bash
# source "$(dirname "$0")/config.env

if ! command -v edge-impulse-uploader &> /dev/null; then
    echo "not found edge-impulse-uploader, please install CLI"
    exit 1
fi

DATA_DIR="../data"

if [ ! -d "$DATA_DIR" ]; then
    echo "not found directory: $DATA_DIR"
    exit 1
fi

echo "Directory Scanning..."
echo "------------------------------------"

count=0
for LABEL_DIR in "$DATA_DIR"/*; do
    if [ -d "$LABEL_DIR" ]; then
        for photo in "$LABEL_DIR"/*; do
            count=$((count + 1))
        done
    fi
done

for LABEL_DIR in "$DATA_DIR"/*; do

    if [ -d "$LABEL_DIR" ]; then
        LABEL_NAME=$(basename "$LABEL_DIR")
    
        for photo in "$LABEL_DIR"/*; do

            # echo "upload label: $LABEL_NAME"
            # echo "dir source: $LABEL_DIR"
            # echo "photo source: $photo"
            if [ -f "$photo" ]; then
                # upload logic
                echo -ne "Uploading $count: $LABEL_NAME/$photo\r"
                count=$((count - 1))

                edge-impulse-uploader \
                    --api-key "$EI_API_KEY" \
                    --category split \
                    --label "$LABEL_NAME" \
                    "$photo"
            fi
        done
    fi
done
