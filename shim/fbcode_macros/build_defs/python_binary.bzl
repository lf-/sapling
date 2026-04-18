"""
Minimal python_binary shim: wraps a single-file python_binary as a
buck command_alias that runs `python3 <src>`. Doesn't support zipapp,
dependency closures, or main_module — those go through prelude's
real python_binary, which we're not wiring up yet.

Only covers the common-enough case of a build-time helper script:

    python_binary(
        name = "gen_version_py_bin",
        srcs = ["gen_version.py"],
        main_module = "eden.scm.gen_version",
    )

For that pattern we emit a command_alias that invokes python3 on the
script. The python runtime comes from the nix shell's PATH.
"""

def python_binary(name, srcs = None, main_module = None, **_kwargs):
    if not srcs:
        # No-op stub for more involved python_binary calls.
        return

    # Filter to sources that actually exist on disk (drop facebook/fb/*
    # entries that got stripped in the OSS release).
    if type(srcs) == "list":
        existing = native.glob([s for s in srcs if type(s) == "string" and "*" not in s])
    else:
        existing = native.glob(list(srcs))

    if not existing:
        return

    main = existing[0]
    if main_module:
        module_basename = main_module.split(".")[-1] + ".py"
        for s in existing:
            if s.endswith(module_basename):
                main = s
                break

    native.command_alias(
        name = name,
        exe = ":_{}_main".format(name),
        visibility = ["PUBLIC"],
    )
    native.sh_binary(
        name = "_{}_main".format(name),
        main = main,
        resources = existing,
        visibility = [],
    )
