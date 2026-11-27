#!/usr/bin/env python3
"""Find which test creates unwanted files or directories, by bisection.

Ashley port of the upstream `find-polluter.sh` from obra/superpowers. The
original is a bash script, which TR-47 forbids in a payload: D2 is native
Windows with no WSL, so a `.sh` in `.opencode/skills/` is dead weight on every
Windows developer's machine. This file is behaviour-for-behaviour equivalent
and runs on macOS, Linux and native Windows with nothing but CPython 3.9+.

Differences from the bash original, all deliberate:

  * The test-file pattern is a real glob (`pathlib.Path.glob` semantics,
    including `**`), not `find -path`. `find -path 'src/**/*.test.ts'` never
    meant what people assumed it meant -- `*` in `-path` crosses `/`, so the
    pattern matched far more than intended and the ordering was `sort`-locale
    dependent. Here `src/**/*.test.ts` means what a developer expects.
  * The runner is configurable (`--runner`). The original hardcoded `npm test`,
    which made it useless for pytest, dotnet or go.
  * Exit codes are unchanged: 1 when a polluter is found, 0 when none is.
    That is the wrong way round for a normal program and right for this one --
    "I found your bug" is a failure of the tree under test.

Usage:
    python3 find_polluter.py <path_that_should_not_appear> <test_glob>
    python3 find_polluter.py .git "src/**/*.test.ts"
    python3 find_polluter.py tmp/state.db "tests/**/test_*.py" --runner "pytest -q"
"""

from __future__ import annotations

import argparse
import shlex
import subprocess
import sys
from pathlib import Path


def parse_args(argv: list[str] | None = None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        prog="find_polluter.py",
        description="Run tests one at a time until one of them creates a path that should not exist.",
        epilog='example: python3 find_polluter.py .git "src/**/*.test.ts"',
    )
    parser.add_argument(
        "pollution_path",
        help="the file or directory that should NOT exist after a clean test run",
    )
    parser.add_argument(
        "test_glob",
        help='glob for the test files, relative to --root. `**` matches nested directories, e.g. "src/**/*.test.ts"',
    )
    parser.add_argument(
        "--runner",
        default="npm test",
        help='command the test file is appended to (default: "npm test")',
    )
    parser.add_argument(
        "--root",
        default=".",
        help="directory to resolve the glob and the pollution path against (default: .)",
    )
    parser.add_argument(
        "--timeout",
        type=float,
        default=None,
        help="per-test timeout in seconds; a hung test is treated as a non-result, not a pass",
    )
    return parser.parse_args(argv)


def main(argv: list[str] | None = None) -> int:
    args = parse_args(argv)

    root = Path(args.root).resolve()
    if not root.is_dir():
        print(f"error: --root {root} is not a directory", file=sys.stderr)
        return 2

    pollution = root / args.pollution_path
    runner = shlex.split(args.runner, posix=(sys.platform != "win32"))
    if not runner:
        print("error: --runner is empty", file=sys.stderr)
        return 2

    test_files = sorted(p for p in root.glob(args.test_glob) if p.is_file())
    total = len(test_files)

    print(f"Searching for the test that creates: {args.pollution_path}")
    print(f"Test glob : {args.test_glob}")
    print(f"Runner    : {args.runner}")
    print(f"Root      : {root}")
    print()

    if total == 0:
        # An empty match is not a clean tree, it is a typo. The bash original
        # reported "Found 1 test files" here, because `echo "" | wc -l` is 1.
        print(f"error: the glob matched no files under {root}", file=sys.stderr)
        return 2

    print(f"Found {total} test files")
    print()

    if pollution.exists():
        print(
            f"error: {args.pollution_path} already exists before any test ran.\n"
            f"       Clean the tree first, or this run tells you nothing.",
            file=sys.stderr,
        )
        return 2

    for index, test_file in enumerate(test_files, start=1):
        rel = test_file.relative_to(root).as_posix()
        print(f"[{index}/{total}] {rel}")

        try:
            subprocess.run(
                [*runner, rel],
                cwd=str(root),
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
                timeout=args.timeout,
                check=False,
            )
        except FileNotFoundError:
            print(
                f"error: runner {runner[0]!r} not found on PATH. Pass --runner.",
                file=sys.stderr,
            )
            return 2
        except subprocess.TimeoutExpired:
            print(f"        (timed out after {args.timeout}s; continuing)")

        if pollution.exists():
            kind = "directory" if pollution.is_dir() else "file"
            print()
            print("FOUND THE POLLUTER")
            print(f"  Test    : {rel}")
            print(f"  Created : {args.pollution_path}  ({kind})")
            print()
            print("To investigate:")
            print(f"  {args.runner} {rel}")
            print(f"  Read {rel}, then look for setup that writes outside a temp dir.")
            return 1

    print()
    print("No polluter found: every test left the tree clean.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
