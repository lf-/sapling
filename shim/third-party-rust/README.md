# third-party-rust

Reindeer-generated BUCK targets for rust third-party crates, derived
from `Cargo.toml` + `fixups/`. Based on
[buck2-fixups](https://github.com/Mercury-Dev/buck2-fixups) (Apache/MIT).

## Regenerate

After editing `Cargo.toml` or any file in `fixups/`:

```sh
# 1. Re-reindeer the crate graph -> shim/third-party-rust/BUCK
nix-shell ~/sapling/shell.nix --run "
  nix-shell -p reindeer --run '
    reindeer --third-party-dir shim/third-party-rust \
      --cargo-path \$(which cargo) \
      --rustc-path \$(which rustc) \
      buckify'
"

# 2. Sync the fbsource//third-party/rust:<crate> alias hub so every
# sapling BUCK ref resolves to the new reindeer output (or to a
# placeholder for crates reindeer doesn't cover yet).
bash shim/scripts/gen_rust_aliases.sh
```

## Common fixup patterns

Rustc errors on `env!("CARGO_PKG_VERSION_PATCH")`, `env!("OUT_DIR")`, or
`self::consts`-style unresolved imports at analysis time are fixed by
editing the crate's fixup:

```toml
# fixups/<crate>/fixups.toml
buildscript.run = true  # if the crate has build.rs
cargo_env = ["CARGO_PKG_VERSION", "CARGO_PKG_VERSION_MAJOR",
             "CARGO_PKG_VERSION_MINOR", "CARGO_PKG_VERSION_PATCH"]
```

Reindeer errors about "unused buildscript fixup for a package that has
no build script" mean the crate was bumped and build.rs was removed —
drop the `buildscript.run` line. Errors about "unused globs" usually
mean files were renamed in the new version; update or delete the glob.

## Status

Reindeer covers ~950 top-level crates (dependency closure includes
~1250 rust_library targets including transitive deps). `cxx-core` is
special-cased as a genrule that copies `rust/cxx.h` out of the cargo
registry — reindeer's `cxx` alone gives the rust-side library but not
the C header.

Currently aliased to reindeer output: 157 crates. Empty placeholders
(for C++ FFI analysis only): 108 crates. Regenerate the split with
`shim/scripts/gen_rust_aliases.sh`.

## Caveats

- Some crates sapling references (aws-config, blake3, buck-resources,
  bincode-2, chrono-english, comfy-table, crossterm, cpython, curl,
  dashmap-5, faccess, fail, faster-hex, filedescriptor, ...) aren't in
  the Cargo.toml yet. Add them when needed.
- Several windows-specific fixups were removed (iana-time-zone-haiku,
  windows_*_gnullvm et al.) because they referenced files not present
  in the currently-resolved crate version. Re-add fixup entries when
  cross-building for those targets.
- `color-spantrace` was yanked upstream; commented out in Cargo.toml.
