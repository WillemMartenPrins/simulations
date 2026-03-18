# Customer Guide: Contributing to ACI CoDeV

Welcome! This guide will help you contribute your devices, algorithms, or rules to this repository.

## What Can You Contribute?

You can contribute three types of projects:

| Type | Language | Output | Example |
|------|----------|--------|---------|
| **Devices** | Python | Docker image + ECS deployment config | Monitoring device model |
| **Algorithms** | Python | Docker image + Lambda deployment config | Data processing algorithm |
| **Rules** | Drools (DRL) | ZIP archive | Business rule definitions |

## Quick Start: Choose Your Project Type

### Industry-standard guidance

> **Disclaimer:** The snippets below are illustrative templates for reference only. They are not production-ready code, so you must lint, test, and secure every file you introduce before merging. Use your own dependencies, environment settings, and security controls and run the appropriate scanners to keep the codebase vulnerability-free.

Follow secure coding practices, rely on approved library versions, and make sure the final code compiles/tests cleanly in your local environment before submitting.

### Option 1: Python Device

**What you need:**
- Python code for your device model
- Tests for your code
- Dockerfile for containerization
- ECS task definition JSON

**Steps:**

1. **Create your project folder:**
   ```bash
   mkdir -p devices/my-device
   cd devices/my-device
   ```

2. **Create the Python project structure:**
   ```
   devices/my-device/
   ├── src/
   │   └── my_device/
   │       ├── __init__.py
   │       └── device.py       # Your device code
   ├── tests/
   │   └── test_device.py      # Your tests
   ├── requirements.txt        # Python dependencies
   ├── Dockerfile              # Docker image definition
   └── ecs-task-defn.json      # ECS deployment configuration
   ```

3. **Create `requirements.txt`:**
   ```txt
   # Add your dependencies here
   pytest>=7.0.0
   pytest-cov>=4.0.0
   ```

4. **Create `Dockerfile`:**
   ```dockerfile
   FROM python:3.11-slim
   WORKDIR /app
   COPY requirements.txt .
   RUN pip install --no-cache-dir -r requirements.txt
   COPY src/ ./src/
   CMD ["python", "-m", "src.my_device.device"]
   ```

5. **Create `ecs-task-defn.json`:**
   ```json
   {
     "family": "my-device",
     "containerDefinitions": [
       {
         "name": "my-device",
         "image": "<DOCKER_IMAGE_URI>",
         "memory": 512,
         "cpu": 256
       }
     ]
   }
   ```

6. **Write your device code** in `src/my_device/device.py`

7. **Write tests** in `tests/test_device.py`

8. **Test locally:**
   ```bash
   pip install -r requirements.txt
   pip install -e .
   pytest
   docker build -t my-device:test .
   ```

9. **Create a workflow file** (see "Setting Up CI/CD" below)

10. **Commit and push** your code

---

### Option 2: Python Algorithm

**What you need:**
- Python source code
- Tests for your code
- Dockerfile for containerization
- Lambda deployment JSON

**Steps:**

1. **Create your project folder:**
   ```bash
   mkdir -p algorithm/my-algorithm
   cd algorithm/my-algorithm
   ```

2. **Create the Python project structure:**
   ```
   algorithm/my-algorithm/
   ├── src/
   │   └── my_algorithm/
   │       ├── __init__.py
   │       └── algorithm.py    # Your algorithm code
   ├── tests/
   │   └── test_algorithm.py   # Your tests
   ├── requirements.txt        # Python dependencies
   ├── Dockerfile              # Docker image definition
   └── lambda-deployment.json  # Lambda deployment configuration
   ```

3. **Create `requirements.txt`:**
   ```txt
   # Add your dependencies here
   numpy>=1.24.0
   pytest>=7.0.0
   pytest-cov>=4.0.0
   ```

4. **Create `Dockerfile`:**
   ```dockerfile
   FROM python:3.11-slim
   WORKDIR /app
   COPY requirements.txt .
   RUN pip install --no-cache-dir -r requirements.txt
   COPY src/ ./src/
   CMD ["python", "-m", "src.my_algorithm.algorithm"]
   ```

