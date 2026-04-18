def expand_external_deps(external_deps):
    # external_deps is a list of tuples like ("glibc", None, "pthread") or
    # ("openssl", None). Map every entry to third-party//<libname>:<libname>
    # (system lib shims live at shim/third-party/<libname>/BUCK).
    result = []
    for dep in external_deps or []:
        if type(dep) == "tuple":
            libname = dep[2] if len(dep) >= 3 else dep[0]
        else:
            libname = dep
        result.append("third-party//{0}:{0}".format(libname))
    return result

def fbcode_srcs(srcs):
    # Some BUCK targets list facebook/*.cpp sources that aren't in the OSS
    # tree. Glob plain string srcs so missing files drop silently; pass
    # select() values and non-string srcs through untouched.
    if not srcs:
        return []
    if type(srcs) != "list":
        # select() or other expr: can't iterate, pass through.
        return srcs
    if type(srcs) == "dict":
        return native.glob(list(srcs.values()))
    plain = [s for s in srcs if type(s) == "string" and "*" not in s]
    other = [s for s in srcs if not (type(s) == "string" and "*" not in s)]
    return (native.glob(plain) if plain else []) + other

def fbcode_headers(headers):
    # fbcode includes headers at their full repo path, e.g.
    # `#include "eden/fs/digest/Blake3.h"`. We build a dict remapping each
    # header to its fbcode path and pair it with header_namespace="" on
    # the cxx_library call.
    #
    # For list form: glob each entry, prefix with the package path.
    # For dict form: the key is the include path relative to the target
    # dir; we prefix with the package path. The value stays as the
    # source path relative to the BUCK file.
    #
    # Generated-but-not-yet-wired headers (e.g. eden-config.h) get
    # filtered via glob so parsing doesn't hard-fail; they just drop.
    if not headers:
        return {}
    base = native.package_name()
    if type(headers) == "dict":
        return {base + "/" + k: v for k, v in headers.items()}
    existing = native.glob(list(headers))
    return {base + "/" + h: h for h in existing}
