"""
Shim for fbcode_macros cpp_library.

fbcode convention: headers are included from the fbcode root, e.g.
`#include "eden/fs/digest/Blake3.h"`. We achieve this by setting
header_namespace = "" and remapping each header to its full fbcode path.
"""

load("@fbcode_macros//build_defs/lib:cpp_common.bzl", "expand_external_deps", "fbcode_headers", "fbcode_srcs")

def cpp_library(
        name,
        srcs = None,
        headers = None,
        exported_headers = None,
        deps = None,
        exported_deps = None,
        external_deps = None,
        exported_external_deps = None,
        compiler_flags = None,
        preprocessor_flags = None,
        visibility = None,
        **_kwargs):
    # header_namespace defaults to the target's package path, so consumers
    # that write `#include "eden/fs/digest/Blake3.h"` resolve correctly
    # without any per-target config.
    native.cxx_library(
        name = name,
        srcs = fbcode_srcs(srcs),
        headers = fbcode_headers(headers),
        exported_headers = fbcode_headers(exported_headers or headers),
        deps = (deps or []) + expand_external_deps(external_deps),
        exported_deps = (exported_deps or []) + expand_external_deps(exported_external_deps),
        compiler_flags = compiler_flags or [],
        preprocessor_flags = preprocessor_flags or [],
        visibility = visibility or ["PUBLIC"],
    )
