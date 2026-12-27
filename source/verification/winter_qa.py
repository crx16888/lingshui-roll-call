"""Run the winter game's targeted checks in private scratch profiles on macOS/Linux."""
import argparse
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile


HERE = Path(__file__).resolve().parent
PROJECT = HERE.parent / "game"


def run(engine, suite, trace):
    with tempfile.TemporaryDirectory(prefix="lingshui-qa-") as temp:
        root = Path(temp).resolve()
        (root / ".winter-qa").touch(exist_ok=False)
        env = dict(os.environ, HOME=str(root), CFFIXED_USER_HOME=str(root),
                   WINTER_QA_HOME=str(root))
        for key in ("XDG_CONFIG_HOME", "XDG_CACHE_HOME", "XDG_DATA_HOME", "XDG_STATE_HOME"):
            folder = root / key
            folder.mkdir()
            env[key] = str(folder)
        args = [engine, "--headless", "--log-file", str(root / "engine.log"),
                "--path", str(PROJECT)]
        if suite == "import":
            args += ["--import"]
        else:
            args += ["--script", str(HERE / ("winter_" + suite + ".gd"))]
            if trace:
                args += ["--", "--trace"]
        print("Running", suite, flush=True)
        try:
            process = subprocess.run(args, env=env, check=False,
                                     stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                     text=True, errors="replace", timeout=480 if suite == "import" else 150)
        except (OSError, subprocess.TimeoutExpired) as exc:
            print(exc, file=sys.stderr)
            return False
        log = process.stdout
        print(log if trace or suite != "import" or "ERROR:" in log else "Import complete.")
        ok = not process.returncode and "ERROR:" not in log and "FAIL " not in log
        return ok and (suite == "import" or ("QA-END " in log and " failed 0 " in log))


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--godot", default=os.getenv("GODOT_BIN", "godot"))
    p.add_argument("--suite", choices=("choices", "walk", "all"), default="all")
    p.add_argument("--import", dest="prepare", action="store_true",
                   help="Let Godot import the project's resources before the first run")
    p.add_argument("--trace", action="store_true", help="Print every task transition")
    args = p.parse_args()
    if sys.platform != "darwin" and not sys.platform.startswith("linux"):
        p.error("This runner requires macOS or Linux to isolate user://.")
    engine = shutil.which(os.path.expanduser(args.godot))
    if not engine:
        p.error("Set GODOT_BIN or pass --godot with a path to the Godot 4.8 executable.")
    engine = str(Path(engine).resolve())
    if args.prepare and not run(engine, "import", args.trace):
        return 1
    suites = ["choices", "walk"] if args.suite == "all" else [args.suite]
    results = [run(engine, suite, args.trace) for suite in suites]
    return int(not all(results))


if __name__ == "__main__":
    sys.exit(main())
