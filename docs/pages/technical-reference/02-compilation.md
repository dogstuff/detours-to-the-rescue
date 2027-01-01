---
title: "Compiling the Project"
description: "Build DttR for 32-bit Windows with mise, run the tests and package a release."
seo_type: "article"
---

# Compiling the Project

Install [mise](https://mise.jdx.dev/) and the prerequisites for your system.

- **Windows (x64)**: Use PowerShell with an up-to-date [MSYS2](https://www.msys2.org/) installation.
  Set `MSYS2_ROOT` if you installed MSYS2 in a directory other than `C:\msys64`.
- **Linux (x64, ARM64)**: Use a distribution with APT, such as Debian 13.
- **macOS (Apple Silicon)**: Install Homebrew and the Xcode Command Line Tools.

Run these commands from the repository root.

```sh
mise trust
mise install --locked
mise run deps
mise run setup
mise exec -- just build
```

With mise activated, you can omit `mise exec --`.

For a clean rebuild, `mise exec -- just clean` removes `build/` and `.toolchain/`. Run `mise run setup` again before building.

## Build options

| Command | Output |
| --- | --- |
| `mise exec -- just build-release` | `build/dist/release/` |
| `mise exec -- just dttr-mods-enabled=ON build` | `build/dist/debug-modding/` |
| `mise exec -- just build-container` | `build-container/dist/debug/` |

The container build uses Podman by default. Set `DOCKER=docker` to use Docker.

For CMake builds, use the `mingw32` or `mingw32-modding` preset for both configuration and compilation.

```sh
mise exec -- cmake --preset mingw32
mise exec -- cmake --build --preset mingw32
```
