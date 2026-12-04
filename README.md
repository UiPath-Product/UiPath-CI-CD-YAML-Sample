# UiPath CI/CD Pipeline Examples

Sample pipelines for the UiPath community and customers: **build, pack, upload, and deploy** automation solutions with the **UiPath CLI** on **GitHub Actions**, **Azure DevOps**, and **Jenkins**.

## How to use these samples

1. **Choose** a file under `github-actions/`, `azure-devops/`, or `jenkins/` (see [Quick reference](QUICK-REFERENCE.md)).
2. **Copy** it into your own repository (for GitHub: place YAML under `.github/workflows/`).
3. **Configure** Orchestrator connection using your platform’s **secrets** and **variables** — never commit real credentials.
4. **Commit** your `.uipx` solution and run the pipeline.

This repository does **not** contain real credentials. Examples use placeholders such as `${{ secrets.UIP_CLIENT_ID }}` or pipeline variables you define yourself.

For safe handling of secrets and external applications, see [SECURITY.md](SECURITY.md). To suggest improvements, see [CONTRIBUTING.md](CONTRIBUTING.md).

**New: troubleshoot samples.** `github-actions/` also has three workflows that investigate failed UiPath jobs automatically with Claude Code and the **uipath-troubleshoot** skill, and report the root cause as a GitHub issue (optionally with a draft pull request and a Jira ticket). See [TROUBLESHOOT-SAMPLES.md](TROUBLESHOOT-SAMPLES.md).

---

## 📋 Table of Contents

