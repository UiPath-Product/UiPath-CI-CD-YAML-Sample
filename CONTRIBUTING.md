# Contributing

Thank you for helping improve these samples for the UiPath community.

## How to contribute

1. **Issues** — Report unclear docs, broken YAML, or missing platform coverage. Describe your CI/CD platform and CLI version when relevant.
2. **Pull requests** — Keep changes focused on one improvement. Match the comment and naming style of existing samples.
3. **Secrets** — Never commit real Orchestrator URLs, tenant names, client IDs, or secrets. Use placeholders and document required variables in README or inline comments.

## What we look for

- Samples stay copy-paste friendly with clear setup steps.
- Pipelines use platform-native secret stores (GitHub Secrets, Azure DevOps secret variables, Jenkins credentials).
- YAML should parse cleanly. On Windows, run `.\scripts\verify-local.ps1` (PyYAML + optional [actionlint](https://github.com/rhysd/actionlint)) before opening a PR.

## License

By contributing, you agree that your contributions are licensed under the same terms as this repository (see [LICENSE](LICENSE)).
