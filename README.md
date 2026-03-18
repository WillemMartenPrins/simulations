# ACI PenTest CoDeV

This repository contains the basic structure for devices, algorithms, and rules with automated CI/CD workflows for building, testing, security scanning, and publishing Python applications as Docker images with deployment configurations.

## Project Structure

```
.github/
  actions/                      # Custom GitHub Actions
    log-workflow-context/       # Logs workflow execution context
    run-blackduck-scan/         # BlackDuck security scanning
    run-codeql-scan/            # CodeQL security analysis
    run-sonarqube-scan/         # SonarQube code quality analysis
  
  workflows/                    # CI/CD workflows
    ci-python-project-reusable-workflow.yml    # Unified reusable workflow for Algorithms and Devices
    ci-maven-rule-reusable-workflow.yml        # Reusable Maven test, scan, and publish workflow for .drl files
    ci-device-caller.yml               # Caller workflow for devices/example-device project
    ci-algorithm-caller.yml            # Caller workflow for algorithm/example-algorithm project
    ci-rule-caller.yml                 # Caller workflow for rules/example-rule project
    lint.yml                                   # Code linting with Mega-Linter
    semantic-pr-title-check.yml                # Validates PR titles follow semantic conventions
    verify-action-sha-pinning.yml              # Ensures GitHub Actions use SHA pinning
  
  linters/                      # Linter configurations
    actionlint.yml              # GitHub Actions workflow linting

.mega-linter.yml                # Mega-Linter configuration

devices/                        # Device applications (Python)
  example-device/               # Template device project
    src/                        # Device source code
    tests/                      # Device tests
    requirements.txt            # Python dependencies
    Dockerfile                  # Docker image definition
    ecs-task-defn.json          # ECS task definition for deployment
    README.md                   # Template guidance

algorithm/                      # Algorithm applications (Python)
  example-algorithm/            # Template algorithm project
    src/                        # Algorithm source code
    tests/                      # Algorithm tests
    requirements.txt            # Python dependencies
    Dockerfile                  # Docker image definition
    lambda-deployment.json      # Lambda deployment configuration
    README.md                   # Template guidance

rules/                          # Business rules (DRL files with Java tests)
  example-rule/                 # Template rule project
    *.drl                       # DRL file
    *.json                      # JSON configs
    tests/                      # Test files (Java/Maven tests)
    README.md                   # Template guidance
```

## Getting Started

### Devices

**Python applications** for device models:
1. Create directory: `devices/<your-device>/`
2. Add source code in `src/`
3. Add tests in `tests/`
4. Add `requirements.txt` for dependencies
5. Create `Dockerfile` for Docker image
6. Add `ecs-task-defn.json` for ECS deployment configuration

See `devices/README.md` and `devices/example-device/README.md` for details.

### Algorithms

**Python applications** for algorithm implementations:

1. Create directory: `algorithm/<your-algorithm>/`
2. Add source code in `src/`
3. Add tests in `tests/`
4. Add `requirements.txt` for dependencies
5. Create `Dockerfile` for Docker image
6. Add `lambda-deployment.json` for Lambda deployment configuration

See `algorithm/README.md` and `algorithm/example-algorithm/README.md` for details.

### Rules

**Drools business rules** with Java/Maven tests:
1. Create directory: `rules/<your-rule>/`
2. Add DRL file and JSON configs (if any)
3. **Generate SHA256 checksums**: Create `.drl.sha256` file for **each** `.drl` file (see `rules/README.md` for commands)
4. Add test files in `tests/` directory (optional)
5. Add `pom.xml` with Maven configuration (optional)

See `rules/README.md` and `rules/example-rule/README.md` for details.

**Note:** Rules are DRL + Java/Maven projects, **not** Python packages. They use a dedicated Maven-based CI/CD workflow.

**⚠️ IMPORTANT:** All `.drl` files **MUST** have corresponding `.sha256` checksum files. However, CI/CD workflows automatically generate these during the build process.

## Generating SHA256 Checksums

All deployment configuration files (`.json` files for devices/algorithms, `.drl` files for rules) require corresponding `.sha256` checksum files for integrity validation.

### ✨ Automated Generation in CI/CD (PRIMARY METHOD)

**SHA256 files are automatically generated during the CI/CD build process:**
- **Python Projects** (Devices/Algorithms): The `ci-python-project-reusable-workflow.yml` automatically generates `.sha256` files for deployment configurations before packaging
- **Rules**: The `ci-maven-rule-reusable-workflow.yml` automatically generates `.sha256` files for all `.drl` files before packaging
- **Line Ending Normalization**: Workflows ensure all files use LF line endings before hash calculation for cross-platform consistency

