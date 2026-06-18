#!/bin/zsh
set -euo pipefail

REPO_DIR="${0:A:h}"
APP_SUPPORT_DIR="$HOME/Library/Application Support/heic2jpg"
SERVICES_DIR="$HOME/Library/Services"

mkdir -p "$APP_SUPPORT_DIR" "$SERVICES_DIR"

install -m 755 "$REPO_DIR/bin/heic2jpg-common.zsh" "$APP_SUPPORT_DIR/heic2jpg-common.zsh"
install -m 755 "$REPO_DIR/bin/heic2jpg-here.zsh" "$APP_SUPPORT_DIR/heic2jpg-here.zsh"
install -m 755 "$REPO_DIR/bin/heic2jpg-folder.zsh" "$APP_SUPPORT_DIR/heic2jpg-folder.zsh"

for workflow in "HEIC → JPG here.workflow" "HEIC → JPG folder.workflow"; do
  rm -rf "$SERVICES_DIR/$workflow"
  cp -R "$REPO_DIR/workflows/$workflow" "$SERVICES_DIR/$workflow"
done

# Ask Launch Services / Services menu cache to refresh when the helper exists.
if [[ -x /System/Library/CoreServices/pbs ]]; then
  /System/Library/CoreServices/pbs -flush >/dev/null 2>&1 || true
fi

echo "Installed Finder Quick Actions:"
echo "  - HEIC → JPG here"
echo "  - HEIC → JPG folder"
echo ""
echo "In Finder: select HEIC image(s) → right click → Quick Actions or Services."
echo "If they do not appear immediately, relaunch Finder or log out/in."
