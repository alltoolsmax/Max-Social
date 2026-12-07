#!/bin/bash
# Cài / cập nhật MaxSocial trên Mac bằng 1 lệnh (không bị macOS chặn "chưa xác minh"):
#   curl -fsSL https://raw.githubusercontent.com/alltoolsmax/Max-Social/main/install-mac.sh | bash
set -e
REPO="https://github.com/alltoolsmax/Max-Social/releases/latest/download"
if [ "$(uname -m)" = "arm64" ]; then FILE="MaxSocial-mac-AppleChip.dmg"; CHIP="chip Apple"; else FILE="MaxSocial-mac-Intel.dmg"; CHIP="chip Intel"; fi
VER=$(sw_vers -productVersion)
MAJOR=${VER%%.*}
if [ "$MAJOR" -lt 12 ]; then
  echo "❌ MaxSocial cần macOS 12 (Monterey) trở lên. Máy này đang chạy macOS $VER."
  echo "   Dùng bản web thay thế: https://maxsocial.mrhuynh.net"
  exit 1
fi
TMP=$(mktemp -d)
trap 'hdiutil detach "$TMP/mnt" -quiet >/dev/null 2>&1 || true; rm -rf "$TMP"' EXIT
echo "⬇️  Đang tải MaxSocial cho Mac $CHIP (macOS $VER)…"
curl -fL --progress-bar "$REPO/$FILE" -o "$TMP/MaxSocial.dmg"
echo "📦 Đang cài vào thư mục Applications…"
hdiutil attach "$TMP/MaxSocial.dmg" -nobrowse -quiet -mountpoint "$TMP/mnt"
osascript -e 'quit app "MaxSocial"' >/dev/null 2>&1 || true
pkill -x MaxSocial >/dev/null 2>&1 || true
sleep 1
DEST="/Applications"
if ! rm -rf "$DEST/MaxSocial.app" 2>/dev/null || ! ditto "$TMP/mnt/MaxSocial.app" "$DEST/MaxSocial.app" 2>/dev/null; then
  echo "   (cần mật khẩu máy Mac để ghi vào Applications)"
  sudo rm -rf "$DEST/MaxSocial.app"
  sudo ditto "$TMP/mnt/MaxSocial.app" "$DEST/MaxSocial.app"
fi
xattr -cr "$DEST/MaxSocial.app" 2>/dev/null || sudo xattr -cr "$DEST/MaxSocial.app" || true
echo "✅ Đã cài xong. Đang mở MaxSocial…"
open "$DEST/MaxSocial.app"