**You do NOT need to commit `.sha256` files** - they will be generated automatically when your CI/CD workflow runs.

### 🛠️ Local Generation Scripts (OPTIONAL)

For local validation and testing, utility scripts are provided to generate `.sha256` files:

**Process All Files:**
```powershell
# Windows
.\scripts\generate-checksums.ps1

# Linux/Mac
./scripts/generate-checksums.sh
```

**Process Specific Directory Only:**
```powershell
# Windows - only process sample-device
.\scripts\generate-checksums.ps1 -TargetDir sample-device

# Windows - only process specific rule (e.g., Pressure)
.\scripts\generate-checksums.ps1 -TargetDir Pressure

# Windows - using full path
.\scripts\generate-checksums.ps1 -TargetDir devices/sample-device

# Linux/Mac - only process sample-device
./scripts/generate-checksums.sh sample-device

# Linux/Mac - only process specific rule (e.g., Instability)
./scripts/generate-checksums.sh Instability

# Linux/Mac - using full path
./scripts/generate-checksums.sh devices/sample-device
```

These scripts will:
- Find all deployment files (`*-task-defn.json`, `algorithm-config.json`, `*-rule-config.json`, `*.drl`)
- Normalize line endings to LF (ensures consistent hashes across platforms)
- Generate `.sha256` files with lowercase hex hashes

**Supported File Types:**
- **Devices**: `*-task-defn.json` (e.g., `ecs-task-defn.json`)
- **Algorithms**: `algorithm-config.json`
- **Rules**: `*-rule-config.json` and `*.drl` files

### Manual Generation

If you prefer to generate checksums manually:

