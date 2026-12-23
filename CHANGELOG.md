# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.130.0] - 2026-12-21

### Changed

- `reusable_pypi_deployment.yml`, `reusable_crates_deployment.yml`, `reusable_npm_deployment.yml`: SLSA Build L3. Split
  into a tokenless `build` job and a `publish` job that attests and publishes the built file as is. Publishing requires
  the source inputs to be the calling repository and ref.
- `reusable_crates_deployment.yml`: upload with HTTP `PUT` instead of `cargo publish`.
- `reusable_npm_deployment.yml`: `npm publish <tarball> --ignore-scripts`.
- `reusable_pypi_deployment.yml`: the GitHub release uses `gh release` instead of `softprops/action-gh-release`, on the
  built commit.

### Removed

- `reusable_crates_deployment.yml`: the log line printing the Artifactory credentials.

## [1.129.1] - 2026-12-23

### Fixed

- `reusable_unit_tests.yml`: when `sdk_reference` is set, the builder image SDK is fetched with the caller `token`
  (`github.token` when omitted). To fetch the private SDK of the `ledger-app-builder-dev` images, a caller other than
  the SDK repository itself must pass a `token` with read access to it, since `github.token` is limited to the caller
  repository.

## [1.129.0] - 2026-12-18

### Added

- `reusable_memory_profiling.yml`, `reusable_ragger_coverage.yml`: `use_case` input, the manifest use case to build the
  application for, as in `reusable_build.yml`. It is ignored if `flags` is set; without either, the default flags are
  unchanged (`DEBUG=1 MEMORY_PROFILING=1` and `DEBUG=1`).

## [1.128.1] - 2026-12-16

### Changed

- `reusable_pypi_deployment.yml`: when neither `container` nor `docker_image_artifact` is given, the package is built on the Python set up with `actions/setup-python`, instead of the runner's system Python. Python 3.14 of `ubuntu-26.04` lacks wheels for some dependencies, such as `pygame`.
- `reusable_pypi_deployment.yml`: the `python_version` input is now used and defaults to `3.12`; the unused `PYTHON_VERSION` environment variable is removed.

## [1.128.0] - 2026-12-16

### Added

- `reusable_app_release.yml`: `use_cases` input, a JSON list of the manifest use cases to build (default `["default"]`).
- `reusable_app_release.yml`: `publish_test_binaries` input (default `false`). When `true`, the workflow updates the rolling
  `test-binaries` pre-release with one `<use_case>.zip` per use case, for the swap tests of other apps, instead of a normal release.

## [1.127.6] - 2026-12-15

### Fixed

- `reusable_codeql_checks.yml`, `reusable_build.yml` (ELF size diff): compatible devices not expanded (single quotes), regression from 1.127.5.

## [1.127.5] - 2026-12-14

### Changed

- `workflows_checking.yml`: new `zizmor` and `actionlint` jobs, per-job permissions.
- `workflows_checking.yml`: octoscan ignores the GitHub-hosted `ubuntu-26.04` label.

### Fixed

- Fix `zizmor` high and medium `template-injection` findings: expressions moved to `env`.

## [1.127.4] - 2026-12-14

### Changed

- Always pass `TARGET` to `make`, the builder SDKs no longer provide a `.target` file:
  - `reusable_build.yml`: `TARGET` was only given when `sdk_reference` was set.
  - `reusable_codeql_checks.yml`, `check_all.sh`, `check_makefile.sh`.
  - `makefile_dump.py`: new `--target` option.
- `check_all.sh`: without `-t`, `manifest` and `scan` run on all devices instead of the SDK `.target` one.

## [1.127.3] - 2026-12-10

### Fixed

- `_check_readme.yml`, `_check_icons.yml`: install `ledgered`, needed by `check_all.sh`.

## [1.127.2] - 2026-12-10

### Changed

