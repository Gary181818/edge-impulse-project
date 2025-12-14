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

curl --request POST \
  --url https://studio.edgeimpulse.com/v1/api/{projectId}/raw-data/delete-all \
  --header 'x-api-key: ei_3b3a662ca96bb65c7f0b594f1316af3bc221463bc942ad97384a56458ec24fef'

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
                
                sample_id=$(curl --silent --request GET \
                    --url https://studio.edgeimpulse.com/v1/api/847613/raw-data/last-uploaded \
                    --header 'x-api-key: ei_3b3a662ca96bb65c7f0b594f1316af3bc221463bc942ad97384a56458ec24fef' | jq -r '.id')

                if [ -z "$sample_id" ]; then
                    echo "Error: Could not retrieve last uploaded sample ID. Skipping $photo."
                    continue
                fi

                curl --silent --request POST \
                    --url https://studio.edgeimpulse.com/v1/api/847613/raw-data/${sample_id}/autolabel \
                    --header 'Content-Type: application/json' \
                    --header 'x-api-key: ei_3b3a662ca96bb65c7f0b594f1316af3bc221463bc942ad97384a56458ec24fef' \
                    --data ' 
                    {
                        "neuralNetwork": "yolov5"
                    }'
                
                bounding_boxes_response=$(curl --silent --request POST \
                    --url https://studio.edgeimpulse.com/v1/api/847613/raw-data/${sample_id}/autolabel \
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

                if [ -z "$bounding_box_x" ] || [ -z "$bounding_box_y" ] || [ -z "$bounding_box_width" ] || [ -z "$bounding_box_height" ]; then
                    echo "Failed to get bounding box coordinates for sample ID: $sample_id"
                    continue
                fi

                curl --request POST \
                    --url https://studio.edgeimpulse.com/v1/api/847613/raw-data/${sample_id}/bounding-boxes \
                    --header 'Content-Type: application/json' \
                    --header 'x-api-key: ei_3b3a662ca96bb65c7f0b594f1316af3bc221463bc942ad97384a56458ec24fef' \
                    --data '
                    {
                    "boundingBoxes": [
                        {
                            "label": "'${LABEL_NAME}'",
                            "x": ${bounding_box_x},
                            "y": ${bounding_box_y},
                            "width": ${bounding_box_width},
                            "height": ${bounding_box_height}
                        }
                    ]}'

            else
                echo "Skipping non-file: $photo"
            fi
        done
    fi
done
