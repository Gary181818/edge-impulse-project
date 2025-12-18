#!/usr/bin/env bash

source ../config/project.conf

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
    for ID in ${list_training}; do
        echo "ID: $ID"

        directory_count=$((directory_count + 1))
        # get bounding box from autolabel response
        bounding_boxes_response=$(curl -s --request POST \
            --url "https://studio.edgeimpulse.com/v1/api/${PROJECT_ID}/raw-data/${ID}/autolabel" \
            --header "Content-Type: application/json" \
            --header "x-api-key: ${API_KEY}" \
            --data ' 
            {
                "neuralNetwork": "yolov5"
            }')
        
        # echo "Bounding boxes response: $bounding_boxes_response"
        bounding_box_x=$(echo "$bounding_boxes_response" | jq '.results[].x')
        bounding_box_y=$(echo "$bounding_boxes_response" | jq '.results[].y')
        bounding_box_width=$(echo "$bounding_boxes_response" | jq '.results[].width')
        bounding_box_height=$(echo "$bounding_boxes_response" | jq '.results[].height')
        echo "x:${bounding_boxes_x} y:${bounding_boxes_y} height:${bounding_boxes_width} width:${bounding_boxes_height}"

        # check if bounding box values are valid
        if [ -z "$bounding_box_x" ] || [ -z "$bounding_box_y" ] || [ -z "$bounding_box_width" ] || [ -z "$bounding_box_height" ]; then
            echo "Failed to get bounding box coordinates for sample ID: $ID"
            continue
        fi
        sleep 1

    done
}

#Program starts here

echo "$SCRIPT_DIR"
echo "$PROJECT_ROOT"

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