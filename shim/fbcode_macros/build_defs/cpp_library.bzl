"""
Shim for fbcode_macros cpp_library.

fbcode convention: headers are included from the fbcode root, e.g.
`#include "eden/fs/digest/Blake3.h"`. We achieve this by setting
header_namespace = "" and remapping each header to its full fbcode path.
"""

def _expand_external_deps(external_deps):
    # external_deps is a list of tuples (repo, version, libname) or (repo, version).
    # Map to pkg-config-style deps inside shim.
    result = []
    for dep in external_deps or []:
        if type(dep) == "tuple":
            repo = dep[0]
            libname = dep[2] if len(dep) >= 3 else repo
        else:
            repo = dep
            libname = dep
        result.append("shim//third-party:" + libname)
    return result

def _fbcode_headers(headers):
    if not headers:
        return {}
    base = native.package_name()
    if type(headers) == "dict":
        return {k: v for k, v in headers.items()}
    return {base + "/" + h: h for h in headers}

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
    native.cxx_library(
        name = name,
        srcs = srcs or [],
        headers = _fbcode_headers(headers),
        exported_headers = _fbcode_headers(exported_headers or headers),
        header_namespace = "",
        deps = (deps or []) + _expand_external_deps(external_deps),
        exported_deps = (exported_deps or []) + _expand_external_deps(exported_external_deps),
        compiler_flags = compiler_flags or [],
        preprocessor_flags = preprocessor_flags or [],
        visibility = visibility or ["PUBLIC"],
    )
