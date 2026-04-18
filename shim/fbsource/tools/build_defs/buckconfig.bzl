def read_bool(section, key, default = False, required = False):
    value = native.read_config(section, key, None)
    if value == None:
        if required:
            fail("Missing required buckconfig value {}.{}".format(section, key))
        return default
    if type(value) == "bool":
        return value
    return value.lower() in ("1", "true", "yes", "on")

def read_string(section, key, default = None, required = False):
    value = native.read_config(section, key, None)
    if value == None:
        if required:
            fail("Missing required buckconfig value {}.{}".format(section, key))
        return default
    return value

def read_int(section, key, default = 0, required = False):
    value = native.read_config(section, key, None)
    if value == None:
        if required:
            fail("Missing required buckconfig value {}.{}".format(section, key))
        return default
    return int(value)
