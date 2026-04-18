def _noop(*_args, **_kwargs):
    return None

# Catch-all stub for Meta-internal rpm packaging. Everything is a no-op:
# the OSS build doesn't ship .rpm packages.
rpm = struct(
    builder = _noop,
    buck_opts = _noop,
    configuration = _noop,
    install = _noop,
    symlink = _noop,
    file_symlink = _noop,
    ensure_dirs_exist = _noop,
    dir = _noop,
    rename = _noop,
    copy = _noop,
    requires = _noop,
    requires_post = _noop,
    requires_pre = _noop,
    requires_preun = _noop,
    requires_postun = _noop,
    scriptlet = _noop,
    tag = _noop,
    attr = _noop,
    user = _noop,
    group = _noop,
    config = _noop,
    ghost = _noop,
    doc = _noop,
    verify = _noop,
    lang = _noop,
    license = _noop,
    readme = _noop,
)
