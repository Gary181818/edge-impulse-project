#!/usr/bin/env pythojn3
import sys
import cv2
import numpy as np
from edge_impulse_linux.runner import ImpulseRunner

def main():
	if len(sys.argv) != 3:
		print("Using methods: python3 classify_mod.py <model.eim> <Photo>")
		sys.exit(1)
	model_path = sys.argv[1]
	image_path = sys.argv[2]
	print(f"loading model: {model_path}")
	print(f"loading image: {image_path}")
	
	runner = ImpulseRunner(model_path)
	try:
		model_info = runner.init()
		print(f"model flag:  {model_info['model_parameters']['labels']}")
		
		width = model_info['model_parameters']['image_input_width']
		height = model_info['model_parameters']['image_input_height']
		img = cv2.imread(image_path)
		img_rgb = cv2.cvtColor(img, cv2.COLOR_BGR2RGB)
		img_gray = cv2.cvtColor(img_rgb, cv2.COLOR_RGB2GRAY)
		img_resized = cv2.resize(img_gray, (width, heigh))

		img_float = img_resize.astype('float32')
		img_processed = img_float.flatten()

		result = runner.classify(img_processed)
		
		if 'bounding_boxes' in result['result']:
			for i, box in enumerate(result['result']['bounding_boxes']):
				print(f"object {i+1}: {box['label']} ({box['value']:.2f})")
	finally:
		runner.stop()
if __name__ == "__main__":
	main()

