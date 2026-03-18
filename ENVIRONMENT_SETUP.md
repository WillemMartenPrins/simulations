# GitHub Environment Configuration

## Overview

All artifact publishing jobs require approval through the **`artifactory`** GitHub environment. This ensures that publishing artifacts to Artifactory only occurs after authorized reviewers approve the publishing.

## Environment Protection Rules

The workflows are configured to use the `artifactory` environment for all publish jobs:
- **Python Algorithms**: `publish-artifact` job publishes Docker images + Lambda deployment configurations
- **Python Devices**: `publish-artifact` job publishes Docker images + ECS task definitions
- **Rules**: `publish-artifact` job publishes DRL/JSON ZIP archives

## Setting Up the Artifactory Environment

### Step 1: Create the Environment

1. Navigate to your repository on GitHub
2. Go to **Settings** → **Environments**
3. Click **New environment**
4. Name it exactly: `artifactory`
5. Click **Configure environment**

### Step 2: Configure Protection Rules

#### Required Reviewers

1. In the environment configuration, enable **Required reviewers**
2. Add up to 6 reviewers who must approve publishing
3. Reviewers can be:
   - Individual users
   - Teams (e.g., `@philips-internal/release-managers`)

**Recommendation**: Add at least 2 reviewers for redundancy.

#### Wait Timer (Optional)

Enable a wait timer to add a delay before publishing:
- Useful for scheduled publishing or additional safety buffer
- Typical value: 5-30 minutes

#### Deployment Branches (Optional)

Restrict which branches can publish to this environment:
- **Recommended**: Only allow `main` and `develop` branches
- This prevents accidental publishing from feature branches

### Step 3: Configure Environment Secrets (Optional)

If you want to use environment-specific credentials:

1. In the environment settings, go to **Environment secrets**
2. Add any secrets specific to the Artifactory environment
3. These will override repository secrets when the job runs

**Note**: Currently, workflows use repository-level secrets. Environment-specific secrets are optional.

## How It Works

### Workflow Execution Flow

1. **Build, Test & Scan Phase**: Runs automatically on workflow dispatch
   - Builds and tests the application
   - Builds Docker image (saved as tar archive)
   - Creates deployment configuration ZIP (lambda-deployment.json or ecs-task-defn.json)
   - Runs mandatory security scans (SonarQube, CodeQL, BlackDuck, AquaSec)
   - Uploads Docker image and deployment artifacts for the publish job
   - ✅ No approval required

2. **Publish Phase**: Triggers only when `publish_artifact: true`
   - ⏸️ **Waits for reviewer approval**
   - Downloads Docker image tar and deployment ZIP from build phase
   - Loads Docker image and pushes to Artifactory Docker registry
   - Publishes deployment configuration ZIP to Artifactory generic repository
   - ✅ **Requires approval from configured reviewers**

### Approval Process

When a publish job runs:

1. The workflow **pauses** at the `publish-*` job
2. Configured reviewers receive a notification
3. Reviewers can:
   - **Approve**: Job proceeds and publishes to Artifactory
   - **Reject**: Job is cancelled, artifacts are not published
4. Once approved, artifacts are uploaded to Artifactory

### Viewing Pending Publishing

1. Go to **Actions** tab in your repository
2. Click on the workflow run
3. You'll see the publish job in "Waiting" state
4. Click **Review deployments** to approve or reject publishing

## Configuration Examples

### Minimal Configuration
```yaml
Environment: artifactory
Required reviewers: 1 person
Deployment branches: Any branch
```

### Recommended Configuration
```yaml
Environment: artifactory
Required reviewers: 2 people or 1 team
Deployment branches: Selected branches (main, develop)
Wait timer: 0 minutes (immediate after approval)
```

### High-Security Configuration
```yaml
Environment: artifactory
Required reviewers: 2 teams (e.g., @org/release-team, @org/security-team)
Deployment branches: Selected branches (main only)
Wait timer: 15 minutes
```

## Testing the Setup

1. Trigger a workflow with `publish_artifact: true` input
2. Verify the `build-test-scan` job completes successfully
   - Docker image is built and scanned with AquaSec
   - Deployment configuration ZIP is created
   - All security scans pass (SonarQube, CodeQL, BlackDuck, AquaSec)
3. Verify the `publish-artifact` job enters "Waiting for approval" state
4. As a reviewer, approve the publishing
5. Verify the artifacts are published to Artifactory:
   - Docker image in Docker registry (e.g., `example-device:1.0.0`)
   - Deployment ZIP in generic repository (e.g., `{customer}/Device/example-device/1.0.0/`)
     - Note: `{customer}` is auto-extracted from repo name (e.g., `aci-uls-mos-codev` → `uls-mos`)

## Troubleshooting

### Job doesn't wait for approval
- **Cause**: Environment `artifactory` not configured
- **Solution**: Follow Step 1 to create the environment

### Wrong reviewers are notified
- **Cause**: Reviewers not configured correctly
- **Solution**: Check environment settings and update required reviewers

### Publish job skipped entirely
- **Cause**: `publish_artifact` condition not met
- **Solution**: Verify trigger conditions in caller workflow (e.g., pushing to `develop` branch)

### Secrets not available in publish job
- **Cause**: Secrets not accessible in environment context
- **Solution**: Ensure repository secrets are configured, or add environment-specific secrets

## Security Best Practices

1. **Principle of Least Privilege**: Only grant reviewer access to trusted team members
2. **Separate Build from Publishing**: Build/scan jobs run without approval, only publishing requires approval
3. **Audit Trail**: All approvals are logged in GitHub Actions history
4. **Branch Protection**: Combine with branch protection rules for defense in depth
5. **Review Artifacts**: Reviewers should verify build artifacts before approving

## Additional Resources

- [GitHub Environments Documentation](https://docs.github.com/en/actions/deployment/targeting-different-environments/using-environments-for-deployment)
- [Deployment Protection Rules](https://docs.github.com/en/actions/deployment/targeting-different-environments/using-environments-for-deployment#deployment-protection-rules)
- [Required Reviewers](https://docs.github.com/en/actions/deployment/targeting-different-environments/using-environments-for-deployment#required-reviewers)