5. **Create `lambda-deployment.json`:**
   ```json
   {
     "FunctionName": "my-algorithm",
     "Runtime": "python3.11",
     "Handler": "index.handler",
     "Role": "<LAMBDA_EXECUTION_ROLE_ARN>",
     "Code": {
       "ImageUri": "<DOCKER_IMAGE_URI>"
     },
     "PackageType": "Image",
     "Timeout": 60,
     "MemorySize": 512
   }
   ```

6. **Write your algorithm code** in `src/my_algorithm/algorithm.py`

7. **Write tests** in `tests/test_algorithm.py`

8. **Test locally:**
   ```bash
   pip install -r requirements.txt
   pip install -e .
   pytest
   docker build -t my-algorithm:test .
   ```

9. **Create a workflow file** (see "Setting Up CI/CD" below)

10. **Commit and push** your code

---

### Option 3: Business Rules (Drools)

**What you need:**
- `.drl` rule files
- Optional: JSON configuration files
- JUnit test files (Java)
- Maven `pom.xml` in `tests/` directory

**Steps:**

1. **Create your rule folder:**
   ```bash
   mkdir -p rules/MyRule
   cd rules/MyRule
   ```

2. **Create the structure:**
   ```
   rules/MyRule/
   ├── MyRule.drl                        # Your rule definition
   ├── MyRuleApplicationConfig.json      # Optional: Configuration
   └── tests/
       ├── pom.xml                       # Maven config for tests
       └── java/
           └── com/philips/rea/rules/myrule/
               └── MyRuleTest.java       # JUnit test
   ```

3. **Write your `.drl` file:**
   ```drl
   package com.philips.rea.rules;

   rule "My Business Rule"
   when
       // Your rule conditions
   then
       // Your rule actions - must be read-only!
       // ❌ FORBIDDEN: insert(), update(), modify(), delete()
       // ❌ FORBIDDEN: setter calls on input facts
       // ❌ FORBIDDEN: System.currentTimeMillis(), UUID.randomUUID()
       // ✅ ALLOWED: insert(new ClinicalFact(...)) or insert(new ClinicalFeature(...))
   end
   ```

   **DRL Security Rules** (automatically enforced):
   - Rules must be **read-only** on inputs (no working memory mutation)
   - No non-deterministic APIs (time, random, UUID)
   - No direct KieSession/KieRuntime access
   - Only `ClinicalFact` and `ClinicalFeature` inserts are allowed
   
   See `semgrep/DRL_SUPPRESSION_GUIDE.md` for suppression instructions if you have a legitimate exception.

4. **Create `tests/pom.xml`:**
   ```xml
   <?xml version="1.0" encoding="UTF-8"?>
   <project xmlns="http://maven.apache.org/POM/4.0.0">
     <modelVersion>4.0.0</modelVersion>
     <groupId>com.philips.rea.rules</groupId>
     <artifactId>myrule-test</artifactId>
     <version>1.0.0-SNAPSHOT</version>
     
     <properties>
       <maven.compiler.source>17</maven.compiler.source>
       <maven.compiler.target>17</maven.compiler.target>
     </properties>
     
     <dependencies>
       <dependency>
         <groupId>org.drools</groupId>
         <artifactId>drools-core</artifactId>
         <version>8.44.0.Final</version>
       </dependency>
       <dependency>
         <groupId>org.junit.jupiter</groupId>
         <artifactId>junit-jupiter</artifactId>
         <version>5.11.4</version>
         <scope>test</scope>
       </dependency>
     </dependencies>
   </project>
   ```

5. **Write your test** in `tests/java/.../MyRuleTest.java`

6. **Test locally:**
   ```bash
   cd tests
   mvn clean test
   ```

7. **Create a workflow file** (see below)

8. **Commit and push** your code

---

## Setting Up CI/CD

Once your code is ready, create a workflow file to enable automated testing and publishing.

### For Python Devices

Create `.github/workflows/ci-caller-my-device.yml`:

