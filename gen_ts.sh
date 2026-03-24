#!/bin/zsh

# Paths to directories
SRC_DIR="/home/khanh/agv300_hmi_cicd/App/src"
QML_DIR="/home/khanh/agv300_hmi_cicd/build/qml"
TRANSLATIONS_DIR="/home/khanh/agv300_hmi_cicd/translations"

# Paths to .ts files
EN_TS="$TRANSLATIONS_DIR/app_en.ts"
JA_TS="$TRANSLATIONS_DIR/app_ja.ts"

# Run lupdate
lupdate "$SRC_DIR" "$QML_DIR" -ts "$EN_TS" "$JA_TS"

echo "Translations updated!"

lrelease "$EN_TS" "$JA_TS"