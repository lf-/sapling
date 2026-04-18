"""
Minimal thrift_library shim.

Invokes `thrift1` (on PATH via nix-shell) as a genrule per .thrift source,
generates C++ (mstch_cpp2) code, and exposes a cxx_library with the
generated sources.

Only the C++ language is wired. python/rust/java/hack generators emit
no-op placeholder targets.

Cross-file thrift includes work by each thrift_library exposing a
`<name>__thrift_sources` filegroup that stages its .thrift at the
fbcode repo-relative path. Codegen genrules for dependers pull these in
alongside their own .thrift so `thrift1 -I .` resolves everything.

Annotation thrift files (thrift/annotation/*.thrift) ship with fbthrift
and are resolved via `-I <fbthrift-include>`.
"""

_CPP2_SUFFIXES = [
    "-cpp2",
    "-cpp2-types",
    "-cpp2-services",
    "-cpp2-clients",
    "-cpp2-metadata",
    "-cpp2-compatibility",
    "-cpp2-utils",
    "-cpp2-thrift-includes",
]

_NOOP_SUFFIXES = [
    "-py",
    "-py3-types",
    "-py3-clients",
    "-py3-services",
    "-py3-server",
    "-py-deprecated",
    "-py-deprecated-asyncio",
    "-py3-deprecated",
    "-python",
    "-python-types",
    "-python-clients",
    "-python-services",
    "-rust",
    "-rust-clients",
    "-rust-services",
    "-rust-server",
    "-javadeprecated",
    "-java-swift",
    "-go",
    "-hs2",
    "-erlang",
]

_CPP2_COMMON_CPP = [
    "_types.cpp",
    "_data.cpp",
    "_constants.cpp",
    "_metadata.cpp",
]

_CPP2_COMMON_H = [
    "_types.h",
    "_types.tcc",
    "_data.h",
    "_constants.h",
    "_metadata.h",
    "_for_each_field.h",
    "_visitation.h",
    "_clients.h",
    "_handlers.h",
    "_fatal.h",
    "_fatal_all.h",
    "_fatal_enum.h",
    "_fatal_struct.h",
    "_fatal_types.h",
    "_fatal_union.h",
]

def _thrift_gen_cmd(thrift_src, include_prefix, all_outputs_flat):
    return """
set -euo pipefail
THRIFT1=`command -v thrift1`
THRIFT_INCLUDE=`dirname "$THRIFT1"`/../include
mkdir -p $OUT/gen-cpp2
"$THRIFT1" \\
    --gen 'mstch_cpp2:include_prefix={include_prefix}' \\
    -I "$THRIFT_INCLUDE" \\
    -I . \\
    -o "$OUT" \\
    "{thrift_src}"
# Touch any expected outputs that mstch_cpp2 didn't emit for this schema
# (e.g. *_clients.h when there are no services) so the cxx_library's
# explicit header list always resolves.
cd "$OUT/gen-cpp2"
for f in {all_outputs}; do
    [ -e "$f" ] || : > "$f"
done
""".format(
        thrift_src = thrift_src,
        include_prefix = include_prefix,
        all_outputs = all_outputs_flat,
    )

