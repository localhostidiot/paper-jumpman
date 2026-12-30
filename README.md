# Paper Jumpman

An unofficial native ARM64 handheld adaptation of the open-source Paper Cut project, with a lightweight OpenGL ES renderer. It targets GKD Pixel 2 / RK3326 (ZyperOS) and has been boot-tested on RG28XX (muOS). This is a source-patch and build workflow, **not a ROM, emulator image, or precompiled game download**.

**Upstream credits:** [LLCOOLT / Paper Cut](https://github.com/LLCOOLT/paper-cut) and [TTYD decompilation](https://github.com/LLCOOLT/ttyd), [jimmygzzmtz / Paper Cut R36S](https://github.com/jimmygzzmtz/paper-cut-r36s), [encounter / Aurora](https://github.com/encounter/aurora), [jimmygzzmtz / Aurora R36S](https://github.com/jimmygzzmtz/aurora-r36s), [bmdhacks / SDL bridge](https://github.com/bmdhacks/SDL), and [Producdevity / SBC Handheld Development Skill](https://github.com/Producdevity/sbc-handheld-development-skill). See [full credits and provenance](CREDITS.md).

Targets 30 FPS on GKD Pixel 2. The normal build is the default; an experimental, separately built ZyperOS checkpoint variant is available below. See [validation notes](docs/validation.md) for the tested handheld settings and limitations.

## Build from your own legally dumped game

On Linux/WSL, install Git, CMake (3.25+), Ninja, Python 3, Clang 18/lld 18, AArch64 GNU cross compiler/binutils, and ARM64 GLES/EGL development libraries. See the pinned upstream Paper Cut and Aurora build documentation for other dependencies. The build requires network access for open-source dependencies.

```sh
./prepare.sh
./build.sh
./package.sh "/absolute/path/to/your/USA-G8ME01.iso"
```

For RG28XX/muOS, run `./package.sh "/absolute/path/to/your/USA-G8ME01.iso" muos` instead. Copy the contents of `dist/muos` to the muOS SD card root, preserving existing saves. FN opens settings; Select remains available. Choose Controls with A or D-pad Right, then navigate to a controller binding with the D-pad. B returns to the category list. The revised navigation has passed the simulated controller test and physical RG28XX testing on muOS.

The default package script creates a local `dist/ports` directory. Copy its contents (including the hidden runtime directory) to your GKD Ports directory; scan the folder if needed. It includes your own input ISO only in the local output; **do not upload or redistribute that output**. The launcher checks the disc ID. Save normally in-game; the game stores saves and settings in the hidden runtime's `saves/` directory. Back it up before replacing a prior install. Do not overwrite a personal save folder.

The scripts pin Paper Cut R36S, Aurora R36S and the SDL bridge revisions and apply only text source patches. SDL3 delegates its window, audio and controller operations to the handheld system SDL2; Aurora uses native OpenGL ES, not SDL GPU or Vulkan. See the validation notes for clean-build status and the tested toolchain.

## Optional ZyperOS Save/Load build (experimental, GKD Pixel 2)

The regular build above is unchanged. If you are running a compatible ZyperOS release with port save states and CRIU, build the optional variant from the same source checkout:

```sh
PAPER_VARIANT=zyperos ./prepare.sh
PAPER_VARIANT=zyperos ./build.sh
PAPER_VARIANT=zyperos ./package.sh "/absolute/path/to/your/USA-G8ME01.iso"
```

This creates a **local-only** package in `dist/zyperos/ports` with separately built private SDL libraries, never a firmware replacement. Copy the launcher/runtime to the GKD Ports directory; preserve and back up the existing `saves/` folder. Keep using regular in-game memory-card saves. Checkpoints are not portable across builds or firmware versions.

**Required manual firmware setup:** in the SD card's `zyperos/portstates.txt`, add this exact launcher filename on its own line (not a path, wildcard, or quoted string):

```text
Paper Mario - The Thousand-Year Door.sh
```

Leave other entries alone. Rescan the port shelf if necessary. The firmware's Save/Load/Continue/Quit menu is used only when the firmware actually starts the checkpoint relay. Official ZyperOS 1.1.3 RC2 currently lists Tile World only; Paper Jumpman is not officially supported by ZyperOS. This is an experimental opt-in tested on the GKD Pixel 2, not a claim of compatibility with every scene/device or muOS. See [checkpoint instructions and limits](docs/optional-zyperos.md).

## Credits

See [CREDITS.md](CREDITS.md), [LICENSE](LICENSE) (MIT, original Paper Jumpman contributions only), and [upstream licenses](licenses/). No affiliation with Nintendo or upstream authors is implied.
