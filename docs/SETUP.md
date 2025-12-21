# Setup Guide

This document describes how to set up your environment for **Edge Impulse Automation**.

It covers system requirements, CLI tools, Python dependencies, and initial configuration. For usage instructions, see **USAGE.md**.

---

## Supported Platforms

- Linux (Ubuntu / Debian recommended)
- macOS (Intel / Apple Silicon)

> Windows is not officially supported.

---

## System Requirements

Ensure the following tools are installed:

- Bash
- `curl`
- `jq`
- `python3`
- Node.js and npm (for Edge Impulse CLI)

### Linux (Debian / Ubuntu)

```bash
sudo apt update
sudo apt install -y curl jq python3 python3-pip nodejs npm
```

### macOS (Homebrew)

```bash
brew install curl jq python node
```

---

## Edge Impulse CLI

Install the Edge Impulse CLI globally:

```bash
npm install -g edge-impulse-cli
```

Verify the installation:

```bash
edge-impulse-uploader --version
```

---

## Python Dependencies

Install the required Python packages:

```bash
pip install opencv-python edge_impulse_linux six numpy
```

### PyAudio (Important)

`edge_impulse_linux` depends on **PyAudio**. On Linux, installing PyAudio via `pip` often fails.

**Recommended (Linux):** install the system package instead:

```bash
sudo apt install python3-pyaudio
```

This avoids common build and runtime issues.

---

## Repository Setup

Clone the repository and prepare configuration:

```bash
git clone <repository-url>
cd edge-impulse-automation
cp config/config.env.example config/config.env
```

Edit `config/config.env` and set:

- `EI_API_KEY`
- `EI_PROJECT_ID`

You can find these values in **Edge Impulse Studio → Settings**.

---

## Verify Setup

Make the entry script executable and run it:

```bash
chmod +x main.sh
./main.sh
```

If the interactive menu appears without errors, setup is complete.

