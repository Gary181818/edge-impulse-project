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

        directory_count=0    
        for photo in "$LABEL_DIR"/*; do

            if [ -f "$photo" ]; then
                # upload logic
                directory_count=$((directory_count + 1))
                echo "Uploading $count: $LABEL_NAME/$photo"
                count=$((count - 1))

                chmod +r "$photo"
                edge-impulse-uploader \
                    --silent \
                    --category split \
                    --label "${LABEL_NAME}_${directory_count}" \
                    "$photo"
            fi
        done
    fi
done
