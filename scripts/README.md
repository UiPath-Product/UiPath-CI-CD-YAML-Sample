# Scripts

Checks for the sample files in this repository. They need no Orchestrator, GitHub, Azure DevOps or Jenkins.

| File | What it does |
|---|---|
| [`verify-local.ps1`](verify-local.ps1) | Runs all the checks: parses every YAML file, and runs `actionlint` on the GitHub Actions workflows when the `ACTIONLINT` environment variable points to an `actionlint` executable |
| [`parse_all_yaml.py`](parse_all_yaml.py) | Parses every `.yml` and `.yaml` file in the repository with PyYAML and lists the ones that fail. `verify-local.ps1` calls it. |

## Usage

```powershell
pip install pyyaml
./scripts/verify-local.ps1

# Also lint the GitHub Actions workflows (download actionlint from https://github.com/rhysd/actionlint/releases):
$env:ACTIONLINT = "/path/to/actionlint"; ./scripts/verify-local.ps1
```

Without PowerShell, run only the YAML check:

```bash
python3 scripts/parse_all_yaml.py
```

These checks catch syntax errors only. To check that a pipeline actually works, run it on its platform against a test tenant.
