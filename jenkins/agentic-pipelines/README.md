# Jenkins: agentic pipelines

Pipelines that run Claude Code in your own CI. Each run installs Claude Code, the UiPath CLI (`uip`) and the UiPath skills on the agent, and gives Claude a prompt with `claude -p`.

| File | Starts | What it does |
|---|---|---|
| [`pr-review.jenkinsfile`](pr-review.jenkinsfile) | Every pull request, through a multibranch pipeline | Builds the project with `uip rpa build`, has Claude review the change, posts the findings on the pull request, and fails the build on a failed build or blocking findings |

This is the Jenkins version of the [GitHub Actions pull request review](../../github-actions/agentic-pipelines/README.md#review-pull-requests), for code hosted on **GitHub**. Jenkins posts comments through the code host's API, so a repository on Bitbucket or GitLab needs a different Post findings stage. It has no `@claude` mention pipeline: that needs a webhook or comment-trigger plugin.

## How the review works

The check has two independent halves:

- **Build:** `uip rpa build` runs as its own stage before Claude starts, and its outcome is saved to a file. Claude can't skip it or overrule it.
- **Review:** Claude reads your context file, the diff and the build log, runs `uip rpa validate` on changed files, and writes three files under `review/`:
  - `summary.md`: verdict, blocking issues, then minor notes
  - `comments.json`: findings tied to a file and line
  - `verdict.txt`: `CLEAN` or `BLOCKERS`

A separate stage posts the summary with `gh pr comment` and each finding as an inline review comment with `gh api`. The last stage fails the build if `uip rpa build` failed, or if the verdict is `BLOCKERS`, missing or unrecognized. The GitHub Branch Source plugin reports the result to the pull request as a status check.

Claude never gets the GitHub token. Only the Check and Post findings stages have it, and they send Claude's text as data. Claude loads no settings or hooks from the repository (`--setting-sources user`), can't read `/proc` or the folders where `uip`, `gh` and other tools keep credentials, and can write only under `review/`. Before posting, the pipeline refuses to publish anything that looks like a credential (a `sk-ant-` key or token, or a JWT).

## Requirements

- A Linux agent labelled `linux` with **Node.js 22**, the **.NET 8 SDK**, `git`, `jq` and the **GitHub CLI** (`gh`).
- The **GitHub Branch Source** plugin. The `disableConcurrentBuilds(abortPrevious: true)` option needs a recent Pipeline plugin.
- The pipeline installs `uip` and Claude Code into `.tools/` in the workspace, so the agent needs no admin rights.

## Setup

1. **Copy the file** into your repository, for example as `Jenkinsfile.review`.
2. **Commit a context file** (`CLAUDE.md` or `AGENTS.md`) and a frozen **`.uipath/config.json`** at the repository root.
3. **Create a Multibranch Pipeline job** with a GitHub branch source. Set **Script Path** to the file and enable **Discover pull requests from origin**.
4. **Add the credentials** in Manage Jenkins → Credentials, all as **Secret text**:

   | ID | Value |
   |---|---|
   | `claude-code-oauth-token` | An OAuth token that authenticates with your Claude subscription, created with `claude setup-token`. To use a Claude API key instead, store it as `anthropic-api-key` and change the Review stage's `withCredentials` block to set `ANTHROPIC_API_KEY`. |
   | `github-token` | A GitHub token with **Pull requests: read and write** on the repository |
   | `uipath-client-id`, `uipath-client-secret` | External application ID and secret. Only when dependencies resolve from Orchestrator or another private feed; also set `UIPATH_LOGIN` to `'true'`. |

5. **Set `UIPATH_TENANT`** in the `environment { }` block.
6. **Make the Jenkins status check required** in your GitHub branch protection or ruleset.
7. **Protect the Jenkinsfile.** Jenkins runs the Jenkinsfile from a pull request when it trusts the author, so a pull request that edits it can make the check pass. Keep **Trust** in the branch source at *From users with Admin or Write permission* or stricter, and require a code owner's review for the file (CODEOWNERS plus the ruleset's **Require review from Code Owners**).

## Things to know

- **Drafts fail the build.** The Check stage asks GitHub whether the pull request is a draft and fails, so a draft never gets a green status without a review. It also fails when it can't get an answer. Run the build again, or push, after you mark it ready for review.
- **The review is pinned to the built revision.** The Check stage confirms the pull request head is the commit this build checked out, and stops if someone pushed in between. The diff comes from the GitHub compare API, so the agent needs no git credential.
- **Each run starts clean.** Jenkins reuses workspaces, so `review/` is deleted before every review; an earlier run's verdict is never graded.
- **Only pull requests are reviewed.** Every stage uses `when { changeRequest() }`, so branch builds do nothing.
- **The build checks the merge result,** if your branch source merges pull requests with the target branch, which is the default. The diff Claude reads is the pull request's own changes. If the target branch changed the same lines, an inline comment can be rejected or land a few lines off.
- **Private feeds.** `uip login` runs inside its own `withCredentials` block, and Claude's stage doesn't get the UiPath credentials. If Claude's own `uip rpa build` or `uip rpa validate` then can't reach the feed, add the UiPath credentials to the Review stage too, and accept that Claude can then read them.
- **Secrets** are bound only inside `withCredentials`, and every `sh` step is single-quoted, so Groovy never interpolates a secret. This is the same pattern as the [solution management](../solution-management/README.md#credentials) samples.
- **Cost and run time:** `--max-turns 60`, a 25-minute timeout, at most `MAX_INLINE_COMMENTS` (default 30) inline comments, and a new push cancels the review it supersedes.

This pipeline hasn't been run end to end yet. The shell scripts pass a syntax check and the merge gate was tested with every verdict case, but the Groovy itself hasn't been checked by Jenkins.

Shared best practices for agentic pipelines: [GitHub Actions agentic pipelines README](../../github-actions/agentic-pipelines/README.md#best-practices).
