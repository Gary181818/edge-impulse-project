#!/bin/bash
EI_API_KEY="ei_3b3a662ca96bb65c7f0b594f1316af3bc221463bc942ad97384a56458ec24fef" #陳柏安你自己填key
User_System="runner-linux-x86_64" #架構大概是"runner-linux-x86_64" #這ai都知道我想說什麼了
projectId="847613" #我怎麼知道專案ID
result_file="model.eim"

if command -v curl &> /dev/null;then #確認curl指令是否存在
    echo "Curl 已安裝，準備就緒。"
else
    echo "未偵測到 curl，正在安裝..."
    if [ "$EUID" -ne 0 ]; then
        sudo apt-get update && sudo apt-get install -y curl
    else
        apt-get update && apt-get install -y curl
    fi
fi

echo "開始下載模型 (Project_id: $projectId)..."
echo "適用架構: $User_System"

#從api取得模型
http_code=$(curl -L --progress-bar \
    -X GET "https://studio.edgeimpulse.com/v1/api/$projectId/deployment/download?type=$User_System" \
    -H "Accept: application/zip" \
    -H "x-api-key: $EI_API_KEY" \
    -o $result_file \
    -w %{http_code})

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
fi