#!/bin/sh
# GitHub のリリースに添付する ZIP（build/4D-TOOL-ErrorLogCollector.zip）を作る。
# 中身はソースのままの ErrorLogCollector.4dbase（コンパイルしない方針）。
set -eu
ROOT=$(cd "$(dirname "$0")/.." && pwd)
BUILD="$ROOT/build"
STAGE="$BUILD/stage"
ZIP="$BUILD/4D-TOOL-ErrorLogCollector.zip"

rm -rf "$STAGE" "$ZIP"
mkdir -p "$STAGE/ErrorLogCollector.4dbase"
rsync -a --exclude 'DerivedData/' --exclude '.DS_Store' --exclude '._*' \
  "$ROOT/ErrorLogCollector.4dbase/Project" "$STAGE/ErrorLogCollector.4dbase/"
(cd "$STAGE" && zip -r -X -q "$ZIP" "ErrorLogCollector.4dbase")
rm -rf "$STAGE"
echo "作成しました: $ZIP"
