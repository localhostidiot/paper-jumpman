#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
cd "$root"
[ -x "$root/ttyd-us" ] && [ -r "$root/libSDL3.so.0" ] && [ -r "$root/disc.iso" ] || { echo "Missing native game, SDL3 shim, or user-provided USA game disc."; exit 1; }
[ "$(dd if="$root/disc.iso" bs=1 count=6 2>/dev/null)" = G8ME01 ] || { echo "Expected USA G8ME01 disc."; exit 1; }
[ -r /usr/lib/libSDL2-2.0.so.0 ] || { echo "Missing firmware SDL2 runtime."; exit 1; }
# Persistent game saves. Seed settings only on first start, never overwrite.
mkdir -p "$root/saves" "$root/cache"
userdir=${PAPERCUT_TEST_USER_DIR:-$root/saves}
mkdir -p "$userdir"
[ -e "$userdir/settings.txt" ] || cp "$root/default-settings.txt" "$userdir/settings.txt"
scale=$(cat "$root/render-scale.txt" 2>/dev/null || echo 0.85)
case "$scale" in 0.80|0.85|0.90|0.95|1.00|1.0) ;; *) scale=0.85;; esac
# Keep the native ZyperOS graphics stack and audio. No driver replacement.
export LD_LIBRARY_PATH="$root${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export SDL_VIDEODRIVER=sdl2 SDL3SHIM_SDL2_VIDEODRIVER=kmsdrm SDL3SHIM_SDL2_LIB=/usr/lib/libSDL2-2.0.so.0
export SDL_AUDIODRIVER=sdl2 SDL3SHIM_SDL2_AUDIODRIVER=alsa SDL_JOYSTICK_HIDAPI=0
export SDL_GAMECONTROLLERCONFIG='19000000010000000221000000010000,gkd_pixel2_joypad,a:b0,b:b1,x:b3,y:b2,back:b8,start:b9,leftshoulder:b4,rightshoulder:b5,dpup:b10,dpdown:b11,dpleft:b12,dpright:b13,lefttrigger:b6,righttrigger:b7,-lefty:b10,+lefty:b11,-leftx:b12,+leftx:b13,crc:d243,platform:Linux,
190043d2010000000221000000010000,gkd_pixel2_joypad,a:b0,b:b1,x:b3,y:b2,back:b8,start:b9,leftshoulder:b4,rightshoulder:b5,dpup:b10,dpdown:b11,dpleft:b12,dpright:b13,lefttrigger:b6,righttrigger:b7,-lefty:b10,+lefty:b11,-leftx:b12,+leftx:b13,crc:d243,platform:Linux,'
export TTYD_GKD_CONTROLS=1 TTYD_QA_FB_SCALE="$scale" TTYD_MIXED_FPS=1 TTYD_GX_THREAD=1 TTYD_PASS_STREAM=0 TTYD_GPU=opengles TTYD_MSAA=0 TTYD_NO_MODS=1
export TTYD_USER_DIR="$userdir" TTYD_CACHE_DIR="$root/cache" MESA_SHADER_CACHE_DIR="$root/cache" XDG_CACHE_HOME="$root/cache"
unset TTYD_QA_CLOCK TTYD_QA_GPU_PASSES TTYD_QA_LOCAL_640 TTYD_QA_LOCAL_SPARSE TTYD_QA_ROUND_ROBIN TTYD_QA_SERVER_WAIT TTYD_FAST TTYD_NO_MIXED_FPS LIBGL_ALWAYS_SOFTWARE
# Stock-supported performance clocks while running (same as physical QA).
# Never increase the system's CPU maximum; restore old governor/limits.
cpu=/sys/devices/system/cpu/cpufreq/policy0
dmc=/sys/class/devfreq/dmc
cpu_min="" cpu_max="" cpu_gov="" dmc_min="" dmc_max="" dmc_gov="" changed=0
pid="" monitor=""
restore(){
 [ "$changed" = 1 ] || return 0
 printf '%s\n' "$dmc_min" > "$dmc/min_freq" 2>/dev/null || :
 printf '%s\n' "$dmc_max" > "$dmc/max_freq" 2>/dev/null || :
 printf '%s\n' "$dmc_gov" > "$dmc/governor" 2>/dev/null || :
 printf '%s\n' "$cpu_min" > "$cpu/scaling_min_freq" 2>/dev/null || :
 printf '%s\n' "$cpu_max" > "$cpu/scaling_max_freq" 2>/dev/null || :
 printf '%s\n' "$cpu_gov" > "$cpu/scaling_governor" 2>/dev/null || :
}
cleanup(){
 [ -z "$monitor" ] || { kill "$monitor" 2>/dev/null || :; wait "$monitor" 2>/dev/null || :; }
 restore
}
trap cleanup EXIT
trap 'if [ -n "$pid" ]; then kill -TERM "$pid" 2>/dev/null || :; wait "$pid" 2>/dev/null || :; fi; exit 143' INT TERM
if [ -w "$cpu/scaling_min_freq" ] && [ -w "$dmc/min_freq" ]; then
 cpu_min=$(cat "$cpu/scaling_min_freq");cpu_max=$(cat "$cpu/scaling_max_freq");cpu_gov=$(cat "$cpu/scaling_governor")
 dmc_min=$(cat "$dmc/min_freq");dmc_max=$(cat "$dmc/max_freq");dmc_gov=$(cat "$dmc/governor")
 if [ "$cpu_max" -ge 1512000 ] && [ "$cpu_min" -le 1512000 ] && [ "$dmc_min" -le 1056000000 ] &&
   grep -qw 1512000 "$cpu/scaling_available_frequencies" && grep -qw 1056000000 "$dmc/available_frequencies"; then
   cool=1
   for f in /sys/class/thermal/thermal_zone*/temp; do [ -r "$f" ] || continue; v=$(cat "$f"); case "$v" in ''|*[!0-9]*) continue;;esac; [ "$v" -lt 65000 ] || cool=0; done
   if [ "$cool" = 1 ]; then
    changed=1
    printf '%s\n' 1512000 > "$cpu/scaling_min_freq" || :
    printf '%s\n' performance > "$cpu/scaling_governor" || :
    printf '%s\n' 1056000000 > "$dmc/max_freq" || :
    printf '%s\n' 1056000000 > "$dmc/min_freq" || :
   fi
 fi
fi
"$root/ttyd-us" "$root/disc.iso" >"$root/last-run.log" 2>&1 &
pid=$!
if [ "$changed" = 1 ]; then
 (while kill -0 "$pid" 2>/dev/null; do
   for f in /sys/class/thermal/thermal_zone*/temp; do [ -r "$f" ] || continue; v=$(cat "$f"); case "$v" in ''|*[!0-9]*) continue;;esac; if [ "$v" -ge 65000 ]; then restore; exit 0; fi; done
   sleep 5
 done) &
 monitor=$!
fi
set +e
wait "$pid";rc=$?
set -e
pid=""
exit "$rc"
