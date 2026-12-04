# Azure DevOps samples

| Folder | What it contains |
|---|---|
| [`solution-management/`](solution-management/) | Pipelines that build, pack, upload and deploy a UiPath solution (`.uipx`) to Orchestrator |
| [`agentic-pipelines/`](agentic-pipelines/) | A pipeline that runs Claude Code in your own CI to review pull requests |

## Solution management

| File | Method | What it does |
|---|---|---|
| [`cli-simple.yml`](solution-management/cli-simple.yml) | UiPath CLI (`uipcli`) | Packs, uploads and deploys in one job on Windows |
| [`cli-multistage.yml`](solution-management/cli-multistage.yml) | UiPath CLI (`uipcli`) | Same steps split into a Build stage and a Deploy stage, on any OS |
| [`plugin-simple.yml`](solution-management/plugin-simple.yml) | UiPath extension for Azure DevOps | Packs, uploads and deploys with the extension's tasks, without scripts |

Setup and details: [solution-management/README.md](solution-management/README.md)

## Agentic pipelines

| File | Starts | What it does |
|---|---|---|
| [`pr-review.yml`](agentic-pipelines/pr-review.yml) | Every pull request in Azure Repos, through a build validation branch policy | Builds the project with `uip rpa build`, has Claude review the change, posts the findings, and fails the run on a failed build or blocking findings |

Setup and details: [agentic-pipelines/README.md](agentic-pipelines/README.md)
