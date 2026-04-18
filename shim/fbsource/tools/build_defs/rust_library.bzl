def rust_library(name, **_kwargs):
    # Rust third-party ecosystem isn't wired yet (needs reindeer). Emit
    # an empty placeholder cxx_library so C++ targets that list a rust
    # crate as a dep still analyse. At link time these will expose no
    # symbols, so anything that actually pulls a Rust FFI surface fails
    # with undefined references.
    native.cxx_library(
        name = name,
        visibility = ["PUBLIC"],
    )
