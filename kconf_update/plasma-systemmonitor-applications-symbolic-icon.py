#!/usr/bin/env python3

# SPDX-FileCopyrightText: 2026 Andelib Taref Ababa
# SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL

# Replace the previous default icons of the Applications page with the symbolic one.
# This technically runs for systemmonitorrc but we don't make any actual changes
# to that file, instead we operate on the page file.
import os
import pathlib

data_home = os.environ.get("XDG_DATA_HOME") or pathlib.Path.home() / ".local" / "share"
page = pathlib.Path(data_home) / "plasma-systemmonitor" / "applications.page"

if page.exists():
    lines = page.read_text(encoding="utf-8").splitlines(keepends=True)
    output = []
    group = ""

    for line in lines:
        if line.startswith("["):
            group = line.strip()
        elif group == "[page]" and line.strip() in ["icon=homerun", "icon=applications-all"]:
            line = "icon=applications-all-symbolic\n"
        output.append(line)

    if output != lines:
        page.write_text("".join(output), encoding="utf-8")
