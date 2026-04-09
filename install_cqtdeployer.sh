#!/bin/bash

# Install CQtDeployer
# This script downloads and installs CQtDeployer, a Qt application deployment tool

set -e

echo "Installing CQtDeployer..."

# Define installation directory
INSTALL_DIR="/opt/cqtdeployer"
# Using the latest stable release (.deb package for easier dependency management)
DOWNLOAD_URL="https://github.com/QuasarApp/CQtDeployer/releases/download/v1.6.2365/CQtDeployer_1.6.2365.7cce7f3_Linux_x86_64.deb"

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
TEMP_FILE=$(mktemp)
trap "rm -f $TEMP_FILE" EXIT

if command -v wget &> /dev/null; then
    if ! wget --timeout=30 -O "$TEMP_FILE" "$DOWNLOAD_URL" 2>&1; then
        echo "Error: Failed to download CQtDeployer with wget"
        exit 1
    fi
elif command -v curl &> /dev/null; then
    if ! curl -L --max-time 30 -o "$TEMP_FILE" "$DOWNLOAD_URL" 2>&1; then
        echo "Error: Failed to download CQtDeployer with curl"
        exit 1
    fi
else
    echo "Error: Neither wget nor curl found. Install one of them first."
    exit 1
fi

# Verify the downloaded file is a valid .deb
echo "Verifying downloaded file..."
if ! file "$TEMP_FILE" | grep -q "Debian"; then
    echo "Error: Downloaded file is not a valid .deb package"
    echo "File type: $(file $TEMP_FILE)"
    exit 1
fi

echo "Installing CQtDeployer .deb package..."
if ! sudo dpkg -i "$TEMP_FILE"; then
    echo "Error: Failed to install .deb package"
    echo "Attempting to fix dependencies..."
    sudo apt-get update && sudo apt-get install -f -y || exit 1
fi

# Verify installation
echo "Verifying CQtDeployer installation..."
if command -v cqtdeployer &> /dev/null; then
    echo "CQtDeployer installed successfully at $(which cqtdeployer)"
    cqtdeployer --version 2>/dev/null || echo "Version check: cqtdeployer is available"
    # Create convenient uppercase alias
    if ! command -v CQtDeployer &> /dev/null; then
        sudo ln -sf /usr/bin/cqtdeployer /usr/local/bin/CQtDeployer 2>/dev/null || true
    fi
    exit 0
else
    echo "Error: CQtDeployer installation verification failed"
    exit 1
fi
