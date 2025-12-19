#!/usr/bin/env bash
set -e

echo "Select project type:"
echo "1) Image Classification"
echo "2) Image Detection"

read -r -p "Enter choice [1/2]: " choice

echo "$choice"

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

cat <<EOF > config/project.conf
PROJECT_MODE="$MODE"
EOF

echo "Project initialized as: $MODE"
