"""Reads the simulator list and prints the identifier of the newest suitable iPhone."""
import json, re, sys

best = None
for runtime, devices in json.load(sys.stdin)["devices"].items():
    match = re.search(r"\.iOS-(\d+)-(\d+)", runtime)
    if not match:
        continue
    version = (int(match[1]), int(match[2]))
    for device in devices:
        name = device["name"]
        if not name.startswith("iPhone"):
            continue
        rank = (version, name == "iPhone 17 Pro", name)
        if best is None or rank > best[0]:
            best = (rank, device["udid"])
print(best[1] if best else "")
