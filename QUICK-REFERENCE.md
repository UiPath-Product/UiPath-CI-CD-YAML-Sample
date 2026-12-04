# Pipeline Examples - Quick Reference

## 📁 File Structure Overview

```
uipath-cicd-examples/
├── README.md                           # Comprehensive documentation
├── QUICK-REFERENCE.md                  # This file
├── SECURITY.md                         # Using secrets safely with samples
├── CONTRIBUTING.md                     # How to contribute improvements
├── TROUBLESHOOT-SAMPLES.md             # Troubleshoot samples: setup and details
├── github-actions/
│   ├── cli-simple.yml                 # GitHub Actions + CLI + Simple (Beginner)
│   ├── cli-multistage.yml             # GitHub Actions + CLI + Multistage (Production)
│   ├── troubleshoot-polling.yml       # Troubleshoot: every 15 min, one issue per problem
│   ├── troubleshoot-daily-summary.yml # Troubleshoot: once a day, one summary issue
│   └── troubleshoot-on-demand.yml     # Troubleshoot: on demand, one job
├── azure-devops/
│   ├── cli-simple.yml                 # Azure DevOps + CLI + Simple (Beginner)
│   ├── cli-multistage.yml             # Azure DevOps + CLI + Multistage (Production)
│   └── plugin-simple.yml              # Azure DevOps + Plugin + Simple (Easiest)
└── jenkins/
    ├── README.md                       # Jenkins-specific documentation
    ├── cli-simple.jenkinsfile          # Jenkins + CLI + Simple (Beginner)
    ├── cli-multistage.jenkinsfile      # Jenkins + CLI + Multistage (Production)
    └── plugin-simple.jenkinsfile       # Jenkins + Plugin + Simple (Easiest)
```

## 🎯 Which File Should I Use?

### Quick Decision Tree

```
Which CI/CD platform do you use?
├─ GitHub Actions
│  ├─ Want simplest setup (beginner-friendly)? 
│  │  └─ Use: github-actions/cli-simple.yml
│  ├─ Want production-ready with stages?
│  │  └─ Use: github-actions/cli-multistage.yml
│  └─ Want to find out automatically why a job failed? (see TROUBLESHOOT-SAMPLES.md)
│     ├─ Soon after each failure:  github-actions/troubleshoot-polling.yml
│     ├─ One summary a day:        github-actions/troubleshoot-daily-summary.yml
│     └─ One job, on demand:       github-actions/troubleshoot-on-demand.yml
│
├─ Azure DevOps
│  ├─ Want absolute easiest (no scripting)?
│  │  └─ Use: azure-devops/plugin-simple.yml
│  ├─ Want simple CLI-based?
│  │  └─ Use: azure-devops/cli-simple.yml
│  └─ Want production-ready with stages?
│     └─ Use: azure-devops/cli-multistage.yml
│
└─ Jenkins
   ├─ Want absolute easiest (no scripting)?
   │  └─ Use: jenkins/plugin-simple.jenkinsfile
   ├─ Want simple CLI-based?
   │  └─ Use: jenkins/cli-simple.jenkinsfile
   └─ Want production-ready with stages?
      └─ Use: jenkins/cli-multistage.jenkinsfile
```

## 📋 File Descriptions

### GitHub Actions Files

| File | Method | OS | Jobs | Best For |
|------|--------|----|----|----------|
| `cli-simple.yml` | CLI | Windows | 1 (All-in-one) | Beginners, dev/test, simplicity |
| `cli-multistage.yml` | CLI | Cross-platform (Linux) | 2 (Build → Deploy) | Production, approvals, cost savings |
| `troubleshoot-polling.yml` | uip CLI + Claude Code | Linux | 1 (Check → Investigate → Report) | Root cause soon after a failure |
| `troubleshoot-daily-summary.yml` | uip CLI + Claude Code | Linux | 1 (List → Group → Investigate → Summary) | Daily overview of failures |
| `troubleshoot-on-demand.yml` | uip CLI + Claude Code | Linux | 1 (Investigate one job) | Trying it out, one job on demand |

### Azure DevOps Files

| File | Method | OS | Stages | Best For |
|------|--------|----|----|----------|
| `plugin-simple.yml` | Plugin | Any | 1 (All-in-one) | Absolute beginners, no scripting |
| `cli-simple.yml` | CLI | Cross-platform (Bash) | 1 (All-in-one) | Quick setup, dev/test |
| `cli-multistage.yml` | CLI | Cross-platform (Bash) | 2 (Build → Deploy) | Production, approvals, environment gates |

### Jenkins Files

| File | Method | OS | Stages | Best For |
|------|--------|----|----|----------|
| `plugin-simple.jenkinsfile` | Plugin | Windows | 1 (All-in-one) | Absolute beginners, no scripting |
| `cli-simple.jenkinsfile` | CLI | Windows | 1 (All-in-one) | Quick setup, dev/test, simplicity |
| `cli-multistage.jenkinsfile` | CLI | Windows | 2 (Build → Deploy) | Production, stage visibility, manual approvals |

