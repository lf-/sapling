load("@fbsource//tools/build_defs:rust_library.bzl", "rust_library")

def fb_xplat_rust_library(**kwargs):
    # xplat variant is treated as a plain rust_library in OSS.
    rust_library(**kwargs)
