#!/usr/bin/env bash

echo "Select project type:"
echo "1) Image Classification"
echo "2) Image Detection"

read -p "Enter choice [1/2]: " choice

case "$choice" in
    1)
        MODE="classification"
        ;;
    2)
        MODE="detection"
        ;;
    *)
        echo "Invalid choice"
        exit 1
        ;;
esac


cat <<EOF > ../config/project.conf
PROJECT_MODE="$MODE"
EOF

echo "Project initialized as: $MODE"