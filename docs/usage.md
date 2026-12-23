# Reusable workflows usage

This page lists the parameters used by the different workflows.

All these reusable workflows are intended to be called from application repositories like:

```yml
jobs:
  job_name:
    name: Executing my reusable workflow
    uses: LedgerHQ/ledger-app-workflows/.github/workflows/reusable_<name>.yml@vx
    with:
      parameter1: parameter_value
```

## Reusable Build

In order to build an App, this workflow can use the following input parameters:

| Parameter                    | Required | Default value             | Comment                                                                                                     |
| ---------------------------- | -------- | ------------------------- | ----------------------------------------------------------------------------------------------------------- |
| app_repository               | ❌       | `github.repository`       | The GIT repository to build                                                                                 |
| app_branch_name              | ❌       | `github.ref`              | The GIT branch to build                                                                                     |
| flags                        | ❌       |                           | Additional compilation flags                                                                                |
| use_case                     | ❌       |                           | The use case to build the application for                                                                   |
| upload_app_binaries_artifact | ❌       |                           | The name of the artifact containing the built app binaries                                                  |
| upload_as_lib_artifact       | ❌       |                           | Prefixes for the built app binaries                                                                         |
| run_for_devices              | ❌       | *ALL*                     | The list of device(s) on which the CI will run                                                              |
| builder                      | ❌       | `ledger-app-builder-lite` | The docker image to build the application in                                                                |
| sdk_reference                | ❌       |                           | A SDK reference to checkout before building the app                                                         |
| cargo_ledger_build_args      | ❌       |                           | Additional arguments to pass to the cargo                                                                   |
| build_comparison             | ❌       | `false`                   | Whether to build the target branch and report ELF size diffs on PRs                                         |
| enable_stack_consumption     | ❌       | `false`                   | Enable stack consumption tracking (`DEBUG_OS_STACK_CONSUMPTION=1` for C, `--features stack_usage` for Rust) |
| artifact_retention_days      | ❌       |                           | Retention (days) for the uploaded build artifacts. Empty uses the repo/org default                          |
| use_cmake                    | ❌       | `false`                   | Build C apps with their CMake presets (one per device, `nanos2` for `nanosp`) instead of make               |

In addition, the following secret can be used:

| Parameter | Required | Default value | Comment                                 |
| --------- | -------- | ------------- | --------------------------------------- |
| token     | ❌       |               | A token passed from the caller workflow |

## Reusable App Release

This workflow builds the application for all compatible devices and creates a GitHub release with ELF binaries attached.
Release notes are automatically extracted from `CHANGELOG.md`.

| Parameter             | Required | Default value             | Comment                                                         |
| --------------------- | -------- | ------------------------- | --------------------------------------------------------------- |
| app_repository        | ❌       | `github.repository`       | The GIT repository to release                                   |
| app_ref_name          | ❌       | `github.ref_name`         | The GIT reference to build                                      |
| builder               | ❌       | `ledger-app-builder-lite` | The docker image to build the application in                    |
| use_cases             | ❌       | `["default"]`             | JSON list of the manifest use cases to build                    |
| publish_test_binaries | ❌       | `false`                   | Publish the `test-binaries` pre-release instead of a release    |

The workflow also checks before building that the tag being released matches the latest version in `CHANGELOG.md` (for C apps) or the version in `Cargo.toml` (for Rust apps).

The `default` use case gives the `app-<app_ref_name>-<device>.elf` files. Any other use case gives the `app-<app_ref_name>-<use_case>-<device>.elf` files.

### Test binaries for swap tests

With `publish_test_binaries: true`, the workflow does not create a normal release and does not check the changelog.
It updates the rolling pre-release tagged `test-binaries`:

- One `<use_case>.zip` file per use case, with the `build/<device>/...` files of all devices.
- Each run replaces the files, then moves the `test-binaries` tag to the built commit.
- Set `app_ref_name` to a commit SHA, so that the tag points to the commit that was built.

The swap tests of other apps download these files instead of building the app. Example:

```yaml
jobs:
  publish_test_binaries:
    permissions:
      contents: write       # Needed to create the tag and the pre-release
      actions: write        # Needed for upload-artifact
      pull-requests: write  # Needed by the reusable build workflow
      packages: read        # Needed to pull the app-builder image
    uses: LedgerHQ/ledger-app-workflows/.github/workflows/reusable_app_release.yml@v1
    with:
      app_ref_name: ${{ github.sha }}
      publish_test_binaries: true
      use_cases: '["use_test_keys", "dbg_use_test_keys"]'
```

