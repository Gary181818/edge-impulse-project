#!/usr/bin/env bash
set -e

PROJECT_ID="$EI_PROJECT_ID"
API_KEY="$EI_API_KEY"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

DATA_DIR="${1:-$PROJECT_ROOT/data/edge-impulse-training-data}"

upload_classification_data() {
    echo "Delete all existing sample on edge-impulse"

    # delete all existing sample in the project
    DELETE_DATA=$(curl -s --request POST \
    --url "https://studio.edgeimpulse.com/v1/api/${PROJECT_ID}/raw-data/delete-all" \
    --header "x-api-key: ${API_KEY}" | jq -r '.success')

    if [ "$DELETE_DATA" = "true" ]; then
        echo "success"
    else 
        echo "Failed"
    fi


    echo "Uploading data..."
    # for every label directory
    for LABEL_DIR in "$DATA_DIR"/*; do

        # if is a directory
        if [ -d "$LABEL_DIR" ]; then
            LABEL_NAME=$(basename "$LABEL_DIR")

            # for every photo in the label directory
            for photo in "$LABEL_DIR"/*; do

                if [ -f "$photo" ]; then
                    echo "$photo"
                    # counter decrement
                    echo "Uploading $count: $LABEL_NAME"
                    echo "photo dir: $photo"

                    RELATIVE_PHOTO_PATH="$(realpath --relative-to="$PROJECT_ROOT" "$photo")"

                    # upload photo
                    chmod +r "$photo"
                    edge-impulse-uploader \
                        --category split \
                        --label "$LABEL_NAME" \
                        "$RELATIVE_PHOTO_PATH"
                else
                    echo "Skipping non-file: $photo"
                fi
            done
        fi
    done

}

upload_detection_data() {
    echo "Delete all existing sample on edge-impulse"

    # delete all existing sample in the project
    DELETE_DATA=$(curl -s --request POST \
    --url "https://studio.edgeimpulse.com/v1/api/${PROJECT_ID}/raw-data/delete-all" \
    --header "x-api-key: ${API_KEY}" | jq -r '.success')

    if [ "$DELETE_DATA" = "true" ]; then
        echo "success"
    else 
        echo "Failed"
    fi

    echo "Uploading data..."
    # for every label directory
    for photo in "$DATA_DIR"/*; do
        if [ -f "$photo" ]; then
            echo "$photo"
            # counter decrement
            echo "photo dir: $photo"

            RELATIVE_PHOTO_PATH="$(realpath --relative-to="$PROJECT_ROOT" "$photo")"

            # upload photo
            chmod +r "$photo"
            edge-impulse-uploader \
                --category split \
                "$RELATIVE_PHOTO_PATH"
        else
            echo "Skipping non-file: $photo"
        fi
    done

    echo "Auto labeling..."

    list_training=$(curl -s --request GET \
    --url "https://studio.edgeimpulse.com/v1/api/${PROJECT_ID}/raw-data?category=training" \
    --header "x-api-key: ${API_KEY}" | jq -r '.samples[].id')

    list_testing=$(curl -s --request GET \
    --url "https://studio.edgeimpulse.com/v1/api/${PROJECT_ID}/raw-data?category=testing" \
    --header "x-api-key: ${API_KEY}" | jq -r '.samples[].id')

    directory_count=0
    echo "Bounding samples:"
    for ID in ${list_training} ${list_testing}; do
        echo "ID: $ID"

        # get autolabel result (results is already an array)
        bounding_boxes=$(curl -s --request POST \
            --url "https://studio.edgeimpulse.com/v1/api/${PROJECT_ID}/raw-data/${ID}/autolabel" \
            --header "Content-Type: application/json" \
            --header "x-api-key: ${API_KEY}" \
            --data '{
                "neuralNetwork": "yolov5"
            }' | jq '.results')

        # check empty
        if [ "$bounding_boxes" = "null" ] || [ "$bounding_boxes" = "[]" ]; then
            echo "No bounding boxes for sample ${ID}"
            continue
        fi

        # set bounding boxes
        set_bounding_box=$(curl -s --request POST \
            --url "https://studio.edgeimpulse.com/v1/api/${PROJECT_ID}/raw-data/${ID}/bounding-boxes" \
            --header "Content-Type: application/json" \
            --header "x-api-key: ${API_KEY}" \
            --data "$(jq -n --argjson boxes "$bounding_boxes" '{boundingBoxes: $boxes}')")

        echo "Bounding box set for sample ${ID}"

        sleep 1

    done
}

#Program starts here

echo "$SCRIPT_DIR"
echo "$PROJECT_ROOT"
echo "$PROJECT_MODE"

echo "$API_KEY"
echo "$PROJECT_ID"


if [ ! -d "$DATA_DIR" ]; then
    echo "not found directory: $DATA_DIR"
    exit 1
fi

echo "Directory Scanning..."
echo "------------------------------------"
if [ ! -d "$DATA_DIR" ]; then
    echo "not found directory: $DATA_DIR"
    exit 1
fi

case "$PROJECT_MODE" in
    "classification")
        upload_classification_data
        ;;
    "detection")
        upload_detection_data
        ;;
    *)
        echo "Unknown PROJECT_MODE: $PROJECT_MODE"
        exit 1
        ;;
esac

echo "Upload Success"
