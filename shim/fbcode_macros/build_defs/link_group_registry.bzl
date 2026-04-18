def link_group_registry(**_kwargs):
    return None

link_group_registry_name = ""

# Python link-group thresholds used by some BUCK files at load time.
EVICT_FBCODE_DEFAULT_DEV_GROUP_MAP = {}
PYTHON_EXTREME_LINK_GROUP_THRESHOLD = 100
PYTHON_MANY_DEPS_LINK_GROUP_THRESHOLD = 50
