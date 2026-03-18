# Example Rule Model

This is a **template** for a Drools rule module with a complete test setup. Use this as a reference when creating your own rule projects.

## What's Included

This example demonstrates:
- **Heart rate monitoring rules** (high/low/normal detection)
- **JUnit 5 test suite** with comprehensive test coverage
- **Maven configuration** with Drools and JaCoCo
- **JSON configuration files** for application settings and filters

## Project Structure

```
example-rule/
├── tests/
│   ├── pom.xml                          # Maven configuration with dependencies
│   ├── ExampleRule.drl                  # Drools rule definitions
│   ├── ExampleRule.drl.sha256           # SHA256 checksum (MANDATORY)
│   ├── ExampleApplicationConfig.json    # Application configuration
│   ├── ExampleObservationFilter.json    # Observation filter settings
│   └── src/test/java/
│       └── com/philips/rea/rules/example/
│           └── ExampleRuleTest.java     # JUnit 5 test class
└── README.md                            # This file
```

## Getting Started

**To create your own rule:**

1. **Copy this structure** to a new directory (e.g., `rules/my-rule/`)
2. **Update `tests/pom.xml`:**
   - Change `artifactId` to `my-rule-tests`
   - Update `name` and `description`
3. **Create your DRL file** in `tests/` (e.g., `MyRule.drl`)
4. **🔐 Generate SHA256 checksum** (MANDATORY):
   ```bash
   # Linux/Mac
   cd tests
   sha256sum MyRule.drl > MyRule.drl.sha256
   
   # Windows PowerShell
   cd tests
   (Get-FileHash -Algorithm SHA256 MyRule.drl).Hash.ToLower() + "  MyRule.drl" | Out-File -Encoding ASCII MyRule.drl.sha256
   ```
5. **Write your tests** in `tests/src/test/java/`
6. **Customize JSON configs** as needed
7. **Update the caller workflow** in `.github/workflows/ci-rule-caller.yml`:
   - Set `working_directory: rules/my-rule`
   - Set `rule_name: my-rule`

## Running Tests Locally

```bash
cd rules/example-rule/tests
mvn clean test
```

## Test Coverage

The example includes tests for:
- ✅ High heart rate detection (> 100 bpm)
- ✅ Low heart rate detection (< 40 bpm)
- ✅ Normal heart rate (no alert)
- ✅ Boundary conditions (exactly 101 and 39 bpm)

## CI/CD Integration

The CI workflow automatically:
1. Runs Maven tests with JaCoCo coverage
2. Executes SonarQube code quality scan
3. Runs CodeQL and BlackDuck security scans
4. Packages and publishes rule artifacts (on manual dispatch)

## Dependencies

The test project depends on:
- **rule-engine-application** (from Artifactory) - provides model classes
- **Drools 8.44.0** - rule engine
- **JUnit 5** - testing framework
- **JaCoCo** - code coverage

## Notes

- **DO NOT create source code** for `Observation`, `Alert`, etc. - these come from `rule-engine-application`
- DRL files are placed in `tests/` directory and loaded by test fixtures
- **⚠️ SHA256 MANDATORY**: Every `.drl` file MUST have a corresponding `.sha256` file
  - CI workflow will **FAIL** if any `.sha256` files are missing
  - See `rules/README.md` for detailed SHA256 creation instructions
- The CI workflow expects this exact structure for successful execution
