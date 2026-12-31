#!/usr/bin/env bash
# Devin Skills sync — macOS / Linux
# Copy ทุกสกิลใน skills/ ไปยัง global skills ของ Devin
# หมายเหตุ: path ตาม documented global config (~/.config/devin/);
# หาก Devin install อ่านจากที่อื่น (เช่น ~/Library/Application Support/devin/skills)
# ให้แก้ DEST ตามนั้น
set -euo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)/skills"
DEST="${DEVIN_SKILLS_DIR:-$HOME/.config/devin/skills}"

if [ ! -d "$SRC" ]; then
  echo "ไม่พบโฟลเดอร์ skills/ — รันจาก repo devin-skills เท่านั้น" >&2
  exit 1
fi

mkdir -p "$DEST"
cp -r "$SRC"/* "$DEST"/

echo
echo "Synced skills -> $DEST"
ls -1 "$DEST"
echo
echo "Restart Devin session เพื่อให้เห็นสกิลใหม่"