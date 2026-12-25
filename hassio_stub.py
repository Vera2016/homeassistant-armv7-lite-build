from enum import StrEnum

class AddonError(Exception):
    pass

class HassioNotReadyError(Exception):
    pass

class AddonState(StrEnum):
    STARTED = "started"
    STOPPED = "stopped"
    ERROR = "error"
    UNKNOWN = "unknown"

class _Stub:
    def __init__(self, *args, **kwargs):
        pass
    def __getattr__(self, name):
        return _Stub()
    def __call__(self, *args, **kwargs):
        return _Stub()

def __getattr__(name):
    if name.endswith("Error"):
        return type(name, (Exception,), {})
    return _Stub

async def async_setup(hass, config):
    return True