```yaml
name: CI - My Device

on:
  workflow_dispatch:
    inputs:
      publish_artifact:
        description: Enable artifact publishing to Artifactory
        type: boolean
        required: false
        default: false
      version:
        description: Version for Docker image and artifacts (required)
        type: string
        required: true

jobs:
  build-test-scan-publish:
    uses: ./.github/workflows/ci-python-project-reusable-workflow.yml
    with:
      working_directory: devices/my-device
      python_version: "3.11"
      version: ${{ inputs.version }}
      application_type: Device
      deployment_config_file: ecs-task-defn.json
      project_name: my-device
      artifactory_docker_repository: aci-rta-artefact-hub-docker-local.artifactory-ehv.ta.philips.com:443
      dockerfile_path: Dockerfile
      publish_artifact: ${{ inputs.publish_artifact }}
      artifactory_url: https://artifactory-ehv.ta.philips.com
    secrets:
      SONAR_HOST_URL: ${{ secrets.SONAR_HOST_URL }}
      SONAR_TOKEN: ${{ secrets.SONAR_TOKEN }}
      BLACKDUCK_TOKEN: ${{ secrets.BLACKDUCK_TOKEN }}
      ARTIFACTORY_USERNAME: ${{ secrets.ARTIFACTORY_USERNAME }}
      ARTIFACTORY_PASSWORD: ${{ secrets.ARTIFACTORY_PASSWORD }}
      ARTIFACTORY_TOKEN: ${{ secrets.ARTIFACTORY_TOKEN }}
      AQUA_SCAN_TOKEN: ${{ secrets.AQUA_SCAN_TOKEN }}
      AQUA_API_KEY: ${{ secrets.AQUA_API_KEY }}
      AQUA_API_SECRET: ${{ secrets.AQUA_API_SECRET }}
```

### For Python Algorithms

Create `.github/workflows/ci-caller-my-algorithm.yml`:

```yaml
name: CI - My Algorithm

on:
  workflow_dispatch:
    inputs:
      publish_artifact:
        description: Enable artifact publishing to Artifactory
        type: boolean
        required: false
        default: false
      version:
        description: Version for Docker image and artifacts (required)
        type: string
        required: true

jobs:
  build-test-scan-publish:
    uses: ./.github/workflows/ci-python-project-reusable-workflow.yml
    with:
      working_directory: algorithm/my-algorithm
      python_version: "3.11"
      version: ${{ inputs.version }}
      application_type: Algorithm
      deployment_config_file: lambda-deployment.json
      project_name: my-algorithm
      artifactory_docker_repository: aci-rta-artefact-hub-docker-local.artifactory-ehv.ta.philips.com:443
      dockerfile_path: Dockerfile
      publish_artifact: ${{ inputs.publish_artifact }}
      artifactory_url: https://artifactory-ehv.ta.philips.com
    secrets:
      SONAR_HOST_URL: ${{ secrets.SONAR_HOST_URL }}
      SONAR_TOKEN: ${{ secrets.SONAR_TOKEN }}
      BLACKDUCK_TOKEN: ${{ secrets.BLACKDUCK_TOKEN }}
      ARTIFACTORY_USERNAME: ${{ secrets.ARTIFACTORY_USERNAME }}
      ARTIFACTORY_PASSWORD: ${{ secrets.ARTIFACTORY_PASSWORD }}
      ARTIFACTORY_TOKEN: ${{ secrets.ARTIFACTORY_TOKEN }}
      AQUA_SCAN_TOKEN: ${{ secrets.AQUA_SCAN_TOKEN }}
      AQUA_API_KEY: ${{ secrets.AQUA_API_KEY }}
      AQUA_API_SECRET: ${{ secrets.AQUA_API_SECRET }}
```

### For Rules

Create `.github/workflows/ci-caller-my-rule.yml`:

```yaml
name: CI - My Rule

on:
  push:
    paths:
      - 'rules/**'

jobs:
  test-and-scan:
    uses: ./.github/workflows/ci-maven-rule-reusable-workflow.yml
    with:
      working_directory: rules/MyRule
      java_version: "17"
      rule_name: MyRule
      publish_artifact: ${{ github.ref == 'refs/heads/develop' }}
      artifactory_url: https://artifactory-ehv.ta.philips.com
    secrets:
      SONAR_HOST_URL: ${{ secrets.SONAR_HOST_URL }}
      SONAR_TOKEN: ${{ secrets.SONAR_TOKEN }}
      BLACKDUCK_TOKEN: ${{ secrets.BLACKDUCK_TOKEN }}
      ARTIFACTORY_USERNAME: ${{ secrets.ARTIFACTORY_USERNAME }}
      ARTIFACTORY_PASSWORD: ${{ secrets.ARTIFACTORY_PASSWORD }}
```

---

## What Happens After You Push?

### Automatic Actions

When you push code or create a pull request:

