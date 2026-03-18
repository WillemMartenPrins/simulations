# Example Device Model

This folder serves as a **template** for a device model project. Replace `example-device` with your actual device name and populate the folders described below when scaffolding your implementation.

## Structure Overview

- `pyproject.toml` – Package metadata, dependencies, and version information
- `src/<device_package>/` – Python package with device logic, utilities, and bindings
- `tests/` – Unit and integration tests validating device functionality
- `README.md` – Project-specific documentation (this file)

## Workflow integration

The device project relies on the shared Python CI workflow. Update your caller workflow (e.g., `.github/workflows/ci-caller-example-device.yml`) so it references `./.github/workflows/ci-python-project-reusable-workflow.yml` and passes:

- `working_directory: devices/example-device`
- `python_version`, `project_type`, and `project_name` for your device
- Optional flags such as `publish_artifact` and `artifactory_url` when publishing packages

This setup ensures the reusable workflow builds, tests, scans, and publishes the device package consistently with other Python-based contributions.
