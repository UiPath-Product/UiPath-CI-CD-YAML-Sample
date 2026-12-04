# Jenkins samples

| Folder | What it contains |
|---|---|
| [`solution-management/`](solution-management/) | Pipelines that build, pack, upload and deploy a UiPath solution (`.uipx`) to Orchestrator |
| [`agentic-pipelines/`](agentic-pipelines/) | A pipeline that runs Claude Code in your own CI to review pull requests |

## Solution management

| File | Method | What it does |
|---|---|---|
| [`cli-simple.jenkinsfile`](solution-management/cli-simple.jenkinsfile) | UiPath CLI (`uipcli`) | Packs, uploads and deploys in one stage on Windows |
| [`cli-multistage.jenkinsfile`](solution-management/cli-multistage.jenkinsfile) | UiPath CLI (`uipcli`) | Same steps split into a Build stage and a Deploy stage, on Windows or Linux |
| [`plugin-simple.jenkinsfile`](solution-management/plugin-simple.jenkinsfile) | UiPath plugin for Jenkins | Packs, uploads and deploys with the plugin's steps, without scripts |

Setup and details: [solution-management/README.md](solution-management/README.md)

## Agentic pipelines

| File | Starts | What it does |
|---|---|---|
| [`pr-review.jenkinsfile`](agentic-pipelines/pr-review.jenkinsfile) | Every pull request on GitHub, through a multibranch pipeline | Builds the project with `uip rpa build`, has Claude review the change, posts the findings, and fails the build on a failed build or blocking findings |

Setup and details: [agentic-pipelines/README.md](agentic-pipelines/README.md)
