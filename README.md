# UiPath CI/CD Pipeline Samples

Ready-to-copy pipelines for UiPath automation solutions on **GitHub Actions**, **Azure DevOps** and **Jenkins**.

There are two kinds of sample:

- **Solution management** pipelines build, pack, upload and deploy a UiPath solution (`.uipx`) to Orchestrator. They are available for all three platforms.
- **Agentic pipelines** run Claude Code in your own CI. They review every pull request on a UiPath project and gate the merge on `uip rpa build` (GitHub Actions, Azure DevOps and Jenkins), and they investigate faulted jobs and failed transactions in Orchestrator and report the root cause as a GitHub issue (GitHub Actions).

Each file is a working pipeline, not just an example. The repository contains no real credentials: every sample reads its connection details from your platform's secrets and variables.

## What's in each folder

Each provider folder has one subfolder per kind of pipeline:

```
github-actions/
  solution-management/   cli-simple.yml, cli-multistage.yml
  agentic-pipelines/     pr-review.yml, pr-review-on-mention.yml,
                         troubleshoot-polling.yml, troubleshoot-daily-summary.yml, troubleshoot-on-demand.yml
azure-devops/
  solution-management/   cli-simple.yml, cli-multistage.yml, plugin-simple.yml
  agentic-pipelines/     pr-review.yml
jenkins/
  solution-management/   cli-simple.jenkinsfile, cli-multistage.jenkinsfile, plugin-simple.jenkinsfile
  agentic-pipelines/     pr-review.jenkinsfile
scripts/                 local checks for the sample files
```

| Folder | Solution management | Agentic pipelines |
|---|---|---|
| [`github-actions/`](github-actions/) | [2 workflows](github-actions/solution-management/README.md) | [5 workflows](github-actions/agentic-pipelines/README.md) |
| [`azure-devops/`](azure-devops/) | [3 pipelines](azure-devops/solution-management/README.md): 2 with the CLI, 1 with the UiPath extension | [Pull request review](azure-devops/agentic-pipelines/README.md) (Azure Repos) |
| [`jenkins/`](jenkins/) | [3 pipelines](jenkins/solution-management/README.md): 2 with the CLI, 1 with the UiPath plugin | [Pull request review](jenkins/agentic-pipelines/README.md) (code on GitHub) |

[`scripts/`](scripts/README.md) has local checks for the sample files (YAML parsing, optional actionlint).

Other documents:

- [QUICK-REFERENCE.md](QUICK-REFERENCE.md): which file to pick, and a feature comparison
- [SECURITY.md](SECURITY.md): handling secrets and external applications safely
- [CONTRIBUTING.md](CONTRIBUTING.md): how to suggest changes

## Which pipeline should I use?

