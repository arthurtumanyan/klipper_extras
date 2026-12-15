#!/bin/sh
# Link the klipper_extras modules into Klipper's klippy/extras directory.
#
# usage: ./install.sh [KLIPPER_DIR]     (default: ~/klipper)
set -e

SRCDIR=$(cd "$(dirname "$0")" && pwd)
KLIPPER_DIR=${1:-$HOME/klipper}
EXTRAS_DIR="$KLIPPER_DIR/klippy/extras"
EXCLUDE="$KLIPPER_DIR/.git/info/exclude"

if [ ! -d "$EXTRAS_DIR" ]; then
    echo "Klipper not found in $KLIPPER_DIR; pass its path as the first argument" >&2
    exit 1
fi

for f in "$SRCDIR"/*.py; do
    name=$(basename "$f")
    target="$EXTRAS_DIR/$name"
    # Never replace a file that belongs to Klipper itself
    if [ -e "$target" ] && [ ! -L "$target" ]; then
        echo "skipping $name: $target exists and is not a link" >&2
        continue
    fi
    ln -sf "$f" "$target"
    # Keep Klipper's git tree clean, so Moonraker does not report it dirty
    if [ -f "$EXCLUDE" ] && ! grep -qxF "klippy/extras/$name" "$EXCLUDE"; then
        echo "klippy/extras/$name" >> "$EXCLUDE"
    fi
    echo "linked $name"
done

echo "Restart Klipper to load the modules, e.g. sudo systemctl restart klipper"
