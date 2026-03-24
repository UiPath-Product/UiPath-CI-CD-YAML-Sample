"""Parse every .yml/.yaml under repo root (used by verify-local.ps1)."""
from __future__ import annotations

import os
import sys

try:
    import yaml
except ImportError:
    print("Install PyYAML: pip install pyyaml", file=sys.stderr)
    sys.exit(2)


def main() -> int:
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    errors: list[str] = []
    for dirpath, dirnames, filenames in os.walk(root):
        dirnames[:] = [d for d in dirnames if d != ".git"]
        for name in filenames:
            if not name.endswith((".yml", ".yaml")):
                continue
            path = os.path.join(dirpath, name)
            try:
                with open(path, encoding="utf-8") as f:
                    yaml.safe_load(f)
            except Exception as e:
                errors.append(f"{path}: {e}")
    if errors:
        print("YAML errors:", file=sys.stderr)
        for e in errors:
            print(e, file=sys.stderr)
        return 1
    print("OK: all YAML files parsed")
    return 0


if __name__ == "__main__":
    sys.exit(main())
