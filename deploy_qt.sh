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

find_first_existing_file() {
    local candidate
    for candidate in "$@"; do
        if [ -n "${candidate:-}" ] && [ -f "$candidate" ]; then
            echo "$candidate"
            return 0
        fi
    done
    return 1
}

find_first_existing_dir() {
    local candidate
    for candidate in "$@"; do
        if [ -n "${candidate:-}" ] && [ -d "$candidate" ]; then
            echo "$candidate"
            return 0
        fi
    done
    return 1
}

resolve_build_dir() {
    local detected_binary=""
    detected_binary="$(find "$BASE_DIR" -maxdepth 5 -type f -name "$APP_NAME" 2>/dev/null | head -n 1 || true)"

    find_first_existing_dir \
        "${BUILD_DIR:-}" \
        "$BASE_DIR/build" \
        "$SCRIPT_DIR/build" \
        "$BASE_DIR/cmake-build-debug" \
        "$BASE_DIR/cmake-build-release" \
        "$BASE_DIR/cmake-build-relwithdebinfo" \
        "$BASE_DIR/cmake-build-minsizerel" \
        "${detected_binary%/*}"
}

resolve_qmake_path() {
    find_first_existing_file \
        "${QMAKE_PATH:-}" \
        "/opt/qt6/gcc_64/bin/qmake" \
        "/opt/qt6/6.9.1/gcc_64/bin/qmake" \
        "/opt/qt6/6.8.0/gcc_64/bin/qmake" \
        "$(command -v qmake6 2>/dev/null || true)" \
        "$(command -v qmake 2>/dev/null || true)"
}

BUILD_DIR="$(resolve_build_dir || true)"
if [ -n "$BUILD_DIR" ]; then
    echo "Build directory found: $BUILD_DIR"
else
    echo "Warning: No build directory found. Expected one of:"
    echo "  $BASE_DIR/build"
    echo "  $BASE_DIR/cmake-build-debug"
    echo "  $BASE_DIR/cmake-build-release"
    echo "  Run './build.sh' first to compile the project."
fi

EXPECTED_BINARY_PATH="${BUILD_DIR:+$BUILD_DIR/$APP_NAME}"
echo "Looking for binary at: ${EXPECTED_BINARY_PATH:-<build dir not found, cannot determine>}"

BINARY_PATH="$(find_first_existing_file \
    "${BINARY_PATH:-}" \
    "${BUILD_DIR:+$BUILD_DIR/$APP_NAME}" \
    "$BASE_DIR/build/$APP_NAME" \
    "$SCRIPT_DIR/build/$APP_NAME" \
    "$BASE_DIR/cqt_testdeploy/bin/$APP_NAME" \
    2>/dev/null || true)"
if [ -n "$BINARY_PATH" ]; then
    echo "Binary found: $BINARY_PATH"
else
    echo "Binary not found at expected path."
fi
QMAKE_PATH="$(resolve_qmake_path || true)"
TARGET_DIR="${TARGET_DIR:-$BASE_DIR/deploy}"
APP_DIR="$TARGET_DIR/${APP_NAME}"
PACKAGE_ROOT="$TARGET_DIR/package/${PACKAGE_NAME}"
DEBIAN_DIR="$PACKAGE_ROOT/DEBIAN"
INSTALL_DIR="$PACKAGE_ROOT${INSTALL_PREFIX}"
TRANSLATION_DIR="$BASE_DIR/translations"
MONGODB_SCRIPT="$BASE_DIR/mongodb_postinst.sh"
QML_DIR="$(find_first_existing_dir \
    "${QML_DIR:-}" \
    "${BUILD_DIR:+$BUILD_DIR/qml}" \
    "$BASE_DIR/build/qml" \
    "$BASE_DIR/cqt_testdeploy/qml" \
    "$BASE_DIR")"

if [ -z "$BINARY_PATH" ] || [ ! -f "$BINARY_PATH" ]; then
    echo "Error: Built binary not found. Checked build directory: ${BUILD_DIR:-<not found>}"
    echo "Hint: Run './build.sh' to build the project first, then re-run this script."
    echo "      Or set BUILD_DIR or BINARY_PATH to the correct location manually."
    exit 1
fi

if [ -z "$QMAKE_PATH" ] || [ ! -x "$QMAKE_PATH" ]; then
    echo "Error: qmake not found. Set QMAKE_PATH before running this script."
    exit 1
fi

echo "Detected build dir: ${BUILD_DIR:-<unknown>}"
echo "Using binary: $BINARY_PATH"
echo "Using qmake: $QMAKE_PATH"

if { [ -e "$TARGET_DIR" ] && [ ! -w "$TARGET_DIR" ]; } || { [ -e "$PACKAGE_ROOT" ] && [ ! -w "$PACKAGE_ROOT" ]; }; then
    FALLBACK_TARGET_DIR="$BASE_DIR/deploy_${USER:-local}"
    echo "Warning: Target directory is not writable: $TARGET_DIR"
    echo "Falling back to: $FALLBACK_TARGET_DIR"
    TARGET_DIR="$FALLBACK_TARGET_DIR"
    APP_DIR="$TARGET_DIR/${APP_NAME}"
    PACKAGE_ROOT="$TARGET_DIR/package/${PACKAGE_NAME}"
    DEBIAN_DIR="$PACKAGE_ROOT/DEBIAN"
    INSTALL_DIR="$PACKAGE_ROOT${INSTALL_PREFIX}"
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

