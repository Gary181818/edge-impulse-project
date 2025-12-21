#!/usr/bin/env bash
set -e

RESULT_FILE="models/model.eim"
PROJECT_ID="${EI_PROJECT_ID}"
API_KEY="${EI_API_KEY}"
MIN_SIZE=100   # bytes

echo "Your system framework (uname -a):"
uname -a
echo

echo "Select your framework:"
echo "1) Linux (AARCH64)"
echo "2) Linux (ARMv7)"
echo "3) Linux (x86_64)"
echo "4) 

read -r -p "Enter choice [1/2/3]: " choice

case "$choice" in
    1) USER_SYSTEM="runner-linux-aarch64" ;;
    2) USER_SYSTEM="runner-linux-armv7" ;;
    3) USER_SYSTEM="runner-linux-x86_64" ;;
    *)
        echo "Invalid choice"
        exit 1
        ;;
esac

echo
echo "Start downloading model..."
echo "Project ID : $PROJECT_ID"
echo "Target     : $USER_SYSTEM"
echo

echo "Preparing models directory..."

if [[ -d "models" ]]; then
    echo "Clearing existing models:"
    ls -lh models
    rm -f models/*
else
    mkdir -p models
fi

echo "Models directory ready."
echo


curl -L --silent --fail \
    "https://studio.edgeimpulse.com/v1/api/${PROJECT_ID}/deployment/download?type=${USER_SYSTEM}" \
    -H "Accept: application/zip" \
    -H "x-api-key: ${API_KEY}" \
    -o "$RESULT_FILE"

echo "Verifying model file..."

if [ -f "$RESULT_FILE" ]; then
    filesize=$(wc -c < "$RESULT_FILE")
    if [ "$filesize" -ge "$MIN_SIZE" ]; then
        echo "Model downloaded successfully: ${filesize} bytes"
        echo "Location: $RESULT_FILE"
    else
        echo "Model file too small (${filesize} bytes)."
        echo "Likely build not ready or API returned an error."
        exit 1
    fi
else
    echo "model.eim not found."
    exit 1
fi

