"""Run the collection's finite checks with the Python standard library.

No dependency downloads, network calls or Lean builds. See ES-001/lean/ to
replay the formal proof. Pass --extended for the additional regressions.
"""

import argparse
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent


def run(note, script="verify.py", *args, expected=None):
    folder = ROOT / ("ES-%03d" % note)
    command = [sys.executable, "-B"]
    if not __debug__:
        command.append("-O")
    command += [script, *args]
    print(f"\n[{folder.name}] {script}", *args, flush=True)
    if expected is None:
        subprocess.run(command, cwd=folder, check=True)
    else:
        result = subprocess.run(command, cwd=folder, capture_output=True)
        if expected == "csv":
            if (
                result.returncode != 0
                or result.stdout.splitlines()
                != (folder / "earlier.csv").read_bytes().splitlines()
            ):
                raise RuntimeError("Failed to regenerate the ES-006 earlier-shift table")
            print("PASS: regenerated all earlier-shift witnesses.")
        elif result.returncode != 1 or expected.encode() not in result.stderr:
            raise RuntimeError("Expected a specific negative-control rejection: " + expected)
        else:
            print("PASS: rejected the insufficient four-factor bound.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--extended", action="store_true")
    extra = parser.parse_args().extended
    for note in range(1, 7):
        run(note)
        if note == 1:
            run(note, "test_verify.py")
        if extra and note == 3:
            run(note, "verify.py", "4096", "4", expected="the chosen partition misses")
            run(note, "projection.py")
            run(note, "labels.py")
        if extra and note == 4:
            run(note, "strict.py")
        if extra and note == 6:
            run(note, "make_earlier.py", expected="csv")
    print("\nPASS: finite checks only. No Lean replay or asymptotic proof checks were run.")


if __name__ == "__main__":
    main()