def thrift_library(
        name,
        thrift_srcs = None,
        deps = None,
        languages = None,
        **_kwargs):
    # Placeholder targets for non-cpp languages.
    for suffix in _NOOP_SUFFIXES:
        native.cxx_library(
            name = name + suffix,
            visibility = ["PUBLIC"],
        )

    if not thrift_srcs:
        for suffix in [""] + _CPP2_SUFFIXES:
            native.cxx_library(name = name + suffix, visibility = ["PUBLIC"])
        return

    base = native.package_name()

    # Deps referenced as thrift_library targets contribute their own
    # .thrift files (transitively) via their __thrift_sources subtarget.
    dep_src_targets = []
    for d in deps or []:
        # Skip thrift/annotation/* deps — those come from fbthrift include.
        if d.startswith("//thrift/annotation") or d.startswith("fbcode//thrift/annotation"):
            continue
        dep_src_targets.append(d + "__thrift_sources")

    # Stage this target's .thrift files at their fbcode repo-relative
    # paths *and* copy every dep's __thrift_sources into the same tree so
    # the staging dir is a transitive closure. This makes every depender
    # see the full include graph after one `cp -rL` from our location.
    stage_own = "\n".join([
        'mkdir -p "$OUT/{0}" && cp "$SRCDIR/{1}" "$OUT/{0}/{1}"'.format(
            base + "/" + thrift_src.rsplit("/", 1)[0] if "/" in thrift_src else base,
            thrift_src.rsplit("/", 1)[-1],
        )
        for thrift_src in thrift_srcs.keys()
    ])
    stage_deps_into_srcdir = "\n".join([
        'cp -rL "$(location {0})"/. "$OUT"/'.format(d) for d in dep_src_targets
    ])
    native.genrule(
        name = name + "__thrift_sources",
        out = "thrift_sources",
        srcs = list(thrift_srcs.keys()),
        cmd = """
set -eu
mkdir -p "$OUT"
{stage_own}
{stage_deps}
""".format(stage_own = stage_own, stage_deps = stage_deps_into_srcdir),
        visibility = ["PUBLIC"],
    )

    all_gen_srcs = []
    all_gen_headers = {}

    for thrift_src in thrift_srcs.keys():
        stem = thrift_src.rsplit("/", 1)[-1].rsplit(".", 1)[0]
        gen_name = "{}__{}__codegen".format(name, stem)

        outs = {}
        for suffix in _CPP2_COMMON_CPP + _CPP2_COMMON_H:
            fname = stem + suffix
            outs[fname] = ["gen-cpp2/" + fname]

        # Layout srcs at their fbcode paths by prefixing with base.
        # This puts eden_config.thrift at eden/fs/config/eden_config.thrift
        # in SRCDIR so `thrift1 -I .` resolves includes that use the
        # repo-relative form.
        src_layout = {
            base + "/" + thrift_src: thrift_src,
        }
        fbcode_thrift_path = base + "/" + thrift_src
        all_outputs = " ".join([
            stem + s for s in _CPP2_COMMON_CPP + _CPP2_COMMON_H
        ])

        # Each dep_src_target is a transitive-closure dir of .thrift files
        # at their fbcode paths. One `cp -rL` per direct dep brings in
        # everything transitively because each dep target already ran its
        # own stage_deps recursion at build time.
        dep_src_cmd_parts = [
            'cp -rL "$(location {0})"/. .'.format(d)
            for d in dep_src_targets
        ]
        stage_deps = "\n".join(dep_src_cmd_parts)

        cmd = """
set -euo pipefail
THRIFT1=`command -v thrift1`
THRIFT_INCLUDE=`dirname "$THRIFT1"`/../include
{stage_deps}
mkdir -p $OUT/gen-cpp2
"$THRIFT1" \\
    --gen 'mstch_cpp2:include_prefix={include_prefix}' \\
    -I "$THRIFT_INCLUDE" \\
    -I . \\
    -o "$OUT" \\
    "{thrift_path}"
cd "$OUT/gen-cpp2"
for f in {all_outputs}; do
    [ -e "$f" ] || : > "$f"
done
""".format(
            stage_deps = stage_deps,
            include_prefix = base,
            thrift_path = fbcode_thrift_path,
            all_outputs = all_outputs,
        )

        native.genrule(
            name = gen_name,
            outs = outs,
            default_outs = ["."],
            srcs = src_layout,
            cmd = cmd,
        )

        for suffix in _CPP2_COMMON_CPP:
            fname = stem + suffix
            all_gen_srcs.append(":{}[{}]".format(gen_name, fname))
        for suffix in _CPP2_COMMON_H:
            fname = stem + suffix
            all_gen_headers["{}/gen-cpp2/{}".format(base, fname)] = ":{}[{}]".format(gen_name, fname)

    # Keep the cpp2 deps tight — we propagate what was listed plus thrift
    # runtime. Dependers bring their own transitive graph.
    cpp2_deps = [
        "//thrift/lib:thriftcpp2",
        "//folly:folly",
        "fbsource//third-party/fmt:fmt",
    ] + [d + "-cpp2" for d in (deps or []) if not d.startswith("//thrift/annotation") and not d.startswith("fbcode//thrift/annotation")]

    native.cxx_library(
        name = name + "-cpp2",
        srcs = all_gen_srcs,
        exported_headers = all_gen_headers,
        header_namespace = "",
        exported_deps = cpp2_deps,
        visibility = ["PUBLIC"],
    )

    for suffix in [""] + [s for s in _CPP2_SUFFIXES if s != "-cpp2"]:
        native.alias(
            name = name + suffix,
            actual = ":" + name + "-cpp2",
            visibility = ["PUBLIC"],
        )