| You want to | Use |
|---|---|
| Try a deployment quickly | The `cli-simple` file for your platform |
| Separate build and deploy, and add an approval before deploy | The `cli-multistage` file for your platform |
| Avoid scripting on Azure DevOps or Jenkins | The `plugin-simple` file (needs the UiPath extension or plugin) |
| Have Claude review every pull request on a UiPath project | `agentic-pipelines/pr-review` for your platform. GitHub Actions also has `@claude` mentions. |
| Find out why jobs fail in Orchestrator | The [troubleshoot](github-actions/agentic-pipelines/README.md#troubleshoot-failed-jobs) agentic pipelines for GitHub Actions |

## How to use a sample

1. **Pick a file** from one of the folders above.
2. **Copy it into your own repository:**
   - GitHub Actions: into `.github/workflows/`
   - Azure DevOps: to the repository root as `azure-pipelines.yml`, or any path you point a pipeline at
   - Jenkins: to the repository root as `Jenkinsfile`, or any path you set as the job's script path
3. **Create an external application** in Orchestrator (see below), and store its client ID and secret as secrets on your platform.
4. **Set the connection details** (Orchestrator URL, organization, tenant) as variables. Each subfolder's README lists the exact names.
5. **Commit your `.uipx` solution** and run the pipeline.

## Before you start

### Tools

| Pipelines | Tool | How it is installed |
|---|---|---|
| Solution management (CLI samples) | UiPath CLI `uipcli` (version `25.10.11` in the samples) on .NET 8 | `dotnet tool install` inside the pipeline |
| Solution management (plugin samples) | UiPath extension for Azure DevOps, or UiPath plugin for Jenkins | Once, from the marketplace or plugin manager |
| Agentic pipelines | UiPath CLI `uip` (npm package `@uipath/cli`), Claude Code and the UiPath skills | Inside the workflow, on each run on a GitHub-hosted runner |

`uipcli` and `uip` are different tools. Solution management samples use `uipcli`, and agentic pipelines use `uip`.

### An external application in Orchestrator

The pipelines sign in to Orchestrator with an **external application** (Admin → External Applications → Add Application → Confidential application).

- **Solution management pipelines** need the solution scopes: `Solutions.Packages`, `Solutions.Deployments` and their `.Read`/`.Write` variants. Recent CLI versions (25.10.2 and later) request the scopes they need automatically. See [Authentication and scopes](https://docs.uipath.com/cicd-integrations/standalone/2025.10/user-guide/solutions-authentication-and-scopes).
- **Agentic pipelines** need their own application, never the deployment one, with the narrowest scopes that work. The troubleshoot workflows need a read-only one (`OR.Jobs.Read`, `OR.Folders.Read` and similar); see [TROUBLESHOOT.md](github-actions/agentic-pipelines/TROUBLESHOOT.md#creating-the-read-only-external-application). The pull request review needs one only when dependencies resolve from a private feed.

### Secrets and variables

| Name | What it is | Store it as |
|---|---|---|
| `UIP_CLIENT_ID` | External application ID | Secret |
| `UIP_CLIENT_SECRET` | External application secret | Secret |
| `UIP_URL` | Orchestrator URL, for example `https://cloud.uipath.com/` | Variable |
| `UIP_ORG` | Organization name | Variable |
| `UIP_TENANT` | Tenant name, for example `DefaultTenant` | Variable |

Each platform stores these differently: GitHub repository secrets and variables, Azure DevOps pipeline variables (mark the client ID and secret as secret), and Jenkins credentials. The plugin samples use a service connection or plugin configuration instead. Each subfolder's README has the details.

## Common settings

These appear in every CLI sample, near the top of the file:

| Setting | Default | What it does |
|---|---|---|
| `PACKAGE_VERSION` | `1.0.<build number>` | Version of the packed solution. Each run gets a new one, so Orchestrator never rejects a duplicate. |
| `UIP_CLI_VERSION` | `25.10.11` | Version of `uipcli` to install |
| `DEPLOYMENT_PARENT_FOLDER` | `Shared` | Orchestrator folder the solution deploys under. Remove it to deploy at the tenant root. |

**Package signing (optional).** Add these options to the `uipcli solution pack` command, and store the certificate password as a secret:

```text
--sign "path/to/cert.pfx" --certificatePassword "<secret>" --timestamp "http://timestamp.digicert.com"
```

## Troubleshooting the solution management pipelines

| Symptom | What to check |
|---|---|
| `uipcli: command not found` | The `dotnet tool install` step succeeded, and the .NET tools folder (`~/.dotnet/tools`) is on `PATH` |
| `401 Unauthorized` | The client ID and secret are correct, and the external application has the solution scopes |
| `No .uipx found` | The `.uipx` file is committed and not excluded by `.gitignore` |
| `Package version already exists` | `PACKAGE_VERSION` changes on every run, or delete the old version in Orchestrator |
| Deployment fails on the folder | The folder in `DEPLOYMENT_PARENT_FOLDER` exists, and the application can access it |

For more output, add `--traceLevel Verbose` to the `uipcli` commands.

## Help and contributing

- [UiPath CI/CD integrations documentation](https://docs.uipath.com/cicd-integrations)
- [UiPath Community Forum](https://forum.uipath.com/)
- Problems with these samples: open an issue in this repository. Never paste real credentials into issues or pull requests.
- Improvements are welcome: see [CONTRIBUTING.md](CONTRIBUTING.md).

## License

See [LICENSE](LICENSE).
