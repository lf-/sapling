def rust_binary(name, **_kwargs):
    # See rust_library.bzl — Rust ecosystem not wired yet.
    native.cxx_binary(
        name = name,
        visibility = ["PUBLIC"],
    )
