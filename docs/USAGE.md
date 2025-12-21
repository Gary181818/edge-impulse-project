# Usage Guide

This document explains how to use **Edge Impulse Automation** after setup is complete.

It focuses on **how the tool behaves** and **how data should be prepared**.

---

## Entry Point

Run the tool using:

```bash
./main.sh
```

You will be presented with an interactive menu.

---

## Menu Overview

```text
1) Run full pipeline
2) Init project only
3) Upload data only
4) Download model only
5) Run local inference only
0) Exit
```

---

## Typical Workflow

A typical workflow follows this order:

1. Initialize project
2. Upload training data
3. Train model in Edge Impulse Studio
4. Download trained model
5. Run local inference

Each step can also be executed independently.

---

## Project Initialization

Select:

```text
2) Init project only
```

Choose one of the following project types:

- Image Classification
- Image Object Detection

The selected mode is saved to:

```text
config/project.conf
```

This file is managed automatically by the tool.

---

## Training Data Preparation

### Image Classification

```text
data/
 └─ edge-impulse-training-data/
     ├─ label_1/
     │   ├─ image1.jpg
     │   └─ image2.jpg
     └─ label_2/
         ├─ image3.jpg
```

- Folder names are used as labels
- Supported formats: JPG, PNG

---

### Image Object Detection

```text
data/
 └─ edge-impulse-training-data/
     ├─ image1.jpg
     ├─ image2.jpg
```

- Simply place images in the directory
- No labels or annotation files are required
- Bounding box annotation is done later in Edge Impulse Studio

---

## Uploading Training Data

Select:

```text
3) Upload data only
```

The tool uploads images based on the selected project mode.

---

## Training Models

Model training is performed inside **Edge Impulse Studio**.

This tool does not modify impulses or training parameters.

Wait until training completes successfully before continuing.

---

## Downloading the Model

Select:

```text
4) Download model only
```

This downloads the latest trained model for local inference.

---

## Local Inference

Place test images into:

```text
data/
 └─ local-inference/
     ├─ test1.jpg
     ├─ test2.jpg
```

Then select:

```text
5) Run local inference only
```

- Images in this folder are **not uploaded**
- Used only for local testing and validation

---

## Full Pipeline

Select:

```text
1) Run full pipeline
```

This runs all steps sequentially with confirmation prompts.

---

## Exit

Select:

```text
0) Exit
```

to quit the tool.

