import pytest
from app import health

def test_health_ok():
    assert health() == "ok\n"