#!/bin/bash
set -e

# ========== 基本設定 ==========
PROJECT_ID="${EI_PROJECT_ID}"
API_KEY="${EI_API_KEY}"

BASE_URL="https://studio.edgeimpulse.com/v1/api"
HEADERS=(
  -H "x-api-key: ${API_KEY}"
  -H "Content-Type: application/json"
)

# ========== Step 1: 建立 Impulse ==========
echo "Creating image classification impulse..."

CREATE_IMPULSE_PAYLOAD=$(cat <<EOF
{
  "name": "Auto Image Classification Impulse",
  "type": "default",

  "inputBlocks": [
    {
      "id": 1,
      "type": "image",
      "name": "Image input",
      "title": "Image",
      "imageWidth": 96,
      "imageHeight": 96,
      "resizeMode": "fit-short",
      "resizeMethod": "lanczos3",
      "cropAnchor": "center"
    }
  ],

  "dspBlocks": [
    {
      "id": 2,
      "type": "image",
      "name": "Image processing",
      "title": "Image",
      "input": 1,
      "implementationVersion": 1
    }
  ],

  "learnBlocks": [
    {
      "id": 3,
      "type": "keras",
      "name": "Transfer Learning (Images)",
      "title": "Image classification",
      "dsp": [2]
    }
  ]
}
EOF
)

CREATE_RESPONSE=$(curl -s -X POST \
  "${BASE_URL}/${PROJECT_ID}/impulse" \
  "${HEADERS[@]}" \
  -d "${CREATE_IMPULSE_PAYLOAD}"
)

SUCCESS=$(echo "$CREATE_RESPONSE" | jq -r '.success')
IMPULSE_ID=$(echo "$CREATE_RESPONSE" | jq -r '.id')

if [[ "$SUCCESS" != "true" ]]; then
  echo "Failed to create impulse"
  echo "$CREATE_RESPONSE"
  exit 1
fi

echo "Impulse created (ID=${IMPULSE_ID})"

# ========== Step 2: Trigger Training ==========
echo "Triggering training job..."

TRAIN_RESPONSE=$(curl -s -X POST \
  "${BASE_URL}/${PROJECT_ID}/jobs/train" \
  "${HEADERS[@]}"
)

JOB_ID=$(echo "$TRAIN_RESPONSE" | jq -r '.id')

if [[ "$JOB_ID" == "null" ]]; then
  echo "Failed to trigger training"
  echo "$TRAIN_RESPONSE"
  exit 1
fi

echo "Training job started (JOB_ID=${JOB_ID})"

# ========== Step 3: Poll Training Status ==========
echo "Polling training status..."

while true; do
  STATUS_RESPONSE=$(curl -s -X GET \
    "${BASE_URL}/${PROJECT_ID}/jobs/${JOB_ID}" \
    "${HEADERS[@]}"
  )

  FINISHED=$(echo "$STATUS_RESPONSE" | jq -r '.finishedSuccessful')
  ERROR=$(echo "$STATUS_RESPONSE" | jq -r '.error')

  if [[ "$FINISHED" == "true" ]]; then
    echo "Training finished successfully"
    break
  fi

  if [[ "$ERROR" != "null" && "$ERROR" != "" ]]; then
    echo "Training failed:"
    echo "$ERROR"
    exit 1
  fi

  echo "Training still running..."
  sleep 15
done

echo "All done."