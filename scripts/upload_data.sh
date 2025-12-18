#!/usr/bin/env bash

PROJECT_ID="$EI_PROJECT_ID"
API_KEY="$EI_API_KEY"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

DATA_DIR="${1:-$PROJECT_ROOT/data/edge-impulse-training-data}"

if [ ! -d "$DATA_DIR" ]; then
    echo "not found directory: $DATA_DIR"
    exit 1
fi

echo "$SCRIPT_DIR"
echo "$PROJECT_ROOT"

echo "Directory Scanning..."
echo "------------------------------------"

count=0
for LABEL_DIR in "$DATA_DIR"/*; do
    [ -d "$LABEL_DIR" ] || continue

    label="$(basename "$LABEL_DIR")"
    echo "Processing label: $label"

    for f in "$LABEL_DIR"/*; do
        if [ ! -f "$f" ]; then 
		continue
	fi
        ((++count))
        dirname="$(dirname "$f")"
        filename="$(basename "$f")"
	
        ext="${filename##*.}"

        new="$dirname/${label}_${count}.${ext}"
        mv "$f" "$new"
    done
done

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
        directory_count=0    
        for photo in "$LABEL_DIR"/*; do

            if [ -f "$photo" ]; then
                echo "$photo"
                # counter decrement
                directory_count=$((directory_count + 1))
                echo "Uploading $count: $LABEL_NAME"
                echo "photo dir: $photo"
                count=$((count - 1))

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

    this_sample=$(curl -s --request GET \
        --url "https://studio.edgeimpulse.com/v1/api/${PROJECT_ID}/raw-data/${ID}" \
        --header "x-api-key: ${API_KEY}" | jq -r '.sample.filename')
    
    this_sample="${this_sample%%_*}"
	echo "$this_sample"

    # upload bounding box
    curl --request POST \
        --url "https://studio.edgeimpulse.com/v1/api/${PROJECT_ID}/raw-data/${ID}/bounding-boxes" \
        --header "Content-Type: application/json" \
        --header "x-api-key: ${API_KEY}" \
        --data "$(jq -n \
            --arg label "${this_sample}" \
            --argjson x "$bounding_box_x" \
            --argjson y "$bounding_box_y" \
            --argjson width "$bounding_box_width" \
            --argjson height "$bounding_box_height" \
            '{boundingBoxes: [{label: $label, x: $x, y: $y, width: $width, height: $height}]}')"
    sleep 1

done

directory_count=0
echo "Bounding samples:"
for ID in ${list_testing}; do
    echo "ID: $ID"

    directory_count=$((directory_count + 1))
    # get bounding box from autolabel response
    bounding_boxes_response=$(curl --silent --request POST \
        --url "https://studio.edgeimpulse.com/v1/api/${PROJECT_ID}/raw-data/${ID}/autolabel" \
        --header "Content-Type: application/json" \
        --header "x-api-key: ${API_KEY}" \
        --data ' 
        {
            "neuralNetwork": "yolov5"
        }')
    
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

    this_sample=$(curl -s --request GET \
        --url "https://studio.edgeimpulse.com/v1/api/${PROJECT_ID}/raw-data/${ID}" \
        --header "x-api-key: ${API_KEY}" | jq -r '.sample.filename')

    this_sample="${this_sample%%_*}"

    # upload bounding box
    curl --request POST \
        --url "https://studio.edgeimpulse.com/v1/api/${PROJECT_ID}/raw-data/${ID}/bounding-boxes" \
        --header "Content-Type: application/json" \
        --header "x-api-key: ${API_KEY}" \
        --data "$(jq -n \
            --arg label "${this_sample}" \
            --argjson x "$bounding_box_x" \
            --argjson y "$bounding_box_y" \
            --argjson width "$bounding_box_width" \
            --argjson height "$bounding_box_height" \
            '{boundingBoxes: [{label: $label, x: $x, y: $y, width: $width, height: $height}]}')"
    sleep 1

done
