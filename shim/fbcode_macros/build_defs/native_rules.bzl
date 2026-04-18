def buck_genrule(**kwargs):
    native.genrule(**kwargs)

def buck_filegroup(**kwargs):
    native.filegroup(**kwargs)

def buck_sh_binary(**kwargs):
    native.sh_binary(**kwargs)

def buck_command_alias(**kwargs):
    native.command_alias(**kwargs)

def alias(**kwargs):
    native.alias(**kwargs)
