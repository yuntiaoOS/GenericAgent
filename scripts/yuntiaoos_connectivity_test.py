#!/usr/bin/env python3
"""
Smoke / connectivity check for GenericAgent on yuntiaoOS (and similar sandboxes).

- Verifies Python version and repo layout.
- Imports core modules without instantiating GenericAgent (no mykey.py required).
"""

from __future__ import annotations

import json
import os
import sys


def main() -> int:
    repo_root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    os.chdir(repo_root)
    if repo_root not in sys.path:
        sys.path.insert(0, repo_root)

    errors: list[str] = []

    if sys.version_info < (3, 10):
        errors.append(f"Python >= 3.10 required, got {sys.version.split()[0]}")

    schema = os.path.join(repo_root, "assets", "tools_schema.json")
    if not os.path.isfile(schema):
        errors.append(f"Missing tools schema: {schema}")
    else:
        try:
            with open(schema, encoding="utf-8") as f:
                json.load(f)
        except json.JSONDecodeError as e:
            errors.append(f"Invalid JSON in {schema}: {e}")

    try:
        import ga  # noqa: F401
    except Exception as e:
        errors.append(f"import ga failed: {e}")

    try:
        import agentmain  # noqa: F401
    except Exception as e:
        errors.append(f"import agentmain failed: {e}")

    if errors:
        print("yuntiaoOS GenericAgent connectivity: FAIL", file=sys.stderr)
        for line in errors:
            print(f"  - {line}", file=sys.stderr)
        return 1

    print("yuntiaoOS GenericAgent connectivity: OK")
    print(f"  repo: {repo_root}")
    print(f"  python: {sys.version.split()[0]}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
