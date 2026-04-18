load("@fbcode_macros//build_defs/lib:cpp_common.bzl", "expand_external_deps", "fbcode_headers", "fbcode_srcs")

def cpp_unittest(
        name,
        srcs = None,
        headers = None,
        deps = None,
        external_deps = None,
        compiler_flags = None,
        preprocessor_flags = None,
        visibility = None,
        **_kwargs):
    native.cxx_test(
        name = name,
        srcs = fbcode_srcs(srcs),
        headers = fbcode_headers(headers),
        header_namespace = "",
        deps = (deps or []) + expand_external_deps(external_deps),
        compiler_flags = compiler_flags or [],
        preprocessor_flags = preprocessor_flags or [],
        visibility = visibility or ["PUBLIC"],
    )