**Windows (PowerShell):**
```powershell
$content = Get-Content -Path "ecs-task-defn.json" -Raw
$contentLF = $content -replace "`r`n", "`n"
$bytes = [System.Text.Encoding]::UTF8.GetBytes($contentLF)
$sha256 = [System.Security.Cryptography.SHA256]::Create()
$hash = [System.BitConverter]::ToString($sha256.ComputeHash($bytes)) -replace '-', ''
$hash.ToLower() | Set-Content -Path "ecs-task-defn.json.sha256" -NoNewline -Encoding UTF8
```

**Linux/Mac (Bash):**
```bash
tr -d '\r' < ecs-task-defn.json | sha256sum | awk '{print $1}' | tr -d '\n' > ecs-task-defn.json.sha256
```

**⚠️ IMPORTANT:** 
- All `.sha256` files use **LF line endings** (not CRLF) for cross-platform consistency
- The `.gitattributes` file enforces `eol=lf` for text files
- This ensures identical SHA256 hashes on Windows, Mac, and Linux
- The CI workflow will fail if `.sha256` files are missing or mismatched

## CI/CD Pipeline

The repository supports two types of CI/CD workflows:

### 1. Python Projects (Devices & Algorithms)

**Reusable Workflow:** `ci-python-project-reusable-workflow.yml`
- Build and test Python applications
- Build Docker images
- **Mandatory Security Scans**: SonarQube, CodeQL, BlackDuck, and AquaSec (cannot be disabled)
- Publish Docker images to Artifactory Docker registry
- Package and publish deployment configurations (ECS or Lambda)

**Key Features:**
- **Version-driven**: Mandatory version input for Docker image and artifact tagging
- **Input validation**: Validates deployment config file exists before proceeding
- **Conditional packaging**: Creates different deployment artifacts based on application type:
  - **Algorithm**: Packages `lambda-deployment.json` for AWS Lambda
  - **Device**: Packages `ecs-task-defn.json` for AWS ECS
- **Docker-first**: All applications are containerized and pushed as Docker images
- **Comprehensive security**: All scans (SonarQube, CodeQL, BlackDuck, AquaSec) are mandatory and run on every execution
- **Container security**: AquaSec scan with SBOM generation (spdx-json format)

**Caller Workflows:**
- `ci-device-caller.yml` - Device-specific configurations
- `ci-algorithm-caller.yml` - Algorithm-specific configurations
- Both workflows use the same reusable workflow with different inputs
- One caller workflow per project

### 2. DRL Rules (Java/Maven Tests)

**Reusable Workflow:** `ci-maven-rule-reusable-workflow.yml`
- Run Maven unit tests for DRL rules
- Execute SonarQube, CodeQL, and BlackDuck scans
- **DRL Security Scanning**: Semgrep-based defensive validation (via MegaLinter)
- Generate test reports and coverage
- Package and publish rules as ZIP archives

**DRL Security Rules** (enforced via Semgrep):
- ❌ Working memory mutation (insert/update/modify/delete/retract)
- ❌ KieSession/KieRuntime access from rules
- ❌ Non-deterministic APIs (time/random/uuid)
- ❌ Setter mutation on input facts
- ✅ Only allowed: `insert(new ClinicalFact(...))` or `insert(new ClinicalFeature(...))`

**Caller Workflows:** e.g., `ci-rule.yml`
- Rule-specific configurations
- Defines event triggers for rule changes
- Points to rule test directory
- One caller workflow per rule

### Workflow Architecture

Both workflows follow a **reusable workflow pattern** for scalability and maintainability:

- **Reusable workflows** contain all logic (test, scan, publish)
- **Caller workflows** provide project-specific configuration

Workflow will be triggered on demand thorugh workflow_dispatch event

### Reusable Workflow (`ci-python-project-reusable-workflow.yml`)

This workflow executes all CI/CD stages in a consolidated job:

#### Build & Test Stage

**What We Build:**
- Python packages using the standard `build` module
- Creates two artifact types:
  - **Wheel (`.whl`)**: Binary distribution format (faster installation)
  - **Source Distribution (`.tar.gz`)**: Source code package (maximum compatibility)
- Artifacts are named: `<package-name>-<version>-<python-tag>.whl` and `<package-name>-<version>.tar.gz`

**Process:**
1. **Python Setup**: Installs Python (configurable version, default: 3.11)
2. **Version Setting**: Automatically sets package version based on:
   - User-provided `version` input (highest priority)
   - PR number: `0.0.0.dev<PR_NUMBER>` for pull requests
   - Run ID: `0.0.0.dev<RUN_ID>` for push/schedule events
   - Updates `pyproject.toml` before build
3. **Init**: Runs initialization commands (default: `pip install --upgrade pip setuptools wheel`)
4. **Build**: Executes build commands (default: `pip install build && python -m build --wheel --sdist`)
   - Reads project metadata from `pyproject.toml`
   - Generates artifacts in `<working_directory>/dist/` folder
5. **Test**: Runs test commands (default: `pip install -e . && pip install pytest pytest-cov && pytest --cov=. --cov-report=xml --cov-report=term --verbose`)

**Default Artifact Locations:**
- Build artifacts: `{working_directory}/dist/*.whl` and `{working_directory}/dist/*.tar.gz`
- Coverage reports: `{working_directory}/coverage.xml`
- Test results: Console output and coverage reports

#### Security & Quality Analysis (Sequential)
- **SonarQube**: Code quality and security analysis
  - Auto-detects source and test folders
  - Analyzes Python code for bugs, vulnerabilities, and code smells
  - Reports code coverage from test stage
  
- **CodeQL**: Security vulnerability scanning
  - GitHub's semantic code analysis engine
  - Identifies potential security issues
  
- **BlackDuck**: Open source license and vulnerability scanning
  - Scans dependencies for known vulnerabilities
  - License compliance checking
  - Configured to handle projects with minimal dependencies

#### Artifact Upload Stage
- Cleans `dist/` directory to keep only `.whl` and `.tar.gz` files (removes extracted directories)
- Uploads build artifacts to GitHub Actions
- Artifacts are retained for only 1 day
- Available for download by publish job

#### Publish Job (Conditional)
- **Trigger**: Only runs when `publish_artifact` input is `true`
- **Process**:
  - Downloads artifacts from build stage
  - Uploads artifacts to Artifactory
    - URL Format: `{ARTIFACTORY_URL}/artifactory/{REPO}/{PATH}/{ARTIFACT}`
    - Repository: `aci-rta-artefact-hub-generic-local`
    - **Customer Name Extraction**: Automatically extracts from repository name pattern `aci-<customer>-codev`
      - Example: `aci-uls-mos-codev` → customer: `uls-mos`
      - Example: `aci-medtech-codev` → customer: `medtech`
    - Path Structure:
      - Python packages: `{customer}/{project_type}/{project_name}/{version}/`
      - DRL rules: `{customer}/rules/{rule_name}/{version}/`
    - Includes SHA256 checksum for integrity
  - Verifies successful upload via HTTP status check (200)
  - Generates publish summary in GitHub Actions UI

**Artifactory Structure:**

*Note: `{customer}` is auto-extracted from repository name (e.g., `aci-uls-mos-codev` → `uls-mos`)*

```
Docker Registry:
  aci-rta-artefact-hub-docker-local.artifactory-ehv.ta.philips.com:443/
    ├── example-device:<version>
    ├── example-algorithm:<version>

Generic Repository (aci-rta-artefact-hub-generic-local):
  {customer}/                        # Auto-extracted from repo name
    ├── Device/
    │   └── example-device/
    │       └── <version>/
    │           └── example-device-deployment-<version>.zip  # Contains ecs-task-defn.json
    ├── Algorithm/
    │   └── example-algorithm/
    │       └── <version>/
    │           └── example-algorithm-deployment-<version>.zip  # Contains lambda-deployment.json
    └── rules/
        └── example-rule/
            └── <version>/
                └── example-rule-drl-<version>.zip  # ZIP archive containing all DRL and JSON files
```

### Required Project Structure

All Python projects (Algorithms and Devices) must follow this standardized structure:

```
<project-name>/
  ├── src/                          # Python source code
  │   └── <package>/
  │       └── *.py
  ├── tests/                        # Test files
  │   └── test_*.py
  ├── requirements.txt              # Python dependencies
  ├── Dockerfile                    # Docker image definition
  ├── lambda-deployment.json        # For Algorithm projects
  └── ecs-task-defn.json            # For Device projects
```

### Customizing Caller Workflows

Each project type has a dedicated caller workflow that needs to be customized with your project details:
- `ci-device-caller.yml` - For device projects
- `ci-algorithm-caller.yml` - For algorithm projects  
- `ci-rule-caller.yml` - For rule projects

#### Steps to Customize

**1. Update the Caller Workflow**

Edit the workflow file directly. Each workflow includes clear comments explaining what to customize:

```yaml
# ============================================================================
# CUSTOMIZATION REQUIRED:
# 1. Rename this file to match your project
# 2. Update 'working_directory' to your project path
# 3. Update 'project_name' to match your project name
# 4. Update 'deployment_config_file' path if different
# 5. Update 'paths' in pull_request trigger
# 6. Customize commands as needed
# ============================================================================

name: CI Build & Publish Device  # Update workflow name

on:
  pull_request:
    paths:
      - 'devices/**'  # TODO: Change to 'devices/your-device-name/**'
      - '.github/workflows/ci-device-caller.yml'
  workflow_dispatch:
    inputs:
      publish_artifact:
        type: boolean
        default: false
      version:
        type: string
        required: true

jobs:
  build-test-scan-publish:
    name: Build - Example Device  # TODO: Change to your device name
    uses: ./.github/workflows/ci-python-project-reusable-workflow.yml
    with:
      working_directory: devices/example-device  # TODO: Update path
      project_name: example-device  # TODO: Update name
      application_type: Device
      deployment_config_file: ecs-task-defn.json
      version: ${{ inputs.version || format('0.0.0-dev-{0}', github.run_number) }}
      
      # Default commands (customize as needed)
      init_commands: |
        pip install --upgrade pip setuptools wheel
        pip install -r requirements.txt
      
      test_commands: |
        pytest tests/ \
          --cov=src \
          --cov-report=xml \
          --junitxml=test-results.xml
      
      sonarqube_commands: |
        pytest tests/ --cov=src --cov-report=xml
```

**2. Update Your Project Directory and Files**

Rename the example directories to match your project:
- `devices/example-device/` → `devices/your-device-name/`
- `algorithm/example-algorithm/` → `algorithm/your-algorithm-name/`
- `rules/Example/` → `rules/YourRuleName/`

Update the code, tests, Dockerfile, and deployment config files for your project.

**3. Workflow Triggers**

Caller workflows are triggered in two ways:

- **Pull Request**: Automatically runs build/test/scan (no publish)
  - Uses default version: `0.0.0-dev-<run_number>`
  - Includes dependency review security check
  - Never publishes artifacts

- **Manual Dispatch** (`workflow_dispatch`):
  - User provides version (required)
  - User can enable publishing via checkbox
  - Runs build/test/scan
  - Publishes only if `publish_artifact` is checked

**4. Default Commands Included**

All Python caller workflows now include sensible defaults:

| Command | Default Behavior |
|---------|------------------|
| `init_commands` | Install pip, setuptools, wheel, and requirements.txt |
| `test_commands` | Run pytest with coverage (XML format for SonarQube) |
| `sonarqube_commands` | Generate coverage report before SonarQube scan |
| `codeql_commands` | (Optional - commented out) |
| `blackduck_commands` | (Optional - commented out) |

**You can customize these commands** based on your project's needs (e.g., add build steps, change test frameworks, etc.).

#### Example: Customizing for Your Device

**Step 1:** Rename the example directory:
```bash
mv devices/example-device devices/my-smart-sensor
```

**Step 2:** Update your code, tests, Dockerfile, `ecs-task-defn.json`

**Step 3:** Edit `.github/workflows/ci-device-caller.yml`:

```yaml
jobs:
  build-test-scan-publish:
    name: Build, Test, Scan & Publish - My Smart Sensor  # Updated
    uses: ./.github/workflows/ci-python-project-reusable-workflow.yml
    with:
      working_directory: devices/my-smart-sensor  # Updated
      project_name: my-smart-sensor  # Updated
      application_type: Device
      deployment_config_file: ecs-task-defn.json
      python_version: "3.11"
      version: ${{ inputs.version || format('0.0.0-dev-{0}', github.run_number) }}
      artifactory_docker_repository: aci-rta-artefact-hub-docker-local.artifactory-ehv.ta.philips.com:443
      publish_artifact: ${{ github.event_name == 'workflow_dispatch' && inputs.publish_artifact || false }}
      artifactory_url: https://artifactory-ehv.ta.philips.com
      
      # Customize commands if needed
      init_commands: |
        pip install --upgrade pip setuptools wheel
        pip install -r requirements.txt
      
      test_commands: |
        pytest tests/ \
          --cov=src \
          --cov-report=xml \
          --junitxml=test-results.xml
    
    secrets:
      # Secrets are configured at repository level - no changes needed
      SONAR_HOST_URL: ${{ secrets.SONAR_HOST_URL }}
      # ... other secrets ...
```

**Step 4:** Commit and push - your workflow is ready!

#### Workflow Behavior Summary

| Trigger | Version | Build/Test/Scan | Dependency Review | Publish |
|---------|---------|----------------|-------------------|----------|
| **Pull Request** | Auto (`0.0.0-dev-<run#>`) | ✅ Yes | ✅ Yes | ❌ Never |
| **Manual Dispatch** | User required | ✅ Yes | ❌ No | ✅ If enabled |

**Key Points:**
- Each repository has **ONE** workflow file per project type
- Just update the values in `working_directory` and `project_name`
- Workflows trigger automatically on any changes in their respective directories (`devices/**`, `algorithm/**`, `rules/**`)

### Workflow Inputs Reference

**Required Inputs (Python Projects):**
- `working_directory` - Path to project (e.g., "algorithm/my-algorithm")
- `version` - Version for Docker image and artifacts (e.g., "1.0.0")
- `application_type` - Either "Algorithm" or "Device"
- `deployment_config_file` - Path to JSON config file
- `project_name` - Project name for Docker image tagging
- `artifactory_docker_repository` - Docker registry URL

**Optional Command Inputs (with defaults):**
- `init_commands` - Initialization (default: install pip tools + requirements.txt)
- `test_commands` - Testing (default: pytest with coverage)
- `sonarqube_commands` - Pre-SonarQube setup (default: generate coverage)
- `codeql_commands` - Pre-CodeQL setup (optional)
- `blackduck_commands` - Pre-BlackDuck setup (optional)

**Optional Configuration:**
- `python_version` - Python version (default: "3.11")
- `dockerfile_path` - Path to Dockerfile (default: "Dockerfile")
- `dependency_review_fail_on_severity` - Dependency check severity (default: "high")


### 3. Dependency Review (Pull Requests Only)

**Security Feature**: Automatic dependency vulnerability scanning on all pull requests

**What It Does:**
- Scans dependency changes in PRs for known vulnerabilities
- Checks license compliance
- Comments scan results directly in the PR
- Fails PR if high/critical vulnerabilities detected

**Configuration (in reusable workflows):**
```yaml
dependency_review_fail_on_severity: "high"  # Fail on high or critical
dependency_review_allow_licenses: ""        # Comma-separated allowed licenses
dependency_review_deny_licenses: ""         # Comma-separated denied licenses
```

**Default behavior**: Fails on "high" or "critical" severity vulnerabilities.

### 4. Code Quality & Linting

**Linting Workflow:** `lint.yml` (with MegaLinter)
- Runs comprehensive linting on all file types
- **Enabled Linters**: GitHub Actions, Shell, Docker, Java, Python, JSON, Markdown, YAML, XML, Terraform
- **Security Linters**: TruffleHog (secrets), Checkov (IaC security), Bandit (Python security)
- **DRL Scanning**: Semgrep with custom Drools governance rules

**DRL Security Validation:**
- Configuration: `.mega-linter.yml` + `semgrep/drools-drl-governance.yml`
- Scans all `.drl` files for security violations
- Enforces read-only rule patterns and immutable inputs
- See `semgrep/DRL_SUPPRESSION_GUIDE.md` for suppression instructions

**Other Workflows:**
- **Semantic PR Title Check**: Ensures PR titles follow conventional commit format
- **Action SHA Pinning Verification**: Validates GitHub Actions use SHA pinning for security

## Configuration

### Required Secrets

Configure these secrets in your GitHub repository settings:

**Artifactory**
- `ARTIFACTORY_USERNAME` - Artifactory username
- `ARTIFACTORY_PASSWORD` - Artifactory password/API token

**SonarQube**
- `SONAR_HOST_URL` - SonarQube server URL
- `SONAR_TOKEN` - SonarQube authentication token

**BlackDuck**
- `BLACKDUCK_URL` - BlackDuck server URL
- `BLACKDUCK_TOKEN` - BlackDuck API token

**AquaSec**
- `AQUA_SCAN_TOKEN` - AquaSec scan token
- `AQUA_API_KEY` - AquaSec API key
- `AQUA_API_SECRET` - AquaSec API secret

### Required Variables

Configure these variables in your GitHub repository settings:

- `ARTIFACTORY_URL` - Your Artifactory instance URL
- `SONAR_PROJECT_KEY` - SonarQube project key for code quality analysis

### Workflow Inputs

The reusable workflow accepts inputs that are passed from caller workflows:

**Required Inputs**
- `working_directory` - Path to the project (e.g., "devices/example-device", "algorithm/my-algorithm")
- `version` - Version for Docker image and artifacts (e.g., "1.0.0") - **MANDATORY**
- `application_type` - Application type: "Algorithm" or "Device" - **MANDATORY**
- `deployment_config_file` - Path to deployment JSON file - **MANDATORY**
- `project_name` - Project name for Docker image tagging - **MANDATORY**
- `artifactory_docker_repository` - Docker registry URL - **MANDATORY**

**Optional Inputs**
- `commit_sha` - Specific commit to checkout (defaults to triggered commit)
- `python_version` - Python version to use (default: "3.11")
- `dockerfile_path` - Path to Dockerfile (default: "Dockerfile")
- `publish_artifact` - Enable artifact publishing to Artifactory (default: false)
- `artifactory_url` - Artifactory server URL (default: `https://artifactory-ehv.ta.philips.com`)

**Build Commands** (all have sensible Python defaults)
- `init_commands` - Initialization commands (default: `pip install --upgrade pip setuptools wheel`)
- `build_commands` - Build commands (default: `pip install build && python -m build --wheel --sdist`)
- `test_commands` - Test commands (default: `pip install -e . && pip install pytest pytest-cov && pytest --cov=. --cov-report=xml --cov-report=term --verbose`)

**Analysis Commands** (optional pre-scan commands)
- `sonarqube_commands` - Pre-scan SonarQube commands
- `sonarqube_args` - Additional SonarQube arguments
- `codeql_commands` - Pre-scan CodeQL commands
- `blackduck_commands` - Pre-scan BlackDuck commands
- `blackduck_args` - Additional BlackDuck arguments

**AquaSec Configuration**
- `aqua_registry` - AquaSec registry name (default: "EI_CI_BRITE-RnD-ACI-BRITE_Registry")
- `max_critical_vulnerabilities` - Maximum allowed critical vulnerabilities (default: 0)
- `max_high_vulnerabilities` - Maximum allowed high vulnerabilities (default: 0)
- `generate_sbom` - Generate SBOM (default: true)
- `sbom_format` - SBOM format (default: "spdx-json")
- `sbom_artifact_name` - SBOM artifact name (optional, auto-generated if not provided)

**Note**: All security scans (SonarQube, CodeQL, BlackDuck, AquaSec) are **mandatory** and run on every workflow execution. They cannot be disabled. To customize scan parameters, modify your caller workflow's `with:` section.

### Validation

The workflow validates inputs before execution:
- ✅ Application type must be "Algorithm" or "Device"
- ✅ Deployment config file must exist
- ✅ Deployment config file must be a JSON file
- ❌ Workflow fails early if validation fails
