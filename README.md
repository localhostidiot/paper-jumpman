# Paper Jumpman

An unofficial native ARM64 handheld adaptation of the open-source Paper Cut project, with a lightweight OpenGL ES renderer. It targets GKD Pixel 2 / RK3326 (ZyperOS). This is a source-patch and build workflow, **not a ROM, emulator image, or precompiled game download**.

## What works

- Native USA (G8ME01) build, 640×480 output, 85% internal rendering by default. Attempts a flat 30 FPS with the original game clock.
- Pixel 2 controls follow the Tales of Symphonia layout: A/B/X/Y by label, L1=L, R1=R, R2=Z, D-pad as left stick, L2 held for digital D-pad, Select+Start to quit.
- Original game-driven rumble, courtesy of Aurora's motor support and the SDL bridge.
- Fixed physical KMSDRM startup using compatible window EGL configuration with surfaceless worker contexts, and corrected controller stick range through the original game's clamp.
- FPS overlay defaults to off. Change the internal scale in `render-scale.txt` if desired.

Earlier native offscreen hardware tests reached full game-clock speed and ~29–30 rendered FPS in several towns and battles. A difficult snowy town improved from approximately 24 FPS to approximately 29.5 FPS at full speed with the lossless pass-stream change. Normal physical Ports startup has been confirmed on Pixel 2; the user has entered actual gameplay. These are representative checkpoints, not a promise every scene remains at 30 FPS. RG28XX/muOS packaging is experimental and has not yet been physically validated.

## Build from your own legally dumped game

On Linux/WSL, install Git, CMake (3.25+), Ninja, Python 3, Clang 18/lld 18, AArch64 GNU cross compiler/binutils, and ARM64 GLES/EGL development libraries. See the pinned upstream Paper Cut and Aurora build documentation for other dependencies. The build requires network access for open-source dependencies.

```sh
./prepare.sh
./build.sh
./package.sh "/absolute/path/to/your/USA-G8ME01.iso"
```

The package script creates a local `dist/ports` directory. Copy its contents (including the hidden runtime directory) to your GKD Ports directory; scan the folder if needed. It includes your own input ISO only in the local output; **do not upload or redistribute that output**. The launcher checks the disc ID. Save normally in-game; the game stores saves and settings in the hidden runtime's `saves/` directory. Back it up before replacing a prior install. Do not overwrite a personal save folder.

The scripts pin the upstream revisions and apply only text source patches. The actual tested build was compiled with these toolchain settings; a fresh end-to-end build using the new wrapper has not yet been independently run. The patch application checks passed against all three clean pinned trees.

## Credits

See [CREDITS.md](CREDITS.md) and [licenses](licenses/). No affiliation with Nintendo or upstream authors is implied.
