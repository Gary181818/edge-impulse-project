#!/bin/bash

# Load config.env from parent directory
source "$(dirname "$0")/../config.env"

if [ -z "$EI_API_KEY" ] || [ -z "$EI_PROJECT_ID" ]; then
    echo "EI_API_KEY 或 EI_PROJECT_ID 未設定"
    exit 1
fi

echo "Starting retraining..."
echo "Project ID: $EI_PROJECT_ID"

# ================================
# Start retraining job
# ================================
JOB_ID=$(curl -request POST \
  --url "https://studio.edgeimpulse.com/v1/api/${EI_PROJECT_ID}/jobs/retrain" \
  --header "x-api-key: ${EI_API_KEY}" | jq -r '.id')

if [ -z "$JOB_ID" ] || [ "$JOB_ID" = "null" ]; then
    echo "❌ 無法啟動模型訓練"
    echo "${JOB_ID}"
    exit 1
fi

echo "Training job started: $JOB_ID"

# ================================
# Poll job status
# ================================
echo "Waiting for job to complete..."

while true; do
    JSON=$(curl -s \
        "https://studio.edgeimpulse.com/v1/api/${EI_PROJECT_ID}/jobs/${JOB_ID}/status" \
        -H "x-api-key: ${EI_API_KEY}")

    HAS_FIELD = $(echo "$JSON" | jq 'has("finishSuccessful")')

    if [ "$HAS_FIELD" = false ]; then
        echo "Job is still running..."
        sleep 5
        continue
    else 
        FINISH_SUCCESSFUL=$(echo "$JSON" | jq -r '.finishSuccessful')
        if [ "$FINISH_SUCCESSFUL" = "true" ]; then
            echo "模型訓練完成"
            exit 0
        else
            echo "模型訓練失敗"
            exit 1
        break
    fi 
    sleep 5
done