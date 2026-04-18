"""
Thrift codegen isn't wired yet. Rather than stub to a full no-op and
break dependers that reference `<name>-cpp2-types`, we emit placeholder
empty cxx_libraries for the common suffixes so parse + analysis succeed.
Compilation of anything that actually pulls thrift symbols will fail at
the link stage — that's a known limitation until we wire thrift1.
"""

_SUFFIXES = [
    "",
    "-cpp2",
    "-cpp2-types",
    "-cpp2-services",
    "-cpp2-clients",
    "-cpp2-metadata",
    "-cpp2-compatibility",
    "-cpp2-utils",
    "-cpp2-thrift-includes",
    "-py",
    "-py3-types",
    "-py3-clients",
    "-py3-services",
    "-py3-server",
    "-py-deprecated",
    "-python",
    "-python-types",
    "-python-clients",
    "-python-services",
    "-rust",
]

def thrift_library(name, **_kwargs):
    for suffix in _SUFFIXES:
        target_name = name + suffix
        native.cxx_library(
            name = target_name,
            visibility = ["PUBLIC"],
        )
