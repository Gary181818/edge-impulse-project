# 📌 Edge Impulse Automated Workflow System  

This project implements a **fully automated Edge Impulse data-processing and model-training pipeline**, using Linux shell scripts and the Edge Impulse CLI. The system enables:

- Automated image dataset uploads  
- Automatic training trigger  
- Automated model download (including quantized `.eim`)  
- Local inference execution  
- Clear team collaboration structure for 5 members  
  
This is a purely software-based automation pipeline.

---

## 🚀 Project Objectives

1. Standardize the dataset structure  
2. Automate dataset upload using Edge Impulse CLI  
3. Trigger model training programmatically  
4. Download trained models automatically  
5. Run inference tests through CLI scripts  
6. Provide a structured GitHub project for team collaboration  
7. Enable future integration with hardware devices if needed  

---

## 📂 Project Structure

```plaintext
edge-impulse-automation/
│
├── data/                      # Image dataset
│   ├── train/                 # Training data
│   ├── test/                  # Test data
│   └── labels.txt             # Label list
│
├── scripts/                   # Automation scripts (Linux)
│   ├── upload_data.sh         # Upload data to Edge Impulse
│   ├── train_model.sh         # Trigger model training
│   ├── download_model.sh      # Download trained/quantized model
│   ├── infer.sh               # Local inference
│   └── config.env             # EI project ID, API key
│
├── docs/                      # Documentation
│   ├── setup.md               # Environment setup
│   ├── flowchart.md           # System flow diagrams
│   └── notes.md               # Development notes
│
├── .gitignore
├── LICENSE
└── README.md


```
## ⚙️ Environment Requirements
- Ubuntu / Debian / WSL / macOS
- Node.js
- Edge Impulse CLI
- curl, jq


## 👥 Team Division of Work

### Member A - Dataset & Upload Pipeline (上傳資料)
member: 吳彥澂


### Member B – Training Automation (edge impulse cli 訓練)
member: 陳柏安

### Member C – Model Download & Packaging 模型下載
member: 龔暐哲

### Member D – Inference System & Evaluation 本地推論
member: 林佳勳


### Member E – Documentation & Project Integration
member: 林國佑