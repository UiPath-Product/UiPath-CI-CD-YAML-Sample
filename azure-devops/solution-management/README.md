# Azure DevOps: solution management

Three pipelines that build, pack, upload and deploy a UiPath solution (`.uipx`) to Orchestrator.

| File | Method | Runs on | What it does |
|---|---|---|---|
| [`cli-simple.yml`](cli-simple.yml) | UiPath CLI (`uipcli`) | `windows-latest` | Packs, uploads and deploys in one job |
| [`cli-multistage.yml`](cli-multistage.yml) | UiPath CLI (`uipcli`) | `ubuntu-latest` (changeable) | Same steps split into a Build stage and a Deploy stage |
| [`plugin-simple.yml`](plugin-simple.yml) | UiPath extension for Azure DevOps | Any agent | Packs, uploads and deploys with the extension's tasks, without scripts |

All three run on a push to `main`.

## How to add one to your project

1. Copy the file into your repository, for example as `azure-pipelines.yml` in the root.
2. In Azure DevOps, go to **Pipelines → New pipeline**, select your repository, choose **Existing Azure Pipelines YAML file**, and pick the file.
3. Add the variables or service connection described below.
4. Save and run.

## The pipelines

### `cli-simple.yml`

One job on `windows-latest`:

1. Installs the UiPath CLI (`uipcli`) as a .NET tool.
2. Finds the `.uipx` solution in the repository.
3. Packs it with version `1.0.<build id>`.
4. Uploads the package to Orchestrator.
5. Deploys it under the folder in `DEPLOYMENT_PARENT_FOLDER` (default `Shared`).

Use it to get started, or for development and test tenants.

### `cli-multistage.yml`

Two stages, both on `ubuntu-latest`. You can change `vmImage` in each stage separately, and the scripts work on Windows, Linux and macOS.

1. **Build**: installs the CLI, packs the solution and uploads it to Orchestrator.
2. **Deploy**: runs after Build and deploys the uploaded version.

To add an approval before deploying, create an Azure DevOps **environment** with an approval check (Pipelines → Environments), and turn the Deploy stage's job into a `deployment` job that targets that environment.

### `plugin-simple.yml`

One job that uses the tasks from the **UiPath** extension: `UiPathInstallPlatform`, `UiPathSolutionPack`, `UiPathSolutionUploadPackage` and `UiPathSolutionDeploy`. Orchestrator credentials come from a service connection, so they never appear in the pipeline.

Before you run it:

1. Install the **UiPath** extension from the Azure DevOps Marketplace.
2. Create a service connection (**Project settings → Service connections → New → UiPath**) named `UiPath-Orchestrator`, with the Orchestrator URL, tenant, client ID and client secret.
3. Set `SOLUTION_NAME` in the file to your solution's name.

## Variables for the CLI pipelines

Add these in **Pipelines → Edit → Variables**:

| Name | Secret? | Value |
|---|---|---|
| `UIP_CLIENT_ID` | Yes | External application ID |
| `UIP_CLIENT_SECRET` | Yes | External application secret |
| `UIP_URL` | No | Orchestrator URL, for example `https://cloud.uipath.com/` |
| `UIP_ORG` | No | Organization name |
| `UIP_TENANT` | No | Tenant name, for example `DefaultTenant` |

Azure DevOps doesn't pass secret variables to scripts automatically, so the pipelines map them into each script's `env:` explicitly. Keep that mapping if you add steps.

You can change these settings at the top of each file: `PACKAGE_VERSION`, `UIP_CLI_VERSION` and `DEPLOYMENT_PARENT_FOLDER`.

## Troubleshooting

| Symptom | What to check |
|---|---|
| `uipcli` not found | The install step succeeded, and the .NET tools folder is on `PATH` |
| `401 Unauthorized` | The secret variables are set and marked secret, and the external application has the solution scopes |
| A variable is empty in a script | Secret variables have to be mapped in the step's `env:` |
| Extension tasks not found (`plugin-simple.yml`) | The UiPath extension is installed in your organization |

See the [root README](../../README.md) for prerequisites and the external application setup.
