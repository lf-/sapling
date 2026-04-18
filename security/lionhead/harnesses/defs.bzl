def _noop(*_args, **_kwargs):
    return None

EXTERNAL_USERS = []
INTERNAL_USERS = []

AllInputHarness = _noop
Lionhead = struct(
    noop = _noop,
    AllInputHarness = AllInputHarness,
)
Harnesses = struct(
    AllInputHarness = AllInputHarness,
)

rust_libfuzzer_harness = _noop
