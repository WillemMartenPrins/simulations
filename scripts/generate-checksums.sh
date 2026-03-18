#!/bin/bash
# Generates SHA256 checksum files for all deployment artifacts
#
# NOTE: CI/CD workflows automatically generate .sha256 files during the build process.
# This script is provided for local validation and testing purposes.
#
# Run this before committing deployment files to ensure .sha256 files are up-to-date
#
# Usage:
#   ./generate-checksums.sh                    # Process all directories
#   ./generate-checksums.sh sample-device      # Only process sample-device
#   ./generate-checksums.sh devices/sample-device  # Only process devices/sample-device

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_DIR="${1:-}"
BASE_PATH="$SCRIPT_DIR/.."

generate_sha256() {
    local file="$1"
    
    echo -e "\033[36mProcessing: $file\033[0m"
    
    # Normalize to LF and calculate SHA256
    hash=$(tr -d '\r' < "$file" | sha256sum | awk '{print $1}')
    
    echo -n "$hash" > "${file}.sha256"
    
    echo -e "  \033[32mSHA256: $hash\033[0m"
    echo -e "  \033[90mWritten to: ${file}.sha256\033[0m"
}

echo -e "\n\033[33m=== Generating SHA256 Checksums ===\033[0m"
echo -e "\033[90mBase path: $BASE_PATH\033[0m"

if [ -n "$TARGET_DIR" ]; then
    echo -e "\033[36mTarget: $TARGET_DIR\033[0m"
else
    echo -e "\033[90mTarget: All directories\033[0m"
fi
echo ""

patterns=("*-task-defn.json" "algorithm-config.json" "*-rule-config.json" "*.drl")
folders=("devices" "algorithm" "rules")

processed_count=0

for folder in "${folders[@]}"; do
    folder_path="$BASE_PATH/$folder"
    
    if [ -d "$folder_path" ]; then
        for pattern in "${patterns[@]}"; do
            while IFS= read -r -d '' file; do
                # If TARGET_DIR is specified, filter by directory name
                if [ -n "$TARGET_DIR" ]; then
                    # Normalize path separators
                    normalized_target="${TARGET_DIR//\\/\/}"
                    
                    # Check if file path contains the target directory
                    if [[ "$file" != *"$normalized_target"* ]]; then
                        continue
                    fi
                fi
                
                generate_sha256 "$file"
                ((processed_count++))
            done < <(find "$folder_path" -name "$pattern" -type f -print0)
        done
    fi
done

echo -e "\n\033[32m✓ Processed $processed_count file(s)\033[0m"
echo -e "\033[32mAll .sha256 files are ready for commit\033[0m\n"
