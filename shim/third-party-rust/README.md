# third-party-rust

Reindeer-generated BUCK targets for rust third-party crates, derived
from `Cargo.toml` + fixups. Based on
[buck2-fixups](https://github.com/Mercury-Dev/buck2-fixups) (Apache/MIT).

## Regenerate

```sh
nix-shell ~/sapling/shell.nix --run "
  nix-shell -p reindeer --run '
    reindeer --third-party-dir shim/third-party-rust \
      --cargo-path \$(which cargo) \
      --rustc-path \$(which rustc) \
      buckify'
"
```

This reads `Cargo.toml` + `fixups/` and rewrites `BUCK`. The reindeer
from nixpkgs is the supported version.

## Status

Currently reindeer generates 950 rust_library targets covering the
common-ecosystem portion of sapling's rust graph. The generated rules
use `@prelude//rust:cargo_package.bzl` which invokes http_archive to
fetch crate sources at build time — nothing is vendored.

C++ consumers (e.g. `//eden/scm/lib/backingstore:sapling_backingstore_error`)
go through `shim/fbsource/third-party/rust/BUCK` which aliases back here
for crates that exist and keeps empty placeholders for anything reindeer
doesn't cover yet. The `cxx-core` target stays as a local genrule that
copies `rust/cxx.h` out of the cargo registry — reindeer doesn't expose
the C++ side of the cxx crate because that's cxx-build's buildscript job.

## Caveats

- Many crates sapling references (aws-config, blake3, buck-resources,
  bincode-2, chrono-english, comfy-table, crossterm, cpython, curl,
  dashmap-5, faccess, fail, faster-hex, filedescriptor, ...) aren't in
  the Cargo.toml yet. Add them when needed.
- Several crates with fixups were removed (iana-time-zone-haiku, some
  windows targets) because they referenced files not present in the
  current crate version. Re-add fixup entries if they come back.