## 🔧 What's "CLI-Based" vs "Plugin-Based"?

### CLI-Based
- **Method:** Direct use of `uipcli` commands
- **Installation:** `dotnet tool install --global UiPath.CLI`
- **Pros:** 
  - ✅ Full control over every parameter
  - ✅ Latest CLI features immediately available
  - ✅ Works on any platform (GitHub, Azure DevOps, Jenkins, GitLab, etc.)
  - ✅ Easy to debug and customize
  - ✅ Cross-platform (Windows, Linux, macOS)
- **Cons:**
  - ❌ More YAML/script to write
  - ❌ Need to manage CLI installation

### Plugin-Based (Azure DevOps & Jenkins)
- **Method:** Pre-built tasks (e.g., `UiPathSolutionPack@6`, `UiPathInstallPlatform@6`)
- **Installation:** Install UiPath extension from marketplace
- **Pros:**
  - ✅ Less YAML to write
  - ✅ No scripting required
  - ✅ Automatic CLI management
  - ✅ Simpler for beginners
- **Cons:**
  - ❌ Plugin must be updated to get new CLI features
  - ❌ Less flexibility
  - ❌ Platform-specific (only Azure DevOps & Jenkins)

## 🚀 Quick Start

### For GitHub Actions

1. Choose your file from `github-actions/`
2. Copy to `.github/workflows/uipath-deploy.yml` in your repo
3. Add secrets in GitHub: Settings → Secrets and variables → Actions
   - `UIP_URL`
   - `UIP_TENANT`
   - `UIP_ORG`
   - `UIP_CLIENT_ID`
   - `UIP_CLIENT_SECRET`
4. Push to `main` branch

### For Azure DevOps

1. Choose your file from `azure-devops/`
2. Copy to your repo root as `azure-pipelines.yml`
3. Create new pipeline: Pipelines → New Pipeline → Existing YAML
4. Add pipeline variables (mark as secret):
   - `UIP_URL`
   - `UIP_TENANT`
   - `UIP_ORG`
   - `UIP_CLIENT_ID`
   - `UIP_CLIENT_SECRET`
5. Run the pipeline

### For Jenkins

1. Choose your file from `jenkins/`
2. Copy to your repo root as `Jenkinsfile`
3. Create credentials in Jenkins: Manage Jenkins → Credentials
   - Add Secret text: `uipath-client-id`
   - Add Secret text: `uipath-client-secret`
4. Create new Pipeline job pointing to your Jenkinsfile
5. Update environment variables in Jenkinsfile (UIP_URL, UIP_TENANT, UIP_ORG)
6. Run the pipeline

## 📊 Feature Comparison

| Feature | Simple Single Job | Multistage |
|---------|------------------|------------|
| Separate Build/Deploy | ❌ | ✅ |
| Artifact Passing | ❌ | ✅ |
| Environment Approvals | ❌ | ✅ (ADO only) |
| Setup Complexity | Low | Medium |
| Lines of YAML | ~70 | ~110-140 |
| Best for | Dev/Test | Production |

## 🔐 Optional: Package Signing

All pipelines support optional package signing. Uncomment these lines in the pack step:

```yaml
# --sign "path/to/cert.pfx" \
# --certificatePassword "${{ secrets.CERT_PASSWORD }}" \
# --timestamp "http://timestamp.digicert.com"
```

**Setup:**
1. Add `CERT_PASSWORD` secret
2. Store certificate securely (Azure Key Vault, GitHub Secrets, etc.)
3. Uncomment the signing parameters

## ❓ FAQ

### Q: Should I use CLI or Plugin files?
**A:** 
- **Plugin:** Absolute beginners, no scripting, easiest setup (Azure DevOps & Jenkins only)
- **CLI:** More control, cross-platform, latest features

### Q: When should I use multistage vs simple?
**A:** 
- **Simple:** Quick setup, dev/test environments, getting started
- **Multistage:** Production, separate build/upload and deploy stages, clearer logs

### Q: Can I use these with self-hosted runners/agents?
**A:** Yes! Just change:
- GitHub: `runs-on: [self-hosted, windows]`
- Azure DevOps: `pool: name: 'MyAgentPool'`

### Q: Do I need to modify the pipelines?
**A:** Minimal changes needed:
- ✅ Secrets/variables configuration (required)
- ✅ CLI version (optional, defaults to 25.10.11)
- ✅ Branch names (optional, defaults to `main`)
- ✅ Folder names (optional, defaults to `Shared`)

### Q: Where can I find more info?
**A:** 
- Full documentation: `README.md` in this folder
- UiPath CLI Docs: https://docs.uipath.com/cicd-integrations
- Community Forum: https://forum.uipath.com/

## 📞 Need Help?

1. Check the full `README.md` for detailed troubleshooting
2. Review the comments in each YAML file
3. Ask in UiPath Community Forum
4. Open an issue on GitHub

---

**Last Updated:** November 2025  
**CLI Version:** 25.10.11  
**Status:** Production Ready ✅

