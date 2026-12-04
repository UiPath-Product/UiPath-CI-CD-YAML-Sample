# GitHub Actions samples

| Folder | What it contains |
|---|---|
| [`solution-management/`](solution-management/) | Workflows that build, pack, upload and deploy a UiPath solution (`.uipx`) to Orchestrator with `uipcli` |
| [`agentic-pipelines/`](agentic-pipelines/) | Workflows that run Claude Code in your own CI: pull request review, and investigation of faulted jobs and failed transactions |

To use a workflow, copy it into `.github/workflows/` in your own repository. The file name there is up to you.

## Solution management

| File | Starts | What it does |
|---|---|---|
| [`cli-simple.yml`](solution-management/cli-simple.yml) | Push to `main`, or by hand | Packs, uploads and deploys in one job on Windows |
| [`cli-multistage.yml`](solution-management/cli-multistage.yml) | Push to `main`, or by hand | Same steps split into a build job and a deploy job, on any OS |

Setup and details: [solution-management/README.md](solution-management/README.md)

## Agentic pipelines

| File | Starts | What it does |
|---|---|---|
| [`pr-review.yml`](agentic-pipelines/pr-review.yml) | Every non-draft pull request | Builds the project with `uip rpa build`, has Claude review the change, and fails the check on a failed build or blocking findings |
| [`pr-review-on-mention.yml`](agentic-pipelines/pr-review-on-mention.yml) | A collaborator writes `@claude` in a pull request comment | Applies the requested change and pushes a commit to the branch |
| [`troubleshoot-polling.yml`](agentic-pipelines/troubleshoot-polling.yml) | Every 15 minutes, by hand, or from a relay | Finds new failures since the last check and opens one issue per problem |
| [`troubleshoot-daily-summary.yml`](agentic-pipelines/troubleshoot-daily-summary.yml) | Once a day, or by hand | Groups all failures since the last run and opens one summary issue |
| [`troubleshoot-on-demand.yml`](agentic-pipelines/troubleshoot-on-demand.yml) | By hand, with a job key or queue item key | Investigates one job or transaction and shows the report in the run summary |

Setup, security model and details: [agentic-pipelines/README.md](agentic-pipelines/README.md)
