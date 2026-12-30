#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 sardor-io
# NitroSense UI ni joriy foydalanuvchiga o'rnatadi: bash install.sh  (sudo'siz)
# Dastur shu papkadan ishlaydi, shuning uchun keyin papkani ko'chirmang.
set -e
[ "$(id -u)" = 0 ] && { echo "sudo'siz ishga tushiring"; exit 1; }
D=$(dirname "$(readlink -f "$0")")
BIN="$HOME/.local/bin/nitrosense"
DATA="$HOME/.local/share"

[ -x "$D/.venv/bin/python3" ] || python3 -m venv "$D/.venv"
"$D/.venv/bin/python3" -m pip install -q -r "$D/requirements.txt"

mkdir -p "$HOME/.local/bin" "$DATA/applications" "$DATA/icons/hicolor"
[ -e "$BIN" ] && cp "$BIN" "$BIN.bak" && echo "Eski skript saqlandi: $BIN.bak"
cat > "$BIN" <<EOF
#!/bin/sh
cd "$D" || exit 1
export QT_SCALE_FACTOR="\${NITROSENSE_SCALE:-1.25}"
exec .venv/bin/python3 -m app --backend=driver "\$@"
EOF
chmod +x "$BIN"
cat > "$DATA/applications/damx.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=NitroSense
Exec=$BIN
Icon=nitrosense
Terminal=false
Categories=Utility;System;
StartupWMClass=NitroSense
EOF
cp -r "$D/desktop/icons/." "$DATA/icons/hicolor/"
[ -S /run/DAMX.sock ] || echo "Diqqat: DAMX xizmati topilmadi, fan va yoritgich boshqaruvi ishlamaydi (README ga qarang)"
echo "Tayyor: menyudan NitroSense'ni oching"
