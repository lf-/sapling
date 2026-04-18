load("@prelude//rust:cargo_package.bzl", "cargo")

def rust_library(
        name,
        srcs = None,
        crate = None,
        crate_root = None,
        deps = None,
        named_deps = None,
        features = None,
        rustc_flags = None,
        edition = None,
        proc_macro = False,
        mapped_srcs = None,
        env = None,
        test_deps = None,
        visibility = None,
        **_kwargs):
    # Forward to prelude's rust_library, dropping fbcode-specific kwargs
    # (autocargo, compatible_with, labels, unittests, doctests, …) via
    # **_kwargs.
    native.rust_library(
        name = name,
        srcs = srcs or [],
        crate = crate,
        crate_root = crate_root,
        deps = deps or [],
        named_deps = named_deps or {},
        features = features or [],
        rustc_flags = rustc_flags or [],
        edition = edition or "2024",
        proc_macro = proc_macro,
        mapped_srcs = mapped_srcs or {},
        env = env or {},
        visibility = visibility or ["PUBLIC"],
    )
    # Expose <name>@header so C++ FFI consumers resolve.
    native.alias(
        name = name + "@header",
        actual = ":" + name,
        visibility = ["PUBLIC"],
    )
