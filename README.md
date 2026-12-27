# Paper Jumpman

An unofficial native ARM64 handheld adaptation of the open-source Paper Cut project, with a lightweight OpenGL ES renderer. It targets GKD Pixel 2 / RK3326 (ZyperOS) and has been boot-tested on RG28XX (muOS). This is a source-patch and build workflow, **not a ROM, emulator image, or precompiled game download**.

**Upstream credits:** [LLCOOLT / Paper Cut](https://github.com/LLCOOLT/paper-cut) and [TTYD decompilation](https://github.com/LLCOOLT/ttyd), [jimmygzzmtz / Paper Cut R36S](https://github.com/jimmygzzmtz/paper-cut-r36s), [encounter / Aurora](https://github.com/encounter/aurora), [jimmygzzmtz / Aurora R36S](https://github.com/jimmygzzmtz/aurora-r36s), [bmdhacks / SDL bridge](https://github.com/bmdhacks/SDL), and [Producdevity / SBC Handheld Development Skill](https://github.com/Producdevity/sbc-handheld-development-skill). See [full credits and provenance](CREDITS.md).

Targets 30 FPS on GKD Pixel 2.

## Build from your own legally dumped game

On Linux/WSL, install Git, CMake (3.25+), Ninja, Python 3, Clang 18/lld 18, AArch64 GNU cross compiler/binutils, and ARM64 GLES/EGL development libraries. See the pinned upstream Paper Cut and Aurora build documentation for other dependencies. The build requires network access for open-source dependencies.

```sh
./prepare.sh
./build.sh
./package.sh "/absolute/path/to/your/USA-G8ME01.iso"
```

For RG28XX/muOS, run `./package.sh "/absolute/path/to/your/USA-G8ME01.iso" muos` instead. Copy the contents of `dist/muos` to the muOS SD card root, preserving existing saves. FN opens settings; Select remains available. Choose Controls with A or D-pad Right, then navigate to a controller binding with the D-pad. B returns to the category list. The revised navigation has passed the simulated controller test and physical RG28XX testing on muOS.

The default package script creates a local `dist/ports` directory. Copy its contents (including the hidden runtime directory) to your GKD Ports directory; scan the folder if needed. It includes your own input ISO only in the local output; **do not upload or redistribute that output**. The launcher checks the disc ID. Save normally in-game; the game stores saves and settings in the hidden runtime's `saves/` directory. Back it up before replacing a prior install. Do not overwrite a personal save folder.

The scripts pin the upstream revisions and apply only text source patches. The actual tested build was compiled with these toolchain settings; a fresh end-to-end build using the new wrapper has not yet been independently run. The patch application checks passed against all three clean pinned trees.

## Credits

See [CREDITS.md](CREDITS.md) and [licenses](licenses/). No affiliation with Nintendo or upstream authors is implied.
