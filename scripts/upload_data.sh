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
                
                # get last uploaded sample ID
                # sample_id=$(curl --silent --request GET \
                #     --url https://studio.edgeimpulse.com/v1/api/847613/raw-data/last-uploaded \
                #     --header 'x-api-key: ei_3b3a662ca96bb65c7f0b594f1316af3bc221463bc942ad97384a56458ec24fef' | jq -r '.id')
                
                # get bounding box from autolabel response
                # bounding_boxes_response=$(curl --silent --request POST \
                #     --url https://studio.edgeimpulse.com/v1/api/847613/raw-data/${sample_id}/autolabel \
                #     --header 'Content-Type: application/json' \
                #     --header 'x-api-key: ei_3b3a662ca96bb65c7f0b594f1316af3bc221463bc942ad97384a56458ec24fef' \
                #     --data ' 
                #     {
                #         "neuralNetwork": "yolov5"
                #     }')
                
                # echo "Bounding boxes response: $bounding_boxes_response"
                # bounding_box_x=$(echo "$bounding_boxes_response" | jq '.boundingBoxes[0].x')
                # bounding_box_y=$(echo "$bounding_boxes_response" | jq '.boundingBoxes[0].y')
                # bounding_box_width=$(echo "$bounding_boxes_response" | jq '.boundingBoxes[0].width')
                # bounding_box_height=$(echo "$bounding_boxes_response" | jq '.boundingBoxes[0].height')

                # # check if bounding box values are valid
                # if [ -z "$bounding_box_x" ] || [ -z "$bounding_box_y" ] || [ -z "$bounding_box_width" ] || [ -z "$bounding_box_height" ]; then
                #     echo "Failed to get bounding box coordinates for sample ID: $sample_id"
                #     continue
                # fi

                # # upload bounding box
                # curl --request POST \
                #     --url https://studio.edgeimpulse.com/v1/api/847613/raw-data/${sample_id}/bounding-boxes \
                #     --header 'Content-Type: application/json' \
                #     --header 'x-api-key: ei_3b3a662ca96bb65c7f0b594f1316af3bc221463bc942ad97384a56458ec24fef' \
                #     --data '
                #     {
                #     "boundingBoxes": [
                #         {
                #             "label": "'${LABEL_NAME}'",
                #             "x": ${bounding_box_x},
                #             "y": ${bounding_box_y},
                #             "width": ${bounding_box_width},
                #             "height": ${bounding_box_height}
                #         }
                #     ]}'
                
                # curl --request POST \
                #     --url https://studio.edgeimpulse.com/v1/api/847613/raw-data/${sample_id}/edit-label \
                #     --header 'Content-Type: application/json' \
                #     --header 'x-api-key: ei_3b3a662ca96bb65c7f0b594f1316af3bc221463bc942ad97384a56458ec24fef' \
                #     --data '
                #     {
                #         "label": "${LABEL_NAME}_${directory_count}" 
                #     }'

            # if is a file
            else
                echo "Skipping non-file: $photo"
            fi
        done
    fi
done

list_training=$(curl --request GET \
  --url 'https://studio.edgeimpulse.com/v1/api/847613/raw-data?category=training' \
  --header 'x-api-key: ei_3b3a662ca96bb65c7f0b594f1316af3bc221463bc942ad97384a56458ec24fef' | jq -c '.data[] | {id: .id, label: .label}')

list_testing=$(curl --request GET \
  --url 'https://studio.edgeimpulse.com/v1/api/847613/raw-data?category=testing' \
  --header 'x-api-key: ei_3b3a662ca96bb65c7f0b594f1316af3bc221463bc942ad97384a56458ec24fef' | jq -c '.data[] | {id: .id, label: .label}')

directory_count=0
echo "Bounding samples:"
for SAMPLE in $(echo "$list_training" | jq -c '.'); do
    ID=$(echo "$SAMPLE" | jq -r '.id')
    LABEL=$(echo "$SAMPLE" | jq -r '.label')
    echo "ID: $ID, Label: $LABEL"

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
    
    echo "Bounding boxes response: $bounding_boxes_response"
    bounding_box_x=$(echo "$bounding_boxes_response" | jq '.boundingBoxes[0].x')
    bounding_box_y=$(echo "$bounding_boxes_response" | jq '.boundingBoxes[0].y')
    bounding_box_width=$(echo "$bounding_boxes_response" | jq '.boundingBoxes[0].width')
    bounding_box_height=$(echo "$bounding_boxes_response" | jq '.boundingBoxes[0].height')

    # check if bounding box values are valid
    if [ -z "$bounding_box_x" ] || [ -z "$bounding_box_y" ] || [ -z "$bounding_box_width" ] || [ -z "$bounding_box_height" ]; then
        echo "Failed to get bounding box coordinates for sample ID: $ID"
        continue
    fi

    # upload bounding box
    curl --request POST \
        --url https://studio.edgeimpulse.com/v1/api/847613/raw-data/${ID}/bounding-boxes \
        --header 'Content-Type: application/json' \
        --header 'x-api-key: ei_3b3a662ca96bb65c7f0b594f1316af3bc221463bc942ad97384a56458ec24fef' \
        --data '
        {
        "boundingBoxes": [
            {
                "label": "'${LABEL}'",
                "x": ${bounding_box_x},
                "y": ${bounding_box_y},
                "width": ${bounding_box_width},
                "height": ${bounding_box_height}
            }
        ]}'
    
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
for SAMPLE in $(echo "$list_testing" | jq -c '.'); do
    ID=$(echo "$SAMPLE" | jq -r '.id')
    LABEL=$(echo "$SAMPLE" | jq -r '.label')
    echo "ID: $ID, Label: $LABEL"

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
    
    echo "Bounding boxes response: $bounding_boxes_response"
    bounding_box_x=$(echo "$bounding_boxes_response" | jq '.boundingBoxes[0].x')
    bounding_box_y=$(echo "$bounding_boxes_response" | jq '.boundingBoxes[0].y')
    bounding_box_width=$(echo "$bounding_boxes_response" | jq '.boundingBoxes[0].width')
    bounding_box_height=$(echo "$bounding_boxes_response" | jq '.boundingBoxes[0].height')

    # check if bounding box values are valid
    if [ -z "$bounding_box_x" ] || [ -z "$bounding_box_y" ] || [ -z "$bounding_box_width" ] || [ -z "$bounding_box_height" ]; then
        echo "Failed to get bounding box coordinates for sample ID: $ID"
        continue
    fi

    # upload bounding box
    curl --request POST \
        --url https://studio.edgeimpulse.com/v1/api/847613/raw-data/${ID}/bounding-boxes \
        --header 'Content-Type: application/json' \
        --header 'x-api-key: ei_3b3a662ca96bb65c7f0b594f1316af3bc221463bc942ad97384a56458ec24fef' \
        --data '
        {
        "boundingBoxes": [
            {
                "label": "'${LABEL}'",
                "x": ${bounding_box_x},
                "y": ${bounding_box_y},
                "width": ${bounding_box_width},
                "height": ${bounding_box_height}
            }
        ]}'
    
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
