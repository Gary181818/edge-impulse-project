#!/bin/bash

source "$(dirname "$0")/config.env"

if [ -z "$EI_API_KEY" ] || [ -z "$EI_PROJECT_ID" ]; then
    echo "❌ EI_API_KEY 或 EI_PROJECT_ID 未設定"
    exit 1
fi

echo "Starting retraining..."
echo "Project ID: $EI_PROJECT_ID"

# ================================
# Start training job (POST)
# ================================

JOB_ID=$(curl --request POST \
  --url https://studio.edgeimpulse.com/v1/api/{"$EI_PROJECT_ID"}/jobs/retrain \
  --header 'x-api-key: {"$EI_API_KEY"}')

if [ "$JOB_ID" = "null" ] || [ -z "$JOB_ID" ]; then
    echo "無法啟動模型訓練"
    exit 1
fi

echo "Training job started: $JOB_ID"

# ================================
# Poll job status
# ================================
echo "Waiting for job to complete..."

while true; do
    STATUS=$(curl -s "https://studio.edgeimpulse.com/v1/api/${EI_PROJECT_ID}/jobs/${JOB_ID}" \
        -H "x-api-key: ${EI_API_KEY}" | jq -r '.status')

    echo "   ➤ Status: $STATUS"

    if [ "$STATUS" = "completed" ]; then
        echo "✅ Training completed!"
        break
    fi

    if [ "$STATUS" = "failed" ]; then
        echo "Training failed"
        exit 1
    fi

    sleep 5
done