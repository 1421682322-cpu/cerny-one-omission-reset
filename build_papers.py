"""Build the English PDF in a fresh directory from the source archive being delivered."""
import argparse
import os
import re
import shutil
import subprocess
import tempfile
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

root = Path(__file__).resolve().parent
parser = argparse.ArgumentParser()
parser.add_argument("--engine", choices=("xelatex", "tectonic"), default="xelatex")
engine = parser.parse_args().engine
out = root / "dist"
out.mkdir(exist_ok=True)
source = root / "papers" / "en" / "main.tex"
bundle = out / "preprint-en-source.zip"
with ZipFile(bundle, "w") as archive:
    entry = ZipInfo("main.tex", date_time=(2026, 11, 29, 0, 0, 0))
    archive.writestr(entry, source.read_bytes(), compress_type=ZIP_DEFLATED)
with tempfile.TemporaryDirectory() as directory:
    temp = Path(directory)
    with ZipFile(bundle) as archive:
        archive.extractall(temp)
    if engine == "xelatex":
        cmd = [engine, "-interaction=nonstopmode", "-halt-on-error", "-file-line-error", "main.tex"]
        passes = 2
    else:
        cmd = [engine, "--keep-logs", "main.tex"]
        passes = 1
    env = os.environ.copy()
    env.setdefault("SOURCE_DATE_EPOCH", "1795910400")  # 2026-11-29 00:00 UTC
    env["FORCE_SOURCE_DATE"] = "1"
    for _ in range(passes):
        result = subprocess.run(cmd, cwd=temp, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        if result.returncode:
            print(result.stdout.decode("utf-8", "replace")[-8000:])
            result.check_returncode()
    log = (temp / "main.log").read_text(encoding="utf-8", errors="replace")
    problems = re.findall(r"^.*(?:Missing character:|There were undefined references|Citation .+ undefined|Reference .+ undefined).*$", log, re.M)
    if problems:
        raise SystemExit("\n".join(problems))
    pdf = temp / "main.pdf"
    if not pdf.read_bytes().startswith(b"%PDF-"):
        raise SystemExit("Invalid PDF for the English preprint")
    shutil.copyfile(pdf, out / "paper-en.pdf")
    print(f"Built English preprint from {bundle.name} with {engine}.")
