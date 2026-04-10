#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
BASE_DIR="${CI_PROJECT_DIR:-$SCRIPT_DIR}"
APP_NAME="RosQML2App"
PACKAGE_NAME="agf-hmi"
INSTALL_PREFIX="/opt/${APP_NAME}"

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

BINARY_PATH="$BASE_DIR/build/${APP_NAME}"
QMAKE_PATH="${QMAKE_PATH:-/opt/qt6/gcc_64/bin/qmake}"
TARGET_DIR="$BASE_DIR/deploy"
APP_DIR="$TARGET_DIR/${APP_NAME}"
PACKAGE_ROOT="$TARGET_DIR/package/${PACKAGE_NAME}"
DEBIAN_DIR="$PACKAGE_ROOT/DEBIAN"
INSTALL_DIR="$PACKAGE_ROOT${INSTALL_PREFIX}"
TRANSLATION_DIR="$BASE_DIR/translations"
MONGODB_SCRIPT="$BASE_DIR/mongodb_postinst.sh"
QML_DIR="$BASE_DIR/build/qml"

if [ ! -f "$BINARY_PATH" ]; then
    echo "Error: Built binary not found at $BINARY_PATH"
    exit 1
fi

if [ ! -x "$QMAKE_PATH" ]; then
    echo "Error: qmake not found at $QMAKE_PATH"
    exit 1
fi

if [ ! -d "$QML_DIR" ]; then
    QML_DIR="$BASE_DIR"
fi

CONFIG_SOURCE=""
if [ -d "$BASE_DIR/App/config" ]; then
    CONFIG_SOURCE="$BASE_DIR/App/config"
elif [ -f "$BASE_DIR/App/include/config.json" ]; then
    CONFIG_SOURCE="$BASE_DIR/App/include/config.json"
elif [ -f "$BASE_DIR/config.json" ]; then
    CONFIG_SOURCE="$BASE_DIR/config.json"
fi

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

rm -rf "$APP_DIR" "$PACKAGE_ROOT"
mkdir -p "$APP_DIR"

CQT_ARGS=(
    -bin "$BINARY_PATH"
    -qmake "$QMAKE_PATH"
    -targetDir "$APP_DIR"
    -qmlDir "$QML_DIR"
)

if [ -n "$CONFIG_SOURCE" ]; then
    CQT_ARGS+=( -extraData "$CONFIG_SOURCE" -extraDataOut "bin/config" )
else
    echo "Warning: No config payload found. Skipping extra data copy."
fi

CQtDeployer "${CQT_ARGS[@]}"

mkdir -p "$APP_DIR/lib" "$APP_DIR/bin/translations"

if [ -d "$TRANSLATION_DIR" ]; then
    find "$TRANSLATION_DIR" -maxdepth 1 -type f -name '*.qm' -exec cp -f {} "$APP_DIR/bin/translations/" \;
fi

for lib in "${XCB_LIBS[@]}"; do
    if [ -e "$lib" ]; then
        echo "Copying library: $lib"
        cp -L "$lib" "$APP_DIR/lib/"
    else
        echo "Warning: Optional library not found: $lib"
    fi
done

VERSION="$(git -C "$BASE_DIR" describe --tags --abbrev=0 2>/dev/null || true)"
if [ -z "$VERSION" ]; then
    VERSION="0.0.0+$(git -C "$BASE_DIR" rev-parse --short HEAD 2>/dev/null || date +%Y%m%d%H%M)"
fi

echo "Package version: $VERSION"

mkdir -p "$DEBIAN_DIR" "$INSTALL_DIR" "$PACKAGE_ROOT/usr/bin"
cp -a "$APP_DIR/." "$INSTALL_DIR/"

cat > "$DEBIAN_DIR/control" <<EOF
Package: ${PACKAGE_NAME}
Version: ${VERSION}
Section: utils
Priority: optional
Architecture: amd64
Maintainer: AGF HMI <noreply@example.com>
Description: AGF Qt HMI application bundle
EOF

cat > "$DEBIAN_DIR/postinst" <<'EOF'
#!/bin/bash
set -e
chmod +x /opt/RosQML2App/RosQML2App.sh || true
exit 0
EOF

if [ -f "$MONGODB_SCRIPT" ] && [ -d "$BASE_DIR/App/config" ]; then
    echo "# Optional MongoDB bootstrap" >> "$DEBIAN_DIR/postinst"
    cat "$MONGODB_SCRIPT" >> "$DEBIAN_DIR/postinst"
fi

chmod 0755 "$DEBIAN_DIR/postinst"

cat > "$PACKAGE_ROOT/usr/bin/${PACKAGE_NAME}" <<'EOF'
#!/bin/bash
exec /opt/RosQML2App/RosQML2App.sh "$@"
EOF
chmod 0755 "$PACKAGE_ROOT/usr/bin/${PACKAGE_NAME}"

OUTPUT_DEB="$TARGET_DIR/${PACKAGE_NAME}_${VERSION}_amd64.deb"
fakeroot dpkg-deb --build "$PACKAGE_ROOT" "$OUTPUT_DEB"

echo "Debian package created successfully at $OUTPUT_DEB"
echo "Deployment completed successfully."

