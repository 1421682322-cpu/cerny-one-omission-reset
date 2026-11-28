"""Build each PDF in a fresh directory from the source archive being delivered."""
import argparse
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
for lang in ("en", "zh"):
    source = root / "papers" / lang / "main.tex"
    bundle = out / f"preprint-{lang}-source.zip"
    with ZipFile(bundle, "w") as archive:
        entry = ZipInfo("main.tex", date_time=(2026, 11, 28, 0, 0, 0))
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
        for _ in range(passes):
            result = subprocess.run(cmd, cwd=temp, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
            if result.returncode:
                print(result.stdout.decode("utf-8", "replace")[-8000:])
                result.check_returncode()
        log = (temp / "main.log").read_text(encoding="utf-8", errors="replace")
        problems = re.findall(r"^.*(?:Missing character:|There were undefined references|Citation .+ undefined|Reference .+ undefined).*$", log, re.M)
        if problems:
            raise SystemExit("\n".join(problems))
        pdf = temp / "main.pdf"
        if not pdf.read_bytes().startswith(b"%PDF-"):
            raise SystemExit(f"Invalid PDF for {lang}")
        shutil.copyfile(pdf, out / f"paper-{lang}.pdf")
        print(f"Built {lang} from {bundle.name} with {engine}.")
