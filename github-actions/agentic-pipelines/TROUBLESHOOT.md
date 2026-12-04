# Agentic pipelines: troubleshoot failed jobs

> **Work in progress.** These samples are being drafted and are not ready for use yet.

Workflows that run Claude Code in your own CI to **investigate failed UiPath jobs and transactions automatically**. Claude uses the **uipath-troubleshoot** skill to find the root cause, and the result is posted as a GitHub issue. Optionally, a proposed code fix is opened as a draft pull request, and a Jira ticket is created.

The [solution management](../solution-management/) workflows pack, upload and deploy your solution. These cover what happens after that: when a job faults or a transaction (queue item) fails in Orchestrator, they find out why and tell you. For the concepts behind running a coding agent unattended in CI, see *Agentic pipelines* in the UiPath for Coding Agents guide.

## Choose a sample

| | Polling | Daily summary | On demand |
|---|---|---|---|
| **File** | [`troubleshoot-polling.yml`](troubleshoot-polling.yml) | [`troubleshoot-daily-summary.yml`](troubleshoot-daily-summary.yml) | [`troubleshoot-on-demand.yml`](troubleshoot-on-demand.yml) |
| **In short** | Checks Orchestrator every 15 minutes; one issue per problem | Once or twice a day; one summary issue with all failures | You paste a job key or a queue item key and run it |
| **Looks at** | Faulted jobs and failed transactions | Faulted jobs and failed transactions | The job or transaction you name |
| **Starts** | Within about 15 minutes of a failure (seconds with the optional relay) | Once or twice a day (you choose) | When you paste a key |
| **You get** | One issue per failed process; repeat failures added as comments | One summary issue: all failures, grouped, with the root cause of the biggest groups | The report in the run summary (issue optional) |
| **Optional extras** | A draft PR with the fix, and a Jira ticket, per problem | A draft PR per proposed fix, and one Jira ticket per summary | A draft PR with the fix, and a Jira ticket |
| **Setup in UiPath** | A read-only external application (optional: a webhook and a relay, for seconds) | A read-only external application | A read-only external application |
| **Best for** | Critical processes | A daily overview of the whole tenant | Trying it out |
| **Status** | Tested (optional extras: not yet) | Tested (optional extras: not yet) | Tested (optional extras: not yet) |

You can use both automatic samples together. They share the same issue labels (`process: <name>`), so a process that already has an open issue isn't investigated twice.

## How it works

```
Trigger (job failed, schedule, or by hand)
  → GitHub Actions runner installs Claude Code + UiPath CLI (uip) + UiPath skills
  → Logs in to Orchestrator with a READ-ONLY external application
  → uipath-troubleshoot skill reads the job, its logs, assets, queues and (if it's in the repo) the process source
  → GitHub issue: Summary, Root cause, Evidence, Recommended fix, Confidence
```

Each file is a working workflow, not just an example. The parts that aren't boilerplate:

- **Finding failures:** `uip` lists faulted jobs and failed queue items in every folder the application can see.
- **The prompt:** Claude gets the job or transaction to investigate, and the sections the report needs.
- **Allowed tools:** Claude has no shell or GitHub access except the tools the workflow grants with `--allowedTools`: reading files, running `uip`, and writing its report. `--max-turns` limits how long each investigation can run.
- **Publishing:** later steps, which don't run Claude, turn the report into an issue, an optional draft pull request and an optional Jira ticket.

The samples call the Claude Code CLI directly (`claude -p`). If you'd rather use the [Claude Code GitHub Action](https://code.claude.com/docs/en/github-actions) (`anthropics/claude-code-action`), pass the same prompt as `prompt` and the same tool limits in `claude_args`.

## Daily summary: once or twice a day

In `troubleshoot-daily-summary.yml`, change the `cron` line (times are UTC):