1. ✅ **Code is checked out**
2. ✅ **Tests run automatically**
3. ✅ **Security scans execute (MANDATORY - cannot be disabled):**
   - SonarQube (code quality)
   - CodeQL (security vulnerabilities)
   - BlackDuck (dependency security)
   - AquaSec (container image security with SBOM)
4. ✅ **Reports are generated**
5. ✅ **Artifacts are built** (Docker images and deployment configs)

**Note:** All four security scans are mandatory and will always run. The workflow will fail if any scan does not pass its configured thresholds.

### Where Your Artifacts Go

**Customer Name Extraction:**
The CI/CD pipeline automatically extracts your customer identifier from the repository name pattern `aci-<customer>-codev`:
- `aci-uls-mos-codev` → customer: `uls-mos`
- `aci-medtech-codev` → customer: `medtech`

This customer identifier is used in all Artifactory paths:

| Project Type | Artifacts | Location in Artifactory |
|-------------|----------|------------------------|
| Python Device | Docker image + deployment ZIP | Docker: `aci-rta-artefact-hub-docker-local/my-device:1.0.0`<br>Config: `{customer}/Device/my-device/1.0.0/` |
| Python Algorithm | Docker image + deployment ZIP | Docker: `aci-rta-artefact-hub-docker-local/my-algorithm:1.0.0`<br>Config: `{customer}/Algorithm/my-algorithm/1.0.0/` |
| Rules | `MyRule-drl-{version}.zip` | `{customer}/rules/MyRule/{version}/` |

*Note: `{customer}` is automatically extracted from your repository name*

### Versioning

Versions must be provided as input when triggering workflows:
- **Format:** Semantic versioning (e.g., `1.0.0`, `1.2.3`, `2.0.0-beta`)
- **Required:** Version is mandatory for all workflow runs
- **Usage:** Used for Docker image tagging and deployment artifact naming

---

## Common Questions

### How do I test my code locally?

**Python (Devices/Algorithms):**
```bash
cd devices/my-device  # or algorithm/my-algorithm
pip install -r requirements.txt
pip install -e .
pytest

# Test Docker build
docker build -t my-project:test .
docker run my-project:test
```

**Rules:**
```bash
cd rules/MyRule/tests
mvn clean test
```

### How do I see test results?

1. Go to **GitHub Actions** tab in the repository
2. Click on your workflow run
3. View the summary with test counts and coverage

### When are artifacts published?

Artifacts are published when:
- You trigger the workflow manually via `workflow_dispatch`
- You set `publish_artifact: true` in the workflow input
- You provide a valid version number

Workflows only run on manual trigger with version input.

### What if my build fails?

1. Check the **GitHub Actions** logs
2. Look for error messages in:
   - Build step
   - Test step
   - Security scan steps
3. Fix the issues locally
4. Push the fix

### How do I update my project?

1. Make changes to your code
2. Test locally
3. Commit and push
4. CI/CD runs automatically

---

## Checklist Before Pushing

- [ ] My code follows the correct folder structure
- [ ] I have `requirements.txt` (Python Devices/Algorithms) or `pom.xml` (Rules)
- [ ] I have a `Dockerfile` (Python projects)
- [ ] I have deployment config: `ecs-task-defn.json` (Device) or `lambda-deployment.json` (Algorithm)
- [ ] I have written tests
- [ ] Tests pass locally
- [ ] Docker image builds successfully locally
- [ ] I created a workflow file in `.github/workflows/`
- [ ] Workflow file has the correct application_type and deployment_config_file
- [ ] I'm pushing to a feature branch first

---

## Getting Help

- **Technical docs:** See `README.md` in each folder
- **Example projects:**
  - `devices/example-device/` (Python)
  - `algorithm/example-algorithm/` (Java)
  - `rules/example-rule/` (Rules)
- **Workflow examples:** `.github/workflows/ci-caller-example-*.yml`

---

## Summary: Your Journey

```
1. Create project folder → 2. Write code → 3. Write tests → 4. Test locally
                                                                     ↓
                                                            5. Create workflow
                                                                     ↓
6. CI tests pass ← Push to GitHub ← Commit changes
        ↓
7. Create PR
        ↓
8. Merge to develop
        ↓
9. ✅ Artifact published to Artifactory
```

**That's it! You're ready to contribute.** 🎉
