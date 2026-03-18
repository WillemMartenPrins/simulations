# Example Algorithm

This folder serves as a **template** for a Java algorithm project. Replace `example-algorithm` with your actual algorithm name and populate the folders described below when scaffolding your implementation.

## Structure Overview

- `pom.xml` – Maven project configuration, dependencies, and build settings
- `Dockerfile` – Container image definition for packaging the algorithm
- `src/main/java/` – Java implementation classes, utilities, and entry points
- `src/test/java/` – JUnit test classes validating algorithm behavior
- `README.md` – Project-specific documentation (this file)

## Workflow Integration

Algorithms use the shared Java CI workflow. Update your caller workflow (e.g., `.github/workflows/ci-caller-example-algorithm.yml`) so it references `./.github/workflows/ci-java-algorithm-reusable-workflow.yml` and passes:

- `working_directory: algorithm/example-algorithm`
- `java_version: "17"`
- `build_command: "mvn clean package"`
- `test_command: "mvn test"`
- `algorithm_name: example-algorithm`
- `artifactory_docker_repository: rea-docker-local/example-algorithm`
- `dockerfile_path: ./Dockerfile`

This setup ensures the reusable workflow builds, tests, scans, and publishes Docker images to Artifactory consistently with other Java algorithm contributions.
