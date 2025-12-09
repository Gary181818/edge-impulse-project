#!/bin/bash

# =================設定區 (Configuration)=================
# 請填入你的 Edge Impulse API Key (以 ei_ 開頭)
EI_API_KEY="ei_abcdefg123456......" 

# 請填入你的專案 ID (數字)
PROJECT_ID="123456"

# 選擇你的機器架構 (取消註解其中一行)
# ---------------------------------------------------
# 選項 A: 給一般電腦/伺服器 (Intel/AMD CPU)
ARCH="runner-linux-x86_64"
# 選項 B: 給 Raspberry Pi / Jetson / Arm 開發板
# ARCH="runner-linux-aarch64"
# ---------------------------------------------------

OUTPUT_FILE="model.eim"
BASE_URL="https://studio.edgeimpulse.com/v1/api"
# =======================================================

# 1. 檢查並安裝 curl (如果沒有的話)
echo ">>> [1/3] 檢查環境工具..."
if ! command -v curl &> /dev/null; then
    echo "    未偵測到 curl，正在安裝..."
    if [ "$EUID" -ne 0 ]; then
        sudo apt-get update && sudo apt-get install -y curl
    else
        apt-get update && apt-get install -y curl
    fi
else
    echo "    Curl 已安裝，準備就緒。"
fi

# 2. 執行下載
echo ">>> [2/3] 開始下載模型 (Project: $PROJECT_ID)..."
echo "    目標架構: $ARCH"

# 使用 curl 下載
# -L: 跟隨重新導向 (Follow redirects)
# -f: 發生伺服器錯誤時不輸出 (Fail silently on HTTP errors)
# --progress-bar: 顯示進度條
http_code=$(curl -L --progress-bar \
    -X GET "$BASE_URL/$PROJECT_ID/deployment/download?type=$ARCH" \
    -H "Accept: application/zip" \
    -H "x-api-key: $EI_API_KEY" \
    -o "$OUTPUT_FILE" \
    -w "%{http_code}") # 捕捉 HTTP 狀態碼

# 3. 驗證結果
echo ">>> [3/3] 驗證檔案..."

if [ "$http_code" -eq 200 ]; then
    # 檢查檔案大小是否合理 (大於 1KB)
    filesize=$(wc -c < "$OUTPUT_FILE")
    if [ "$filesize" -gt 1000 ]; then
        echo "    [Success] 下載成功！"
        chmod +x "$OUTPUT_FILE"
        echo "    已賦予執行權限: chmod +x $OUTPUT_FILE"
        echo "    現在你可以執行: ./$OUTPUT_FILE"
    else
        echo "    [Error] 檔案過小，可能是錯誤訊息或 Build 尚未準備好。"
        cat "$OUTPUT_FILE" # 印出內容讓使用者看錯誤訊息
    fi
else
    echo "    [Error] 下載失敗。HTTP 狀態碼: $http_code"
    echo "    請檢查 API Key、Project ID 或是否已在網頁上 Build 過模型。"
fi