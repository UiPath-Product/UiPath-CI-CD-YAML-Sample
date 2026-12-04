# GitHub repository setup (maintainers)

Use this checklist when publishing or maintaining this repo for **community and customers**.

## 1. Repository basics

- **Visibility:** Public (so samples are easy to find and fork).
- **Description (example):**  
  `Sample CI/CD pipelines for UiPath: GitHub Actions, Azure DevOps, and Jenkins — pack, upload, and deploy with UiPath CLI.`
- **Topics:** `uipath`, `cicd`, `github-actions`, `azure-devops`, `jenkins`, `rpa`, `automation`, `devops`, `pipeline`, `dotnet`

## 2. Features to enable

Recommended for a community sample repo:

| Feature      | Suggestion |
|-------------|------------|
| **Issues**  | On — questions and sample fixes |
| **Discussions** | Optional — broader Q&A |
| **Wiki**    | Off unless you maintain docs there |
| **Projects**| Optional |

Pull requests: enable merge options you prefer (squash merge keeps history tidy for small doc fixes).

## 3. GitHub Actions

- **Actions:** **Disable** (recommended) — this repository only ships sample YAML under `github-actions/` (in subfolders); nothing under `.github/workflows/` should run automatically. Customers copy files into their own repos to run pipelines.
- **Secrets:** Do not add Orchestrator or other production secrets to **this** repository.

## 4. Branch protection (optional)

For `main`, consider requiring PR reviews for maintainers.

## 5. Files in this repo

Each provider folder has one subfolder per kind of pipeline: `solution-management/` (all providers) and `agentic-pipelines/` (GitHub Actions).

- **`github-actions/<subfolder>/*.yml`** — copy into **your** repo as `.github/workflows/<name>.yml`.
- **`azure-devops/solution-management/*.yml`** — copy to your repo (often as `azure-pipelines.yml`).
- **`jenkins/solution-management/*.jenkinsfile`** — use as `Jenkinsfile` or referenced script path.

This sample repository intentionally has **no** workflows under `.github/workflows/` so GitHub does not run CI here.

## 6. Community files

- [README.md](README.md) — how customers use the samples  
- [SECURITY.md](SECURITY.md) — secret handling  
- [CONTRIBUTING.md](CONTRIBUTING.md) — how to contribute  
- [LICENSE](LICENSE) — license terms  

## 7. Quick verification

After a change:

1. Confirm YAML still parses (editor, `yamllint`, or a short local PyYAML check).
2. Confirm no real credentials appear in diffs.
