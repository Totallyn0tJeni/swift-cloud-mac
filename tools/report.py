"""Turns the output folder into one page: index.html, plus errors.txt if anything broke."""
import html, pathlib, re, sys

out, project = pathlib.Path(sys.argv[1]), sys.argv[2]
steps = [l.split("\t") for f in ("mac", "iphone") if (out / f"steps-{f}.tsv").exists()
         for l in (out / f"steps-{f}.tsv").read_text().splitlines()]

errors = []
for log in sorted((out / "logs").glob("*.txt")):
    for line in log.read_text(errors="replace").splitlines():
        if re.search(r"\berror: |recorded an issue|Fatal error", line):
            line = re.sub(r"^.*?/projects/", "projects/", line.strip())
            if line not in errors:
                errors.append(line)
if errors:
    (out / "errors.txt").write_text("\n".join(errors) + "\n")

shots = [("iphone-light.png", "iPhone, light"), ("iphone-dark.png", "iPhone, dark"), ("mac.png", "Mac")]
figures = "".join(
    f'<figure class="{f.split("-")[0].split(".")[0]}"><a href="{f}"><img src="{f}" alt="{t}"></a><figcaption>{t}</figcaption></figure>'
    for f, t in shots if (out / f).exists())
items = "".join(f'<li class="{html.escape(s)}"><b>{html.escape(n)}</b> {html.escape(s)}</li>' for s, n, *_ in steps)
problems = f"<h2>What to fix</h2><pre>{html.escape(chr(10).join(errors))}</pre>" if errors else ""
files = "".join(f'<li><a href="{html.escape(p.name)}">{html.escape(p.name)}</a></li>' for p in sorted(out.glob("*.zip")))
files = f"<h2>Your built apps</h2><ul>{files}</ul>" if files else ""

(out / "index.html").write_text(f"""<!doctype html><html lang="en"><meta charset="utf-8">
<meta name="viewport" content="width=device-width"><title>{project} on the cloud Mac</title>
<style>
:root{{color-scheme:light dark}}
body{{font:16px/1.5 "Segoe UI",system-ui,sans-serif;max-width:1100px;margin:40px auto;padding:0 20px}}
ul.steps{{list-style:none;padding:0;display:flex;flex-wrap:wrap;gap:8px 24px}}
.ok{{color:light-dark(#17693a,#7bd69c)}}.failed{{color:light-dark(#b3261e,#ff9d94)}}.skipped{{opacity:.7}}
.shots{{display:flex;flex-wrap:wrap;gap:24px;align-items:flex-start}}
figure{{margin:0}}figure.iphone img{{height:560px}}figure.mac{{flex:1 1 480px}}figure.mac img{{width:100%}}
img{{border-radius:14px;border:1px solid #8886}}figcaption{{opacity:.75}}
pre{{white-space:pre-wrap;padding:16px;border:1px solid #8886;border-radius:8px}}
</style><h1>{project}</h1><ul class="steps">{items}</ul>{problems}<div class="shots">{figures}</div>{files}</html>""")

lines = [f"# {project} on the cloud Mac", ""]
lines += [f"- {'✅' if s == 'ok' else '❌' if s == 'failed' else '➖'} {n} ({t[0] if t else '?'} seconds in)" for s, n, *t in steps]
if errors:
    lines += ["", "## What to fix", "", "```", *errors, "```"]
lines += ["", " ".join(f'<img src="{f}" alt="{t}" height="480">' for f, t in shots if (out / f).exists())]
(out / "README.md").write_text("\n".join(lines) + "\n")
