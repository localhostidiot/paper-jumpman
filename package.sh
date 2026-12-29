#!/usr/bin/env bash
set -euo pipefail
root="$(cd -- "$(dirname -- "$0")" && pwd -P)"
[[ $# -ge 1 && $# -le 2 && -f "$1" ]] || { echo "Usage: $0 /path/to/your-USA-disc.iso [gkd|muos]"; exit 2; }
platform=${2:-gkd}
case "$platform" in gkd|muos) ;; *) echo 'Expected gkd or muos'; exit 2;; esac
[[ "$(dd if="$1" bs=1 count=6 status=none)" = G8ME01 ]] || { echo 'Expected a USA G8ME01 disc image'; exit 2; }
if [[ "$platform" == muos ]]; then
  runtime="$root/dist/muos/ports/paper-mario-ttyd"
  launcher="$root/dist/muos/ROMS/PORTS"
else
  runtime="$root/dist/ports/.papercut-native-pixel2"
  launcher="$root/dist/ports"
fi
[[ ! -e "$runtime" ]] || { echo 'dist already exists; move it elsewhere to protect your files.'; exit 2; }
mkdir -p "$runtime" "$launcher"
install -m 755 "$root/work/build-paper/ttyd-us" "$runtime/ttyd-us"
install -m 755 "$root/work/build-sdl/libSDL3.so.0" "$runtime/libSDL3.so.0"
if [[ "$platform" == muos ]]; then
  install -m 755 "$root/launch/muos.sh" "$launcher/Paper Mario - The Thousand-Year Door.sh"
else
  install -m 755 "$root/launch/run.sh" "$runtime/run.sh"
  install -m 755 "$root/launch/Paper Mario - The Thousand-Year Door.sh" "$launcher/Paper Mario - The Thousand-Year Door.sh"
fi
cp "$root/launch/default-settings.txt" "$root/launch/render-scale.txt" "$runtime/"
cp "$1" "$runtime/disc.iso"
cp -r "$root/licenses" "$runtime/"
cp "$root/LICENSE" "$runtime/licenses/Paper-Jumpman-MIT.txt"
echo "Local only: $runtime. Keep your personal game disc private."