In addition, the following secret can be used:

| Parameter | Required | Default value | Comment                                 |
| --------- | -------- | ------------- | --------------------------------------- |
| token     | ❌       |               | A token passed from the caller workflow |

## Reusable Ragger tests

In order to test an App, this workflow can use the following input parameters:

| Parameter                            | Required | Default value            | Comment                                                                                                                           |
| ------------------------------------ | -------- | ------------------------ | --------------------------------------------------------------------------------------------------------------------------------- |
| app_repository                       | ❌       | `github.repository`      | The GIT repository to test                                                                                                        |
| app_branch_name                      | ❌       | `github.ref`             | The GIT branch to test                                                                                                            |
| test_dir                             | ❌       | `ledger_app.toml` config | The directory where the Python tests are stored                                                                                   |
| download_app_binaries_artifact       | ✅       |                          | The name of the artifact containing the app binaries to be tested                                                                 |
| additional_app_binaries_artifact     | ❌       |                          | The name of the artifact containing the additional app binaries                                                                   |
| additional_app_binaries_artifact_dir | ❌       |                          | The directory where the additional app binaries will be downloaded                                                                |
| lib_binaries_artifact                | ❌       |                          | The name of the artifact containing the library binaries                                                                          |
| lib_binaries_artifact_dir            | ❌       |                          | The directory where the additional lib binaries will be downloaded                                                                |
| run_for_devices                      | ❌       | *ALL*                    | The list of device(s) on which the CI will run                                                                                    |
| upload_snapshots_on_failure          | ❌       | `true`                   | Enable or disable upload of tests snapshots if the job fails                                                                      |
| regenerate_snapshots                 | ❌       | `false`                  | Clean snapshots, regenerate them, commit the changes in a branch, and open a PR                                                   |
| test_filter                          | ❌       |                          | Specify an expression which implements a substring match on the test names                                                        |
| test_options                         | ❌       |                          | Specify optional parameters to be passed to the running test                                                                      |
| container_image                      | ❌       |                          | Optional container image to run the ragger_tests job                                                                              |
| capture_file                         | ❌       |                          | Optional file name to capture pytest logs into an artifact                                                                        |
| post_stack_consumption               | ❌       | `false`                  | Post a stack consumption summary on PRs. Requires `reusable_build` with `enable_stack_consumption` and `build_comparison` enabled |
| artifact_retention_days              | ❌       |                          | Retention period (days) for the artifacts uploaded by this workflow. Empty uses the repo/org default                              |
| delete_input_artifacts_after_test    | ❌       | `false`                  | Delete the downloaded app binary artifacts once tests are done (skip retention)                                                   |
| test_splits                          | ❌       | `1`                      | Split the tests of each device into N jobs (`pytest-split`), balanced with `<test_dir>/.test_durations` if present                |

In addition, the following secrets can be used:

| Parameter           | Required | Default value  | Comment                                                                                |
| ------------------- | -------- | -------------- | -------------------------------------------------------------------------------------- |
| token               | ❌       | `github.token` | A token passed from the caller workflow; needed for private repositories or submodules |
| secret_test_options | ❌       |                | A string of secret options to be given to `pytest`                                     |

With `test_splits` greater than 1, each device runs N jobs, named `(<device>, <group>)`. A summary job
per device, named `(<device>)` as an unsplit job, fails if any of its groups failed or has no result,
so required status checks keep the same names. It also merges the results of the groups: the stack
consumption summary (artifact, job summary and PR comment) lists all the tests with the overall worst
case, and the coverage reports are merged into the `coverage-<device>` lcov file (without HTML
report). The captured pytest logs are concatenated. To balance the groups by duration rather than by
test count, commit a `<test_dir>/.test_durations` file generated with
`pytest --store-durations --durations-path=<test_dir>/.test_durations` (requires `pytest-split`).

## Reusable Ragger tests coverage

This workflow measures the firmware C code coverage exercised by the Ragger functional tests: it builds the application with debug symbols, then runs the Ragger tests with coverage tracing enabled, producing an lcov file and an HTML report as the `coverage-<device>` artifact(s). When a Codecov token is provided, the lcov file is also uploaded to codecov.io under the `functionaltests` flag.

