#!/usr/bin/env bash
set -e

MODEL_PATH="../models/model.eim"
TEST_INPUT="../data/local-inference"
CLASSIFICATION_INFERENCR_PATH=../inference/classification.py
DETECTION_INFERENCE_PATH=../inference/detection.py
PROJECT_MODE="classification"

export EI_MODEL_PATH="$MODEL_PATH"


if [ "$PROJECT_MODE" = "classification" ]; then
    echo "Starting Local classification..."
    chmod +x "../inference/classification.py"
    python3 ../inference/classification.py "$TEST_INPUT"
else
    echo "Not a classification project"
    exit 1
fi
