#!/bin/bash

source = "$(dirname "$0")/../config.env"

if [ -z "$EI_API_KEY" ] || [ -z "$EI_PROJECT_ID"]; then
    echo "Missing EI_API_KEY or EI_PROJECT_ID in config.env"
    exit 1
fi

echo "=============================="
echo "Edge Impulse Model training..."
echo "=============================="


# trigger model training
echo "Triggering training pipline..."