It can use the following input parameters:

| Parameter        | Required | Default value             | Comment                                                                           |
| ---------------- | -------- | ------------------------- | --------------------------------------------------------------------------------- |
| app_repository   | ❌       | `github.repository`       | The GIT repository to test                                                        |
| app_branch_name  | ❌       | `github.ref`              | The GIT branch to test                                                            |
| flags            | ❌       | `DEBUG=1`                 | Compilation flags. Must produce an ELF with debug symbols                         |
| use_case         | ❌       |                           | Manifest use case to build the application for. Ignored if `flags` is set         |
| run_for_devices  | ❌       | *ALL*                     | The list of device(s) on which the CI will run                                    |
| builder          | ❌       | `ledger-app-builder-lite` | The docker image to build the application in                                      |
| sdk_reference    | ❌       |                           | A SDK reference to checkout before building the app                               |
| test_filter      | ❌       |                           | Specify an expression which implements a substring match on the test names        |
| test_options     | ❌       |                           | Specify optional parameters to be passed to the running test                      |
| coverage_exclude | ❌       |                           | Comma-separated source paths to exclude from coverage (e.g. a vendored submodule) |
| container_image  | ❌       |                           | Optional container image to run the ragger tests                                  |
| test_splits      | ❌       | `1`                       | Split the tests of each device into N jobs                                        |

In addition, the following secrets can be used:

| Parameter           | Required | Default value | Comment                                                                                              |
| ------------------- | -------- | ------------- | ---------------------------------------------------------------------------------------------------- |
| token               | ❌       |               | A token passed from the caller workflow (used to checkout/build the app)                             |
| secret_test_options | ❌       |               | A string of secret options to be given to pytest                                                     |
| codecov_token       | ❌       |               | Codecov token; if provided, the lcov file is uploaded to codecov.io under the `functionaltests` flag |

## Reusable Erase Artifact

