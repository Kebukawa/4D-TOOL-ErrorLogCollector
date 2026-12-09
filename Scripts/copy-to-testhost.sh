#!/bin/sh
# ErrorLogCollector.4dbase を ELCTestHost/Components にコピーして、テスト用の対象データベースのコンポーネントをそろえる。
# ELCTestHost/Components はリポジトリにコミットする。コンポーネントのソースを直したら、
# このスクリプトを実行してから、ソースとコピーを一緒にコミットすること。
set -eu
ROOT=$(cd "$(dirname "$0")/.." && pwd)
SRC="$ROOT/ErrorLogCollector.4dbase"
DEST_DIR="$ROOT/ELCTestHost/Components"
DEST="$DEST_DIR/ErrorLogCollector.4dbase"

mkdir -p "$DEST_DIR"
rm -rf "$DEST"
mkdir -p "$DEST"
# Project フォルダだけをコピーする（4D が作る DerivedData などは除く）
rsync -a --exclude 'DerivedData/' --exclude '.DS_Store' --exclude '._*' "$SRC/Project" "$DEST/"
echo "コピーしました: $DEST"
