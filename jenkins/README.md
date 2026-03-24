# Jenkins Pipeline Examples

Ready-to-use Jenkinsfiles for deploying UiPath solutions using UiPath CLI.

## 📋 Available Pipelines

| File | Method | Architecture | Best For |
|------|--------|--------------|----------|
| `plugin-simple.jenkinsfile` | Plugin | Single Stage | Absolute beginners, no scripting |
| `cli-simple.jenkinsfile` | CLI | Single Stage | Quick setup, dev/test |
| `cli-multistage.jenkinsfile` | CLI | Multi-Stage (5 stages) | Production, manual approvals |

## 🚀 Quick Start

### 1. Prerequisites

#### Jenkins Setup
- Jenkins 2.x or higher
- Pipeline plugin installed
- Windows and/or Linux agents configured

#### Agent Requirements
- **.NET 8 SDK** installed on the agent
  - Windows: Download from https://dotnet.microsoft.com/download/dotnet/8.0
  - Linux: `sudo apt install dotnet-sdk-8.0` (Ubuntu/Debian)
- Sufficient permissions to install global .NET tools

### 2. Configure Credentials

Add these credentials in Jenkins:

1. Go to **Manage Jenkins → Credentials → System → Global credentials**

2. Add **Secret text** for each:
   - **ID:** `uipath-client-id`
     - **Value:** Your Orchestrator Client ID
   - **ID:** `uipath-client-secret`
     - **Value:** Your Orchestrator Client Secret

The **CLI** samples (`cli-simple.jenkinsfile`, `cli-multistage.jenkinsfile`) load these only inside **`withCredentials`** for upload/deploy steps—not via `environment { credentials() }`—to align with safer masking and scripting practices.

**Optional for signing:**
   - **ID:** `uipath-cert-password`
     - **Value:** Certificate password

### 3. Create Pipeline Job

1. **New Item → Pipeline**
2. **Name:** `UiPath-Deploy`
3. **Pipeline → Definition:** Pipeline script from SCM
4. **SCM:** Git
5. **Repository URL:** Your repo URL
6. **Script Path:** `Jenkinsfile` (or specific path to .jenkinsfile)
7. **Save**

### 4. Update Environment Variables

Edit the chosen Jenkinsfile and update these values:

```groovy
environment {
    UIP_URL = 'https://cloud.uipath.com/'  // Your Orchestrator URL
    UIP_TENANT = 'DefaultTenant'            // Your tenant name
    UIP_ORG = 'YourOrganization'           // Your organization name
}
```

### 5. Run the Pipeline

Click **Build Now** in your Jenkins job.

## 📝 Jenkinsfile Details

### Plugin Simple (Easiest!)

**File:** `plugin-simple.jenkinsfile`

```groovy
// Uses UiPath plugin tasks - no scripting required
stages {
    stage('Build & Deploy') {
        steps {
            UiPathInstallPlatform()
            UiPathPack()
            UiPathUpload()
            UiPathDeploy()
        }
    }
}
```

**Best for:**
- ✅ Absolute beginners
- ✅ No scripting knowledge needed
- ✅ Quickest setup

### CLI Simple

**File:** `cli-simple.jenkinsfile`

```groovy
// All steps in one stage using CLI commands
stages {
    stage('Build & Deploy') {
        steps {
            // Install CLI, pack, upload, deploy
        }
    }
}
```

**Best for:**
- ✅ Quick setup and testing
- ✅ Development environments
- ✅ More control than plugin

### CLI Multistage (Production-Ready)

**File:** `cli-multistage.jenkinsfile`

```groovy
stages {
    stage('Setup') { }
    stage('Build & Pack') { }
    stage('Upload to Orchestrator') { }
    stage('Deploy Solution') { }
}
```

**Best for:**
- ✅ Production deployments
- ✅ Artifact archiving
- ✅ Stage-by-stage visibility
- ✅ Manual approval gates

## 🔧 Customization

### Change Agent Label

Update the agent label to match your Jenkins setup:

```groovy
agent {
    label 'windows'  // Change to your label: 'windows-prod', 'linux-build', etc.
}
```

### Add Manual Approval

Add an `input` step between stages:

```groovy
stage('Approval Gate') {
    steps {
        input message: 'Deploy to production?', ok: 'Deploy'
    }
}

stage('Deploy Solution') {
    // ... deployment steps
}
```

### Use Jenkins Parameters

Add parameters to make the pipeline configurable:

```groovy
pipeline {
    agent { label 'windows' }
    
    parameters {
        choice(
            name: 'ENVIRONMENT',
            choices: ['dev', 'qa', 'prod'],
            description: 'Target environment'
        )
        string(
            name: 'FOLDER_NAME',
            defaultValue: 'Shared',
            description: 'Orchestrator folder'
        )
    }
    
    environment {
        UIP_URL = "${params.ENVIRONMENT == 'prod' ? 'https://prod.uipath.com/' : 'https://dev.uipath.com/'}"
        FOLDER = "${params.FOLDER_NAME}"
    }
    
    // ... rest of pipeline
}
```

