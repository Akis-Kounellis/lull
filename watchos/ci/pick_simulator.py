#!/usr/bin/env python3
"""Print the UDID of an available Apple Watch simulator: newest watchOS, 46 mm if there is one."""
import json, re, subprocess
data = json.loads(subprocess.check_output(["xcrun", "simctl", "list", "devices", "available", "-j"]))
def version(runtime):
    return [int(n) for n in re.findall(r"\d+", runtime.split("watchOS")[-1])]
watches = [(version(rt), d) for rt, devices in data["devices"].items() if "watchOS" in rt for d in devices]
watches.sort(key=lambda w: (w[0], "46mm" in w[1]["name"], "Series" in w[1]["name"]), reverse=True)
if watches:
    print(watches[0][1]["udid"])
    print(f"Using {watches[0][1]['name']} ({'.'.join(map(str, watches[0][0]))})", file=__import__('sys').stderr)
