#!/bin/bash

# Base path in CI
BASE_DIR="${CI_PROJECT_DIR:-.}"

# Ensure CQtDeployer is installed
if ! command -v CQtDeployer &> /dev/null; then
    echo "CQtDeployer not found. Installing..."
    SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
    if [ -f "$SCRIPT_DIR/install_cqtdeployer.sh" ]; then
        chmod +x "$SCRIPT_DIR/install_cqtdeployer.sh"
        "$SCRIPT_DIR/install_cqtdeployer.sh"
    else
        echo "Error: install_cqtdeployer.sh not found"
        exit 1
    fi
fi

# Verify CQtDeployer is available
echo "Using CQtDeployer: $(which CQtDeployer)"

# Define paths relative to repo root
BINARY_PATH="$BASE_DIR/build/RosQML2App"
QMAKE_PATH="/opt/qt6/gcc_64/bin/qmake"
TARGET_DIR="$BASE_DIR/deploy"
DEB_PATH="$TARGET_DIR/defaultDEBTemplate/RosQML2App"
EXTRA_FILES="$BASE_DIR/App/config"
EXTRA_FILES_OUT="bin"
TRANSLATION_FILES="$BASE_DIR/translations/"
TRANSLATION_FILES_OUT="/opt/RosQML2App/"
EXTRA_LIBS_OUT="defaultDEBTemplate/RosQML2App/opt/RosQML2App/lib"  # The output directory for the libraries
QML_DIR="$BASE_DIR/build/qml"
DEBIAN_CONTROL="$DEB_PATH/DEBIAN/control"
PACKAGE_NAME="agf-hmi"
MONGODB_SCRIPT="$BASE_DIR/mongodb_postinst.sh" # Path to your MongoDB post-install script
# Define necessary XCB libraries
XCB_LIBS=(
    "/lib/x86_64-linux-gnu/libxcb-cursor.so.0"
    "/lib/x86_64-linux-gnu/libxcb-render-util.so.0"
    "/lib/x86_64-linux-gnu/libxcb-render.so.0"
    "/lib/x86_64-linux-gnu/libxcb-image.so.0"
    "/lib/x86_64-linux-gnu/libxcb.so.1"
    "/lib/x86_64-linux-gnu/libxcb-shm.so.0"
    "/lib/x86_64-linux-gnu/libxcb-util.so.1"
    "/lib/x86_64-linux-gnu/libXau.so.6"
    "/lib/x86_64-linux-gnu/libXdmcp.so.6"
    "/lib/x86_64-linux-gnu/libbsd.so.0"
    "/usr/local/lib/libmongocxx.so"
    "/usr/local/lib/libbsoncxx.so"
    "/usr/local/lib/libmongocxx.so._noabi"
    "/usr/local/lib/libbsoncxx.so._noabi"
    "/usr/local/lib/libmongoc-1.0.so.0"
    "/usr/local/lib/libbson-1.0.so.0"
    "/opt/qt6/gcc_64/lib/libicui18n.so.73.2"
    "/opt/qt6/gcc_64/lib/libicuuc.so.73"
    "/opt/qt6/gcc_64/lib/libicuio.so.73"
    "/opt/qt6/gcc_64/lib/libicuio.so.73.2"
    "/opt/qt6/gcc_64/lib/libicui18n.so.73"
    "/opt/qt6/gcc_64/lib/libicutest.so.73.2"
    "/opt/qt6/gcc_64/lib/libicutu.so.73.2"
    "/opt/qt6/gcc_64/lib/libicudata.so.73"
    "/opt/qt6/gcc_64/lib/libicudata.so.73.2"
    "/opt/qt6/gcc_64/lib/libicutu.so.73"
    "/opt/qt6/gcc_64/lib/libicuuc.so.73.2"
    "/opt/qt6/gcc_64/lib/libicutest.so.73"
)

# Run cqtdeployer to package the application along with extra data (XCB libraries)
CQtDeployer -bin "$BINARY_PATH" -qmake "$QMAKE_PATH" -targetDir "$TARGET_DIR" \
            -deb "$DEB_PATH" \
            -extraData "$EXTRA_FILES" -extraDataOut "$EXTRA_FILES_OUT" \
            -qmlDir "$QML_DIR"

cp -r "$TRANSLATION_FILES" "$DEB_PATH/$TRANSLATION_FILES_OUT"

# Copy each library manually to the lib directory
for lib in "${XCB_LIBS[@]}"; do
    echo "Copying library: $lib"
    cp "$lib" "$TARGET_DIR/$EXTRA_LIBS_OUT"
done

# Verify that the libraries were copied correctly
echo "Libraries have been copied to: $TARGET_DIR/$EXTRA_LIBS_OUT"
ls -l "$TARGET_DIR/$EXTRA_LIBS_OUT"

# Get the latest Git release tag
LATEST_TAG=$(git describe --tags --abbrev=0 2>/dev/null)
if [ -z "$LATEST_TAG" ]; then
    echo "No Git tags found. Exiting."
    exit 1
fi

echo "Latest release tag: $LATEST_TAG"

# Update the Version field in debian/control
if [ -f "$DEBIAN_CONTROL" ]; then
    sed -i "s/^Version:.*/Version: $LATEST_TAG/" "$DEBIAN_CONTROL"
    sed -i "s/^Package:.*/Package: $PACKAGE_NAME/" "$DEBIAN_CONTROL"
    echo "Updated Version to $LATEST_TAG and Package to $PACKAGE_NAME in debian/control"
else
    echo "Error: debian/control file not found at $DEBIAN_CONTROL"
    exit 1
fi

# Copy the existing MongoDB post-installation script (if any) and append new MongoDB script
echo "Appending MongoDB post-install script..."

if [ -f "$DEB_PATH/DEBIAN/postinst" ]; then
    # If postinst already exists, append the MongoDB script
    echo "Appending to existing postinst..."
    echo "# MongoDB Post Install Script" >> "$DEB_PATH/DEBIAN/postinst"
    cat "$MONGODB_SCRIPT" >> "$DEB_PATH/DEBIAN/postinst"
    chmod +x "$DEB_PATH/DEBIAN/postinst"
    echo "MongoDB script has been appended to postinst."
else
    echo "Error: postinst file not found at $DEB_PATH/DEBIAN/postinst"
    exit 1
fi

# Change to DEB_PATH and run fakeroot to build the .deb package
cd "$DEB_PATH" || { echo "Error: Failed to change directory to $DEB_PATH"; exit 1; }
fakeroot dpkg-deb --build . "../${PACKAGE_NAME}_${LATEST_TAG}.deb"

echo "Debian package created successfully at ../${PACKAGE_NAME}_${LATEST_TAG}.deb"

echo "Deployment completed successfully."
