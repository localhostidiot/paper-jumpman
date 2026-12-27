#!/bin/bash
# muOS RG28XX: Paper Cut USA native, use the OS's SDL2/GLES and gamepad mapping.
set -e
card=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd -P)
root="$card/ports/paper-mario-ttyd"
cd "$root"
controlfolder="$card/MUOS/PortMaster"
[ -r "$controlfolder/control.txt" ] && . "$controlfolder/control.txt"
[ -r "$controlfolder/mod_${CFW_NAME:-muos}.txt" ] && . "$controlfolder/mod_${CFW_NAME:-muos}.txt"
type get_controls >/dev/null 2>&1 && get_controls || :
cd "$root"
[ -n "${sdl_controllerconfig:-}" ] && export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"
[ -r "$root/disc.iso" ] && [ -r "$root/libSDL3.so.0" ] && [ -x "$root/ttyd-us" ] || { echo 'Missing local Paper Cut runtime or USA disc.' >&2; exit 1; }
[ "$(dd if="$root/disc.iso" bs=1 count=6 2>/dev/null)" = G8ME01 ] || exit 1
mkdir -p "$root/saves" "$root/cache"
[ -e "$root/saves/settings.txt" ] || cp "$root/default-settings.txt" "$root/saves/settings.txt"
scale=$(cat "$root/render-scale.txt" 2>/dev/null || echo 0.85)
case "$scale" in 0.80|0.85|0.90|0.95|1.00|1.0) ;; *) scale=0.85;; esac
export LD_LIBRARY_PATH="$root${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
# SDL3 has its own hint. Preserve the firmware's SDL2 driver selection,
# matching the working Tales and PK ports instead of forcing Pixel KMSDRM.
export SDL_VIDEO_DRIVER=sdl2
unset SDL3SHIM_SDL2_VIDEODRIVER SDL3SHIM_SDL2_LIB
if [ "${SDL_VIDEODRIVER:-}" = sdl2 ]; then unset SDL_VIDEODRIVER; fi
# Use the same system SDL2 selection as the other native ports.
export SDL_AUDIO_DRIVER=sdl2 SDL3SHIM_SDL2_AUDIODRIVER="${SDL_AUDIODRIVER:-alsa}" SDL_JOYSTICK_HIDAPI=0
# Pixel2 and RG28XX are both D-pad-only handhelds. Use the portable input fallback,
# not Pixel2's raw button GUID. Select+Start cleanly quits; L2 held for digital D-pad.
export TTYD_GKD_CONTROLS=1 TTYD_QA_FB_SCALE="$scale" TTYD_MIXED_FPS=1 TTYD_GX_THREAD=1 TTYD_PASS_STREAM=0 TTYD_GPU=opengles TTYD_MSAA=0 TTYD_NO_MODS=1
export TTYD_USER_DIR="$root/saves" TTYD_CACHE_DIR="$root/cache" MESA_SHADER_CACHE_DIR="$root/cache" XDG_CACHE_HOME="$root/cache"
unset TTYD_QA_CLOCK TTYD_QA_GPU_PASSES TTYD_QA_LOCAL_640 TTYD_QA_LOCAL_SPARSE TTYD_QA_ROUND_ROBIN TTYD_QA_SERVER_WAIT TTYD_FAST TTYD_NO_MIXED_FPS LIBGL_ALWAYS_SOFTWARE
type pm_platform_helper >/dev/null 2>&1 && pm_platform_helper "$root/ttyd-us" >/dev/null || true
if [ -r "$root/last-run.log" ]; then tail -c 262144 "$root/last-run.log" > "$root/last-run.prev.log"; fi
{
  printf 'muOS Paper Mario: SDL2 driver=%s; SDL3 driver=%s\n' "${SDL_VIDEODRIVER:-automatic}" "$SDL_VIDEO_DRIVER"
  printf 'DRM nodes: '; ls /dev/dri 2>/dev/null || true
  exec "$root/ttyd-us" "$root/disc.iso"
} >"$root/last-run.log" 2>&1
