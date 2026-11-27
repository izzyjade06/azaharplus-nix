# AzaharPlus packages for NixOS

A Nix flake with three projects from the [AzaharPlus](https://github.com/AzaharPlus) GitHub organisation, for x86_64-linux.
nixpkgs is pinned to `d4f25a3e562008648d45bcf2d70bcc7422cad84e`.

## Packages

### azaharplus (default)

- What: a fork of the Azahar 3DS emulator with extra features (works with all Citra-compatible game files, downloads system files from official servers, ZipPass StreetPass exchange, built-in cheats, Amiibo generation, better multiplayer with other Citra forks).
- Upstream: https://github.com/AzaharPlus/AzaharPlus, release `AZAHAR_PLUS_2126_2_A` (2126.2-A), based on Azahar 2126.2.
- Licence: GPL-3.0 (the repository's LICENSE.txt; Azahar itself is GPL-2.0).
- Build: from source, by overriding nixpkgs' `azahar` recipe. Changes from that recipe:
  - source is the AzaharPlus tag, with the same submodules plus `libzip`;
  - nixpkgs' macOS-only `quartzcore.patch` is dropped (it no longer applies);
  - FFmpeg 7 instead of FFmpeg 6 (AzaharPlus requires libavutil 59);
  - the bundled libzip is built without zstd (as in upstream's own builds);
  - Discord presence uses the renamed flag `USE_DISCORD_PRESENCE`.
- Programs: `azahar` (upstream's name, kept), `azaharplus` (the same program), `azahar-room`. The desktop entry is named AzaharPlus in menus, but its file and icons keep upstream's names (`org.azahar_emu.Azahar.desktop`), so do not install it next to nixpkgs' plain `azahar`.
- Accessibility: built against nixpkgs' Qt 6, so Qt's AT-SPI bridge is present (checked: the linked qtbase 6.12.0 `libQt6Gui` contains the `org.a11y.atspi` interfaces).

### citraplus

- What: the last Citra (PabloMK7 fork) release with CTGP-7 support restored.
- Upstream: https://github.com/AzaharPlus/CitraPlus, release `CITRAPLUS_1_0`.
- Licence: GPL-2.0 or later.
- Build: upstream's AppImages (from `citraplus-1.0-linux.zip`), wrapped with `appimageTools.wrapType2`.
- Programs: `citraplus` (Qt GUI), `citraplus-cli` (SDL frontend), `citraplus-room` (multiplayer room server). Desktop entry `citraplus.desktop`. Upstream's Python scripting helper is at `share/citraplus/scripting/citra.py`.
- Accessibility: the AppImage bundles its own Qt 6. Its `libQt6Gui` contains the AT-SPI bridge (`org.a11y.atspi` interfaces) and `libQt6DBus` is bundled, so screen readers should be able to read it.
- Settings go in `~/.config/citra-emu` (shared with any other Citra build).

### shadps4plus-pkg-extractor

- What: a standalone command-line extractor for PS4 `.pkg` files, from code that used to be in shadPS4.
- Upstream: https://github.com/AzaharPlus/shadPS4Plus, release `PKG_EXTRACTOR_1_1` (1.1 fixes corruption when extracting pkg files over 2 GB).
- Licence: GPL-2.0.
- Build: upstream's AppImage, wrapped with `appimageTools.wrapType2`.
- Programs: `shadps4plus-pkg-extractor` and `pkg_extractor` (same program). Usage: `pkg_extractor file.pkg [output-folder]`; without an output folder it extracts next to the pkg file. A desktop entry (opens a terminal) lets a file manager open `.pkg` files with it.
- Accessibility: it is a plain command-line program with no Qt or GUI, so its output is read by the terminal's screen reader.
- Not included: upstream's `install_pkg.sh`, which has to be edited with the shadPS4 game and add-on folders before use. It is in `ShadPs4Plus-PkgExtractor-1.1-linux.zip` on the release page.

## Adding to a NixOS configuration

In the configuration flake's inputs:

```nix
azaharplus.url = "path:/path/to/azaharplus";   # or a git URL once it is pushed
azaharplus.inputs.nixpkgs.follows = "nixpkgs"; # optional; the recipes were tested with the pinned nixpkgs
```

Then either use the packages directly:

```nix
environment.systemPackages = [
  inputs.azaharplus.packages.x86_64-linux.azaharplus
  inputs.azaharplus.packages.x86_64-linux.citraplus
  inputs.azaharplus.packages.x86_64-linux.shadps4plus-pkg-extractor
];
```

or the overlay:

```nix
nixpkgs.overlays = [ inputs.azaharplus.overlays.default ];
environment.systemPackages = with pkgs; [ azaharplus citraplus shadps4plus-pkg-extractor ];
```

Following another nixpkgs means the azaharplus source build will be redone against it, and may need changes if nixpkgs' `azahar` recipe changes.

## Building

```sh
nix build .#azaharplus
nix build .#citraplus
nix build .#shadps4plus-pkg-extractor
```

## Binary cache

Built on GitHub Actions and cached at `https://izzyjade06.cachix.org`
(public key `izzyjade06.cachix.org-1:QCYakBAHrBRL1i913Bg63UVR6xHHNCiE7bRpf90ep+g=`).

The packaging files are MIT licensed (LICENSE); the packaged software keeps its upstream licence.

*These Nix packaging files were written with help from Claude (Anthropic's AI assistant) and tested by the repository owner.*