### Add Package Signing

Uncomment the signing lines in the pack step:

```groovy
bat """
    uipcli solution pack "${solution}" ^
      --output "%WORKSPACE%\\artifacts" ^
      --version "%PACKAGE_VERSION%" ^
      --sign "C:\\certs\\codesign.pfx" ^
      --certificatePassword "%CERT_PASSWORD%" ^
      --timestamp "http://timestamp.digicert.com"
"""
```

Add credential:

```groovy
environment {
    CERT_PASSWORD = credentials('uipath-cert-password')
}
```

### Multi-Environment Deployment

Deploy to multiple environments in sequence:

```groovy
stage('Deploy to Dev') {
    environment {
        UIP_URL = 'https://dev.uipath.com/'
        UIP_TENANT = 'Dev'
    }
    steps {
        // ... deploy steps
    }
}

stage('Approval for Prod') {
    when { branch 'main' }
    steps {
        input message: 'Deploy to Production?'
    }
}

stage('Deploy to Prod') {
    when { branch 'main' }
    environment {
        UIP_URL = 'https://prod.uipath.com/'
        UIP_TENANT = 'Production'
    }
    steps {
        // ... deploy steps
    }
}
```

## 🐛 Troubleshooting

### CLI Not Found

**Error:** `uipcli is not recognized`

**Solution:**
```groovy
// For Linux, ensure PATH includes dotnet tools
environment {
    PATH = "$HOME/.dotnet/tools:$PATH"
}

// For Windows, CLI should be in PATH automatically
// If not, add:
environment {
    PATH = "${env.USERPROFILE}\\.dotnet\\tools;${env.PATH}"
}
```

### .NET SDK Not Found

**Error:** `dotnet command not found`

**Solution:**
- Verify .NET 8 SDK is installed on the agent
- Check agent configuration in Jenkins
- Test manually: SSH to agent and run `dotnet --version`

### Credentials Not Working

**Error:** `401 Unauthorized`

**Solution:**
- Verify credential IDs match in Jenkinsfile:
  ```groovy
  credentials('uipath-client-id')  // Must match Jenkins credential ID
  ```
- Check external app scopes in Orchestrator
- Ensure credentials are not expired

### Solution File Not Found

**Error:** `No .uipx found`

**Solution:**
- Ensure `.uipx` file is in the repository
- Check SCM checkout is working:
  ```groovy
  stage('Checkout') {
      steps {
          checkout scm
          bat 'dir /s *.uipx'  // Windows
          // or
          sh 'find . -name "*.uipx"'  // Linux
      }
  }
  ```

### Package Already Exists

**Error:** `Package version already exists`

**Solution:**
- Delete package from Orchestrator, or
- Update version scheme:
  ```groovy
  PACKAGE_VERSION = "1.0.${BUILD_NUMBER}-${GIT_COMMIT[0..7]}"
  ```

## 📊 Best Practices

### 1. Use Credential Binding

✅ **Good:**
```groovy
environment {
    UIP_CLIENT_SECRET = credentials('uipath-client-secret')
}
```

❌ **Bad:**
```groovy
environment {
    UIP_CLIENT_SECRET = 'hardcoded-secret'  // Never do this!
}
```

### 2. Archive Artifacts

```groovy
post {
    always {
        archiveArtifacts artifacts: 'artifacts/*.zip', fingerprint: true
    }
}
```

### 3. Clean Workspace

```groovy
post {
    always {
        cleanWs()  // Clean after each build
    }
}
```

### 4. Use Build Parameters

Make pipelines reusable across environments:

```groovy
parameters {
    choice(name: 'ENV', choices: ['dev', 'qa', 'prod'])
}
```

### 5. Add Notifications

```groovy
post {
    success {
        emailext(
            subject: "✅ UiPath Deploy Success: ${env.JOB_NAME}",
            body: "Build ${env.BUILD_NUMBER} completed successfully.",
            to: 'team@company.com'
        )
    }
    failure {
        emailext(
            subject: "❌ UiPath Deploy Failed: ${env.JOB_NAME}",
            body: "Build ${env.BUILD_NUMBER} failed. Check logs.",
            to: 'team@company.com'
        )
    }
}
```

## 📚 Additional Resources

- [Jenkins Pipeline Documentation](https://www.jenkins.io/doc/book/pipeline/)
- [UiPath CLI Documentation](https://docs.uipath.com/cicd-integrations)
- [Credentials Plugin](https://plugins.jenkins.io/credentials/)
- [Pipeline Syntax Reference](https://www.jenkins.io/doc/book/pipeline/syntax/)

## 🆘 Need Help?

1. Check Jenkins console output for detailed errors
2. Verify all prerequisites are met
3. Test CLI commands manually on the agent
4. Ask in [UiPath Community Forum](https://forum.uipath.com/)

---

**Last Updated:** November 2025  
**CLI Version:** 25.10.11  
**Status:** Production Ready ✅

