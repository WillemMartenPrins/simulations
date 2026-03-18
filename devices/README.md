# Devices

This directory contains device models implemented as Python packages.

## Structure

Each device model follows this structure:

```
devices/
  <device-name>/
    pyproject.toml          # Package metadata and dependencies
    src/
      <device_package>/     # Python source code
    tests/                  # Unit and integration tests
    README.md               # Project-specific documentation
```

## Creating a New Device

1. **Create directory structure**: `devices/<your-device>/`
2. **Add `pyproject.toml`**: Configure package metadata, dependencies, and version
3. **Implement source code**: Create your Python package in `src/<device_package>/`
4. **Write tests**: Add unit and integration tests in `tests/`
5. **Document your device**: Update `README.md` with usage and configuration details

See `example-device/` for a template structure with folder organization and workflow integration guidance.

## CI/CD for Device Models

Device models are built, tested, and published automatically using GitHub Actions:

1. **Configure the caller workflow**: `.github/workflows/ci-device-caller.yml`
2. **Configure inputs**: Set `working_directory`, `project_type: devices`, `project_name`
3. **Automatic versioning**: Packages are versioned based on PR number or run ID
4. **Security scans**: SonarQube, CodeQL, and BlackDuck run automatically
5. **Artifact publishing**: Built packages published to Artifactory under `<repo>/devices/<device-name>/`

