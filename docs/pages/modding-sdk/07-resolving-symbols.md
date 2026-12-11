---
title: "Manually Resolving Symbols (Advanced)"
description: "Resolve symbol metadata manually when a mod needs lower-level SDK access."
seo_type: "article"
---

# Manually Resolving Symbols (Advanced)

Most mods should not need to manually resolve PCDogs symbols. Prefer SDK wrappers when possible.

## SDK Wrapper Checks

DttR resolves normal PCDogs symbols before loading mods. In most mod code, check the helper you plan to use:

- Function helpers: `Status(&ctx->runtime)`, `IsCallable(&ctx->runtime)`, `Call(...)`.
- Global helpers: `Read(...)`, `Write(...)`, or `IsResolved()`.
- Patch helpers: `PatchSpec(...)`.

An SDK wrapper may say a symbol is unavailable, in which case it cannot be used.

## Raw Addresses

SDK wrappers expose `Address()` for cases where another SDK API needs a raw address.

This is sometimes necessary, but the rest of your mod should use typed helpers wherever possible.

## Untyped Helpers

Every catalogued function has a `DTTR_PCDOGS_SYMBOL_FUNCTION_ID_*` identifier. Use `DTTR_PCDOGS_SymbolFunctionResolve(...)` with that ID to look up its address, including functions without typed wrappers. Unstable symbols require `DTTR_SDK_ENABLE_UNSTABLE`.

`DTTR_PCDOGS_FunctionResolve(...)` takes a `DTTR_PCDOGS_FUNCTION_*` ID. For globals, use `DTTR_PCDOGS_DataResolve(...)`.
