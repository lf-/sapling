_NATIVE_DROP = [
    "bypass_restricted_cmd",
    "autocargo",
    "compatible_with",
    "contacts",
    "oncall",
]

def _drop_unknown(kwargs):
    for k in _NATIVE_DROP:
        kwargs.pop(k, None)
    # ci.skip_target() etc. return None which shows up inside labels lists;
    # filter those out so attrs.list(attrs.string()) coercion passes.
    if "labels" in kwargs and type(kwargs["labels"]) == "list":
        kwargs["labels"] = [l for l in kwargs["labels"] if l != None]
    return kwargs

def buck_genrule(**kwargs):
    native.genrule(**_drop_unknown(kwargs))

def buck_filegroup(**kwargs):
    native.filegroup(**_drop_unknown(kwargs))

def buck_sh_binary(**kwargs):
    native.sh_binary(**_drop_unknown(kwargs))

def buck_command_alias(**kwargs):
    native.command_alias(**_drop_unknown(kwargs))

def alias(**kwargs):
    native.alias(**_drop_unknown(kwargs))
