"""Builds the two email setup scripts from the templates and Module 6's locked package list.
Lives in setup/install. Run from this folder: python3 build.py   (re-run whenever starters/module-6/uv.lock changes)."""
import pathlib, subprocess
here = pathlib.Path(__file__).parent
m6 = here.parent.parent / "starters" / "module-6"
req = subprocess.run(["uv", "export", "--frozen", "--no-hashes", "--no-emit-project", "--no-header",
                      "--format", "requirements-txt"], cwd=m6, check=True, capture_output=True, text=True).stdout
lines = [l for l in req.splitlines() if l.strip() and not l.lstrip().startswith("#")]
count = sum(1 for l in lines if "==" in l)
for tpl, out in [("template-windows.ps1", "finnacledesk-setup-windows.ps1"),
                 ("template-mac-linux.sh", "finnacledesk-setup-mac-linux.sh")]:
    text = (here / tpl).read_text()
    text = text.replace("__REQUIREMENTS__", "\n".join(lines)).replace("__COUNT__", str(count)).replace("__MIN_UV__", "0.13.0")
    nl = "\r\n" if out.endswith(".ps1") else "\n"
    (here / out).write_bytes(text.replace("\r\n", "\n").replace("\n", nl).encode("ascii"))
    print(out, count, "packages")
