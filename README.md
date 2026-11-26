# TexFx Transparency Fix

[简体中文](README.zh-CN.md) | **v1.0.0-beta.1** (O2-A4 / BASELINE-02)

An unofficial compatibility patch for semi-transparent materials in TexFx-based Genshin Impact mods. It contains the three modified INI/HLSL source files directly; no executable, DLL, installer, game assets, or network component is included.

## What it fixes

- Incorrect layering between transparent clothing and in-game objects or effects, including portal halos, shields and translucent UI in tested scenes.
- Clothing becoming darker, changing color or looking less transparent at certain camera angles or distances.
- Previously observed regressions when changing game resolution or render scale.
- Missing transparency composition in tested scenes that use a different pixel shader variant.

These improvements are based on visual tests of the O2-A1 through O2-A4 development builds, not an exhaustive compatibility certification. A4 resolved the previously reported shield and other scene regressions in the user's tests. Successful A3/A4 frame-analysis logs are still pending; A1 and A2 have runtime log evidence. This is a public beta, not a promise of full coverage.

## Installation

1. Make sure you already have a compatible working XXMI/GIMI and TexFx installation. This is **not** a full TexFx distribution and does not replace its other dependencies.
2. Close the game. Locate the existing TexFx files (the upstream repository stores them under `hic_sunt_dracones/`). Back up the three originals outside all loaded mod/include directories.
3. Download this repository's ZIP using **Code > Download ZIP**, or a release archive if available. Extract it to a separate temporary folder.
4. Replace `TransparencyAnchors.ini`, `TransparencyDriver.ini` and `DebugShaderOutput.hlsl` in their existing locations with the three files of the same names from this patch. Preserve the original directory layout. Do not install a second copy of the INIs, rename them, or load the whole extracted repository as a mod.
5. Start the game and test the affected scene. To uninstall, close the game and restore the three backed-up files.

No individual character mod needs editing for the supported TexFx rendering path. If your mod does not use TexFx, this patch may not address its problem. An upstream update may replace the patched files or change compatibility; do not blindly overwrite a different TexFx version.

## Implementation

The patch retains TexFx's original B/F capture and overlay pipeline. The main changes are:

| Stage | Implementation |
| --- | --- |
| Depth | Copy the current scene depth immediately before early composition; temporarily replace `ResourceLatestoD` and restore it afterwards. |
| Timing and color | Composite into the HDR scene buffer before later native effects and color processing. Use `y70=0` on the early path; retain the existing V18 conditional RGB encoding for the late path. |
| Dynamic dimensions | Track capture width and height separately in the driver; require matching stage dimensions and recreate capture resources on size changes. |
| Resource recognition | Keep the original HDR/depth hashes and add format/bind-flag descriptor candidates for unknown hashes. |
| Stage recognition | Keep PS `16345609ed225364` and add shared VS `a0a5ec4b790c99a5`. Both call `CommandListO2A4EarlyHDR`. The additional VS route requires a single color output. |
| Safety | Validate resources, use `$drawn` to prevent repeated overlay composition for a pending batch, save/restore output and PS resource bindings, and retain the original fallback routes. |

The code does not modify native shield shaders or use region/character-specific rules. The current matching conditions still include fixed shader identities and resource descriptors. The patch is not a general-purpose order-independent transparency implementation.

## Known limitations and feedback

- Other shader variants, MRT layouts, depth formats, MSAA, multiple cameras and overlapping transparent layers may require further work.
- Cross-PC testing, full graphics-setting coverage and comprehensive multi-character regression tests remain incomplete.
- Diagnostic frame-analysis commands are retained from the tested baseline. F8 captures may create large DDS files; they are not required for normal installation.
- If you encounter an issue, report the game and TexFx versions, GPU, render scale, resolution, scene, symptoms and reproduction steps, ideally with a screenshot. If supplying an F8 log, remove private paths or unrelated personal information first.

## Source and licensing

The three runtime files are the tested O2-A4 patch with comments removed only. All non-comment lines, including their order and line endings, are unchanged. This packaging revision has not been separately game-tested. See [CHANGELOG.md](CHANGELOG.md), [NOTICE.md](NOTICE.md), [LICENSE](LICENSE), and [SHA256SUMS.txt](SHA256SUMS.txt).

Based on [TexFx by SinsOfSeven](https://github.com/SinsOfSeven/TexFx). The original `DebugShaderOutput.hlsl` credits Unicornshell and SinsOfSeven. Modified files are distributed under the upstream [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) license. This project is independent and is not endorsed by the original authors or the game developer. No third-party character models, textures or game captures are redistributed.
