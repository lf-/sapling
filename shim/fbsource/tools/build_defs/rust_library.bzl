def rust_library(name, **_kwargs):
    # Rust third-party ecosystem isn't wired yet (needs reindeer). Emit
    # an empty placeholder cxx_library so C++ targets that list a rust
    # crate as a dep still analyse. At link time these expose no
    # symbols, so anything that actually pulls a Rust FFI surface fails
    # with undefined references — expected until reindeer lands.
    #
    # Real buck2 rust_library creates a <name>@header subtarget for FFI
    # consumers; we mirror that as a plain alias so dependers resolve.
    native.cxx_library(
        name = name,
        visibility = ["PUBLIC"],
    )
    native.alias(
        name = name + "@header",
        actual = ":" + name,
        visibility = ["PUBLIC"],
    )
