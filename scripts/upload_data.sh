#!/bin/bash
# source "$(dirname "$0")/config.env

if ! command -v edge-impulse-uploader &> /dev/null; then
    echo "not found edge-impulse-uploader, please install CLI"
    exit 1
fi

if ! command -v jq &> /dev/null; then
    echo "jq not found, installing..."
    sudo apt-get update
    sudo apt-get install -y jq
fi

DATA_DIR="../data/edge-impulse-training-data"

if [ ! -d "$DATA_DIR" ]; then
    echo "not found directory: $DATA_DIR"
    exit 1
fi

echo "Directory Scanning..."
echo "------------------------------------"

count=0
for LABEL_DIR in "$DATA_DIR"/*; do
    [ -d "$LABEL_DIR" ] || continue

    label="$(basename "$LABEL_DIR")"
    echo "Processing label: $label"

    for f in "$LABEL_DIR"/*; do
        [ -f "$f" ] || continue

        ((count++))

        dirname="$(dirname "$f")"
        filename="$(basename "$f")"

        ext="${filename##*.}"

        new="$dirname/${label}_${count}.${ext}"

        mv "$f" "$new"
    done
done

# delete all existing sample in the project
curl --request POST \
  --url https://studio.edgeimpulse.com/v1/api/847613/raw-data/delete-all \
  --header 'x-api-key: ei_3b3a662ca96bb65c7f0b594f1316af3bc221463bc942ad97384a56458ec24fef'

# for every label directory
for LABEL_DIR in "$DATA_DIR"/*; do

    # if is a directory
    if [ -d "$LABEL_DIR" ]; then
        LABEL_NAME=$(basename "$LABEL_DIR")

        # for every photo in the label directory
        directory_count=0    
        for photo in "$LABEL_DIR"/*; do

            if [ -f "$photo" ]; then
                # counter decrement
                directory_count=$((directory_count + 1))
                echo "Uploading $count: $LABEL_NAME/$photo"
                count=$((count - 1))

                # upload photo
                chmod +r "$photo"
                edge-impulse-uploader \
                    --silent \
                    --category split \
                    "$photo"
            else
                echo "Skipping non-file: $photo"
            fi
        done
    fi
done

list_training=$(curl -s --request GET \
  --url 'https://studio.edgeimpulse.com/v1/api/847613/raw-data?category=training' \
  --header 'x-api-key: ei_3b3a662ca96bb65c7f0b594f1316af3bc221463bc942ad97384a56458ec24fef' | jq -r '.samples[].id')

list_testing=$(curl -s --request GET \
  --url 'https://studio.edgeimpulse.com/v1/api/847613/raw-data?category=testing' \
  --header 'x-api-key: ei_3b3a662ca96bb65c7f0b594f1316af3bc221463bc942ad97384a56458ec24fef' | jq -r '.samples[].id')

directory_count=0
echo "Bounding samples:"
for ID in ${list_training}; do
    echo "ID: $ID"

    directory_count=$((directory_count + 1))
    # get bounding box from autolabel response
    bounding_boxes_response=$(curl -s --request POST \
        --url https://studio.edgeimpulse.com/v1/api/847613/raw-data/${ID}/autolabel \
        --header 'Content-Type: application/json' \
        --header 'x-api-key: ei_3b3a662ca96bb65c7f0b594f1316af3bc221463bc942ad97384a56458ec24fef' \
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
        --url https://studio.edgeimpulse.com/v1/api/847613/raw-data/${ID} \
        --header 'x-api-key: ei_3b3a662ca96bb65c7f0b594f1316af3bc221463bc942ad97384a56458ec24fef' | jq -r '.sample.filename')
	echo "$this_sample"

    # upload bounding box
    curl --request POST \
        --url https://studio.edgeimpulse.com/v1/api/847613/raw-data/${ID}/bounding-boxes \
        --header 'Content-Type: application/json' \
        --header 'x-api-key: ei_3b3a662ca96bb65c7f0b594f1316af3bc221463bc942ad97384a56458ec24fef' \
        --data "$(jq -n \
            --arg label "${this_sample}" \
            --argjson x "$bounding_box_x" \
            --argjson y "$bounding_box_y" \
            --argjson width "$bounding_box_width" \
            --argjson height "$bounding_box_height" \
            '{boundingBoxes: [{label: $label, x: $x, y: $y, width: $width, height: $height}]}')"
    
    curl --request POST \
        --url https://studio.edgeimpulse.com/v1/api/847613/raw-data/${ID}/edit-label \
        --header 'Content-Type: application/json' \
        --header 'x-api-key: ei_3b3a662ca96bb65c7f0b594f1316af3bc221463bc942ad97384a56458ec24fef' \
        --data '
        {
            "label": "${LABEL}_${directory_count}" 
        }'
    sleep 1

done

directory_count=0
echo "Bounding samples:"
for ID in ${list_testing}; do
    echo "ID: $ID"

    directory_count=$((directory_count + 1))
    # get bounding box from autolabel response
    bounding_boxes_response=$(curl --silent --request POST \
        --url https://studio.edgeimpulse.com/v1/api/847613/raw-data/${ID}/autolabel \
        --header 'Content-Type: application/json' \
        --header 'x-api-key: ei_3b3a662ca96bb65c7f0b594f1316af3bc221463bc942ad97384a56458ec24fef' \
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
        --url https://studio.edgeimpulse.com/v1/api/847613/raw-data/${ID} \
        --header 'x-api-key: ei_3b3a662ca96bb65c7f0b594f1316af3bc221463bc942ad97384a56458ec24fef' | jq -r '.sample.filename')

    # upload bounding box
    curl --request POST \
        --url https://studio.edgeimpulse.com/v1/api/847613/raw-data/${ID}/bounding-boxes \
        --header 'Content-Type: application/json' \
        --header 'x-api-key: ei_3b3a662ca96bb65c7f0b594f1316af3bc221463bc942ad97384a56458ec24fef' \
        --data "$(jq -n \
            --arg label "${this_sample}" \
            --argjson x "$bounding_box_x" \
            --argjson y "$bounding_box_y" \
            --argjson width "$bounding_box_width" \
            --argjson height "$bounding_box_height" \
            '{boundingBoxes: [{label: $label, x: $x, y: $y, width: $width, height: $height}]}')"
    
    curl --request POST \
        --url https://studio.edgeimpulse.com/v1/api/847613/raw-data/${ID}/edit-label \
        --header 'Content-Type: application/json' \
        --header 'x-api-key: ei_3b3a662ca96bb65c7f0b594f1316af3bc221463bc942ad97384a56458ec24fef' \
        --data '
        {
            "label": "${LABEL}_${directory_count}" 
        }'
    sleep 1

done
