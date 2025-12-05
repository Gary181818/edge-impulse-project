#!/bin/bash
# run_inferance.sh

set -e

# 顏色定義
RED = '\033[0;31m'
GREEN = '\033[0;32m'
YELLOW = '\033[1;33m'
NC = '\033[0m' # No Color

# 日誌函數
log_info(){
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_error(){
    echo -e "${RED}[ERROR]${NC} $1"
}

log_warning(){
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

main(){
    local MODEL_PATH="model/model.eim"
    local SCRIPT_PATH="scripts/classify_od.py"

    if[]
}