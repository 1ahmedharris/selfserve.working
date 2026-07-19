#!/usr/bin/env python3

import os
import json
import pwd


user = os.environ.get("USER_NAME")

logs = [
    "/var/log/auth.log",
    "/var/log/syslog"
]

f2 = open("/selfserviac/users/user.error.log", "w")

for path in logs:

    f = open(path)

    for line in f:

        if "failed" in line.lower() or "error" in line.lower():

            if user in line.lower():

                f2.write(line)

    f.close()
f2.close()