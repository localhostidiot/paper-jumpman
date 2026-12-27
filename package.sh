#!/usr/bin/env bash
set -euo pipefail
root="$(cd -- "$(dirname -- "$0")" && pwd -P)"
[[ $# = 1 && -f "$1" ]] || { echo "Usage: $0 /path/to/your-USA-disc.iso"; exit 2; }
[[ "$(dd if="$1" bs=1 count=6 status=none)" = G8ME01 ]] || { echo 'Expected a USA G8ME01 disc image'; exit 2; }
runtime="$root/dist/ports/.papercut-native-pixel2"
[[ ! -e "$runtime" ]] || { echo 'dist already exists; move it elsewhere to protect your files.'; exit 2; }
mkdir -p "$runtime"
install -m 755 "$root/work/build-paper/ttyd-us" "$runtime/ttyd-us"
install -m 755 "$root/work/build-sdl/libSDL3.so.0" "$runtime/libSDL3.so.0"
install -m 755 "$root/launch/run.sh" "$runtime/run.sh"
install -m 755 "$root/launch/Paper Mario - The Thousand-Year Door.sh" "$root/dist/ports/Paper Mario - The Thousand-Year Door.sh"
cp "$root/launch/default-settings.txt" "$root/launch/render-scale.txt" "$runtime/"
cp "$1" "$runtime/disc.iso"
cp -r "$root/licenses" "$runtime/"
echo 'Local only: dist/ports. Keep your personal game disc private.'
