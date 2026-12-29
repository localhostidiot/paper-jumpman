# Handheld validation

This is a native ARM64 Paper Cut/Aurora OpenGL ES integration. It does not use Gekko Recomp or Starlet. The currently pinned source already implements optional GL_EXT_buffer_storage persistent/coherent uploads, with a fenced two-slot buffer ring and a glBufferSubData fallback. This is upstream Aurora R36S functionality, not a new Paper Jumpman rendering algorithm.

Both launchers select the same tested .85 EFB render-scale preset and disable optional command-stream pass segmentation with TTYD_PASS_STREAM=0. This does not remove mandatory EFB copy/texture dependencies or change game-clock timing. Scale can be changed using render-scale.txt; .85 is not full native internal resolution (output remains full screen). No new resolution reduction is claimed.

Earlier GKD Pixel 2 native hardware QA used stock-supported CPU/DMC operating frequencies, the same .85 EFB preset and identical route for each comparison. Game-clock speed is relative to the original 60 Hz logic clock; FPS is unique fresh rendered frames, not duplicate presents.

| Actual scene | Optional pass stream enabled | Optional pass stream disabled |
| --- | --- | --- |
| Fahr Outpost, matched field | 99.924% / 24.056 FPS | 99.810% / 29.463 FPS |
| Fahr Outpost, reverse control | 99.933% / 24.414 FPS | same candidate above |
| Rogueport, short matched walk | 99.608% / 29.808 FPS | 99.253% / 29.701 FPS |
| Three-Goomba battle | 99.650% / 29.895 FPS | 99.961% / 29.961 FPS |

These were earlier native hardware builds using the published renderer/launcher logic, not an uncapped benchmark or a fresh device test of this clean clone. Gloomtail and other larger scenes can have lower rates; 30 FPS is a target, not a guarantee. The RG28XX muOS boot, controller menu and D-pad navigation were tested physically; the GKD performance figures must not be attributed to RG28XX.

The EGL window-config fallback, controller bridge, stick clamp and handheld settings navigation are already included in the public source patches. The pinned Aurora SDK also provides its own GameCube motor API. Actual rumble depends on the game, controller, system SDL driver and device support.

## Local build validation

A fresh clone fetched all three pinned upstream source trees and applied the patches successfully. The SDL bridge is built with SDL_GPU=OFF (native Aurora GLES does not use that subsystem) and SDL_UNIX_CONSOLE_BUILD=ON (no desktop X11/Wayland window backend is needed). These options match the previously used native toolchain.

The corrected wrapper completed an AArch64 build on Ubuntu 24.04 (Clang 18.1.3, CMake 3.28.3). The explicit ARM target flag also keeps libpng's separate preprocessing step on the same cross-compiler target. The produced game links GLESv2 and the SDL3 bridge; a local packaging run succeeded for both GKD and muOS with the matching USA disc. The original disc and build outputs are ignored by Git, and are not distributed.

The stick-clamp fixture passed all four axis/direction cases. The ImGui controller fixture passed A/right into Controls, D-pad selection of a binding and B back to categories. A software-rendered ARM64 QEMU boot test initialized the game, SDL2 bridge, GLES, the card API, original disc data and the .85 EFB target, and rendered hundreds of startup frames. This is a local boot/render sanity check, not a physical handheld performance figure or a claim of fresh gameplay-route validation.
