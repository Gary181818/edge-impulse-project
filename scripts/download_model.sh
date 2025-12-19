#!/bin/bash

result_file="../models/model.eim"
API_KEY="ei_ee6c2e325072c5ed461897525602361efd71bd6ac7b223a86dbd8a145d540d9f"
PROJECT_ID="835331"
User_System=""

echo "Select your framwork"
echo "1) Linux (AARCH64)"
echo "2) Linux (ARMv7)"
echo "3) Linux (x86)"

read -r -p "Enter choice [1/2/3]: " choice

echo "$choice"

case "$choice" in
    1)
        User_System="runner-linux-aarch64"
        ;;
    2)
        User_System="runner-linux-armv7"
        ;;
    3)
        User_System="runner-linux-x86_64"
        ;;
    *)
        echo "Invalid choice"
        exit 1
        ;;
esac


echo "開始下載模型 (Project_id: $PROJECT_ID)..."
echo "適用架構: $User_System"

#從api取得模型
http_code=$(curl -L --progress-bar \
    -X GET "https://studio.edgeimpulse.com/v1/api/${PROJECT_ID}/deployment/download?type=${User_System}" \
    -H "Accept: application/zip" \
    -H "x-api-key: $API_KEY" \
    -o $result_file \
    -w %{http_code})

echo "$http_code"

echo "驗證結果..."
if [ $http_code -eq 200 ];then #確認http狀態碼
    filesize=$(wc -c < $result_file)
    if [ $filesize -gt 1000 ];then #確認大小
        echo "下載成功！"
        chmod +x $result_file
        echo "已賦予執行權限: chmod +x $result_file"
        echo "現在你可以執行: ./$result_file"
    else
        echo "檔案過小，可能是錯誤訊息或 Build 尚未準備好。"
        cat $result_file
    fi
else 
    echo "$http_code"
fi
