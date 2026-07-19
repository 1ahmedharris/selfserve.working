
#!/usr/bin/env python3

import os
import sys
import json
import pwd


USER_JSON = "/selfserviac/users/user.commands.json"

with open(USER_JSON, "w") as f:
  json.dump(
            {
                "audit_offset": 0,
                "commands": []
            },
            f,
            indent=4
        )
f.close()