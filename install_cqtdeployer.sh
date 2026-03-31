#!/bin/bash

# Install CQtDeployer
# This script downloads and installs CQtDeployer, a Qt application deployment tool

set -e

echo "Installing CQtDeployer..."

# Define installation directory
INSTALL_DIR="/opt/cqtdeployer"
DOWNLOAD_URL="https://github.com/QuasarApp/CQtDeployer/releases/download/v1.4.7/CQtDeployer-1.4.7-Linux-x86_64.tar.gz"

# Check if CQtDeployer is already installed
if command -v CQtDeployer &> /dev/null; then
    echo "CQtDeployer is already installed at $(which CQtDeployer)"
    CQtDeployer --version
    exit 0
fi

# Create installation directory
sudo mkdir -p "$INSTALL_DIR"

# Download CQtDeployer
echo "Downloading CQtDeployer from $DOWNLOAD_URL..."
cd /tmp
if ! wget -q "$DOWNLOAD_URL" -O cqtdeployer.tar.gz; then
    echo "Error: Failed to download CQtDeployer. Trying alternative method..."
    # Alternative: try curl
    if ! curl -L -o cqtdeployer.tar.gz "$DOWNLOAD_URL"; then
        echo "Error: Could not download CQtDeployer using wget or curl"
        exit 1
    fi
fi

# Extract
echo "Extracting CQtDeployer..."
tar -xzf cqtdeployer.tar.gz

# Find the extracted directory and move to install location
EXTRACTED_DIR=$(ls -d CQtDeployer* 2>/dev/null | head -1)
if [ -z "$EXTRACTED_DIR" ]; then
    echo "Error: Could not find extracted CQtDeployer directory"
    exit 1
fi

# Move to install location
sudo mv "$EXTRACTED_DIR"/* "$INSTALL_DIR/"

# Create symlink in /usr/local/bin
sudo ln -sf "$INSTALL_DIR/CQtDeployer" /usr/local/bin/CQtDeployer

# Clean up
rm -f cqtdeployer.tar.gz
[ -n "$EXTRACTED_DIR" ] && rm -rf "$EXTRACTED_DIR"

# Verify installation
echo "Verifying CQtDeployer installation..."
if command -v CQtDeployer &> /dev/null; then
    echo "CQtDeployer installed successfully at $(which CQtDeployer)"
    CQtDeployer --version
else
    echo "Error: CQtDeployer installation failed"
    exit 1
fi

echo "Installation complete!"
