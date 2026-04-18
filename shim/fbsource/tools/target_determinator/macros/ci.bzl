def _noop(*_args, **_kwargs):
    return None

ci = struct(
    skip_target = _noop,
    label = _noop,
    labels = _noop,
    package = _noop,
    remove_labels = _noop,
    cover = _noop,
    force_skip_target = _noop,
    opt_out = _noop,
    mark_asic = _noop,
    force_opt_in = _noop,
    os = _noop,
    mode = _noop,
    linux = _noop,
    mac = _noop,
    windows = _noop,
)
