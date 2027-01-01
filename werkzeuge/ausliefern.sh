#!/bin/sh
# Builds the downloads for Mac and Windows into ausgabe/. Nothing is uploaded.
#   werkzeuge/ausliefern.sh            the public packages
#   werkzeuge/ausliefern.sh --toene    the same with the old sounds beside the game, only to be shared with a licence for them
set -e
cd "$(dirname "$0")/.."
GODOT="${GODOT:-$HOME/Applications/Godot.app/Contents/MacOS/Godot}"
NAME="Skyline 2000"; OUT="$PWD/ausgabe"; END=""; WORK="${WORK:-$(mktemp -d)}"
[ "$1" = "--toene" ] && { OUT="$PWD/ausgabe/mit-toenen"; END="-mit-Toenen"; }
V=$(sed -n 's/^const VERSION := "\(.*\)"/\1/p' spiel/ui.gd)
for f in spiel/project.godot spiel/export_presets.cfg; do grep -q "\"$V" "$f" || { echo "$f does not say $V"; exit 1; }; done
mkdir -p "$OUT" "$WORK/mac" "$WORK/$NAME"
if [ -z "$SKIP_EXPORT" ]; then
	"$GODOT" --headless --path "${PROJECT:-spiel}" --export-release Mac "$WORK/mac/$NAME.app"
	"$GODOT" --headless --path "${PROJECT:-spiel}" --export-release Windows "$WORK/$NAME/$NAME.exe"
fi
test -d "$WORK/mac/$NAME.app"; test -f "$WORK/$NAME/$NAME.pck"
if [ "$END" ]; then
	cp -R Original-Assets/klang "$WORK/mac/$NAME.app/Contents/Resources/klang_frueher"
	cp -R Original-Assets/klang "$WORK/$NAME/klang_frueher"
fi
codesign --force --deep --sign - "$WORK/mac/$NAME.app"
codesign --verify --deep --strict "$WORK/mac/$NAME.app"
rm -f "$OUT/Skyline-2000-Mac$END.zip" "$OUT/Skyline-2000-Windows$END.zip"
ditto -c -k --norsrc --keepParent "$WORK/mac/$NAME.app" "$OUT/Skyline-2000-Mac$END.zip"
ditto -c -k --norsrc --keepParent "$WORK/$NAME" "$OUT/Skyline-2000-Windows$END.zip"
ls -lh "$OUT"/*.zip
