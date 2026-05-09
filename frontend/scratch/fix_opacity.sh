#!/bin/bash

# Define the target directory
TARGET_DIR="/Users/shauryatiwari/music-app/frontend/lib"

# Use find to locate all .dart files and sed to perform the replacement
# The regex matches .withValues(alpha: X.Y) and replaces it with .withOpacity(X.Y)
# We handle both integer and decimal alpha values.

find "$TARGET_DIR" -name "*.dart" -type f -exec sed -i '' 's/\.withValues(alpha: \([0-9.]*\))/.withOpacity(\1)/g' {} +

echo "Replacement complete."
