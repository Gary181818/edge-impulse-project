#!/usr/bin/env bash
set -e

MODEL_PATH="../models/model.eim"
TEST_INPUT="data/local-inference"
INFERENCE_PATH="inference/inference.py"


echo "Starting local inference..."

# basic sanity checks
[ -f "$MODEL_PATH" ] || { echo "Model file not found: $MODEL_PATH"; exit 1; }
[ -f "$INFERENCE_PATH" ] || { echo "Inference script not found: $INFERENCE_PATH"; exit 1; }
[ -d "$TEST_INPUT" ] || { echo "Test input directory not found: $TEST_INPUT"; exit 1; }

chmod +x "$INFERENCE_PATH" 
chmod +x "$MODEL_PATH"

for photo in "$TEST_INPUT"/*; do 
	if [ -f "$photo" ]; then 
		echo "$photo"
		echo "photo dir: $photo"
		python3 "$INFERENCE_PATH" "$MODEL_PATH" "$photo"
	fi
done
