#!/bin/sh
# Installs OpenBoard for this user: the `openboard` executable (the app, and the agent command when
# given arguments), a desktop entry, and the icon. Nothing needs root.
#
# From a release download: run ./install.sh in the unpacked folder; it installs the binary beside it.
# From the source: it builds first. Needs Rust (rustup) and the GTK 4 headers:
#   sudo apt install build-essential libgtk-4-dev
# The font and the other app icons are inside the binary.
set -eu
cd "$(dirname "$0")"

if [ -x ./kaku-board ] && [ -f ./kaku-board.png ]; then
  binary=./kaku-board icon=./kaku-board.png icon48=""
else
  cargo build --release
  binary=target/release/kaku-board icon=../site/shared/icons/kaku-dragon.png icon48=icons/kaku-dragon-48.png
fi

bin="${XDG_BIN_HOME:-$HOME/.local/bin}"
data="${XDG_DATA_HOME:-$HOME/.local/share}"
id=io.github.kaku.Board

install -Dm755 "$binary" "$bin/kaku-board"
install -Dm644 "$icon" "$data/icons/hicolor/256x256/apps/$id.png"
if [ -n "$icon48" ] && [ -f "$icon48" ]; then
  install -Dm644 "$icon48" "$data/icons/hicolor/48x48/apps/$id.png"
fi
mkdir -p "$data/applications"
# The full path: launchers don't always have ~/.local/bin on their PATH.
cat > "$data/applications/$id.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=KakuBoard
Comment=Plan. Organize. Execute. (kaku-app shadow fork)
Exec=$bin/kaku-board
Icon=$id
Categories=Office;ProjectManagement;
StartupWMClass=$id
DESKTOP

if command -v gtk-update-icon-cache >/dev/null 2>&1; then
  gtk-update-icon-cache -f -t "$data/icons/hicolor" 2>/dev/null || true
fi
if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database "$data/applications" 2>/dev/null || true
fi

echo "installed $bin/kaku-board"
