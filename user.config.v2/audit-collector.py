#!/usr/bin/env python3

import json
import os
import pwd
import re
import sys


timestamp_re = re.compile(r'audit\(([^)]+)\)')
execve_re = re.compile(r"type=EXECVE.*:\s*(argc=.*)")

USER_JSON = "/selfserviac/users/user.commands.json"
AUDIT_LOG = "/selfserviac/users/audit.temp.log"


with open(USER_JSON, "r") as f:
    data = json.load(f)

#
# Ensure required keys exist
#

#
# Convert existing commands into a set
#
existing = set(data["commands"])

#
# Open audit log
with open(AUDIT_LOG, "r") as audit:

    #
    # Resume where previous execution stopped
    #

    #
    # Read only newly appended lines
    #
    for line in audit:

        if "type=EXECVE" not in line:
            continue

        ts = timestamp_re.search(line)
        ex = execve_re.search(line)

        if not ts or not ex:
            continue
        command = f"{ts.group(1)}:{ex.group(1)}"

        #
        # Prevent duplicates
        #
        if command not in existing:
            data["commands"].append(command)
            existing.add(command)

    #
    # Remember where we stopped reading
    #

#
# Atomic write
#
tmp = USER_JSON + ".tmp"

with open(tmp, "w") as f:
    json.dump(data, f, indent=4)

os.replace(tmp, USER_JSON)