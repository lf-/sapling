"""
OSS-mode detector used by BUCK files to gate Meta-internal deps.
Callers sometimes import `is_oss_build` directly, and sometimes the
whole `rust_oss` struct — we expose both so either load works.
"""

def is_oss_build():
    return True

rust_oss = struct(
    is_oss_build = is_oss_build,
)
