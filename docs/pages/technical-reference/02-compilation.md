---
title: "Compiling the Project"
description: "Cross-compile DttR for 32-bit Windows with mise or Nix, run the tests and package a release."
seo_type: "article"
---

# Compiling the Project

Build DttR for 32-bit Windows with [mise](https://mise.jdx.dev/) or [Nix](https://github.com/NixOS/nix).

!!! info "Windows Builds"

    On Windows, use WSL with the Nix flow below.

## mise

Run from the repository root on Linux (apt) or macOS (Apple Silicon).
On macOS, you'll need to install Homebrew and the Xcode Command Line Tools first.

```sh
mise trust
mise bootstrap packages apply
mise install --locked
mise run setup
mise exec -- just build
# Output: build-mise/dist/debug/
```

With mise activated, you can omit `mise exec --`.

## Nix Flake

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
