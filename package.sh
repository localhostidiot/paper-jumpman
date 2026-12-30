#!/usr/bin/env bash
set -euo pipefail
root="$(cd -- "$(dirname -- "$0")" && pwd -P)"
variant=${PAPER_VARIANT:-standard}
case "$variant" in
  standard) work="$root/work"; output="$root/dist";;
  zyperos) work="$root/work/zyperos"; output="$root/dist/zyperos";;
  *) echo 'PAPER_VARIANT must be standard or zyperos' >&2; exit 2;;
esac
[[ $# -ge 1 && $# -le 2 && -f "$1" ]] || { echo "Usage: $0 /path/to/your-USA-disc.iso [gkd|muos]"; exit 2; }
platform=${2:-gkd}
case "$platform" in gkd|muos) ;; *) echo 'Expected gkd or muos'; exit 2;; esac
[[ "$(dd if="$1" bs=1 count=6 status=none)" = G8ME01 ]] || { echo 'Expected a USA G8ME01 disc image'; exit 2; }
if [[ "$variant" = zyperos && "$platform" != gkd ]]; then
  echo 'The experimental ZyperOS checkpoint package is only validated on GKD Pixel 2.' >&2; exit 2
fi
if [[ "$platform" == muos ]]; then
  runtime="$output/muos/ports/paper-mario-ttyd"
  launcher="$output/muos/ROMS/PORTS"
else
  runtime="$output/ports/.papercut-native-pixel2"
  launcher="$output/ports"
fi
[[ ! -e "$runtime" ]] || { echo 'dist already exists; move it elsewhere to protect your files.'; exit 2; }
[[ -x "$work/build-paper/ttyd-us" && -r "$work/build-sdl/libSDL3.so.0" ]] || { echo "Build $variant before packaging." >&2; exit 2; }
if [[ "$variant" = zyperos ]]; then
  [[ -r "$work/build-sdl2-state/libSDL2-2.0.so.0" ]] || { echo 'Build the private SDL2 state library first.' >&2; exit 2; }
fi
mkdir -p "$runtime" "$launcher"
install -m 755 "$work/build-paper/ttyd-us" "$runtime/ttyd-us"
install -m 755 "$work/build-sdl/libSDL3.so.0" "$runtime/libSDL3.so.0"
if [[ "$platform" == muos ]]; then
  install -m 755 "$root/launch/muos.sh" "$launcher/Paper Mario - The Thousand-Year Door.sh"
else
  if [[ "$variant" = zyperos ]]; then
    # A stable versioned executable and two private SDL libraries must remain
    # available for checkpoints; do not overwrite a prior installation's saves.
    state="$runtime/state-runtime-v1"
    mkdir "$state"
    mv "$runtime/ttyd-us" "$runtime/libSDL3.so.0" "$state/"
    install -m 755 "$work/build-sdl2-state/libSDL2-2.0.so.0" "$state/libSDL2-2.0.so.0"
    install -m 755 "$root/launch/run-zyperos.sh" "$runtime/run.sh"
  else
    install -m 755 "$root/launch/run.sh" "$runtime/run.sh"
  fi
  install -m 755 "$root/launch/Paper Mario - The Thousand-Year Door.sh" "$launcher/Paper Mario - The Thousand-Year Door.sh"
fi
cp "$root/launch/default-settings.txt" "$root/launch/render-scale.txt" "$runtime/"
cp "$1" "$runtime/disc.iso"
cp -r "$root/licenses" "$runtime/"
cp "$root/LICENSE" "$runtime/licenses/Paper-Jumpman-MIT.txt"
if [[ "$variant" = zyperos ]]; then
  cp "$work/sdl2-state/LICENSE.txt" "$runtime/licenses/SDL2-zlib.txt"
fi
echo "Local only: $runtime. Keep your personal game disc private."
