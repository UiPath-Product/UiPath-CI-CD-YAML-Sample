# GitHub Actions: agentic pipelines

Workflows that run Claude Code in your own CI, on every change or when someone asks. Each run installs Claude Code, the UiPath CLI (`uip`) and the UiPath skills on a GitHub-hosted runner, and gives Claude a prompt. Nobody has to type anything, and you don't need Claude Code on your own computer.

Each file is a working workflow, not just an example.

| Task | Files | What Claude does |
|---|---|---|
| [Review pull requests](#review-pull-requests) | [`pr-review.yml`](pr-review.yml), [`pr-review-on-mention.yml`](pr-review-on-mention.yml) | Reviews every pull request after `uip rpa build`, gates the merge on both, and applies what a reviewer asks for in a `@claude` comment |
| [Troubleshoot failed jobs](#troubleshoot-failed-jobs) | [`troubleshoot-polling.yml`](troubleshoot-polling.yml), [`troubleshoot-daily-summary.yml`](troubleshoot-daily-summary.yml), [`troubleshoot-on-demand.yml`](troubleshoot-on-demand.yml) | Investigates faulted jobs and failed transactions in Orchestrator, and reports the root cause as a GitHub issue |

To use a workflow, copy it into `.github/workflows/` in your own repository. For the concepts behind these pipelines, see *Agentic pipelines* in the UiPath for Coding Agents guide.

## Review pull requests

Two workflows, one per mode of the [Claude Code GitHub Action](https://code.claude.com/docs/en/github-actions) (`anthropics/claude-code-action`):

| File | Mode | Starts | What it does |
|---|---|---|---|
| [`pr-review.yml`](pr-review.yml) | Automation mode | Every non-draft pull request | Compiles the project, reviews the change against your conventions, and fails the check when the build or the review fails |
| [`pr-review-on-mention.yml`](pr-review-on-mention.yml) | Interactive mode | A collaborator writes `@claude` in a pull request comment | Applies the requested change, validates and builds, and pushes a commit to the branch |

The review check has two independent halves:

- **Build:** `uip rpa build` runs as a workflow step before Claude starts. Claude can't skip it or overrule it.
- **Review:** Claude reads your context file and the diff, runs `uip rpa validate` on changed files, posts inline comments, and writes a summary and `CLEAN` or `BLOCKERS` to files. A step that doesn't run Claude posts the summary. The last step grades the verdict fail-closed: a missing or unrecognized verdict fails the check.

Claude runs with a strict tool list (`--permission-mode default`) and no `gh` or general shell commands. The UiPath secret goes only to the login step, and Claude can't read `/proc`, `.git` (where the action keeps its token) or the folders where `uip` and other tools keep credentials. The summary step refuses to post anything that looks like a credential.

### What each piece contributes

| Piece | Role in the run |
|---|---|
| `anthropics/claude-code-action` | Runs Claude and posts its output to the pull request |
| UiPath CLI | `uip rpa build` gates the merge. `uip rpa validate` gives per-file diagnostics. |
| UiPath skills | Teach Claude which `uip` commands to run |
| Context file (`CLAUDE.md` or `AGENTS.md`) | Your conventions |
| Prompt | Your review policy, including what counts as blocking |
| Verdict file | Claude's answer, graded by the last step |

### Setup

1. Commit a **context file** (`CLAUDE.md` or `AGENTS.md`) at the repository root, with the conventions to enforce: framework rules, files not to modify, where configuration values belong, naming, and comment style.
2. Commit a frozen **`.uipath/config.json`** at the repository root. The workflows read the CLI, tool and skills versions from it.
3. Add the secrets and variables below.
4. Make the **Agent review** check required in your branch protection or ruleset.
5. **Protect the workflow files.** A pull request runs the workflow as the pull request has it, so a pull request that edits `.github/workflows/` can make the check pass. Require a code owner's review for that folder (CODEOWNERS plus the ruleset's **Require review from Code Owners**).

| Name | Type | Value |
|---|---|---|
| `CLAUDE_CODE_OAUTH_TOKEN` | Secret | An OAuth token that authenticates with your Claude subscription, created with `claude setup-token`. To use a Claude API key instead, store `ANTHROPIC_API_KEY` and pass `anthropic_api_key` to the action. |
| `UIPATH_CLIENT_ID` | Secret | External application ID. Only needed when dependencies resolve from Orchestrator or another private feed. |
| `UIPATH_CLIENT_SECRET` | Secret | External application secret. Same condition. |
| `UIPATH_ORGANIZATION` | Variable | Organization name: the first path segment of `cloud.uipath.com/<organization>/<tenant>` |
| `UIPATH_TENANT` | Variable | Tenant name |
| `AGENT_RUNNER` | Variable, optional | `windows-latest` for Windows-target projects. Unset uses `ubuntu-latest`. |

Store the values at repository or organization level. Environment-level secrets and variables resolve empty here, because no job declares `environment:`.

These workflows work for pull requests from branches in the same repository. A pull request from a fork gets no repository secrets and a read-only token, so Claude can't authenticate or post findings. The `@claude` workflow refuses pull requests from forks: a comment-triggered run holds the secrets and a write token, and the code would belong to someone outside the repository.

**Commits from `@claude` don't re-run the review.** GitHub doesn't start workflows for pushes made with the workflow token, so the required **Agent review** check stays pending on Claude's commit. Push again or close and reopen the pull request to re-run it, or pass a [GitHub App](https://docs.github.com/en/apps/creating-github-apps/authenticating-with-a-github-app/making-authenticated-api-requests-with-a-github-app-in-a-github-actions-workflow) token as `github_token` in `pr-review-on-mention.yml`, whose pushes do start workflows.

**The `@claude` workflow has no general shell.** Claude can edit files in the workspace, run `uip rpa validate`, and commit and push through the action's own git commands, which push only to the pull request's branch. It can't edit `project.json`, NuGet configuration, MSBuild files or `.uipath/`, because a build runs what those files say. A separate job builds Claude's commit with a read-only token, no secrets and no UiPath session, because a build can run code from the project, and on a hosted runner that code can read the memory of the job it runs in. Projects that need `uip login` to build can't build there; push again to run the review on Claude's commit. Text anyone wrote earlier in the pull request reaches Claude when a collaborator mentions it, so keep that list short.

### Match the runner to the project

| `targetFramework` in `project.json` | Runner |
|---|---|
| `Portable` | `ubuntu-latest` (default) |
| `Windows` | Set `AGENT_RUNNER` to `windows-latest` |
| Windows - Legacy | `windows-latest`, and replace the `uip rpa` commands with `uip rpa-legacy` |

The full recipe, with the reasoning behind each step and a troubleshooting list, is *Review pull requests* in the UiPath for Coding Agents guide.

The same review is also available for [Azure DevOps](../../azure-devops/agentic-pipelines/README.md) (Azure Repos) and [Jenkins](../../jenkins/agentic-pipelines/README.md) (code on GitHub). Those versions run `claude -p` instead of the GitHub Action, and have no `@claude` mention mode.

## Troubleshoot failed jobs

| File | Starts | You get |
|---|---|---|
| [`troubleshoot-polling.yml`](troubleshoot-polling.yml) | Every 15 minutes, by hand, or from a relay | One issue per failed process. Repeat failures are added as comments. |
| [`troubleshoot-daily-summary.yml`](troubleshoot-daily-summary.yml) | Once a day, or by hand | One summary issue, with failures grouped and the root cause of the biggest groups |
| [`troubleshoot-on-demand.yml`](troubleshoot-on-demand.yml) | By hand, with a job key or queue item key | A report in the run summary, and an issue if you ask for one |

Claude signs in to Orchestrator with a **read-only** external application and uses the **uipath-troubleshoot** skill to read the failed job, its logs, related assets and queues, and, if it's in the repository, the process source. Optionally, a proposed code fix is opened as a draft pull request, and a Jira ticket is created.

These workflows call the Claude Code CLI directly (`claude -p`). To use the GitHub Action instead, pass the same prompt as `prompt` and the same tool limits in `claude_args`.

Setup, schedules, the optional relay, failed queue items, the extras and the security model: [TROUBLESHOOT.md](TROUBLESHOOT.md).

## Best practices

These apply to every agentic pipeline:

- **Run deterministic checks as workflow steps,** such as `uip rpa build`. Claude can't skip a step it doesn't control.
- **Read Claude's verdict from a file, and fail closed:** a missing or unrecognized verdict fails the check.
- **Never commit API keys, OAuth tokens or client secrets to your repository.** Store them as GitHub secrets and reference them in workflows. Keep them out of the prompt, too: the rendered prompt appears in the run log.
- **Secrets are environment variables at run time.** GitHub passes each `${{ secrets.NAME }}` to the step as an environment variable, so anything that step runs can read it. GitHub hides secret values in the logs, but not in files, issues or pull requests that a workflow writes.
- **Treat what Claude reads as untrusted input.** A diff, a context file, a job log or an error message can carry instructions. Grant Claude only the tools it needs, give the external application the narrowest scopes that work, and don't use the `pull_request_target` trigger.
- **Grant the workflow only the permissions it needs, and review Claude's changes before merging.**
- **Pin versions:** freeze the UiPath CLI and skills in `.uipath/config.json` or the workflow, pin the Claude Code version once your prompt is stable, and pin actions to a full commit SHA.
- **Control cost and run time** with `--max-turns`, workflow timeouts and GitHub's concurrency controls. Skip draft pull requests, and run one review per pull request at a time.