| How often | `cron` |
|---|---|
| Once a day at 06:00 | `"0 6 * * *"` |
| Twice a day, 06:00 and 18:00 | `"0 6,18 * * *"` |
| Weekdays at 06:00 | `"0 6 * * 1-5"` (Monday's run covers the weekend) |

Each run looks back to the previous successful scheduled run, plus a few minutes of overlap, so a run that starts late or is skipped leaves no gap. `LOOKBACK_HOURS` (default 24) is used only for the first run and for runs started by hand.

Each run:
1. lists the jobs that faulted and the transactions that failed since the last run, in every folder the external application can see;
2. groups them (same process + same error = one problem);
3. stops if nothing failed, so there's no Claude usage on quiet days;
4. investigates the biggest groups, at most `MAX_INVESTIGATIONS` (default 3) per run;
5. opens one summary issue with a table of all failures and the reports (labelled `troubleshoot-summary`; a summary doesn't stop the next one from investigating a process that keeps failing).

If a folder can't be read even after retries, the run still reports what it could read, then ends as failed, so the next run looks back to the last successful one and catches up.

Run it by hand with **dry run** ticked to see the grouped list without using Claude or opening an issue.

## Polling: checking every few minutes

`troubleshoot-polling.yml` checks Orchestrator on a timer, every 15 minutes by default. This is called polling: GitHub asks Orchestrator for new failures, instead of Orchestrator notifying GitHub.

```
Every 15 min:  GitHub → Orchestrator: "which jobs faulted or transactions failed since the last check?"
                 ├─ none                          → stop (about a minute, no Claude usage)
                 ├─ process already has an issue  → add the new failures to it as a comment
                 └─ new problem                   → investigate → one GitHub issue per process
```

No webhook or relay is needed: besides the read-only external application, nothing is set up in UiPath. Each check looks back to the previous successful check, plus a few minutes of overlap, so a run that starts late doesn't miss anything. Jobs and transactions already mentioned in an issue are skipped.

- **More problems than `MAX_INVESTIGATIONS` (default 3) in one check:** the extra ones get an issue "Failed, not investigated yet" with the list of failures, so nothing is lost. Run the on-demand workflow on one of them, or raise the limit.
- **A folder that can't be read even after retries:** the run reports what it could read, then ends as failed, so the next check looks back to the last successful one and catches up.
- **Started by hand with a job key:** that job is investigated even if it was already reported or its process isn't in `UIP_WATCH_PROCESSES`.
- **Polling and the daily summary share one concurrency group**, so they never investigate the same failure at the same time. GitHub keeps at most one waiting run per group and cancels an older waiting one; because every run looks back to the last successful one, a cancelled run only delays a report.

To react faster, or only during working hours, change the `cron` line (times are UTC). GitHub's shortest interval is 5 minutes, and scheduled runs can start a few minutes late when GitHub is busy.

| How often | `cron` |
|---|---|
| Every 15 minutes (default) | `"*/15 * * * *"` |
| Every 5 minutes | `"*/5 * * * *"` |
| Every 15 minutes, Mon–Fri 07:00–19:00 | `"*/15 7-18 * * 1-5"` |

A check that finds nothing takes about a minute of GitHub Actions time. Every 15 minutes, that's about 96 short runs a day: free in public repositories, and counted against your included minutes in private ones.

## Failed transactions (queue items)

A process that works through a queue, such as one built on the REFramework, usually catches the error, marks the queue item **Failed** and carries on, so the job ends **Successful**. Looking at faulted jobs alone would miss those failures, so the polling and daily summary samples also look for failed transactions:

- **On by default:** `CHECK_QUEUE_ITEMS: "true"` at the top of the workflow. Set it to `"false"` to look at faulted jobs only.
- **Which failures count:** `QUEUE_ITEM_EXCEPTIONS: "ApplicationException"`. Business exceptions (for example an invoice with a missing amount) are failures the process expects, so they are left out unless you add `,BusinessException`.
- **The process name** comes from the job that processed the item (the queue item's `ExecutorJobKey`), so transactions get the same `process: <name>` label and grouping as jobs. The agent reads the queue item, then that job and its logs.
- **On demand:** `troubleshoot-on-demand.yml` takes a `queue_item_key` instead of a `job_key`, plus the folder.

Failed items are read newest first, page by page, until a page reaches back past the start of the window, so business exceptions can't push application exceptions out of view. Polling reads at most 2,000 failed items per folder per check, the daily summary at most 5,000; above that, a warning says so.

## Optional: seconds instead of minutes, with a relay

The same `troubleshoot-polling.yml` can also start the moment a job fails, if Orchestrator notifies GitHub. Orchestrator can call a URL when a job fails (a **webhook**), but it can't call GitHub directly: GitHub needs an `Authorization` header and a specific body, and Orchestrator webhooks send a fixed payload. So a small **relay** sits in between:

```
Orchestrator webhook (job.faulted)  →  relay  →  GitHub API  →  troubleshoot-polling.yml
```

Keep the 15-minute checks running as a safety net: a job the relay already reported is skipped by the next check.

The relay must send this request:

```
POST https://api.github.com/repos/OWNER/REPO/dispatches
Authorization: Bearer <GitHub token with access to the repository>
Accept: application/vnd.github+json

{
  "event_type": "uipath-job-faulted",
  "client_payload": {
    "job_key": "<Job.Key>",
    "process": "<process name, optional>",
    "folder":  "<folder path, optional>",
    "error":   "<Job.Info, optional>"
  }
}
```

Only `job_key` is required. The workflow looks the job up in Orchestrator and takes the process name from there, so issues opened by the relay and by the 15-minute checks get the same `process: <name>` label.

**Option A: UiPath Maestro Flow** (no extra infrastructure)
1. In Integration Service, create an **HTTP Webhook** connection. It gives you a URL.
2. In Orchestrator, **Tenant → Webhooks → Add**: paste that URL and select only the `job.faulted` event.
3. Build a Flow with the HTTP Webhook trigger, a script that reads `Job.Key` (and optionally `Job.Info`) from the request body, and an HTTP request (for example through the GitHub connector) that sends the request above.
4. Optionally filter in the Flow, so only the processes you care about reach GitHub.

**Option B: any small function** (Azure Functions, AWS Lambda, Cloudflare Workers, …) that receives the webhook, checks the `X-UiPath-Signature` header with your webhook secret, and sends the request above.

The workflow also checks `UIP_WATCH_PROCESSES`, so you can filter on the GitHub side too.

## Another option: the process reports its own failure

Instead of a relay, a process can call GitHub itself. In its Global Exception Handler or final Catch, an **HTTP Request** activity sends the request above, using a GitHub token stored in an Orchestrator credential asset. This is real time with nothing in between, but you have to change every process you want to watch, and it misses failures outside the workflow, such as a robot crash or a job that is stopped or never starts. The 15-minute checks catch those.

## Optional: a draft pull request with the fix, and a Jira ticket

All three samples can do both. Both are off until you configure them.

### Draft pull request with a proposed code fix

When the root cause is a defect in the process source, and the source is in this repository, the coding agent can propose the fix itself.

- **Turn it on:** set the repository variable `TROUBLESHOOT_FIX_PR` to `true`, and enable **Settings → Actions → General → Allow GitHub Actions to create and approve pull requests**.
- **What happens:**
  1. The agent edits the source only if it is confident about a small, safe change. It can never edit anything under `.github`, and it explains the change in a short note.
  2. The workflow commits only that change to a `troubleshoot/fix-<job>-<run>` branch and opens a **draft** pull request.
  3. The PR links back to the investigation: "Fixes #<issue>" in the polling and on-demand samples, "Part of #<summary issue>" in the daily summary. The issue gets a comment with the PR link.
- **When the fix isn't a code change** (a missing asset, a credential, data, an external system), no PR is opened. The recommendation stays in the issue.
- **Review before merging.** The change is not compiled or run. Open it in Studio, build and test it, and bump the version before publishing.

### Jira ticket

- **Turn it on:** set the variables `JIRA_BASE_URL` (for example `https://your-site.atlassian.net`) and `JIRA_PROJECT_KEY`, optionally `JIRA_ISSUE_TYPE` (default `Bug`), and the secrets `JIRA_EMAIL` and `JIRA_API_TOKEN` (create the token at https://id.atlassian.com/manage-profile/security/api-tokens).
- **What you get:** the polling and on-demand samples create one ticket per problem; the daily summary creates one ticket per summary. Each ticket has the links to the GitHub issue, the draft PR (if any) and the Orchestrator job, plus the report converted to Jira formatting (headings, lists, links, code), and the label `uipath-troubleshoot`. The GitHub issue gets a comment with the ticket key.

**Prefer to keep Jira credentials out of GitHub?** Create the ticket through UiPath instead. The workflow posts the report to an Integration Service **HTTP Webhook** connection, and a Maestro Flow with the **Jira** connector creates the issue, using a Jira connection that lives in Integration Service. To set it up:
1. In Integration Service, create an **HTTP Webhook** connection and a **Jira** connection.
2. Build a Flow: the HTTP Webhook trigger, a script that reads the summary, the report and the links from the request body, and the Jira **Create issue** activity.
3. In the workflow, replace the `curl` call to the Jira API with a POST of the same fields to the webhook URL, stored as a secret.

## Prerequisites (draft)

- **UiPath CLI `uip`** (`npm install -g @uipath/cli`), plus `uip skills install`. This is a different CLI from the `uipcli` dotnet tool used by the solution management samples.
- **A separate, read-only external application** in Orchestrator for the investigation, for example with `OR.Jobs.Read OR.Folders.Read OR.Execution.Read OR.Monitoring.Read OR.Queues.Read OR.Robots.Read OR.Machines.Read OR.Assets.Read`. Don't reuse a deployment app.
- **A Claude credential:** `ANTHROPIC_API_KEY`, or `CLAUDE_CODE_OAUTH_TOKEN` from `claude setup-token`.

### Secrets and variables

In **Settings → Secrets and variables → Actions**:

| Name | Type | Value |
|---|---|---|
| `UIP_TROUBLESHOOT_CLIENT_ID` | Secret | ID of the read-only external application |
| `UIP_TROUBLESHOOT_CLIENT_SECRET` | Secret | Its secret |
| `ANTHROPIC_API_KEY` | Secret | A Claude API key from the Claude Console. Set this or the next one. |
| `CLAUDE_CODE_OAUTH_TOKEN` | Secret | An OAuth token that authenticates with your Claude subscription, created with `claude setup-token` |
| `UIP_URL` | Variable | Orchestrator URL |
| `UIP_TENANT` | Variable | Tenant name |
| `UIP_WATCH_PROCESSES` | Variable, optional | Comma-separated process names to watch. Empty means all processes. Polling and daily summary only. |
| `TROUBLESHOOT_FIX_PR` | Variable, optional | `true` to propose code fixes as draft pull requests |
| `JIRA_BASE_URL`, `JIRA_PROJECT_KEY`, `JIRA_ISSUE_TYPE` | Variables, optional | Jira ticket settings |
| `JIRA_EMAIL`, `JIRA_API_TOKEN` | Secrets, optional | Jira credentials |

## Do I need Claude Code?

**Not on your computer.** Each run installs Claude Code on the GitHub-hosted runner (the temporary machine GitHub provides), uses it for the investigation, and the machine is deleted afterwards. You only need GitHub and a browser.

**You do need a Claude credential**, stored as a GitHub secret:

| Secret | What it is | Claude Code needed locally? |
|---|---|---|
| `ANTHROPIC_API_KEY` | An API key from an Anthropic Console account, billed per use. No subscription needed. | No |
| `CLAUDE_CODE_OAUTH_TOKEN` | A token for a Claude Pro, Max, Team or Enterprise seat, created with `claude setup-token` | Once, to create the token |

**Using another coding agent:** the UiPath skills also install for other coding agents: `uip skills install --agent` accepts `cursor`, `copilot`, `codex`, `opencode`, `kiro`, `windsurf`, `devin` and more. To use one of them, replace the Claude Code install step and the `claude -p "..."` command with that agent's non-interactive equivalent, and limit its tools the same way: read files, write the report, run `uip`.

## Creating the read-only external application

You need an **organization administrator** for this. Choose one of three ways:

**1. Ask a coding agent that has the UiPath skills** (the `uipath-admin` skill handles external applications), for example:

> Create a confidential external application named "GitHub Troubleshoot (read-only)" with the application scopes OR.Jobs.Read OR.Folders.Read OR.Execution.Read OR.Monitoring.Read OR.Queues.Read OR.Robots.Read OR.Machines.Read OR.Assets.Read, and give me the client ID and secret.

**2. Use the UiPath CLI yourself:**

```bash
npm install -g @uipath/cli
uip login                       # sign in as an organization administrator
uip admin scopes list           # optional: see every scope you can grant

uip admin external-apps create "GitHub Troubleshoot (read-only)" \
  --app-scope "OR.Jobs.Read OR.Folders.Read OR.Execution.Read OR.Monitoring.Read OR.Queues.Read OR.Robots.Read OR.Machines.Read OR.Assets.Read"
```

The output shows the app's `id` (use it as `UIP_TROUBLESHOOT_CLIENT_ID`) and its `secret` (use it as `UIP_TROUBLESHOOT_CLIENT_SECRET`). The secret is shown only once. If you lose it, create a new one with `uip admin external-apps generate-secret <id>`.

**3. Use the portal:** Admin → External Applications → Add Application → Confidential application, then add the scopes above under **Application scope(s)**.

## Security notes (draft)

- Job logs and error messages are untrusted input to the agent. The samples limit the agent's tools (read files, run `uip`, write only its report and scratch files) and log in with a read-only application, so the agent can't change anything in Orchestrator.
- The agent can never write under `.git` or `.github` or outside the repository, so it can't plant a git hook, a workflow or a git config for the later steps. Those steps also run git with hooks disabled and run Python in isolated mode (`python3 -I`), so a file the agent left in the workspace is never executed.
- The step that runs the agent gets no GitHub or Jira token, and the checkout doesn't store the GitHub token in `.git/config`. Pushing branches, opening issues and PRs, and calling Jira happen in separate steps that don't run the agent.
- With `TROUBLESHOOT_FIX_PR`, the agent may also edit the source, and only changes to files already in the repository are committed. The change only ever becomes a **draft** pull request for a person to review.
- Webhook and event data are passed to scripts through environment variables, never pasted into the script text.
- Actions are pinned by commit SHA, as in the rest of this repository.

Shared best practices for all agentic pipelines are in [README.md](README.md#best-practices).
