# Credits and provenance

Paper Jumpman is an independent handheld adaptation; it does not claim ownership of upstream code, assets, or game IP.

- [Paper Cut (LLCOOLT)](https://github.com/LLCOOLT/paper-cut), native PC port and decompilation-derived work, MIT; reference checkout 739eb4c0c9c69fb5a09774268504a0553c8a30fe.
- [Paper Cut R36S (jimmygzzmtz)](https://github.com/jimmygzzmtz/paper-cut-r36s), pinned revision [661af72c](https://github.com/jimmygzzmtz/paper-cut-r36s/commit/661af72cfeeccb24830676bbe906d31bd7e5b957), MIT, handheld GLES backend.
- [Aurora (encounter)](https://github.com/encounter/aurora), GameCube SDK compatibility work, MIT; [Aurora R36S (jimmygzzmtz)](https://github.com/jimmygzzmtz/aurora-r36s) revision [5c79c19a](https://github.com/jimmygzzmtz/aurora-r36s/commit/5c79c19a883a90dc3a5cd9285ddc1bb187c8f405), MIT.
- [SDL](https://github.com/libsdl-org/SDL), zlib license; [bmdhacks SDL2-delegating SDL3 fork](https://github.com/bmdhacks/SDL) revision [6057d79b](https://github.com/bmdhacks/SDL/commit/6057d79baf8321bf190479a699655f06cc2a962f), zlib.
- [TTYD matching decompilation reference](https://github.com/LLCOOLT/ttyd).
- [Producdevity SBC handheld development skill](https://github.com/Producdevity/sbc-handheld-development-skill), handheld profiling/build/deployment reference.
- [ZyperOS](https://github.com/tarikbc/ZyperOS), native firmware SDL2/Panfrost and device support.
- Brian Fink / localhostidiot and AI-assisted implementation: handheld integration, testing, EGL window-config fallback, SDL analog D-pad bridge, stick clamp correction, 30 FPS and render-scale integration and packaging.

The included patch texts retain the relevant upstream source licenses. Third-party dependencies are built or fetched from their original sources under their own licenses. No original game disc, extracted assets, game music, proprietary cover art, saves, or executable is in this repository.

Original Paper Jumpman integration contributions are offered under the [MIT license](LICENSE), without changing or extending the licenses of upstream code, third-party dependencies or game IP. The native persistent-buffer upload path and the optional EFB pass-streaming implementation are inherited from Aurora R36S; Paper Jumpman selects the tested non-streaming launcher setting.

The optional ZyperOS variant fetches the official SDL2 board patches and checkpoint adapter from ZyperOS revision [571388c](https://github.com/tarikbc/ZyperOS/commit/571388c5187ada236bbf48a0b37bba8ba4617204). ZyperOS itself is GPL-3.0; its SDL2 states package explicitly inherits SDL2's zlib license. SDL2 is pinned at [5d249570](https://github.com/libsdl-org/SDL/commit/5d249570393f7a37e037abf22cd6012a4cc56a71) (2.32.10). Only original integration changes are kept here as text deltas on those upstream sources; no firmware, original game material, checkpoint files, shader-cache database, private logs, or executable is included. SDL changes retain SDL's zlib terms; Paper Cut/Aurora changes retain their MIT terms.
