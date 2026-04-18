def expand_external_deps(external_deps):
    result = []
    for dep in external_deps or []:
        if type(dep) == "tuple":
            libname = dep[2] if len(dep) >= 3 else dep[0]
        else:
            libname = dep
        result.append("shim//third-party:" + libname)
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
    # Buck2 cxx_library with header_namespace=<package> makes
    # `#include "eden/fs/digest/Blake3.h"` work when the target lives at
    # eden/fs/digest.
    #
    # Headers are filtered through glob() so generated-but-not-yet-wired
    # headers (e.g. eden-config.h) don't fail parsing — they just
    # silently drop out. We revisit when genrule-backed headers land.
    if not headers:
        return []
    if type(headers) == "dict":
        names = list(headers.values())
    else:
        names = list(headers)
    return native.glob(names)
