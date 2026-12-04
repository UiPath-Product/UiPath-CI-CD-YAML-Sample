# Quick reference

## Files

```
README.md                     Overview, prerequisites, common settings
QUICK-REFERENCE.md            This file
SECURITY.md                   Using secrets safely with the samples
CONTRIBUTING.md               How to suggest changes
github-actions/
  solution-management/
    cli-simple.yml            CLI, one job, Windows
    cli-multistage.yml        CLI, build job + deploy job, any OS
  agentic-pipelines/
    pr-review.yml             Claude reviews every pull request; gate on uip rpa build + verdict
    pr-review-on-mention.yml  Claude applies what a reviewer asks for in a @claude comment
    troubleshoot-polling.yml          Every 15 min: one issue per failed process
    troubleshoot-daily-summary.yml    Once a day: one summary issue
    troubleshoot-on-demand.yml        One job or transaction, by hand
    TROUBLESHOOT.md           Full guide to the troubleshoot workflows
azure-devops/
  solution-management/
    cli-simple.yml            CLI, one job, Windows
    cli-multistage.yml        CLI, Build stage + Deploy stage, any OS
    plugin-simple.yml         UiPath extension tasks, one job, no scripts
  agentic-pipelines/
    pr-review.yml             Claude reviews every pull request (Azure Repos, branch policy)
jenkins/
  solution-management/
    cli-simple.jenkinsfile    CLI, one stage, Windows
    cli-multistage.jenkinsfile  CLI, Build stage + Deploy stage, Windows or Linux
    plugin-simple.jenkinsfile   UiPath plugin steps, one stage, no scripts
  agentic-pipelines/
    pr-review.jenkinsfile     Claude reviews every pull request (code on GitHub, multibranch)
scripts/                      Local checks for the sample files
```

Every folder and subfolder has a README that explains its files.

## Which file should I use?

```
What do you want to do?
├─ Deploy a solution (.uipx) to Orchestrator  → <provider>/solution-management/
│  ├─ Simplest setup:               cli-simple
│  ├─ Separate build and deploy:    cli-multistage
│  └─ No scripting (ADO, Jenkins):  plugin-simple
│
├─ Have Claude review pull requests on a UiPath project  → <provider>/agentic-pipelines/
│  ├─ Review and gate every pull request:   pr-review (all three providers)
│  └─ Apply what reviewers ask for:         pr-review-on-mention.yml (GitHub Actions only)
│
└─ Find out why jobs fail in Orchestrator  → github-actions/agentic-pipelines/
   ├─ Soon after each failure:  troubleshoot-polling.yml
   ├─ One summary a day:        troubleshoot-daily-summary.yml
   └─ One failure, on demand:   troubleshoot-on-demand.yml
```

## CLI or plugin?

| | CLI (`uipcli`) | Plugin (Azure DevOps extension, Jenkins plugin) |
|---|---|---|
| How it's installed | `dotnet tool install` inside the pipeline | Once, from the marketplace or plugin manager |
| Control | Every parameter is in the file | The task or step exposes the parameters |
| New CLI features | As soon as you change `UIP_CLI_VERSION` | When the plugin is updated |
| Platforms | Any CI system | Azure DevOps and Jenkins only |
| Best for | Most teams | Teams that prefer no scripting |

## Simple or multistage?

| | Simple | Multistage |
|---|---|---|
| Build and deploy | One job or stage | Separate jobs or stages |
| Approval before deploy | Not possible | Add one: a GitHub environment, an Azure DevOps environment check, or a Jenkins `input` step |
| Best for | Getting started, dev and test | Production |

## Where to store connection details

| Value | GitHub Actions | Azure DevOps | Jenkins |
|---|---|---|---|
| Client ID and secret | Repository secrets `UIP_CLIENT_ID`, `UIP_CLIENT_SECRET` | Secret pipeline variables of the same names | Secret text credentials `uipath-client-id`, `uipath-client-secret` |
| URL, organization, tenant | Repository variables `UIP_URL`, `UIP_ORG`, `UIP_TENANT` | Pipeline variables of the same names | `environment { }` block in the Jenkinsfile |

The plugin samples use a service connection (Azure DevOps) or the plugin's configuration (Jenkins) instead. The agentic pipelines use their own names; see [their README](github-actions/agentic-pipelines/README.md).

## FAQ

**Can I use self-hosted runners or agents?** Yes. Change `runs-on` (GitHub), `pool` (Azure DevOps) or the agent label (Jenkins). The CLI samples need the .NET 8 SDK on the machine.

**What do I need to change in a sample?** The secrets and variables (required). Optionally the CLI version, the branch that triggers it (default `main`) and the deployment folder (default `Shared`).

**Where do I find more?** The README in each folder, the [UiPath CI/CD integrations documentation](https://docs.uipath.com/cicd-integrations), and the [UiPath Community Forum](https://forum.uipath.com/).
