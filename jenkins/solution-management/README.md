# Jenkins: solution management

Three Jenkinsfiles that build, pack, upload and deploy a UiPath solution (`.uipx`) to Orchestrator.

| File | Method | Agent | What it does |
|---|---|---|---|
| [`cli-simple.jenkinsfile`](cli-simple.jenkinsfile) | UiPath CLI (`uipcli`) | `windows` label | Packs, uploads and deploys in one stage |
| [`cli-multistage.jenkinsfile`](cli-multistage.jenkinsfile) | UiPath CLI (`uipcli`) | Windows or Linux label | Same steps split into a Build stage and a Deploy stage, and archives the package |
| [`plugin-simple.jenkinsfile`](plugin-simple.jenkinsfile) | UiPath plugin for Jenkins | Any agent | Packs, uploads and deploys with the plugin's steps, without scripts |

## How to add one to your Jenkins

1. Copy the file into your repository, for example as `Jenkinsfile` in the root.
2. Create a **Pipeline** job: **New Item → Pipeline**, then under **Pipeline**, choose **Pipeline script from SCM**, enter your repository, and set **Script Path** to the file.
3. Add the credentials described below.
4. Edit the connection details at the top of the file (`UIP_URL`, `UIP_TENANT`, `UIP_ORG`).
5. Click **Build Now**.

## Requirements

- Jenkins 2.x with the Pipeline plugin.
- For the CLI samples: the **.NET 8 SDK** on the agent, and permission to install global .NET tools. On Linux, `~/.dotnet/tools` must be on `PATH`. `cli-multistage.jenkinsfile` adds it for you.
- For the plugin sample: the **UiPath** plugin, from **Manage Jenkins → Plugins**.

## The pipelines

### `cli-simple.jenkinsfile`

One stage on an agent labelled `windows`:

1. Installs the UiPath CLI (`uipcli`) as a .NET tool.
2. Finds the `.uipx` solution in the workspace.
3. Packs it with version `1.0.<build number>`.
4. Uploads the package to Orchestrator.
5. Deploys it under the folder in `DEPLOYMENT_PARENT_FOLDER` (default `Shared`).

Use it to get started, or for development and test tenants.

### `cli-multistage.jenkinsfile`

Two stages. The commands detect Windows or Linux, so you choose the OS with the agent label.

1. **Build**: installs the CLI, packs the solution, uploads it to Orchestrator, and archives the package as a build artifact.
2. **Deploy**: deploys the uploaded version.

To add an approval before deploying, put an `input` step at the start of the Deploy stage:

```groovy
input message: 'Deploy to production?', ok: 'Deploy'
```

### `plugin-simple.jenkinsfile`

One stage that uses the UiPath plugin's steps: `UiPathPack`, `UiPathUploadPackage` and `UiPathDeploy`. Before you run it, set `SOLUTION_NAME` and the Orchestrator address, tenant and folder in the file.

## Credentials

Add two credentials in **Manage Jenkins → Credentials → System → Global credentials**:

| ID | Value |
|---|---|
| `uipath-client-id` | External application ID |
| `uipath-client-secret` | External application secret |

The CLI samples store these as **Secret text** and read them only inside `withCredentials` blocks, around the upload and deploy commands. They are not in the pipeline-wide `environment { }`, so other steps never see them. Keep that pattern if you add steps. The plugin sample passes the same two IDs to the plugin's `credentials:` parameter.

Never put a client secret directly in a Jenkinsfile.

You can change these settings at the top of each CLI file: `PACKAGE_VERSION`, `UIP_CLI_VERSION` and `DEPLOYMENT_PARENT_FOLDER`.

## Troubleshooting

| Symptom | What to check |
|---|---|
| `uipcli is not recognized` / `not found` | The .NET tools folder is on `PATH` (`~/.dotnet/tools` on Linux, `%USERPROFILE%\.dotnet\tools` on Windows) |
| `dotnet: command not found` | The .NET 8 SDK is installed on the agent. Run `dotnet --version` on the agent to check. |
| `401 Unauthorized` | The credential IDs match the ones in the Jenkinsfile, and the external application has the solution scopes |
| `No .uipx found` | The `.uipx` file is committed, and the job checks out the repository |
| `Package version already exists` | `PACKAGE_VERSION` changes on every build, for example `1.0.${BUILD_NUMBER}` |

See the [root README](../../README.md) for prerequisites and the external application setup.
