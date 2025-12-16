# Edge Impulse Automated Workflow System  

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

## 🏁 Quick Start
Follow these steps to set up and run the automated Edge Impulse workflow.
### Install Dependencies & Sign up Edge Impulse Account 

### Install needed packages

#### Upgrade system 
```
# update package list
sudo apt upgrade

# update intstalled package
sudo apt upgrade -y

# install basic development tools
sudo apt install -y build-essential curl wget git unzip python3 python3-pip
```

#### Nodejs 

#### 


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

Responsibilities:
- Organize the dataset folder structure
- write `upload_data.sh` 
- Implement automatic label detection and category mapping
- Verify upload success using EI CLI API calls
- Maintain labels.txt

Deliverables:
- Stable upload script
- Dataset documentation (docs/setup.md)
- Data validation process

### Member B – Training Automation (edge impulse cli 訓練)
member: 陳柏安

Responsibilities:
- Implement `train_model.sh`
- Use Edge Impulse REST/CLI to trigger training
- Handle asynchronous training status polling
- Log training results
- Support retraining with new datasets




### Member C – Model Download & Packaging 模型下載

Responsibilities:
- Download trained models from Edge Impulse platform
- Package models into required formats for deployment
- Maintain version control of model files
- Document the model download and packaging process

member: 龔暐哲 

### Member D – Inference System & Evaluation 本地推論

Responsibilities:
- Develop and maintain local inference scripts
- Integrate downloaded models into the inference system
- Evaluate model performance on test data
- Benchmark inference speed and accuracy
- Report and document evaluation results

member: 林佳勳


### Member E – Documentation & Project Integration

Responsibilities:
- Write and maintain project documentation (README, setup, usage, etc.)
- Integrate contributions from all team members
- Ensure documentation is up-to-date and clear
- Coordinate project deliverables and deadlines

member: 林國祐、陳柏安

