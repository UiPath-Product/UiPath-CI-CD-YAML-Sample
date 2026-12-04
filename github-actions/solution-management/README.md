# GitHub Actions: solution management

Two workflows that build, pack, upload and deploy a UiPath solution (`.uipx`) to Orchestrator with the UiPath CLI (`uipcli`).

| File | Starts | Runs on | What it does |
|---|---|---|---|
| [`cli-simple.yml`](cli-simple.yml) | Push to `main`, or by hand | `windows-latest` | Packs, uploads and deploys in one job |
| [`cli-multistage.yml`](cli-multistage.yml) | Push to `main`, or by hand | `ubuntu-latest` (changeable) | Same steps split into a build job and a deploy job |

To use one, copy it into `.github/workflows/` in your own repository. The file name there is up to you.

## `cli-simple.yml`

One job on `windows-latest`:

1. Installs the UiPath CLI (`uipcli`) as a .NET tool.
2. Finds the `.uipx` solution in the repository.
3. Packs it with version `1.0.<run number>`.
4. Uploads the package to Orchestrator.
5. Deploys it under the folder in `DEPLOYMENT_PARENT_FOLDER` (default `Shared`).

Use it to get started, or for development and test tenants.

## `cli-multistage.yml`

Two jobs on `ubuntu-latest`. Change `runs-on` to use Windows or macOS.

1. **Build & Pack**: installs the CLI, packs the solution and uploads it to Orchestrator. It passes the solution name to the next job.
2. **Deploy Solution**: deploys the uploaded version.

Because deploy is its own job, you can put an approval in front of it. Create a GitHub **environment** with required reviewers (Settings → Environments), then add `environment: <name>` to the deploy job.

## Setup

In **Settings → Secrets and variables → Actions**:

| Name | Type | Value |
|---|---|---|
| `UIP_CLIENT_ID` | Secret | External application ID |
| `UIP_CLIENT_SECRET` | Secret | External application secret |
| `UIP_URL` | Variable | Orchestrator URL, for example `https://cloud.uipath.com/` |
| `UIP_ORG` | Variable | Organization name |
| `UIP_TENANT` | Variable | Tenant name |

You can change these settings at the top of each file: `PACKAGE_VERSION`, `UIP_CLI_VERSION` and `DEPLOYMENT_PARENT_FOLDER`.

## Notes

- Never commit client secrets to your repository. Store them as GitHub secrets and reference them in workflows, as these samples do.
- `actions/checkout` is pinned to a full commit SHA. Update the SHA to upgrade it.

See the [root README](../../README.md) for prerequisites, the external application setup and common errors.
