Logging policy:
DEBUG = logger lifecycle (setup, teardown)
INFO  = everything protocol-related (packets, parses, decisions)
WARN  = unexpected but tolerable (cache miss, retry)
ERROR = broken (write failure, parse failure)
FATAL = about to exit (config missing, TAP unavailable)
