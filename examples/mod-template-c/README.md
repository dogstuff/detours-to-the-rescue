# DttR C mod template

Install [mise](https://mise.jdx.dev/) and run these commands from the extracted template.
Use APT or DNF on Linux, Homebrew on macOS, or PowerShell with [MSYS2](https://www.msys2.org/) on Windows.
If MSYS2 is outside `C:\msys64`, set `MSYS2_ROOT` to its installation directory.

```sh
mise trust
mise run deps
mise run setup
mise run build
```

Setup downloads the SDK for the release in `dttr-version.txt`. After editing `src/mod.c`, run `mise run build` again.
The 32-bit Windows DLL goes in `build/debug/`. Use `mise run build release` for `build/release/`.

See the [project setup guide](https://dttr.102.dog/modding-sdk/00-project-setup/) for manual and container builds.
