# Tasks

## Project objective

Maintain a small derived Kroki image that restores PlantUML math rendering using JLaTeXMath while preserving ordinary rendering and the official image's native PlantUML executable. Build and test locally, then validate CI and GHCR publication when an authorized GitHub repository is available.

## Scope and constraints

- Use a versioned official Kroki image, aligned PlantUML JAR, pinned artifact hashes, a wrapper, and the supported executable override; do not fork Kroki unnecessarily.
- Restore the unprivileged `kroki` runtime user. Keep dependency updates explicit and avoid automatic merging.
- Do not push, publish, or create or modify external GitHub resources without authorization.

## Current status

The image, test script, README, GitHub Actions workflow, and Dependabot configuration exist. T001 local build and rendering verification passed again on 2026-12-03 in Ubuntu WSL, as recorded below. GitHub Actions, GHCR publication, package permissions, and Dependabot operation remain unverified. A local initial commit `174f8e8` already exists. The historical conversation was imported into this file and `AGENTS.md` on 2026-12-02; that import did not rerun its results.

## Current plan

1. `T002` — Verify GitHub Actions and GHCR publication once repository setup and external operations are authorized.
2. `T003` — Verify Dependabot operation in the GitHub repository after setup.

The local checks precede remote verification; T001 completed on 2026-12-03. Last reviewed: 2026-12-03.

## Active work

- Task: `none`
- Current step: None.
- Waiting on: `none`
- Required action: None.

## Tasks

### T001 — Build and test the overlay

- Status: completed
- Objective: Verify the current image builds and renders ordinary and mathematical PlantUML through Kroki.
- Implemented: Kroki `0.32.1`, PlantUML `1.2026.6`, pinned SHA-256 digests, Java wrapper, HTTP regression tests, and documentation.
- Historical verification, 2026-09-06, from the imported conversation: Docker build succeeded; WSL ran `./scripts/test-image.sh kroki-jlatexmath:test` with `PASS: ordinary (3830 bytes)` and `PASS: jlatexmath (16696 bytes)`. The stock image returned a 490-byte SVG containing the literal formula. Shell syntax checks and YAML parsing passed; the image was checked for `kroki` user, both executables, and PlantUML version. Cygwin readiness tests timed out despite server startup; WSL passed.
- Verification, 2026-12-03: From the repository root in Ubuntu WSL, `docker build -t kroki-jlatexmath:test .` passed; the download/install step ran and both pinned artifact SHA-256 checks passed. Built image: `sha256:6094eeb70627d21ad659feee08b94950f1edd71ea8cc7f5b8058f7ff84de9582`.
- Functional verification, 2026-12-03: `./scripts/test-image.sh kroki-jlatexmath:test` passed in Ubuntu WSL: `PASS: ordinary (3830 bytes)` and `PASS: jlatexmath (16696 bytes)`. The math test checks SVG content and rejects the literal formula fallback; HTTP 200 alone was not used as the acceptance criterion.
- Shell and runtime verification, 2026-12-03: `sh -n bin/plantuml-jlatexmath scripts/test-image.sh` passed in Ubuntu WSL; `test -x` passed for both scripts and `git ls-files --stage bin/plantuml-jlatexmath scripts/test-image.sh` recorded both as `100755`. A `docker run --rm --entrypoint sh kroki-jlatexmath:test -c ...` inspection confirmed runtime user `kroki`, executable native and wrapper paths, `KROKI_PLANTUML_BIN_PATH=/usr/local/bin/plantuml-jlatexmath`, and PlantUML `1.2026.6` from both executables.
- Native preservation, 2026-12-03: `docker run --rm --entrypoint sha256sum yuzutech/kroki:0.32.1 /usr/bin/plantuml` and the same command with `kroki-jlatexmath:test` both returned `b362fc773af502578b0962af8e67f055a07d965b4d56199ddc5be1e635049de2`. These two commands ran from PowerShell against Docker Desktop.
- Diagnostic failure, 2026-12-03: An initial combined WSL shell hash comparison failed with `sh: 1: /usr/bin/plantuml: not found` while passing a quoted multi-command expression through PowerShell/WSL. Separate direct Docker checksum commands above succeeded and resolved this check. WSL also emitted a localhost-proxy/NAT warning; build and functional tests nevertheless passed.
- Remaining: None for T001. Remote checks belong to T002 and T003; no GitHub execution or image publication was performed in this verification cycle.
- Notes: The math regression rejects the known literal fallback. The unversioned HTTP JLaTeXMath bundle is integrity-checked with a pinned digest.

### T002 — Verify CI and image publication

- Status: in progress
- Objective: Verify pull-request build and test behavior, and successful main/release publication to GHCR after tests.
- Implemented: Workflow builds and tests before GHCR login and publishing on pushes; PRs do not publish.
- Verification: YAML parsed locally on 2026-09-06. GitHub execution, GHCR publication, and package permissions remain unverified.
- Remaining: With explicit authorization and a configured GitHub repository, run the workflow and verify the published image and permissions. No external GitHub resources were changed in the historical implementation.

### T003 — Verify dependency update automation

- Status: in progress
- Objective: Confirm Dependabot proposes Docker and GitHub Actions updates without automatic merging.
- Implemented: `.github/dependabot.yml` and the documented Kroki/PlantUML version synchronization procedure.
- Verification: YAML parsed locally on 2026-09-06; Dependabot operation on GitHub has not been verified.
- Remaining: Verify operation after authorized repository setup and normal scheduled execution.

## Decisions

### D001 — Use a derived image and supported executable override

- Date: 2026-09-06
- Status: accepted
- Decision: Keep Kroki and `/usr/bin/plantuml` intact; install a JAR wrapper and set `KROKI_PLANTUML_BIN_PATH`.
- Rationale: Current Kroki ships a native PlantUML executable and supports this configuration, making replacement of the native binary unnecessary.
- Related tasks: `T001`, `T002`.

### D002 — Align PlantUML and Kroki versions

- Date: 2026-09-06
- Status: accepted
- Decision: Use the PlantUML version bundled by the chosen Kroki release and update both deliberately.
- Rationale: Limit behavior changes and make dependency synchronization reviewable.
- Related tasks: `T001`, `T003`.

## Blocked items

- None. Remote verification requires an authorized GitHub repository and external operations.

## Cancelled items

- None.

## Candidate items

- None.