- [Overview](#overview)
- [Prerequisites](#prerequisites)
- [Pipeline Examples](#pipeline-examples)
- [Configuration](#configuration)
- [Features](#features)
- [Usage](#usage)
- [Troubleshooting](#troubleshooting)
- [Contributing](#contributing)

## Overview

This repository contains ready-to-use CI/CD pipeline examples for deploying UiPath automation solutions across different platforms:

- **GitHub Actions** - Cloud-hosted CI/CD for GitHub repositories
- **Azure DevOps** - Microsoft's DevOps platform with pipelines
- **Jenkins** - Self-hosted automation server

Each example demonstrates the complete workflow: **Build → Pack → Upload → Deploy**

The **troubleshoot samples** (GitHub Actions) cover what happens after deployment: when a job faults or a transaction (queue item) fails in Orchestrator, they find the root cause and report it. See [GitHub Actions → Troubleshoot samples](#troubleshoot-samples) below and [TROUBLESHOOT-SAMPLES.md](TROUBLESHOOT-SAMPLES.md).

## Prerequisites

### Required Software

- **.NET 8 SDK** - Required to install and run UiPath CLI
  - Download: https://dotnet.microsoft.com/download/dotnet/8.0
- **UiPath CLI 25.10.11** - Installed automatically via `dotnet tool install` (version pinned in samples; adjust as needed)
- **UiPath Solution** - A `.uipx` file in your repository

### Required Secrets

Configure these secrets in your CI/CD platform:

| Secret Name | Description | Example |
|------------|-------------|---------|
| `UIP_URL` | Orchestrator URL | `https://cloud.uipath.com/` |
| `UIP_TENANT` | Tenant name | `DefaultTenant` |
| `UIP_ORG` | Organization name | `MyOrganization` |
| `UIP_CLIENT_ID` | External app client ID | `abc123...` |
| `UIP_CLIENT_SECRET` | External app secret | `***` |

**Optional for package signing:**

| Secret Name | Description |
|------------|-------------|
| `CERT_PASSWORD` | Certificate password |
| `SIGNING_CERT_BASE64` | Base64-encoded .pfx certificate |

### Orchestrator Setup

1. **Create an External Application** in Orchestrator:
   - Navigate to **Admin** → **External Applications**
   - Click **Add Application**
   - **Application Type:** Confidential Application
   - Note the **Application ID** and **Secret**

2. **Grant required scopes:**
   - `AutomationSolutions`
   - `Solutions.Deployments`
   - `Solutions.Deployments.Read`
   - `Solutions.Deployments.Write`
   - `Solutions.Packages`
   - `Solutions.Packages.Read`
   - `Solutions.Packages.Write`
   
   See [Authentication and Scopes](https://docs.uipath.com/cicd-integrations/standalone/2025.10/user-guide/solutions-authentication-and-scopes) for details.
   
   **Note:** Recent UiPath CLI versions (25.10.2+) automatically include the required scopes, so you don't need to specify `--applicationScope` in commands.

## Pipeline Examples

### GitHub Actions

#### 1. CLI Simple (Beginner-Friendly)
**File:** `github-actions/cli-simple.yml`

- **Runner:** `windows-latest`
- **Features:** Single job, all steps in one, fastest execution
- **Best for:** Getting started, development, testing

```yaml
# Copy to: .github/workflows/uipath-deploy.yml
```

#### 2. CLI Multistage (Production-Ready)
**File:** `github-actions/cli-multistage.yml`

- **Runner:** Cross-platform (Windows, Linux, macOS)
- **Features:** 2 stages (Build & Upload → Deploy), artifact passing
- **Best for:** Production with approval gates, multi-environment deployments

```yaml
# Copy to: .github/workflows/uipath-multistage.yml
```

#### Troubleshoot samples

These don't deploy anything. They investigate faulted jobs and failed transactions (queue items) with Claude Code and the uipath-troubleshoot skill, using a read-only external application, and open a GitHub issue with the root cause. Optionally they also open a draft pull request with a proposed code fix and create a Jira ticket. Setup, secrets and details: [TROUBLESHOOT-SAMPLES.md](TROUBLESHOOT-SAMPLES.md).

##### 3. Troubleshoot Polling (Every 15 minutes)
**File:** `github-actions/troubleshoot-polling.yml`

- **Runner:** `ubuntu-latest`
- **Features:** Checks Orchestrator for faulted jobs and failed transactions since the last check; one issue per problem; repeat failures added as comments; optional relay for seconds instead of minutes
- **Best for:** Critical processes, root cause soon after a failure

```yaml
# Copy to: .github/workflows/uipath-troubleshoot-polling.yml
```

##### 4. Troubleshoot Daily Summary (Once or twice a day)
**File:** `github-actions/troubleshoot-daily-summary.yml`

- **Runner:** `ubuntu-latest`
- **Features:** Groups all faulted jobs and failed transactions since the last run, investigates the biggest groups, opens one summary issue
- **Best for:** A daily overview of the whole tenant

```yaml
# Copy to: .github/workflows/uipath-troubleshoot-daily-summary.yml
```

##### 5. Troubleshoot On Demand (You start it, one job)
**File:** `github-actions/troubleshoot-on-demand.yml`

- **Runner:** `ubuntu-latest`
- **Features:** Paste a failed job key or queue item key and run; report in the run summary, issue optional
- **Best for:** Getting started, investigating one job

```yaml
# Copy to: .github/workflows/uipath-troubleshoot-on-demand.yml
```

### Azure DevOps

#### 1. CLI Simple (Beginner-Friendly)
**File:** `azure-devops/cli-simple.yml`

- **Agent:** `windows-latest`
- **Features:** Single job, all steps in one, fastest setup
- **Best for:** Getting started, development, testing

```yaml
# Copy to: azure-pipelines.yml
```

#### 2. CLI Multistage (Production-Ready)
**File:** `azure-devops/cli-multistage.yml`

- **Agent:** Cross-platform (Windows or Linux)
- **Features:** 2 stages (Build & Upload → Deploy)
- **Best for:** Production with approval gates

```yaml
# Copy to: azure-pipelines.yml
```

#### 3. Plugin Simple (Easiest!)
**File:** `azure-devops/plugin-simple.yml`

- **Agent:** Any OS
- **Features:** No scripting, uses UiPath tasks, service connection
- **Best for:** Absolute beginners, quickest setup

```yaml
# Copy to: azure-pipelines.yml
```

#### 4. Plugin Multistage (Production-Ready)
**File:** `azure-devops/plugin-multistage.yml`

- **Agent:** Any OS
- **Features:** 3 stages with environment approvals, uses UiPath tasks
- **Best for:** Production with approval gates, no scripting required

```yaml
# Copy to: azure-pipelines.yml
```

### Jenkins

#### 1. CLI Simple (Beginner-Friendly)
**File:** `jenkins/cli-simple.jenkinsfile`

- **Agent:** Windows (configurable)
- **Features:** Single stage, all steps in one, fastest setup
- **Best for:** Getting started, development, testing

```groovy
# Copy to: Jenkinsfile
```

#### 2. CLI Multistage (Production-Ready)
**File:** `jenkins/cli-multistage.jenkinsfile`

- **Agent:** Cross-platform (Windows or Linux)
- **Features:** 2 stages (Build & Upload → Deploy)
- **Best for:** Production with approval gates

```groovy
# Copy to: Jenkinsfile
```

#### 3. Plugin Simple (Easiest!)
**File:** `jenkins/plugin-simple.jenkinsfile`

- **Agent:** Windows (configurable)
- **Features:** No scripting, uses UiPath plugin tasks
- **Best for:** Absolute beginners, quickest setup

```groovy
# Copy to: Jenkinsfile
```

#### 4. Plugin Multistage (Production-Ready)
**File:** `jenkins/plugin-multistage.jenkinsfile`

- **Agent:** Cross-platform (Windows or Linux)
- **Features:** 3 stages with manual approval, uses UiPath plugin tasks
- **Best for:** Production with approval gates, no scripting required

```groovy
# Copy to: Jenkinsfile
```

## Configuration

### Package Versioning

Versions are auto-generated using build numbers:

**GitHub Actions:**
```yaml
PACKAGE_VERSION: "1.0.${{ github.run_number }}"
```

**Azure DevOps:**
```yaml
PACKAGE_VERSION: '1.0.$(Build.BuildNumber)'
```

### CLI Version

Set the UiPath CLI version to install:

```yaml
UIP_CLI_VERSION: "25.10.11"  # Update to match your CLI release
```

### Package Signing (Optional)

Integrate signing directly in the pack step:

```powershell
uipcli solution pack $solution.FullName `
  --output "$outdir" `
  --version "$version" `
  --sign "path/to/cert.pfx" `
  --certificatePassword "${{ secrets.CERT_PASSWORD }}" `
  --timestamp "http://timestamp.digicert.com"
```

**Recommended timestamp servers:**
- DigiCert: `http://timestamp.digicert.com`
- Sectigo: `http://timestamp.sectigo.com`
- GlobalSign: `http://timestamp.globalsign.com`

### Deployment Configuration

Customize deployment settings:

```powershell
uipcli solution deploy $project `
  -v $version `
  -d $deploymentName `      # Deployment name in Orchestrator
  -f $folderName `          # Orchestrator folder (e.g., "Shared", "Production")
  -U $orchestratorUrl `
  -T $tenant `
  -A $organization `
  -I $clientId `
  -S $clientSecret
```

## Features

### ✅ Included in All Examples

- ✅ Automatic project detection (finds `.uipx` file)
- ✅ Version management using build numbers
- ✅ Secure secret handling
- ✅ .NET 8 setup
- ✅ UiPath CLI installation via `dotnet tool`
- ✅ Solution packing
- ✅ Upload to Orchestrator
- ✅ Deployment to Orchestrator

### 🔒 Optional Features

- 🔐 Package signing with certificates and timestamping
- 🧪 Test Manager integration
- 🎯 Multi-environment deployments (Dev → QA → Prod)
- 📊 Test result publishing
- 🚀 Approval gates (Azure DevOps environments)

## Usage

### Quick Start (GitHub Actions)

1. Copy the desired example to `.github/workflows/`:
   ```bash
   cp github-actions/cli-simple.yml .github/workflows/uipath-deploy.yml
   ```

2. Configure secrets in GitHub:
   - Go to Settings → Secrets and variables → Actions
   - Add required secrets (see [Required Secrets](#required-secrets))

3. Push to `main` branch:
   ```bash
   git add .github/workflows/uipath-deploy.yml
   git commit -m "Add UiPath CI/CD pipeline"
   git push origin main
   ```

4. Watch the workflow run in the Actions tab

### Quick Start (Azure DevOps)

1. Copy the desired example to repository root:
   ```bash
   cp azure-devops/cli-simple.yml azure-pipelines.yml
   ```

2. Create a new pipeline in Azure DevOps:
   - Pipelines → New Pipeline
   - Select your repository
   - Choose "Existing Azure Pipelines YAML file"
   - Select `/azure-pipelines.yml`

3. Configure variables:
   - Pipeline → Edit → Variables
   - Add required variables as secrets

4. Save and run the pipeline

### Customization

#### Change Target Environment

Modify the Orchestrator connection variables:

```yaml
env:
  UIP_URL: ${{ secrets.UIP_URL_PROD }}        # Production URL
  UIP_TENANT: ${{ secrets.UIP_TENANT_PROD }}
  # ... other prod secrets
```

#### Add Multiple Stages

Duplicate the deploy stage with different environments:

```yaml
- stage: DeployDev
  # ... deploy to development
  
- stage: DeployProd
  dependsOn: DeployDev
  condition: eq(variables['Build.SourceBranch'], 'refs/heads/main')
  # ... deploy to production only from main branch
```

#### Add Test Execution

After deployment, run Test Manager tests:

```powershell
uipcli test run "$UIP_URL" "$UIP_TENANT" `
  --projectKey "MyTestProject" `
  --testsetkey "RegressionTests" `
  -A "$UIP_ORG" `
  -I "$UIP_CLIENT_ID" `
  -S "$UIP_CLIENT_SECRET" `
  -o "Shared" `
  --out "junit" `
  --result_path "./test-results"
```

**Note:** Test Manager commands may require additional scopes: `TM.Projects`, `TM.TestSets`, `TM.TestExecutions`. Recent CLI versions handle scopes automatically.

## Troubleshooting

### Common Issues

#### 1. CLI Not Found
**Error:** `uipcli: command not found`

**Solution:** Ensure .NET 8 SDK is installed and CLI installation step completes:
```yaml
- name: Verify CLI Installation
  run: |
    dotnet tool list --global
    which uipcli  # Linux
    # or
    Get-Command uipcli  # Windows
```

#### 2. Authentication Failed
**Error:** `401 Unauthorized`

**Solution:** 
- Verify Client ID and Secret are correct
- Check external app has required scopes in Orchestrator
- Ensure scopes in command match granted scopes

#### 3. Solution File Not Found
**Error:** `No .uipx found`

**Solution:**
- Ensure `.uipx` file is committed to repository
- Check file is not in `.gitignore`
- Verify checkout step includes entire repository

#### 4. Package Already Exists
**Error:** `Package version already exists`

**Solution:**
- Delete existing package version in Orchestrator, or
- Increment version number in pipeline

#### 5. Deployment Fails
**Error:** `Deployment not found`

**Solution:**
- Check folder exists in Orchestrator
- Verify permissions on target folder

### Debug Mode

Enable verbose CLI output:

```yaml
env:
  TRACE_LEVEL: "Verbose"  # Options: None, Critical, Error, Warning, Information, Verbose
```

Add to CLI commands:
```powershell
--traceLevel "$TRACE_LEVEL"
```

### Getting Help

- 📖 [UiPath CLI Documentation](https://docs.uipath.com/cicd-integrations)
- 💬 [UiPath Community Forum](https://forum.uipath.com/)
- 🐛 Open an issue in **this repository** for problems with these samples

## Version Information

- **UiPath CLI:** 25.10.11 (stable)
- **Required .NET:** 8.0
- **Platform Support:**
  - Windows (windows-latest, windows-2022, windows-2019)
  - Linux (ubuntu-latest, ubuntu-22.04, ubuntu-20.04)
  - macOS (coming soon - ARM64 only)

## Contributing

Improvements and fixes are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines. Please do not submit real credentials in issues or pull requests.

## License

These examples are provided as-is for educational and production use.

---

**Need help?** Open an issue in this repository or ask in the [UiPath Community Forum](https://forum.uipath.com/).