- Harden permissions across workflows: per-job `GITHUB_TOKEN` permissions (#320), `persist-credentials: false`.
- pre-commit: `zizmor` hook.

## [1.127.1] - 2026-12-08

### Removed

- E2E workflow test: sideloaded applications not used by the app-exchange CI (stellar, xrp, bitcoin_legacy, solana, tron, cardano, sui, hedera, boilerplate, celo) are no longer built.

## [1.127.0] - 2026-12-08

### Removed

- `reusable_unit_tests.yml`: `use_cmake_presets` input, the `unit-tests` preset is now used for CMake apps and the CMake SDK.

## [1.126.4] - 2026-12-08

### Changed

- `check_all.sh`: CMake apps run the static analysis through the SDK `scan-build` target, so the app's `SCAN_BUILD` is honored.

## [1.126.3] - 2026-12-08

### Changed

- Dependabot: all actions grouped (minor/patch and major PRs), pre-commit hooks updated monthly, 7-day cooldown.
- pre-commit: `pinact` hook checks that actions are pinned to a SHA.

## [1.126.2] - 2026-12-08

### Changed

- update and pin actions with pinact

## [1.126.1] - 2026-12-07

### Added

- `reusable_unit_tests.yml`: new `enable_coverage` input (default `true`). When `false`, the coverage is neither generated nor reported (artifact, Codecov upload, job summary and PR comment).

## [1.126.0] - 2026-12-04

### Changed

- `reusable_ragger_tests.yml`: with a split test suite, the per-group artifacts (group results, stack consumption parts, coverage and pytest log parts) are deleted once merged.
- `reusable_ragger_tests.yml`: the stack consumption summaries of all devices are merged into one `<stack_consumption_section_id>` artifact, replacing the per-device `<stack_consumption_section_id>-<device>` ones.

## [1.125.0] - 2026-12-02

### Changed

- Detect CMake applications automatically, as the deployment pipeline does.
- Ignore unknown variants of CMake applications, as with make.

### Removed

- `use_cmake` input.

## [1.124.2] - 2026-11-30

### Changed

- `check_all.sh`: the Rust Clippy check always runs `cargo ledger clippy <device>`. The fallback to `cargo clippy --target <device>` for cargo-ledger versions without the `clippy` subcommand is removed, as ledger-app-builder 5.8.0 ships cargo-ledger 1.17.0.

## [1.124.1] - 2026-11-30

### Fixed

- `_get_test_metadata.yml`: accept a `CMakeLists.txt` as the build file of C applications, as `_get_app_metadata.yml` does. The Ragger and swap tests of CMake applications failed on the manifest check, which requires a `Makefile`.

## [1.124.0] - 2026-11-30

### Added

- `reusable_app_release.yml`, `reusable_swap_tests.yml`, `reusable_memory_profiling.yml` and `reusable_ragger_coverage.yml`: new `use_cmake` input, forwarded to `reusable_build.yml`, so that applications built with CMake can be released and tested. `reusable_app_release.yml` and `reusable_swap_tests.yml` also get the `sdk_reference` input. In `reusable_swap_tests.yml`, both only apply to the application under test: Exchange and Ethereum are still built with make, on the builder image SDK.

### Fixed

- `_get_app_metadata.yml`: accept a `CMakeLists.txt` as the build file of C applications. The manifest check only verified that a `Makefile` exists in the build directory, which CMake applications don't have.

## [1.123.0] - 2026-11-27

### Changed

- `check_all.sh` (`scan` step of Rust apps, run by the Clang Static Analyzer job): lint with `cargo ledger clippy <device> -- -- -Dwarnings` instead of `cargo clippy --target <device> -- -Dwarnings`, when the cargo-ledger of the image has that subcommand (1.17.0 or later). Apps building with the built-in Rust triples (`builtin_target = true`) are then linted on the target and flags they are built with, and need no `[target.<device>]` section passing the `ledger_device` cfg. Other apps are linted on the custom target spec, as before.

## [1.122.0] - 2026-11-19

### Changed

- `reusable_swap_tests.yml`: when built from source, Exchange and Ethereum come from the `master` branch of a public repository and from the `develop` branch of a `-dev` repository, instead of always from `develop`. The default artifact names carry that branch.

## [1.121.2] - 2026-11-18

### Fixed

- `check_icons.sh`: a 1-bit, 2-color PNG stored with the grayscale color type is accepted as monochrome. ImageMagick 7, shipped on `ubuntu-26.04`, reports it as `Grayscale` instead of `Bilevel`, so the check rejected it on Nano and Apex devices.

## [1.121.1] - 2026-11-16

### Changed

- All workflows: pin the runner image to `ubuntu-26.04` instead of `ubuntu-24.04`, including the default `runs_on` input of `reusable_docker_deployment.yml`.
- `reusable_ragger_tests.yml`: when no `container_image` is given, the tests run on Python 3.12 set up with `actions/setup-python`, instead of the runner's system Python. Python 3.14 of `ubuntu-26.04` lacks wheels for some test dependencies, such as `coincurve`.
- `reusable_ragger_tests.yml`: install `qemu-user` instead of `qemu-user-static`, which is only a virtual package on `ubuntu-26.04`, and link `qemu-arm-static` to `qemu-arm` when the package does not provide it.

## [1.121.0] - 2026-11-16

### Added

- `reusable_ragger_tests.yml`, `reusable_ragger_coverage.yml`, `reusable_memory_profiling.yml`: `test_splits` input, splitting the tests of each device into several jobs with `pytest-split`. Defaults to 1, which keeps the current jobs and artifact names.

### Fixed

- `reusable_ragger_tests.yml`: captured pytest logs of several devices no longer overwrite each other when merged.

## [1.120.1] - 2026-10-28

### Fixed

- `reusable_python_checks.yml`: the type-checking job installs its dependencies under `config/pip-constraints.txt`, which excludes PyQt6 6.12.0, whose stubs mypy cannot parse.

## [1.120.0] - 2026-10-27

### Added

- `reusable_clusterfuzz_tests.yml`: when the `APP_BUILDER_REGISTRY` variable is set, the `ledger-app-builder-lite` image of that registry is pulled and tagged with its public name before building, so the fuzzing Dockerfile builds against that registry's SDK. A Dockerfile based on another app-builder image keeps the public SDK.

### Changed

- `reusable_clusterfuzz_tests.yml`: free runner disk space in the background, and wait for it before building.

### Removed

- `reusable_clusterfuzz_tests.yml`: the ClusterFuzzLite image cache job. GitHub already pulls those images at the start of every job.

## [1.119.5] - 2026-10-27

### Changed

- All workflows: pin the runner image to `ubuntu-24.04` instead of `ubuntu-latest`, including the default `runs_on` input of `reusable_docker_deployment.yml`.

## [1.119.4] - 2026-10-27

### Changed

- `end_to_end_tests_of_reusable_workflows.yml`: use main/master branch of public repositories

## [1.119.3] - 2026-10-26

### Changed

- `check_all.sh`: when run on all targets, the `manifest` and `scan` checks process every target before reporting a failure, and list the failed targets. A failed manifest is removed so that the next checks only use the valid ones, and the script only stops when no manifest could be generated.

## [1.119.2] - 2026-10-23

### Changed

- `reusable_ragger_tests.yml`: the per-test stack consumption table of the step summary is collapsed in a `<details>` block, below the worst case line, and the stack consumption section of the PR comment is wrapped in an open `<details>` block.
- `reusable_build.yml`: the ELF sizes section of the PR comment is wrapped in an open `<details>` block.

## [1.119.1] - 2026-10-14

### Fixed

- Request `packages: read` to pull the app-builder images.

## [1.119.0] - 2026-10-14

### Added

- The app-builder images registry can be overridden with the `APP_BUILDER_REGISTRY` variable of the caller repository (defaults to `ghcr.io/ledgerhq/ledger-app-builder`). When set, the images are pulled with the caller `github.token`.

## [1.118.0] - 2026-10-14

### Added

- `reusable_docker_deployment.yml`: the `token` secret is passed to the build as the BuildKit secret `github_token`, so that a Dockerfile can clone repositories that need authentication (`RUN --mount=type=secret,id=github_token`).

## [1.117.2] - 2026-10-12

### Changed

- `end_to_end_tests_of_reusable_workflows.yml`: the end-to-end tests now build the public application repositories instead of their `-dev` mirrors.

## [1.117.1] - 2026-10-09

### Fixed

- `reusable_unit_tests.yml`: with `use_cmake_presets` and `repo_is_tool`, the unit tests are built from the repository root instead of reading `ledger_app.toml`, which tool/SDK repositories don't have.

## [1.117.0] - 2026-10-08

### Added

- update for full cmake builds unit-tests

## [1.116.0] - 2026-10-07

### Added

- `reusable_build.yml`: new `use_cmake` input, to build C applications with their CMake presets instead of make.
- `reusable_unit_tests.yml`: new `use_cmake_presets` input, to build and run the unit tests with the application `unit-tests` CMake preset.
- `reusable_unit_tests.yml`: new `sdk_reference` input, to checkout a SDK reference before building the unit tests.
- `reusable_codeql_checks.yml`: new `use_cmake` and `sdk_reference` inputs, as in `reusable_build.yml`.

## [1.115.0] - 2026-10-07

### Changed

- `reusable_swap_tests.yml`: by default, Exchange and Ethereum are built from `LedgerHQ/app-exchange-dev` and `LedgerHQ/app-ethereum-dev` only when `app_repository` ends with `-dev`. Other applications use `LedgerHQ/app-exchange` and `LedgerHQ/app-ethereum`.

## [1.114.0] - 2026-10-02

### Added

- `reusable_swap_tests.yml`: new `token` secret, to support private repositories and submodules.
- `reusable_swap_tests.yml`: new `exchange_repository` and `ethereum_repository` inputs.

### Changed

- `reusable_swap_tests.yml`: Exchange and Ethereum are built from `LedgerHQ/app-exchange-dev` and `LedgerHQ/app-ethereum-dev` by default. Callers that do not give `exchange_binaries_artifact` and `ethereum_binaries_artifact` must give a `token` with read access to these repositories.

### Fixed

- `reusable_build.yml`, `reusable_ragger_tests.yml`: the `token` secret is no longer kept in the git configuration of the application checkout, where the application build and test code could read it.

## [1.113.0] - 2026-09-24

### Added

- `reusable_ragger_tests.yml`: new `token` secret, to support private repositories and submodules.

### Fixed

- `reusable_guidelines_enforcer.yml`: forward `git_token` to the dispatched checks.

## [1.112.3] - 2026-09-22

### Fixed

- Security review: allow the `Write` tool, needed to post the report.

## [1.112.2] - 2026-09-22

### Fixed

- Claude workflows: pass the model via `claude_args` instead of the invalid `model` input.

## [1.112.1] - 2026-09-22

### Changed

- Security review: on-demand only, label renamed to `run-security-review`.
- Claude workflows: pinned to `claude-opus-5`.

## [1.112.0] - 2026-09-22

### Added

- New `reusable_claude.yml` workflow: on-demand Claude responses to `@claude` mentions in issues,
  PR comments and PR reviews.
- New `reusable_claude_code_review.yml` workflow: runs Claude's generic code-review plugin
  automatically on every PR and posts findings as inline comments.
- New `reusable_claude_security_review.yml` workflow: runs a Ledger embedded-application security
  review on every PR (APDU reachability, clear-signing bypass, memory safety, crypto misuse) and
  posts the report as a PR comment; can also be re-triggered on demand via a PR label.

## [1.111.6] - 2026-09-15

### Added

- `reusable_build.yml` and `reusable_ragger_tests.yml`: new `artifact_retention_days` input to set the
  retention (in days) of the artifacts they upload.
- `reusable_ragger_tests.yml`: new `delete_input_artifacts_after_test` boolean input to delete the
  downloaded app binary artifacts once the tests are done.
- New `reusable_erase_artifact.yml` workflow to delete one or more artifacts. It can also be called
  directly from an App repository.

## [1.111.5] - 2026-09-04

### Added

- `reusable_codeql_checks.yml`: on private/internal repositories, the SARIF results are published as
  a build artifact (`codeql-sarif-<language>-<device>`), as a replacement for the unavailable
  'Code scanning' tab.

### Fixed

- `reusable_codeql_checks.yml`: don't try to upload the results to the 'Code scanning' tab on
  private/internal repositories, where GitHub Advanced Security is unavailable. The analysis itself
  still runs.

## [1.111.4] - 2026-09-03

### Fixed

- `_get_workflow_version.yaml`: drop the dependency on `canonical/get-workflow-version-action` and read `workflow_sha` from the job context.

## [1.111.3] - 2026-08-27

### Fixed

- `reusable_clusterfuzz_tests.yml`: Enable recursive submodule checkout in the clone step of the ClusterFuzzLite coverage job.

## [1.111.2] - 2026-08-25

### Fixed

- `reusable_app_release.yml`: grant `pull-requests: write` so it can pass it down to
  `reusable_build.yml`, which requires it.

## [1.111.1] - 2026-08-19

### Fixed

- `reusable_guidelines_enforcer.yml`: icon/load_params/makefile checks no longer skip because of
  `call_build`, which they don't directly depend on.

## [1.111.0] - 2026-08-17

### Changed

- Remove *deprecated* parameters from reusable_python_checks.yml

## [1.110.0] - 2026-08-14

### Added

- `reusable_clusterfuzz_tests.yml`: cache ClusterFuzzLite Docker images.

## [1.109.1] - 2026-08-13

### Fixed

- `_check_icons.yml`: install `imagemagick` (provides `identify`) which is no longer pre-installed on `ubuntu-latest`.

## [1.109.0] - 2026-08-12

### Changed

- Use packages from docker images rather than installing them in the workflow.
- Run jobs on ubuntu-latest instead of 22.04

## [1.108.0] - 2026-08-10

### Added

- `reusable_unit_tests.yml` : new `repo_is_tool` boolean input for SDK or tool repositories
  (no manifest file). When set, `test_directory` is used directly instead of reading from
  `ledger_app.toml`.
- `reusable_unit_tests.yml` : multi-module support for CMake-based tool/SDK repos. When
  `repo_is_tool: true` and `use_cmake_ut_framework: true`, subdirectories containing a
  `CMakeLists.txt` are auto-detected and built/tested/covered independently.
- `reusable_unit_tests.yml` : cache Unity/CMock FetchContent sources between runs, keyed on
  `cmake/LedgerUT.cmake` to invalidate when pinned tags change.

### Changed

- `check_changelog.sh` : Restrict the `CHANGELOG` check to only files at the repo root level
- `reusable_unit_tests.yml` : artifact upload paths, Codecov `files`, and CodeCoverageSummary
  `filename` now use globs (`**/coverage`, `**/coverage.xml`, `**/coverage.info`) to collect
  outputs from all modules in multi-module builds.
- `reusable_unit_tests.yml` : GitHub coverage upload uses a `find_xml` step to locate the first
  `coverage.xml` dynamically, supporting nested multi-module output trees.

## [1.107.1] - 2026-08-10

### Fixed

- `reusable_clusterfuzz_tests.yml` : write the exported lcov to `RUNNER_TEMP` instead of
  the workspace. The coverage container runs as root, so the workspace directory it
  leaves behind was not writable by the runner user and the export failed.

## [1.107.0] - 2026-08-06

### Added

- `reusable_clusterfuzz_tests.yml` : export the fuzzing coverage as lcov and upload it to
  Codecov under the `fuzzing` flag, controlled by `enable_codecov` and `codecov_token`.

### Changed

- `reusable_clusterfuzz_tests.yml` : batch runs also fuzz with the undefined sanitizer,
  previously pull-request only. New `seconds_prune` input bounds the prune run.

### Fixed

- `reusable_clusterfuzz_tests.yml` : run `prune` after the batch jobs, so the corpus later
  runs start from is the minimized one rather than whichever sanitizer uploaded last.

## [1.106.4] - 2026-08-03

### Changed

- Allow tools' repositories (without manifest) to run C linter

## [1.106.3] - 2026-07-31

### Changed

- migrate python scripts to use ruff

## [1.106.2] - 2026-07-30

### Fixed

- `check_makefile.sh` : support hyphenated variant names.

## [1.106.1] - 2026-07-29

### Fixed

- fuzzing duration on the trigger so batch runs long on schedule/dispatch.

## [1.106.0] - 2026-07-10

### Added

- `reusable_ragger_tests.yml`: add `also_delete_snapshots` input to make regenerated-snapshot PRs also delete obsolete snapshots.

## [1.105.1] - 2026-07-09

### Fixed

- `reusable_codeql_checks.yml`: add missing `secrets` declaration in `workflow_call` trigger for the `token` secret.

## [1.105.0] - 2026-07-09

### Added

- `scripts/apt_install.sh`: install apt packages with automatic retry (and deactivating `unattended-upgrades`). Retries up to 3 times with a 60s dpkg lock timeout and 30s delay between attempts.

### Fixed

- All workflows: replaced bare `apt-get` calls with `scripts/apt_install.sh`. Fixes intermittent CI hangs caused by `unattended-upgrades` holding the dpkg lock on GitHub-hosted runners.

## [1.104.2] - 2026-07-09

### Fixed

- `reusable_guidelines_enforcer.yml` : fix `call_build` job shall be called for all apps as subsequent jobs depends on it
## [1.104.1] - 2026-07-08

### Fixed

- `reusable_unit_tests.yml`: fix `ctest` failing on the legacy UT framework.

## [1.104.0] - 2026-07-07

### Added

- `reusable_unit_tests.yml`: new `use_cmake_ut_framework` input to run tests and coverage from the `build/` subdirectory.

## [1.103.0] - 2026-07-06

### Added

- `container_image` parameter for `reusable_ragger_coverage` workflow.
- support for test containers including the ones that are run as root

## [1.102.1] - 2026-07-01

### Changed

- Relaxed glyphs size check on Nano: Accept 16x16 to avoid breaking existing applications, while still warning that 14x14 is the recommended size.

## [1.102.0] - 2026-06-30

### Added

- Icons and glyphs are now checked against the sizes supported by each device, with separate size constraints for icons and glyphs.
- Icons and glyphs must now be monochrome on Nano and Apex devices; grayscale is only allowed on Stax and Flex.

### Changed

- Glyphs are now filtered to those actually embedded in the application binary, so glyphs that are not shipped on the targeted device are no longer checked. The application must therefore be built before the check: when no binary is available the manifest dump now fails with an explicit error asking to build the application first.
- The `CHANGELOG` check now only prints the GitHub summary in a PR context.

### Fixed

- Fixed a variable reference bug in the icons check that caused incorrect error reporting.

## [1.101.0] - 2026-06-25

### Changed

- `reusable_python_checks.yml` : the formatting and linting now use `ruff` by default (`ruff format --check` and `ruff check`)

### Deprecated

- `reusable_python_checks.yml` : the `run_linter` input is now optional and deprecated. When omitted, `ruff` is used; when set, the legacy linter (`pylint`, `flake8`, `yapf` or `black`) is run instead for backward compatibility.

## [1.100.0] - 2026-06-26

### Changed

- `reusable_build.yml` : allow callers to specify Cargo features when building Rust applications, while deprecating the previous cargo_ledger_build_args

## [1.99.0] - 2026-06-23

### Changed

- `reusable_guidelines_enforcer.yml` : the `changelog` check is now non-blocking by default. When the `CHANGELOG` is not updated, a warning annotation and a job summary are produced but the workflow does not fail (typo fixes, snapshot updates, ...); it only fails when the PR changes the application version (`APPVERSION*` in the `Makefile` for C apps, or the package `version` in `Cargo.toml` for Rust apps) without updating the `CHANGELOG`.

## [1.98.0] - 2026-06-22

### Added

- `reusable_guidelines_enforcer.yml` : add a `changelog` check ensuring that a repository owning a `CHANGELOG` file updates it in the PR (can be bypassed with the `no_changelog` label). The check is also available locally through `check_all.sh -c changelog`.

## [1.97.0] - 2026-06-22

### Added

- `reusable_python_checks.yml` : add `bandit` security check support, configurable through the `run_security_check`, `bandit_severity_level` and `bandit_non_blocking` inputs
- `reusable_python_checks.yml` : add `black` as a `run_linter` option

### Changed

- `reusable_lint.yml` : the `source` input now accepts a space-separated list of directories

## [1.96.3] - 2026-06-16

### Changed

- `reusable_build.yml` : delete Rust toolchain check (override by docker RUSTUP_TOOLCHAIN env variable
- `check_rust_sdk.sh` : check if Rust tool chain set in rust-toolchain.toml matches RUSTUP_TOOLCHAIN

## [1.96.2] - 2026-06-15

### Changed

- `reusable_build.yml`: do not override silently Rust toolchain but check if current active toolchain is the same as the one set in builder

## [1.96.1] - 2026-06-12

### Fixed

- `reusable_ragger_tests.yml` : Pass pytest options in the `--opt=value` form, so an option value matching a real directory (e.g. `coverage_exclude`) cannot be taken as a test path and shift pytest's rootdir, which broke snapshot resolution.

## [1.96.0] - 2026-06-12

### Added

- `reusable_ragger_coverage.yml` : New reusable workflow bundling the firmware C coverage pipeline.
- `reusable_ragger_tests.yml` : New `coverage` input (default `false`) to collect firmware C coverage during the functional tests and upload the lcov file + HTML report.

## [1.95.19] - 2026-06-11

### Changed

- `reusable_ragger_tests.yml` : Removed the hardcoded 8 KB max stack size for `nanox`. The maximum stack size is now always computed from the `_estack` and `_stack` symbols of the app binary, like for the other devices.

## [1.95.18] - 2026-06-11

### Changed

- `reusable_crates_deployment.yml` : Replaced deprecated `actions-rs/toolchain@v1.0.7` with `actions-rust-lang/setup-rust-toolchain@v1.16.1` to fix Node-related deprecation warnings.

## [1.95.17] - 2026-06-10

### Added

- `reusable_unit_tests.yml` : New `enable_codecov` input (default `true`) to make the Codecov upload optional. The upload is also automatically skipped when no `codecov_token` is provided.

## [1.95.16] - 2026-06-08

### Fixed

- `_get_workflow_version.yaml` : fixed permissions.
- `reusable_codeql_checks.yml` : fixed permissions.

## [1.95.15] - 2026-06-08

### Changed

- Make the C linting use the app-builder's clang-format

## [1.95.14] - 2026-06-08

### Added

- `reusable_memory_profiling.yml` : New reusable workflow bundling the memory profiling pipeline (build with `DEBUG=1` and `MEMORY_PROFILING=1`, run Ragger tests capturing the Speculos output, and process the logs with `valground` to detect memory leaks).

## [1.95.13] - 2026-06-04

### Fixed

- `reusable_unit_tests.yml` : Bumped `codecov/codecov-action` from `v5` to `v6` to fix a Node 20 deprecation warning.

### Added

- `reusable_unit_tests.yml` : Coverage report in the job summary, with a per-file breakdown for the files modified in a PR.
- `reusable_unit_tests.yml` : New `coverage_exclude_paths` input to exclude extra paths from the coverage result.
- `reusable_unit_tests.yml` : Cobertura report (`coverage.xml`), a coverage comment on pull requests and native GitHub PR coverage.

## [1.95.12] - 2026-06-02

### Fixed

- `reusable_unit_tests.yml` : Unblock `lcov` coverage capture under gcov 14. Added `--ignore-errors negative` on the `--capture` commands (gcov 14 occasionally emits negative branch-taken counts that lcov 2.x rejects as fatal) and replaced the deprecated `--rc lcov_branch_coverage=1` with `--branch-coverage` on all subcommands.

## [1.95.11] - 2026-05-26

### Fixed

- Bumped `actions/upload-artifact/merge` from `v4` to `v6` to fix Node-related deprecation warnings.

## [1.95.10] - 2026-05-25

### Fixed

- `end_to_end_tests_of_reusable_workflows.yml` : fixing e2e failures

## [1.95.9] - 2026-05-25

### Fixed

- `reusable_unit_tests.yml` : Fix working directory for coverage upload

## [1.95.8] - 2026-05-12

### Removed

- `reusable_pypi_deployment.yml` : Removed `pypi_token` secret (no longer required).
- `reusable_pypi_deployment.yml` : Removed deprecated `jfrog_deployment` input.
- `reusable_npm_deployment.yml` : Removed `jfrog_deployment` input.

## [1.95.7] - 2026-05-11

### Added

- Added CODEOWNERS file in .github directory

## [1.95.6] - 2026-05-07

### Changed

- `reusable_build.yml` : change the target branch build job name to avoid name collision in firmware-application-tools when creating branches status checks

## [1.95.5] - 2026-05-05

### Changed

- `reusable_build.yml` : Use environment variable `${ENABLE_STACK_CONSUMPTION}` instead of direct input `${{ inputs.enable_stack_consumption }}` in shell scripts to prevent script injection.

## [1.95.4] - 2026-05-04

### Changed

- `reusable_build.yml` : `build_comparison` and `enable_stack_consumption` are now disable by default.
- `reusable_ragger_tests.yml` : `post_stack_consumption` is now disabled by default.

## [1.95.3] - 2026-04-30

### Changed

- `reusable_crates_deployment.yml` : Changed Artifactory registry from `embedded-apps-cargo-prod-green` to `embedded-apps-cargo-prod-public`.

## [1.95.2] - 2026-04-30

### Changed

- `reusable_crates_deployment.yml` : Removed `jfrog_deployment` input parameter and crates.io publishing step. Crate deployment now exclusively uses Ledger Artifactory via OIDC.
- `reusable_crates_deployment.yml` : Removed `cargo_token` secret (no longer needed with OIDC authentication).

## [1.95.1] - 2026-04-28

### Changed

- `reusable_build.yml` : hotfix : do not fail if PR comment fails. Comments will fail in PR from external forks.
- `reusable_ragger_tests.yml` : same

## [1.95.0] - 2026-04-28

### Added

- `reusable_build.yml` : added option `build_comparison` for elf sections comment in prs.
- `reusable_build.yml` : added option `enable_stack_consumption` so `reusable_ragger_tests.yml` can use `--get-stack-consumption` for stack consumption comment in prs.
- `reusable_ragger_tests.yml` : added option `post_stack_consumption` for stack consumption comment in prs. requires `enable_stack_consumption == true` in `reusable_build.yml`.

## [1.94.27] - 2026-04-27

### Changed

- `reusable_app_release.yml` : Added `builder` input parameter. Added a version check step that verifies the tag matches the last changelog entry (C apps) or `Cargo.toml` version (Rust apps) before releasing.

## [1.94.26] - 2026-04-24

### Added

- `reusable_app_release.yml` : New reusable workflow to build the application for all compatible devices and create a GitHub release with ELF binaries attached. Release notes are automatically extracted from `CHANGELOG.md`.

## [1.94.25] - 2026-04-23

### Changed

- `reusable_crates_deployment.yml` : Fixing deployment for non nested workspaces

## [1.94.24] - 2026-04-16

### Changed

- `reusable_pypi_deployment.yml` : target new jfrog registry (embedded-apps-pypi-prod-public)

## [1.94.23] - 2026-04-13

### Changed

- `reusable_pypi_deployment.yml` : remove explicit deployment to pypi following jfrog/pypi sync

## [1.94.22] - 2026-04-09

### Fixed

- `reusable_pypi_deployment.yml` : fixed CHANGELOG version regex to correctly match multi-digit version segments (e.g. `12.34.56`)

## [1.94.21] - 2026-04-09

### Fixed

- Change permission of dist directory before signing

## [1.94.20] - 2026-03-31

### Changed

- Added DEBUG_OS_STACK_CONSUMPTION to forbidden flags

## [1.94.19] - 2026-03-27

### Added

- `reusable_pypi_deployment.yml` : added option `docker_image_artifact` to load a locally built Docker image from a previous job and use it as the execution container.

## [1.94.18] - 2026-03-26

### Changed

- `reusable_docker_deployment.yml` : changed login and push conditions

## [1.94.17] - 2026-03-25

### Added

- `reusable_pypi_deployment.yml` : added option workspace_mark_safe, needed for jobs running in containers with root UID.

## [1.94.16] - 2026-03-25

### Fixed

- Changed `==` to `=` in shell test for POSIX sh compatibility

## [1.94.15] - 2026-02-20

### Changed

- `reusable_spell_check.yml` : Add input parameter to support `skip` option.

## [1.94.14] - 2026-02-17

### Changed

- `reusable_docker_deployment.yml` : artifact retention period is set to 1 day for built images, as they are only needed for testing in subsequent steps and not for long term storage.

## [1.94.13] - 2026-02-17

### Changed

- `reusable_docker_deployment.yml` : adding optional output for built image to be tested in subsequent steps.

## [1.94.12] - 2026-02-06

### Changed

- Updated all actions references to latest major versions

## [1.94.11] - 2026-02-10

### Changed

- `reusable_unit_tests.yml` : test_directory is deprecated and overridden by `$(ledger-manifest -otu ledger-app-toml)`. To be removed eventually.

## [1.94.10] - 2026-02-06

### Fixed

- docker deployment : newlines in image list

## [1.94.9] - 2026-02-06

### Fixed

- `reusable_docker_deployment.yml` : jfrog image shall not be listed in test builds

## [1.94.8] - 2026-02-03

### Fixed

- `reusable_crates_deployment.yml` : move version check out of reusable

## [1.94.7] - 2026-02-03

### Fixed

- `reusable_crates_deployment.yml` : Fixed trace

## [1.94.6] - 2026-02-03

### Changed

- `reusable_pypi_deployment.yml` : sync with downstream changes.

## [1.94.5] - 2026-01-30

### Added

- skip existing not supported for twine upload to jfrog, only for pypi.

## [1.94.4] - 2026-01-30

### Added

- twine upload --skip-existing to avoid failing when package version already exists on pypi.

## [1.94.3] - 2026-01-30

### Fixed

- `reusable_pypi_deployment.yml` : for pypi deployment, ubuntu-latest runner is not in jfrog's whitelist

## [1.94.2] - 2026-01-30

### Fixed

- `reusable_pypi_deployment.yml` : fix case where images that do not derive from ubuntu which do not necessarily have sudo command
- `reusable_pypi_deployment.yml` : using github actions in a containerized runs the action in a sibling container, not the expected container

## [1.94.1] - 2026-01-30

### Added

- Adding parameter in `reusable_pypi_deployment.yml` to specify container to use.

## [1.94.0] - 2026-01-16

### Added

- adding `reusable_docker_deployment.yml` reusable workflow to deploy docker images to Jfrog and subsequently to ghcr.io.

## [1.93.2] - 2026-01-22

### Fixed

- `reusable_crates_deployment.yml` : on artifactory, credentials.toml is needed for cargo search.

## [1.93.1] - 2026-01-20

### Fixed

- missing index update in `reusable_unit_tests.yml`, causing UTs to fail in app repositories.

## [1.93.0] - 2026-01-16

### Added

- adding `reusable_crates_deployment.yml` reusable workflow to deploy Rust crates to Jfrog and subsequently to crates.io.

## [1.92.1] - 2026-01-16

### Fixed

- Adding missing -r for rust codebases in `_check_makefile.yml`

## [1.92.0] - 2026-01-13

### Added

- Reusable workflow `reusable_npm_deployment.yml` to deploy npm packages to Jfrog, and subsequently to npmjs.com.

## [1.91.3] - 2026-01-13

### Fixed

- Fixing check_makefile.sh having wrong path in a CI context.

## [1.91.2] - 2026-01-08

### Fixed

- Following 1.91.0, check that no forbidden rust flags are delivered.

## [1.91.1] - 2026-01-08

### Fixed

- Override nightly version when building Rust apps

## [1.91.0] - 2026-01-07

### Added

- `config/forbidden-flags.json` : file that keeps track of compilation flags that shall not be used for production.
- Step in reusable workflow `_check_makefile.yml` that checks none of these flags are merged to production branches.

## [1.90.1] - 2025-12-29

### Fixed

- Change concurrency name to avoid conflicts

## [1.90.0] - 2025-12-15

### Added

- CHANGELOG.md
- reusable workflow `reusable_add_tag.yml` enabling the automation of tags creation.