This workflow deletes one or more previously uploaded artifacts, using [`geekyeggo/delete-artifact`](https://github.com/geekyeggo/delete-artifact). It is used internally by `reusable_ragger_tests` (`delete_input_artifacts_after_test`), but can also be called directly from an App repository.

| Parameter     | Required | Default value | Comment                                                                     |
| ------------- | -------- | ------------- | --------------------------------------------------------------------------- |
| artifact_name | ✅       |               | Name(s) of the artifact(s) to delete, one per line. Empty lines are ignored |
| use_glob      | ❌       | `true`        | Whether `artifact_name` should be treated as a glob pattern                 |
| fail_on_error | ❌       | `false`       | Whether to fail the job if an artifact is not found                         |

## Reusable Memory Profiling

This workflow bundles the whole memory profiling pipeline: it builds the application with memory profiling enabled, runs the Ragger functional tests while capturing the Speculos output, then processes the captured logs with the SDK `valground` tool to detect memory leaks (the job fails if a leak is reported).

It can use the following input parameters:

| Parameter       | Required | Default value                | Comment                                                                    |
| --------------- | -------- | ---------------------------- | -------------------------------------------------------------------------- |
| app_repository  | ❌       | `github.repository`          | The GIT repository to test                                                 |
| app_branch_name | ❌       | `github.ref`                 | The GIT branch to test                                                     |
| flags           | ❌       | `DEBUG=1 MEMORY_PROFILING=1` | Compilation flags. Must enable at least `DEBUG=1 MEMORY_PROFILING=1`       |
| use_case        | ❌       |                              | Manifest use case to build the app for. Ignored if `flags` is set          |
| run_for_devices | ❌       | *ALL*                        | The list of device(s) on which the CI will run                             |
| builder         | ❌       | `ledger-app-builder-lite`    | The docker image to build the application in                               |
| sdk_reference   | ❌       |                              | A SDK reference to checkout before building the app                        |
| test_filter     | ❌       |                              | Specify an expression which implements a substring match on the test names |
| test_options    | ❌       |                              | Specify optional parameters to be passed to the running test               |
| test_splits     | ❌       | `1`                          | Split the tests of each device into N jobs                                 |

In addition, the following secrets can be used:

| Parameter           | Required | Default value | Comment                                          |
| ------------------- | -------- | ------------- | ------------------------------------------------ |
| token               | ❌       |               | A token passed from the caller workflow          |
| secret_test_options | ❌       |               | A string of secret options to be given to pytest |

## Reusable Guideline Enforcer

In order to check an App, this workflow can use the following input parameters:

| Parameter       | Required | Default value       | Comment                                        |
| --------------- | -------- | ------------------- | ---------------------------------------------- |
| app_repository  | ❌       | `github.repository` | The GIT repository to build                    |
| run_for_devices | ❌       | *ALL*               | The list of device(s) on which the CI will run |

In addition, the following secret can be used:

| Parameter | Required | Default value  | Comment                                                                                                                               |
| --------- | -------- | -------------- | ------------------------------------------------------------------------------------------------------------------------------------- |
| git_token | ❌       | `github.token` | A token used as authentication for GIT operations, forwarded to every dispatched check; needed for private repositories or submodules |

On pull requests, if the repository owns a `CHANGELOG` file, this workflow checks whether it has been
updated by the PR. The verdict is always recorded in the job summary, and the check is **not blocking
by default**:

- if the `CHANGELOG` is updated, the check passes ;
- if the `CHANGELOG` is **not** updated, a warning annotation is emitted but the workflow does **not**
  fail (typo fixes, snapshot updates, ...) ;
- if the PR **changes the application version** (`APPVERSION*` in the `Makefile` for C apps, or the
  package `version` in `Cargo.toml` for Rust apps) **without** updating the `CHANGELOG`, the check
  **fails**: a version bump must always be documented.

| CHANGELOG present | updated | version changed | verdict | Local (VSCode) | CI                                    |
| ----------------- | ------- | --------------- | ------- | -------------- | ------------------------------------- |
| no                | –       | –               | `skip`  | ℹ️ status      | ℹ️ job summary                        |
| yes               | yes     | –               | `ok`    | ✅ status      | ✅ job summary                        |
| yes               | no      | no              | `soft`  | ⚠️ status      | ⚠️ job summary + annotation           |
| yes               | no      | yes             | `hard`  | ❌ status      | ❌ job summary + annotation + failure |

This check can be entirely bypassed by adding the `no_changelog` label to the PR. The label is read
from the triggering event, so adding it does not, by itself, re-trigger the workflow: if the check
already ran, push a new commit so a fresh run picks up the label (or make the caller workflow listen
to the `labeled` pull-request activity type).

This check is also part of `check_all.sh` and can be run locally with `check_all.sh -c changelog`.
When run locally it is purely informational (it never fails) and compares the current branch against
the default branch (`origin/HEAD`, falling back to `origin/main`/`origin/master`).

## Reusable Lint

In order to check an App, this workflow can use the following input parameters:

| Parameter    | Required | Default value | Comment                                                                                             |
| ------------ | -------- | ------------- | --------------------------------------------------------------------------------------------------- |
| source       | ✅       |               | The source directory to lint (space-separated list is supported)                                    |
| repo_is_tool | ❌       | `false`       | Set to `true` for tool repos (no manifest file): skips language detection and always runs C linting |
| version      | ❌       | 14            | ⚠️ **DEPRECATED** - The `clang-format` version to use                                               |
| extensions   | ❌       | `h,c,proto`   | ⚠️ **DEPRECATED** - The file extensions to lint, comma-separated                                    |

## Reusable Python Checks

In order to check an App, this workflow can use the following input parameters:

| Parameter             | Required | Default value       | Comment                                                                              |
| --------------------- | -------- | ------------------- | ------------------------------------------------------------------------------------ |
| app_repository        | ❌       | `github.repository` | The GIT repository to build                                                          |
| app_branch_name       | ❌       | `github.ref`        | The GIT branch to build                                                              |
| run_type_check        | ✅       | `false`             | Whether to run mypy type check                                                       |
| req_directory         | ❌       |                     | The directory containing the `requirements.txt`                                      |
| setup_directory       | ❌       |                     | The directory containing the `setup.cfg`                                             |
| src_directory         | ✅       |                     | The directory containing the python sources to check (relative to `setup_directory`) |
| additional_packages   | ❌       |                     | Additional packages to install                                                       |

## Reusable Yaml Lint

In order to check an App, this workflow can use the following input parameters:

| Parameter   | Required | Default value | Comment        |
| ----------- | -------- | ------------- | -------------- |
| file_or_dir | ❌       | `.`           | Files to check |

## Reusable Spell Checks

In order to check an App, this workflow can use the following input parameters:

| Parameter         | Required | Default value       | Comment                                                 |
| ----------------- | -------- | ------------------- | ------------------------------------------------------- |
| app_repository    | ❌       | `github.repository` | The GIT repository to check                             |
| app_branch_name   | ❌       | `github.ref`        | The GIT branch to check                                 |
| check_filenames   | ❌       | `true`              | Whether to check filenames for misspellings             |
| ignore_words_list | ❌       |                     | Comma-separated list of words to ignore                 |
| ignore_words_file | ❌       |                     | Path to a file containing words to ignore               |
| src_path          | ❌       |                     | Comma-separated list of paths to check for misspellings |
| skip_path         | ❌       |                     | Comma-separated list of paths to skip for misspellings  |

## Reusable CodeQL Checks

In order to build an App, this workflow can use the following input parameters:

| Parameter       | Required | Default value             | Comment                                             |
| --------------- | -------- | ------------------------- | --------------------------------------------------- |
| app_repository  | ❌       | `github.repository`       | The GIT repository to build                         |
| app_branch_name | ❌       | `github.ref`              | The GIT branch to build                             |
| run_for_devices | ❌       | *ALL*                     | The list of device(s) on which the CI will run      |
| builder         | ❌       | `ledger-app-builder-lite` | The docker image to build the application in        |
| flags           | ❌       |                           | Additional compilation flags                        |
| sdk_reference   | ❌       |                           | A SDK reference to checkout before building the app |
| use_cmake       | ❌       | `false`                   | Build with the app CMake presets instead of make    |

In addition, the following secrets can be used:

| Parameter | Required | Default value  | Comment                                                                                |
| --------- | -------- | -------------- | -------------------------------------------------------------------------------------- |
| token     | ❌       | `github.token` | A token passed from the caller workflow; needed for private repositories or submodules |

For this workflow, it is important to also set the secrets for called workflow. For example:

```yml
jobs:
  analyse:
    name: Call Ledger CodeQL analysis
    uses: LedgerHQ/ledger-app-workflows/.github/workflows/reusable_codeql_checks.yml@v1
    secrets:
      token: ${{ secrets.GITHUB_TOKEN }}
```

## Reusable Unit Tests

In order to test an App, this workflow can use the following input parameters:

| Parameter              | Required | Default value             | Comment                                                                                                                           |
| ---------------------- | -------- | ------------------------- | --------------------------------------------------------------------------------------------------------------------------------- |
| app_repository         | ❌       | `github.repository`       | The GIT repository to test                                                                                                        |
| app_branch_name        | ❌       | `github.ref`              | The GIT branch to test                                                                                                            |
| test_directory         | ❌       |                           | Only used (and required) for tool/SDK repos with `repo_is_tool: true`                                                             |
| builder                | ❌       | `ledger-app-builder-lite` | The docker image to build the application in                                                                                      |
| additional_packages    | ❌       |                           | Additional packages to install                                                                                                    |
| coverage_exclude_paths | ❌       |                           | Space-separated glob patterns to exclude from the coverage result (`/usr/*`, `/opt/*` and the test directory are always excluded) |
| enable_codecov         | ❌       | `true`                    | Whether to upload coverage to Codecov; `false` for repos that can't use it, e.g. internal (also skipped without `codecov_token`)  |
| enable_coverage        | ❌       | `true`                    | Whether to generate and report the coverage (artifact, Codecov, job summary, PR comment); `false` to only run the tests           |
| use_cmake_ut_framework | ❌       | `false`                   | Use the CMake UT framework: tests run and coverage generated in a `build/` subdirectory (else directly in the test directory)     |
| repo_is_tool           | ❌       | `false`                   | Set to `true` for tool/SDK repos (no `ledger_app.toml`): uses `test_directory` directly instead of reading from the manifest      |
| sdk_reference          | ❌       |                           | A SDK reference to checkout in `BOLOS_SDK` before building the tests                                                              |

In addition, the following secrets can be used:

| Parameter     | Required | Default value  | Comment                                                                                |
| ------------- | -------- | -------------- | -------------------------------------------------------------------------------------- |
| token         | ❌       | `github.token` | A token passed from the caller workflow; needed for private repositories or submodules |
| codecov_token | ❌       |                | The Codecov token used to authorize the coverage upload                                |

Pass only the secrets the workflow needs (preferred over `secrets: inherit`). On pull
requests, the workflow also posts a coverage comment and (optionally) publishes native
GitHub PR coverage; for these the calling job's token must grant the matching permissions,
otherwise they simply degrade (no comment / no native coverage) without failing the run:

```yml
jobs:
  job_unit_test:
    name: Call Ledger unit_test
    uses: LedgerHQ/ledger-app-workflows/.github/workflows/reusable_unit_tests.yml@v1
    # test_directory is deprecated and auto-detected from ledger_app.toml
    secrets:
      codecov_token: ${{ secrets.CODECOV_TOKEN }}
      token: ${{ secrets.GITHUB_TOKEN }}
    permissions:
      contents: read
      actions: write        # upload/download the coverage artifact
      pull-requests: write  # post the coverage comment on PRs
      code-quality: write   # native GitHub PR coverage (requires the repo's "Code Quality" feature)
```

The Codecov view (and its PR comment) can additionally be tuned per repository with a
`codecov.yml`, e.g. to exclude paths from Codecov itself:

```yml
ignore:
  - "tests"
```

## Reusable ClusterFuzzLite Tests

In order to test an App, this workflow can use the following input parameters:

| Parameter        | Required | Default value | Comment                                                                   |
| ---------------- | -------- | ------------- | ------------------------------------------------------------------------- |
| exec_mode        | ✅       |               | Execution mode: `github.event_name` (`pull_request`, `push`, `schedule`)' |
| seconds_pr       | ❌       | 300           | Fuzzing duration in seconds for Pull Requests                             |
| seconds_push     | ❌       | 600           | Fuzzing duration in seconds when push on branch                           |
| seconds_schedule | ❌       | 18000         | Fuzzing duration in seconds for scheduled tasks                           |

## Reusable Swap Tests

In order to test an App, this workflow can use the following input parameters:

| Parameter                      | Required | Default value                                                                                  | Comment                                                                         |
| ------------------------------ | -------- | ---------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------- |
| app_repository                 | ❌       | `github.repository`                                                                            | The GIT repository to test                                                      |
| app_branch_name                | ❌       | `github.ref`                                                                                   | The GIT branch to test                                                          |
| download_app_binaries_artifact | ❌       |                                                                                                | If not provided, the workflow will build the app to test                        |
| exchange_repository            | ❌       | `LedgerHQ/app-exchange-dev` if `app_repository` ends with `-dev`, else `LedgerHQ/app-exchange` | The GIT repository to build Exchange from                                       |
| exchange_binaries_artifact     | ❌       |                                                                                                | If not provided, the workflow will build Exchange from `exchange_repository`    |
| ethereum_repository            | ❌       | `LedgerHQ/app-ethereum-dev` if `app_repository` ends with `-dev`, else `LedgerHQ/app-ethereum` | The GIT repository to build Ethereum from                                       |
| ethereum_binaries_artifact     | ❌       |                                                                                                | If not provided, the workflow will build Ethereum from `ethereum_repository`    |
| regenerate_snapshots           | ❌       | `false`                                                                                        | Clean snapshots, regenerate them, commit the changes in a branch, and open a PR |

In addition, the following secret can be used:

| Parameter | Required | Default value  | Comment                                                                                |
| --------- | -------- | -------------- | -------------------------------------------------------------------------------------- |
| token     | ❌       | `github.token` | A token passed from the caller workflow; needed for private repositories or submodules |

## Reusable pypi deployment

In order to deploy a package, this workflow can use the following input parameters:

| Parameter             | Required | Default value                | Comment                                                                                                                               |
| --------------------- | -------- | ---------------------------- | ------------------------------------------------------------------------------------------------------------------------------------- |
| repository_name       | ❌       | `github.repository`          | The GIT repository to deploy                                                                                                          |
| branch_name           | ❌       | `github.ref`                 | The GIT branch to deploy                                                                                                              |
| package_name          | ✅       |                              | The name of the package                                                                                                               |
| package_directory     | ❌       | `.`                          | The directory where the Python package lies                                                                                           |
| dry_run               | ❌       | `false`                      | Whether to run all pre-publishing steps but skips the actual publishing                                                               |
| publish               | ✅       | `true`                       | Whether the package should be published                                                                                               |
| release               | ❌       | `true`                       | Whether the package should be packaged as a release                                                                                   |
| runs_on               | ❌       | public-ledgerhq-shared-small | The type of runner to use                                                                                                             |
| container             | ❌       |                              | The container image that should be used to run the job                                                                                |
| python_version        | ❌       | `3.12`                       | The Python version to set up, used only when neither `container` nor `docker_image_artifact` is given                                 |
| workspace_mark_safe   | ❌       | `false`                      | Mark the workspace as safe for git, needed for jobs running in containers with root UID                                               |
| docker_image_artifact | ❌       |                              | Name of a Docker image artifact (tar) built by a previous job to use as the execution container. Mutually exclusive with `container`. |

The workflow targets SLSA Build L3:

- The `build` job builds the package without the `id-token` permission, so the package code cannot sign anything.
- The `publish` job runs no package code. It checks the package digests, generates the build provenance, then uploads,
  signs and releases the package.
- When publishing, `repository_name` and `branch_name` must keep their default values, and the package is built from
  `github.sha`. Other values are only allowed for test builds (`publish: false` or `dry_run: true`).

The provenance of a published package can be verified with:

```bash
gh attestation verify <package file> \
  --repo <owner>/<repository> \
  --signer-workflow LedgerHQ/ledger-app-workflows/.github/workflows/reusable_pypi_deployment.yml
```

## Reusable crates deployment

In order to deploy a crate, this workflow can use the following input parameters:

| Parameter         | Required | Default value       | Comment                                                                 |
| ----------------- | -------- | ------------------- | ----------------------------------------------------------------------- |
| repository_name   | ❌       | `github.repository` | The GIT repository to deploy                                            |
| branch_name       | ❌       | `github.ref`        | The GIT branch to deploy                                                |
| package_directory | ❌       | `.`                 | The directory where the rust codebase lies                              |
| dry_run           | ❌       | `false`             | Whether to run all pre-publishing steps but skips the actual publishing |
| publish           | ✅       | `true`              | Whether the package should be published                                 |
| release           | ❌       | `true`              | Whether the package should be packaged as a release                     |

The workflow meets SLSA Build L3:

- The `build` job packages the crate with no token. The `publish` job attests and uploads that exact `.crate`, without
  running code from the repository.
- When publishing, `repository_name` and `branch_name` must be the calling repository and ref.

To verify a published crate:

```sh
gh attestation verify <crate>-<version>.crate \
  --repo <owner>/<repository> \
  --signer-workflow LedgerHQ/ledger-app-workflows/.github/workflows/reusable_crates_deployment.yml \
  --deny-self-hosted-runners
```

## Reusable docker deployment

In order to build and deploy a docker image, this workflow can use the following input parameters:

| Parameter           | Required | Default value       | Comment                                                                                               |
| ------------------- | -------- | ------------------- | ----------------------------------------------------------------------------------------------------- |
| app_repository      | ❌       | `github.repository` | The GIT repository to deploy                                                                          |
| app_ref             | ❌       | `github.ref`        | The GIT branch to deploy                                                                              |
| image_name          | ✅       |                     | The docker image name to build                                                                        |
| build_dir           | ❌       | `.`                 | The directory from where to perform the build                                                         |
| dockerfile_path     | ❌       | `./Dockerfile`      | The path to the dockerfile to build                                                                   |
| build_args          | ❌       |                     | Extra args to pass to docker build                                                                    |
| dry_run             | ❌       | `false`             | To perform a build but skip publishing steps                                                          |
| jfrog_instance      | ❌       |                     | hostname of the jfrog instance to deploy to                                                           |
| jfrog_registry_name | ❌       |                     | registry within the instance to publish to                                                            |
| runs_on             | ❌       | `ubuntu-26.04`      | The type of runner to use                                                                             |
| outputs             | ❌       |                     | type and location of the output. Useful to test the built image in the same workflow it was built in. |

In addition, the following secret can be used:

| Parameter | Required | Default value | Comment                                      |
| --------- | -------- | ------------- | -------------------------------------------- |
| token     | ✅       |               | A token with access to the target repository |

## Reusable Check Ethereum SDK

No parameters for this workflow

## Reusable Documentation Generation

In order to check an App, this workflow can use the following input parameters:

| Parameter       | Required | Default value       | Comment                     |
| --------------- | -------- | ------------------- | --------------------------- |
| app_repository  | ❌       | `github.repository` | The GIT repository to clone |
| app_branch_name | ❌       | `github.ref`        | The GIT branch to clone     |
| doxy_file       | ❌       | `.doxygen/Doxyfile` | Doxygen configuration file  |

## Reusable Claude Code (on-demand)

Lets Claude respond to `@claude` mentions in issue/PR comments and PR reviews. No parameters for this workflow.

In addition, the following secret can be used:

| Parameter               | Required | Default value | Comment                                    |
| ----------------------- | -------- | ------------- | ------------------------------------------ |
| claude_code_oauth_token | ✅       |               | OAuth token for the Claude Code GitHub app |

The caller workflow decides the trigger:

```yml
on:
  issue_comment:
    types: [created]
  pull_request_review_comment:
    types: [created]
  issues:
    types: [opened, assigned]
  pull_request_review:
    types: [submitted]

jobs:
  claude:
    uses: LedgerHQ/ledger-app-workflows/.github/workflows/reusable_claude.yml@v1
    secrets:
      claude_code_oauth_token: ${{ secrets.CLAUDE_CODE_OAUTH_TOKEN }}
```

## Reusable Claude Code Review

Runs Claude's generic code-review plugin automatically on every PR and posts findings as inline
comments. No parameters for this workflow.

In addition, the following secret can be used:

| Parameter               | Required | Default value | Comment                                    |
| ----------------------- | -------- | ------------- | ------------------------------------------ |
| claude_code_oauth_token | ✅       |               | OAuth token for the Claude Code GitHub app |

```yml
on:
  pull_request:
    types: [opened, synchronize, ready_for_review, reopened]

jobs:
  claude-review:
    uses: LedgerHQ/ledger-app-workflows/.github/workflows/reusable_claude_code_review.yml@v1
    secrets:
      claude_code_oauth_token: ${{ secrets.CLAUDE_CODE_OAUTH_TOKEN }}
```

## Reusable Claude Security Review

Runs a Ledger embedded-application security review (APDU reachability, clear-signing bypass,
memory safety, crypto misuse) on demand and posts the report as a PR comment. Tailored for
repositories that embed the `ledger-app-ai-instructions` submodule, but degrades gracefully
otherwise. Triggered by applying a PR label.

| Parameter                  | Required | Default value                                          | Comment                                      |
| -------------------------- | -------- | ------------------------------------------------------ | -------------------------------------------- |
| security_review_skill_path | ❌       | `ledger-app-ai-instructions/skills/SECURITY.REVIEW.md` | Path to the security-review skill definition |
| trigger_label              | ❌       | `run-security-review`                                  | PR label that triggers the review on demand  |

In addition, the following secret can be used:

| Parameter               | Required | Default value | Comment                                    |
| ----------------------- | -------- | ------------- | ------------------------------------------ |
| claude_code_oauth_token | ✅       |               | OAuth token for the Claude Code GitHub app |

The trigger label (`run-security-review` by default) must already exist on the repository —
GitHub requires a label to exist before it can be applied from the PR sidebar:

```sh
gh label create run-security-review --repo <org>/<repo> --color B60205 \
  --description "Triggers an on-demand Claude security review"
```

```yml
on:
  pull_request:
    types: [labeled]

jobs:
  security-review:
    uses: LedgerHQ/ledger-app-workflows/.github/workflows/reusable_claude_security_review.yml@v1
    secrets:
      claude_code_oauth_token: ${{ secrets.CLAUDE_CODE_OAUTH_TOKEN }}
```

## Reusable NPM Deployment

In order to deploy an npm package, this workflow can use the following input parameters:

| Parameter         | Required | Default value                   | Comment                                                                         |
| ----------------- | -------- | ------------------------------- | ------------------------------------------------------------------------------- |
| app_repository    | ❌       | `github.repository`             | The GIT repository to deploy                                                    |
| app_ref_name      | ❌       | `github.ref`                    | The GIT reference to deploy                                                     |
| package_directory | ❌       | `.`                             | The directory where the npm packages lies (where the package.json can be found) |
| dry_run           | ❌       | `false`                         | If true, runs all pre-publishing steps but run `npm publish --dry-run`          |
| jfrog_registry    | ❌       | `embedded-apps-npm-prod-public` | The package registry where the package will be pushed                           |

The workflow meets SLSA Build L3:

- The `build` job builds and packs the package with no token. The `publish` job attests and publishes that exact tarball,
  without running code from the repository.
- Unless `dry_run` is set, `app_repository` and `app_ref_name` must be the calling repository and ref.
