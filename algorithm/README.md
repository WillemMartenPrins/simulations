# Algorithms

This directory contains **Java** algorithm implementations.

## Structure

Algorithms follow the standard Maven project structure:

```
algorithm/
  <algorithm-name>/
    pom.xml                 # Maven configuration
    Dockerfile              # Container image definition
    src/
      main/java/            # Java implementation classes
      test/java/            # JUnit test classes
    README.md               # Project-specific documentation
```

Algorithms are built as Docker images and pushed to Artifactory Docker registry.

See `example-algorithm/` for a template structure.

## Creating a New Algorithm

1. **Create directory structure**: `algorithm/<your-algorithm>/`
2. **Add `pom.xml`**: Configure Maven dependencies and build settings
3. **Create `Dockerfile`**: Define container image build instructions for your algorithm
4. **Implement source code**: Create your Java classes in `src/main/java/`
5. **Write tests**: Add JUnit tests in `src/test/java/`
6. **Document your algorithm**: Update `README.md` with usage and configuration details

## CI/CD for Algorithms

Algorithms are built, tested, and published automatically using GitHub Actions.

Use the **Java reusable workflow** (`ci-java-algorithm-reusable-workflow.yml`):

1. **Configure the caller workflow**: `.github/workflows/ci-algorithm-caller.yml`
2. **Configure inputs**: Set `working_directory`, `algorithm_name`, Docker repository
3. **Automatic versioning**: Docker images are versioned based on PR number or run ID
4. **Publishing**: Docker images are pushed to Artifactory Docker registry