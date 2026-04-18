def _noop(*_args, **_kwargs):
    return None

EXTERNAL_USERS = []
INTERNAL_USERS = []

Metadata = _noop
Severity = struct(
    CriticalSecurity = "critical",
    HighSecurity = "high",
    MediumSecurity = "medium",
    LowSecurity = "low",
    FILE_SECURITY_TASK = "file_security_task",
    HideFromTelemetry = "hide_from_telemetry",
    TEST_INGESTION = "test_ingestion",
)

lionhead_qa = _noop
lionhead_harness = _noop
Harness = struct()
Lionhead = struct(harness = lionhead_harness)
