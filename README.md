# Edge Impulse Automation

> A personal yet professional open-source CLI tool that automates Edge Impulse image workflows — from dataset upload to local inference — using a guided, menu-driven interface.

This repository provides a **command-line automation tool** for Edge Impulse image projects. It is designed for users who want to **run Edge Impulse pipelines locally without repeatedly clicking through Edge Impulse Studio**.

The tool guides you step by step and allows you to:

- Initialize an Edge Impulse image project
- Upload datasets
- Train models in Edge Impulse Studio
- Download trained models
- Run local inference

No prior knowledge of Edge Impulse APIs is required.

---

## Quick Start

```bash
git clone https://github.com/Gary181818/edge-impulse-project.git
cd edge-impulse-project

cp config/config.env.example config/config.env
# edit config/config.env with your API key and project info

chmod +x main.sh
./main.sh
```

You will be guided through the workflow via an interactive menu.

---

## System Requirements

This tool is intended for **Linux** environments.

Required dependencies:

- Bash
- `curl`
- `jq`
- `python3`
- Edge Impulse CLI (`edge-impulse-uploader`)

Install Edge Impulse CLI:

```bash
npm install -g edge-impulse-cli
```

The tool automatically checks all dependencies before execution.

---

## Configuration

### 1. Edge Impulse Credentials

Create the file:

```text
config/config.env
```

Example:

```bash
EI_API_KEY="your_edge_impulse_api_key"
EI_PROJECT_ID="your_project_id"
```

You can find these values in **Edge Impulse Studio → Settings**.

---

### 2. Project Mode Configuration

Project mode is stored in:

```text
config/project.conf
```

This file is **automatically created** when you initialize the project. You do not need to edit it manually.

---

## Dataset Preparation

### Image Classification

Prepare your dataset using the following structure:

```text
├── README.md
├── config
│   ├── config.env.example
│   └── project.conf
├── data
│   ├── edge-impulse-training-data
│   │   ├── Audi
│   │   │   ├── 1.jpg
│   │   │   ├── 2.jpg
│   │   │   └── 3.jpg
│   │   └── Toyota
│   │       ├── 1.jpg
│   │       ├── 2.jpg
│   │       └── 3.jpg
│   └── local-inference
│       ├── 1.jpg
│       └── 2.jpg
├── docs
│   ├── REPORT.md
│   ├── SETUP.md
│   └── USAGE.md
├── inference
│   └── inference.py
├── logs
├── main.sh
├── models
├── results
└── scripts
    ├── download_model.sh
    ├── init_project.sh
    ├── pre_do.sh
    ├── run_inference.sh
    ├── train_model.sh
    └── upload_data.sh
```

- Folder names are used as labels
- Supported formats: JPG, PNG

---

### Image Object Detection

For object detection projects, each image must have a corresponding bounding box annotation.

Example annotation format:

```json
{
  "boundingBoxes": [
    {
      "label": "object",
      "x": 120,
      "y": 80,
      "width": 200,
      "height": 300
    }
  ]
}
```

---

## Using the Tool

Run the main entry point:

```bash
./main.sh
```

You will see the following menu:

```text
1) Run full pipeline
2) Init project only
3) Upload data only
4) Download model only
5) Run local inference only
0) Exit
```

---

## Menu Options Explained

### 1. Run Full Pipeline

Runs the complete workflow:

1. Check system dependencies
2. Initialize project (classification or detection)
3. Upload dataset
4. Train model in Edge Impulse Studio
5. Download trained model
6. Run local inference

Each major step requires user confirmation before proceeding.

---

### 2. Init Project Only

- Select project type (classification or detection)
- Generate `config/project.conf`

Use this once per project.

---

### 3. Upload Data Only

- Upload prepared dataset to Edge Impulse
- Does not modify impulse or training settings

Use this when you add or update data.

---

### 4. Download Model Only

- Download the latest trained model from Edge Impulse Studio

---

### 5. Run Local Inference Only

- Run inference locally using the downloaded model
- Useful for quick validation and testing

---

## Training Behavior

- Model training is performed in **Edge Impulse Studio**
- This tool assumes training has completed successfully before model download
- The tool does not modify impulse architecture automatically

---

## Limitations

- Image projects only (no audio or time-series support)
- Requires Edge Impulse CLI
- Command-line interface only (no GUI)

---

## Common Issues

### `bash\r` Error

```text
/usr/bin/env: ‘bash\r’: No such file or directory
```

Fix line endings:

```bash
sed -i 's/\r$//' *.sh
```

---

### Missing Dependencies

If a dependency is missing, the tool will exit with a clear error message. Install the missing dependency and rerun the tool.

---

## Who This Tool Is For

- Individual developers using Edge Impulse
- Makers and hobbyists
- Engineers who prefer repeatable CLI workflows

---

## Contributing

Bug reports, feature requests, and pull requests are welcome.

---

## License

MIT License

