#!/usr/bin/env bash
set -e

CONFIG_FILE="config/project.conf"

check_dependency () {
    local cmd="$1"
    local name="$2"

    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "Missing dependency: $name"
        echo "Please install $name before running this script."
        exit 1
    else
        echo "$name found"
    fi
}

confirm_step () {
    local message="$1"
    local description="$2"

    echo "$message"
    echo "$description"
    echo
    read -p "Have you completed this step? (y/n): " answer

    if [[ "$answer" != "y" ]]; then
        echo "Please complete the step before continuing. Exiting."
        exit 1
    fi
    echo
}


echo $' _____ ____   ____ _____   ___ __  __ ____  _   _ _     ____  _____ 
| ____|  _ \\ / ___| ____| |_ _|  \\/  |  _ \\| | | | |   / ___|| ____|
|  _| | | | | |  _|  _|    | || |\\/| | |_) | | | | |   \\___ \\|  _|  
| |___| |_| | |_| | |___   | || |  | |  __/| |_| | |___ ___) | |___ 
|_____|____/_\\____|_____|_|___|_|  |_|_|___ \\___/|_____|____/|_____|
   / \\ | | | |_   _/ _ \\|  \\/  |  / \\|_   _|_ _/ _ \\| \\ | |         
  / _ \\| | | | | || | | | |\\/| | / _ \\ | |  | | | | |  \\| |         
 / ___ \\ |_| | | || |_| | |  | |/ ___ \\| |  | | |_| | |\\  |         
/_/   \\_\\___/  |_| \\___/|_|  |_/_/   \\_\\_| |___\\___/|_| \\_|  '


echo "Welcome to Edge Impulse Automation..."

echo "Checking required dependencies..."
echo "------------------------------------------------------------"

check_dependency curl "curl"
check_dependency jq "jq"
check_dependency node "Node.js"
check_dependency edge-impulse-uploader "Edge Impulse CLI"
check_dependency python3 "Python 3"
check_dependency pip3 "pip3"

echo "------------------------------------------------------------"
echo "All required dependencies are installed."
echo


echo "Welcome to Edge Impulse Automation..."
echo "Before running this script, please complete the following preparation steps."
echo "------------------------------------------------------------"
echo

confirm_step \
"1. Set up your Edge Impulse account and project." \
"- Create an Edge Impulse account and ensure the target project is created and accessible."

confirm_step \
"2. Configure your environment variables in config.env file." \
"- Fill in required variables such as PROJECT_ID, API_KEY, and other credentials.\n- Make sure config.env is correctly loaded by the script."

confirm_step \
"3. Ensure you have the necessary permissions and API keys." \
"- Verify your API key has permission to upload data and trigger training.\n- Test the API key if necessary."


echo "4. Check project type"

chmod +w $CONFIG_FILE
chmod +x scripts/init_project.sh
bash scripts/init_project.sh

source "$CONFIG_FILE"

if [ "$PROJECT_MODE" = "classification" ]; then
    confirm_step \
    "Project mode is set to Image Classification." \
    "- Navigate to data/edge-impulse-training-data/\n- Group samples with the same label into the same folder\n- Name each folder exactly as the label you want to use in Edge Impulse\n- Example:\n  data/edge-impulse-training-data/\n  ├── walking/\n  ├── running/\n  └── idle/"
elif [ "$PROJECT_MODE" = "detection" ]; then
    confirm_step \
    "Project mode is set to Image Detection." \
    "- Navigate to data/edge-impulse-training-data/\n- Place all images directly in this folder without subfolders\n- Ensure each image has an associated annotation file if required by your detection model\n- Example:\n  data/edge-impulse-training-data/\n  ├── image1.jpg\n  ├── image1.txt\n  ├── image2.jpg\n  └── image2.txt"
fi


echo "------------------------------------------------------------"
echo "All steps confirmed. Proceeding with Edge Impulse automation..."

chmod +r config/config.env

if [[ ! -f config/config.env ]]; then
    echo "❌ config.env not found"
    exit 1
fi

set -a
source config/config.env
source config/project.conf
set +a


required_vars=(EI_API_KEY EI_PROJECT_ID)

for var in "${required_vars[@]}"; do
    if [[ -z "${!var}" ]]; then
        echo "❌ Missing required environment variable: $var"
        exit 1
    fi
done

edge-impulse-uploader --clean --silent || true

chmod +x scripts/upload_data.sh
chmod +x scripts/download_model.sh
chmod +x scripts/run_inference.sh

bash scripts/upload_data.sh


confirm_step \
"Setting model and trigger model " \
"- Please go to Edge Impulse Studio and configure the model settings before continuing."

bash scripts/download_model.sh

