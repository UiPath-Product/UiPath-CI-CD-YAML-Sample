# Security Policy

## Using these samples safely

These files are **intended to be copied** into your own repositories and adapted. Keep the following in mind:

### 1. No secrets in sample source

- This repository should not contain real **client secrets**, **passwords**, or **private keys**.
- Samples reference secrets through your CI/CD platform (for example `${{ secrets.UIP_CLIENT_ID }}` on GitHub Actions, secret variables in Azure DevOps, or Jenkins credential IDs).

### 2. Where to store credentials

Configure Orchestrator access only in your platform’s secure store:

| Platform        | Where to configure |
|----------------|--------------------|
| GitHub Actions | Repository **Settings → Secrets and variables → Actions** |
| Azure DevOps   | Pipeline **Variables** (mark sensitive values as secret) or variable groups |
| Jenkins        | **Manage Jenkins → Credentials** |

Never commit Orchestrator client secrets, refresh tokens, or `.pfx` passwords into git.

### 3. External application in Orchestrator

Create a **confidential external application** in Orchestrator, grant the scopes required for Solutions / packages / deployments (see README), and use that application’s **Application ID** and **Secret** only as protected pipeline secrets.

### 4. What you must replace in samples

- `UIP_URL`, `UIP_TENANT`, `UIP_ORG` — your cloud or on-prem Orchestrator details (often as **variables**, not hardcoded).
- `UIP_CLIENT_ID`, `UIP_CLIENT_SECRET` — from your external application (**secrets**).
- `YourSolutionName` and paths — match your `.uipx` and folder layout.
- Jenkins credential IDs — match IDs you create in Jenkins.

### 5. Forking this repository

Forking is fine. If you enable GitHub Actions on your fork, add your own secrets before expecting deploy steps to succeed. Prefer **private** repositories when experimenting with real credentials.

### 6. Hardening patterns in these samples

- **GitHub Actions:** every action (`actions/checkout`, `actions/setup-node`, `anthropics/claude-code-action` and others) is pinned to a full **commit SHA** (not a mutable tag) in `github-actions/**/*.yml`. When upgrading, resolve the new SHA from the action's releases, for example `gh api repos/actions/checkout/commits/v4 --jq .sha`.
- **Agentic pipelines:** files, diffs and job logs that Claude reads are untrusted input. The samples limit Claude's tools with `--allowedTools`, use narrowly scoped external applications, and never use `pull_request_target`. See [github-actions/agentic-pipelines/README.md](github-actions/agentic-pipelines/README.md#best-practices).
- **Jenkins CLI samples:** Orchestrator client ID and secret are loaded with **`withCredentials`** (not `environment { credentials() }`) for the upload and deploy steps, and those steps use **single-quoted** Groovy shell strings (`sh '''...'''` / `bat '''...'''`) so secrets are expanded by the shell at runtime—**not** interpolated by Groovy (which can bypass console masking). On Windows, credential values are passed via **`%UIP_CLIENT_ID%` / `%UIP_CLIENT_SECRET%`** so they are not embedded in the Groovy string body.

> **Note:** `uipcli` still accepts credentials via flags; depending on the OS, the running `uipcli` process may show arguments in process listings. Use locked-down or single-tenant agents for sensitive tenants, and prefer minimal secret retention in logs.

## Reporting security issues

If you find a vulnerability in these **example** pipelines (for example, a pattern that could leak secrets in logs), please open an issue or contact the maintainers privately if the issue is sensitive.

## License

These examples are provided “AS IS” without warranty. Use at your own risk.
