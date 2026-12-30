"""Lists the projects changed since a commit: those with screens, and those without."""
import json, pathlib, re, subprocess, sys

before = sys.argv[1]
known = subprocess.run(["git", "cat-file", "-e", before + "^{commit}"], capture_output=True).returncode == 0
files = subprocess.check_output(["git", "diff", "--name-only", before if known else "HEAD~1", "HEAD"], text=True)
names = sorted({m[1] for m in re.finditer(r"^projects/([A-Za-z][A-Za-z0-9]*)/", files, re.M)})
names = [n for n in names if (pathlib.Path("projects") / n / "Package.swift").exists()]
print("screens=" + json.dumps([n for n in names if (pathlib.Path("projects") / n / "App").exists()]))
print("plain=" + json.dumps([n for n in names if not (pathlib.Path("projects") / n / "App").exists()]))
