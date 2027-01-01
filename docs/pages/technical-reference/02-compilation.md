---
title: "Compiling the Project"
description: "Build DttR for 32-bit Windows with mise or Nix, run the tests and package a release."
seo_type: "article"
---

# Compiling the Project

Build DttR for 32-bit Windows with [mise](https://mise.jdx.dev/) or [Nix](https://github.com/NixOS/nix).

## mise

- **Windows x64** — Use PowerShell with an up-to-date [MSYS2](https://www.msys2.org/) installation.
  Set `MSYS2_ROOT` if you installed MSYS2 in a directory other than `C:\msys64`.
- **Linux (x64, ARM64)** — Use a distribution with APT, such as Debian 13.
- **macOS (Apple Silicon)** — Install Homebrew and the Xcode Command Line Tools.

Run these commands from the repository root.

```sh
mise trust
mise install --locked
mise run deps
mise run setup
mise exec -- just build
# Output: build-mise/dist/debug/
```

With mise activated, you can omit `mise exec --`.

## Nix Flake

On Windows, use WSL for the Nix build.

Enter the development shell, then build the debug distribution:

```sh
nix develop
just build
# Output: build/dist/debug/
```

To configure the default local build, run:

```sh
just setup-build

# Equivalent CMake preset:
cmake --preset mingw32-nix
```

Both commands configure `build/` with `Ninja Multi-Config`. The default is `DTTR_MODS_ENABLED=OFF`.

To build with modding enabled, set `DTTR_MODS_ENABLED=ON` and run the same `just` command:

```sh
DTTR_MODS_ENABLED=ON just build
# Output: build/dist/debug-modding/
```

## Container Build

Use the project container when you need a clean toolchain:

```sh
just build-container
# Output: build-container/dist/debug/
```

Before sharing a build, run the local tests:

```sh
just test-all
```

Create archives with:

```sh
just package-debug
just package-release
```
