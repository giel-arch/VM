#!/usr/bin/env bash
set -euo pipefail

# Konfigurasi awal KDE Plasma agar nyaman dipakai lewat VNC / software rendering.
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
mkdir -p "$CONFIG_DIR"

kw() {
  local file="$1" group="$2" key="$3" value="$4"
  if command -v kwriteconfig6 >/dev/null 2>&1; then
    kwriteconfig6 --file "$CONFIG_DIR/$file" --group "$group" --key "$key" "$value"
  fi
}

# Tanpa compositing: KWin X11 lebih stabil dan ringan di Xvnc
kw kwinrc Compositing Enabled false
kw kwinrc Compositing OpenGLIsUnsafe false

# Jangan kunci / matikan layar otomatis (khas sesi remote)
kw kscreenlockerrc Daemon Autolock false
kw kscreenlockerrc Daemon LockOnResume false
kw kscreenlockerrc Daemon Timeout 0

# Hindari dialog KWallet saat pertama login
kw kwalletrc Wallet Enabled false
kw kwalletrc Wallet FirstUse false

# Mulai dengan sesi kosong supaya tidak ada dialog restore / crash
kw ksmserverrc General loginMode emptySession
kw ksmserverrc General confirmLogout false

# Browser default
if [ ! -f "$CONFIG_DIR/mimeapps.list" ]; then
  cat > "$CONFIG_DIR/mimeapps.list" <<'EOF'
[Default Applications]
text/html=firefox.desktop
x-scheme-handler/http=firefox.desktop
x-scheme-handler/https=firefox.desktop
EOF
fi

echo "KDE desktop config initialized in $CONFIG_DIR"
