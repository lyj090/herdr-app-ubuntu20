#!/usr/bin/env bash
# Install the extracted community build for this user, keeping previous files.
set -euo pipefail
cd "$(dirname "$0")"
test -x ./herdr-app && test -s herdr-ui-icon-clean.png || { echo "Run from the extracted release." >&2; exit 1; }
data=${XDG_DATA_HOME:-$HOME/.local/share}
bin="$HOME/.local/bin/herdr-app"
desktop="$data/applications/herdr-app.desktop"
icon="$data/icons/herdr-app.png"
mkdir -p "$(dirname "$bin")" "$(dirname "$desktop")" "$(dirname "$icon")"
backup=$(mktemp -d "$data/herdr-app-backup.XXXXXXXX")
echo "Backup directory: $backup"
for file in "$bin" "$desktop" "$icon"; do
    if [[ -e "$file" || -L "$file" ]]; then cp -a -- "$file" "$backup/"; fi
done
stage=$(mktemp -d "$HOME/.local/bin/.herdr-install.XXXXXXXX")
trap 'rm -r -- "$stage"' EXIT
install -m755 ./herdr-app "$stage/herdr-app"
install -m644 herdr-ui-icon-clean.png "$stage/herdr-app.png"
cat > "$stage/herdr-app.desktop" <<ENTRY
[Desktop Entry]
Type=Application
Name=Herdr
Comment=Terminals and coding agents that keep running
Exec="$bin"
Icon=$icon
Terminal=false
Categories=Development;
StartupWMClass=herdr-app
ENTRY
if command -v desktop-file-validate >/dev/null; then desktop-file-validate "$stage/herdr-app.desktop"; fi
mv -fT "$stage/herdr-app.png" "$icon"
mv -fT "$stage/herdr-app" "$bin"
mv -fT "$stage/herdr-app.desktop" "$desktop"
if command -v update-desktop-database >/dev/null; then update-desktop-database "$data/applications"; fi
echo "Installed $bin. Open Herdr from the application menu."
