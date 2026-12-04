# Azure DevOps: agentic pipelines

Pipelines that run Claude Code in your own CI. Each run installs Claude Code, the UiPath CLI (`uip`) and the UiPath skills on a Microsoft-hosted agent, and gives Claude a prompt with `claude -p`.

| File | Starts | What it does |
|---|---|---|
| [`pr-review.yml`](pr-review.yml) | Every pull request, through a build validation branch policy | Builds the project with `uip rpa build`, has Claude review the change, posts the findings on the pull request, and fails the run on a failed build or blocking findings |

This is the Azure DevOps version of the [GitHub Actions pull request review](../../github-actions/agentic-pipelines/README.md#review-pull-requests), for code in **Azure Repos**. It has no `@claude` mention workflow: Azure DevOps can't start a pipeline from a pull request comment without a service hook and a webhook.

## How the review works

The check has two independent halves:

- **Build:** `uip rpa build` runs as a pipeline step before Claude starts, and its outcome is saved to a file. Claude can't skip it or overrule it.
- **Review:** Claude reads your context file, the diff and the build log, runs `uip rpa validate` on changed files, and writes three files under `review/`:
  - `summary.md`: verdict, blocking issues, then minor notes
  - `comments.json`: findings tied to a file and line
  - `verdict.txt`: `CLEAN` or `BLOCKERS`

A separate step posts the summary as a pull request comment and each finding as an inline comment, through the pull request threads REST API. The last step fails the run if the build failed, or if the verdict is `BLOCKERS`, missing or unrecognized.

Claude never gets an Azure DevOps token. Only the posting step has `System.AccessToken`, and it sends Claude's text as data. Claude loads no settings or hooks from the repository (`--setting-sources user`), can't read `/proc` or the folders where `uip` and other tools keep credentials, and can write only under `review/`. Every step except the one that prepares the diff runs with restricted logging commands, so output that includes pull request text can't set pipeline variables or change `PATH`. That one step prints nothing from the pull request, only a count of changed files. Pull request values reach scripts as environment variables, never as `$(...)` macros, and the `uip` version from `.uipath/config.json` must be a plain version number. Before posting, the pipeline refuses to publish anything that looks like a credential (a `sk-ant-` key or token, or a JWT).

## Setup

1. **Copy the file** into your repository, for example as `pipelines/agent-review.yml`, and create a pipeline from it: **Pipelines → New pipeline → Azure Repos Git → Existing Azure Pipelines YAML file**.
2. **Commit a context file** (`CLAUDE.md` or `AGENTS.md`) at the repository root, with the conventions to enforce.
3. **Commit a frozen `.uipath/config.json`** at the repository root. The pipeline reads the `uip` version from it.
4. **Add the pipeline variables** (Pipelines → Edit → Variables):

   | Name | Secret? | Value |
   |---|---|---|
   | `CLAUDE_CODE_OAUTH_TOKEN` | Yes | An OAuth token that authenticates with your Claude subscription, created with `claude setup-token`. Set this or the next one. |
   | `ANTHROPIC_API_KEY` | Yes | A Claude API key from the Claude Console |
   | `UIPATH_CLIENT_ID` | Yes | External application ID. Only when dependencies resolve from Orchestrator or another private feed. |
   | `UIPATH_CLIENT_SECRET` | Yes | External application secret. Same condition. |
   | `UIPATH_TENANT` | No | Tenant name |

5. **Let the build service comment on pull requests:** Project settings → Repositories → your repository → Security → **\<project\> Build Service (\<organization\>)** → **Contribute to pull requests**: Allow.
6. **Run it on pull requests:** Repos → Branches → `main` → Branch policies → **Build validation** → add this pipeline and set it to **Required**. A `pr:` trigger in YAML does nothing for Azure Repos; the branch policy starts the pipeline.

7. **Protect the pipeline file.** A pull request runs the YAML as the pull request has it, so a pull request that edits this file can make the check pass. Add a **Require a minimum number of reviewers** policy with a path filter on the file, or **Automatically included reviewers** for it.

For Windows-target projects, change `vmImage` to `windows-latest`. The scripts use `bash`, which Microsoft-hosted Windows agents also have.

## Things to know

- **Drafts fail the run.** Azure DevOps doesn't normally queue build validation for drafts; if a run is queued anyway, it fails instead of passing, so a draft never gets a green check without a review. Queue the run again, or push, after you publish the draft.
- **The build checks the merge result.** Azure DevOps builds the pull request merged into the target branch. The diff Claude reads is the pull request's own changes, taken from the merge commit's two parents, so no fetch or repository credential is needed. If the target branch changed the same lines, an inline comment can land a few lines off.
- **Project names with spaces** work: the REST calls use `System.TeamProjectId`.
- **Private feeds.** `uip login` runs in its own step, and Claude's step doesn't get the UiPath credentials. If Claude's `uip rpa validate` then can't reach the feed, map `UIPATH_CLIENT_ID` and `UIPATH_CLIENT_SECRET` into the review step too, and accept that Claude can then read them.
- **Cost and run time:** `--max-turns 60`, a 25-minute job timeout, and at most `MAX_INLINE_COMMENTS` (default 30) inline comments.

This pipeline hasn't been run end to end yet. The scripts pass a syntax check, and the merge gate was tested with every verdict case.

Shared best practices for agentic pipelines: [GitHub Actions agentic pipelines README](../../github-actions/agentic-pipelines/README.md#best-practices).
