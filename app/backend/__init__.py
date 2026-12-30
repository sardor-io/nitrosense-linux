# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 sardor-io
"""Backend tanlovi: mock (QML MockBackend), fake (DriverBackend + FakeDriverClient), driver (haqiqiy)."""
from .client import DriverClient, FakeDriverClient  # noqa: F401


def make_client(kind):
    """kind: "fake" yoki "driver". Haqiqiy drayver mijozi yozilgach shu yerga ulang."""
    if kind == "fake":
        return FakeDriverClient()
    if kind == "driver":
        from .damx_client import DamxClient
        return DamxClient()
    raise ValueError(kind)
