#!/usr/bin/env bash
set -e

#######################################
# Config
#######################################
CONFIG_FILE="config/project.conf"
ENV_FILE="config/config.env"

#######################################
# Utilities
#######################################
check_dependency () {
    local cmd="$1"
    local name="$2"

    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "❌ Missing dependency: $name"
        exit 1
    else
        echo "✔ $name found"
    fi
}

load_env () {
    if [[ ! -f "$ENV_FILE" ]]; then
        echo "❌ $ENV_FILE not found"
        echo "   Please create it first (API key, project info)"
        exit 1
    fi
    set -a
    source "$ENV_FILE"
    set +a
}

load_project_mode () {
    if [[ ! -f "$CONFIG_FILE" ]]; then
        echo "❌ $CONFIG_FILE not found"
        echo "   Please run init_project.sh first"
        exit 1
    fi
    set -a
    source "$CONFIG_FILE"
    set +a
}

confirm_step () {
    local title="$1"
    local desc="$2"

    echo
    echo "▶ $title"
    echo "$desc"
    echo
    read -r -p "Continue? (y/n): " answer
    [[ "$answer" == "y" ]] || exit 1
}

#######################################
# Steps
#######################################
step_check_dependencies () {
    echo "🔍 Checking system dependencies..."
    check_dependency curl "curl"
    check_dependency jq "jq"
    check_dependency python3 "Python 3"
    check_dependency edge-impulse-uploader "Edge Impulse CLI"
}

step_init_project () {
    if [[ ! -f scripts/init_project.sh ]]; then
        echo "❌ scripts/init_project.sh not found"
        exit 1
    fi
    chmod +x scripts/init_project.sh
    bash scripts/init_project.sh
}

step_upload_data () {
    load_project_mode
    chmod +x scripts/upload_data.sh
    bash scripts/upload_data.sh
}

step_download_model () {
    chmod +x scripts/download_model.sh
    bash scripts/download_model.sh
}

step_run_inference () {
    chmod +x scripts/run_inference.sh
    bash scripts/run_inference.sh
}

#######################################
# Pipeline
#######################################
run_full_pipeline () {
    step_check_dependencies
    load_env
    edge-impulse-uploader --clean || true

    confirm_step \
        "Initialize project" \
        "- Select classification or detection\n- Create project.conf"

    step_init_project
    load_project_mode

    confirm_step \
        "Upload dataset" \
        "- Dataset prepared\n- Folder structure correct"

    step_upload_data

    confirm_step \
        "Train model in Studio" \
        "- Impulse configured\n- Training finished"

    step_download_model
    step_run_inference
}

#######################################
# Menu
#######################################
show_menu () {
    echo
    echo "====================================="
    echo " Edge Impulse Automation"
    echo "====================================="
    echo "1) Run full pipeline"
    echo "2) Init project only"
    echo "3) Upload data only"
    echo "4) Download model only"
    echo "5) Run local inference only"
    echo "0) Exit"
    echo
}

#######################################
# Entry
#######################################
echo $' _____ ____   ____ _____   ___ __  __ ____  _   _ _     ____  _____ 
| ____|  _ \\ / ___| ____| |_ _|  \\/  |  _ \\| | | | |   / ___|| ____|
|  _| | | | | |  _|  _|    | || |\\/| | |_) | | | | |   \\___ \\|  _|  
| |___| |_| | |_| | |___   | || |  | |  __/| |_| | |___ ___) | |___ 
|_____|____/_\\____|_____|_|___|_|  |_|_|___ \\___/|_____|____/|_____|
   / \\ | | | |_   _/ _ \\|  \\/  |  / \\|_   _|_ _/ _ \\| \\ | |         
  / _ \\| | | | | || | | | |\\/| | / _ \\ | |  | | | | |  \\| |         
 / ___ \\ |_| | | || |_| | |  | |/ ___ \\| |  | | |_| | |\\  |         
/_/   \\_\\___/  |_| \\___/|_|  |_/_/   \\_\\_| |___\\___/|_| \\_|  '


echo "Welcome to Edge Impulse Automation"

while true; do
    show_menu
    read -r -p "Select option: " choice

    case "$choice" in
        1) run_full_pipeline ;;
        2) load_env; step_init_project ;;
        3) load_env; step_upload_data ;;
        4) load_env; step_download_model ;;
        5) load_env; step_run_inference ;;
        0) echo "Bye."; exit 0 ;;
        *) echo "Invalid option" ;;
    esac
done

