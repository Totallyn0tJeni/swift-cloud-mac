"""Quick check: runs a project's tests and writes a readable page. check.py PROJECT OUTPUT_FOLDER

Lesson projects (with a LESSONS.md) show progress. Unfinished lessons are not a failure.
"""
import os, pathlib, re, signal, subprocess, sys


def run(command, folder, seconds):
    process = subprocess.Popen(command, cwd=folder, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                               text=True, errors="replace", start_new_session=True)
    try:
        said, _ = process.communicate(timeout=seconds)
        return process.returncode, said
    except subprocess.TimeoutExpired:
        os.killpg(process.pid, signal.SIGKILL)  # the tests it started, too
        said, _ = process.communicate()
        return 1, said + f"\nerror: stopped after {seconds} seconds. Is there a loop that never ends?"


def read_tests(log):
    """Returns ({test name: passed}, {test name: [what was wrong]}) from Swift Testing's output."""
    results, issues = {}, {}
    for line in log.splitlines():
        # A test name may be in quotes, and one with several inputs adds "with N test cases"
        match = re.search(r"Test (\"(.+?)\"|\w+\(.*?\))(?: with \d+ test cases)? (passed|failed) after", line)
        if match:
            results[match[2] or match[1]] = match[3] == "passed"
        match = re.search(r"Test (\"(.+?)\"|\w+\(.*?\)) recorded an issue.*? at ([^:]+:\d+):\d+: (.+)", line)
        if match:
            found = issues.setdefault(match[2] or match[1], [])
            if match[4] not in found:
                found.append(match[4])
    return results, issues


def link(name, folder):
    """Turns "Lesson 3: ..." into a link that opens that lesson's file in GitHub's editor."""
    repository, number = os.environ.get("GITHUB_REPOSITORY"), re.match(r"Lesson (\d+):", name)
    files = sorted((folder / "Core").glob(f"{int(number[1]):02}-*.swift")) if number else []
    if not repository or not files:
        return name
    return f"[{name}](https://github.com/{repository}/edit/main/{files[0].as_posix()})"


def main(project, out):
    folder, out = pathlib.Path("projects") / project, pathlib.Path(out)
    out.mkdir(parents=True, exist_ok=True)
    lessons = (folder / "LESSONS.md").exists()
    code, log = run(["stdbuf", "-oL", "swift", "test", "--no-parallel"], folder, int(os.environ.get("CHECK_SECONDS", 180)))
    print(log)
    results, issues = read_tests(log)
    # Tests run one at a time, so the last one that started and never ended is the one that crashed or got stuck
    started = [m[2] or m[1] for m in re.finditer(r"Test (\"(.+?)\"|\w+\(.*?\)) started", log)]
    stuck = next((n for n in reversed(started) if n not in results), None)
    problems = []
    for line in log.splitlines():
        if re.search(r"\berror: |Fatal error", line) and "fatalError" not in line and "recorded an issue" not in line and "emit-module" not in line:
            line = re.sub(r"^.*?/projects/", "projects/", line.strip())
            line = re.sub(r"^Swift/\S+: ", "", line)
            if re.match(r"[|`]|rbp|error: Exited", line) is None and line not in problems:
                problems.append(line)

    # Count from the test files, since a crash hides the tests after it
    total = max(len(results), sum(f.read_text(encoding="utf-8").count("@Test") for f in (folder / "Tests").glob("*.swift")))
    page = [f"# {project}", ""]
    broken = not started
    if stuck:
        results[stuck] = False
    if broken:
        page += ["Swift could not run this yet. Fix the first problem, then check again.", ""]
    elif lessons:
        done = sum(results.values())
        page += [f"**{done} of {total} lessons done**", "", "🟩" * done + "⬜" * (total - done), ""]
        if done == total:
            page += ["You finished every lesson. Next, change something in FocusTimer or FlashCards.", ""]
    else:
        page += [f"**{sum(results.values())} of {total} tests passed**", ""]
    order = sorted(results, key=lambda name: [int(p) if p.isdigit() else p for p in re.split(r"(\d+)", name)])
    page += [f"- {'✅' if results[n] else '⬜' if lessons else '❌'} {link(n, folder)}" for n in order]
    unfinished = [n for n in order if not results[n]]
    if stuck:
        pass
    elif lessons and unfinished:
        page += ["", f"## Next up: {link(unfinished[0], folder)}", "", "```", *issues.get(unfinished[0], [])[:4], "```"]
    elif unfinished:
        page += ["", "## What to fix", "", "```", *[f"{n}: {i}" for n in unfinished for i in issues.get(n, [])], "```"]
    if broken or stuck:
        page += ["", f"## Fix this first: {stuck} stopped everything" if stuck else "## What to fix", "", "```", *(problems[:15] or log.splitlines()[-15:]), "```"]
    if not broken and (folder / "Play" / "main.swift").exists():
        _, said = run(["swift", "run", "Play"], folder, 60)
        said = [l for l in said.splitlines() if not re.match(r"(Building for|Build of|Build complete|\[\d+/\d+\]|\[[A-Z][a-z]+( [a-z]+)+\]$|warning:)", l.strip())]
        if any(l.strip() for l in said):
            page += ["", "## What Play printed", "", "```", *said[:60], "```"]
    (out / "README.md").write_text("\n".join(page) + "\n", encoding="utf-8")
    print("\n".join(page))
    return 1 if broken or stuck or (code and not lessons) else 0


if __name__ == "__main__":
    sys.exit(main(*sys.argv[1:]))
