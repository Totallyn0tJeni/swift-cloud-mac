"""Turns a project's tour.txt into steps the Mac can follow, and collects the photos afterwards.

  tour.py steps  projects/Name/tour.txt Steps.swift
  tour.py photos <exported folder> <output folder> mac|iphone
"""
import json, pathlib, re, shutil, sys

NEEDS_TEXT = {"tap", "see", "gone", "photo"}


def parse(text):
    """Returns (steps, problems). A step is (line number, action, target, text)."""
    steps, problems = [], []
    for number, line in enumerate(text.splitlines(), 1):
        line = line.strip()
        if not line or line.startswith("#"):
            continue
        action, _, rest = line.partition(" ")
        action, rest = action.lower(), rest.strip()
        if action in NEEDS_TEXT and rest:
            steps.append((number, action, rest, ""))
        elif action == "wait" and re.fullmatch(r"\d{1,2}", rest):
            steps.append((number, action, rest, ""))
        elif action == "type" and re.fullmatch(r"[^:]+:\s*\S.*", rest):
            field, _, words = rest.partition(":")
            steps.append((number, action, field.strip(), words.strip()))
        else:
            problems.append((number, f"cannot understand '{line}'"))
    return steps, problems


def quote(text):
    return json.dumps(text, ensure_ascii=False).replace("\\/", "/")


def write_steps(source, target):
    source = pathlib.Path(source)
    steps, problems = parse(source.read_text(encoding="utf-8-sig"))
    for number, problem in problems:
        print(f"projects/{source.parent.name}/tour.txt:{number}: error: {problem}")
    if problems:
        return 1
    rows = "\n".join(f"    Step(line: {n}, action: {quote(a)}, target: {quote(t)}, text: {quote(x)})," for n, a, t, x in steps)
    pathlib.Path(target).write_text(f"let tourSteps: [Step] = [\n{rows}\n]\n", encoding="utf-8")
    return 0


def collect(exported, out, part):
    exported, out = pathlib.Path(exported), pathlib.Path(out)
    photos = []
    for test in json.loads((exported / "manifest.json").read_text()):
        for item in test.get("attachments", []):
            name = re.sub(r"_\d+_[0-9A-Fa-f-]{36}(\.\w+)?$", "", item["suggestedHumanReadableName"])
            match = re.match(r"(\d\d) (.+)", name)
            if match:
                photos.append((match[1], match[2], item["exportedFileName"]))
    lines = []
    for number, caption, file in sorted(photos):
        shutil.copy(exported / file, out / f"tour-{part}-{number}.png")
        lines.append(f"tour-{part}-{number}.png\t{caption}\n")
    (out / f"tour-{part}.tsv").write_text("".join(lines), encoding="utf-8")
    print(f"{len(photos)} photos")
    return 0 if photos else 1


if __name__ == "__main__":
    sys.exit(write_steps(*sys.argv[2:]) if sys.argv[1] == "steps" else collect(*sys.argv[2:]))
