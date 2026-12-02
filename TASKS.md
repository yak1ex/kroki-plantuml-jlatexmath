# Tasks

## Project objective

Maintain a small derived Kroki image that restores PlantUML math rendering using JLaTeXMath while preserving ordinary rendering and the official image's native PlantUML executable. Build and test locally, then validate CI and GHCR publication when an authorized GitHub repository is available.

## Scope and constraints

- Use a versioned official Kroki image, aligned PlantUML JAR, pinned artifact hashes, a wrapper, and the supported executable override; do not fork Kroki unnecessarily.
- Restore the unprivileged `kroki` runtime user. Keep dependency updates explicit and avoid automatic merging.
- Do not push, publish, or create or modify external GitHub resources without authorization.

## Current status

The image, test script, README, GitHub Actions workflow, and Dependabot configuration exist. Local rendering was tested on 2026-09-06 as recorded below. GitHub Actions, GHCR publication, and package permissions have not been verified. A local initial commit `174f8e8` already exists. The historical conversation was imported into this file and `AGENTS.md` on 2026-12-02; its results have not been rerun in that import.

## Current plan

1. `T001` — Refresh local build and functional verification when next working on the image.
2. `T002` — Verify GitHub Actions and GHCR publication once repository setup and external operations are authorized.
3. `T003` — Verify Dependabot operation in the GitHub repository after setup.

The local checks precede remote verification. Last reviewed: 2026-12-02.

## Active work

- Task: `none`
- Current step: None.
- Waiting on: `none`
- Required action: None.

## Tasks

### T001 — Build and test the overlay

- Status: in progress
- Objective: Verify the current image builds and renders ordinary and mathematical PlantUML through Kroki.
- Implemented: Kroki `0.32.1`, PlantUML `1.2026.6`, pinned SHA-256 digests, Java wrapper, HTTP regression tests, and documentation.
- Historical verification, 2026-09-06, from the imported conversation: Docker build succeeded; WSL ran `./scripts/test-image.sh kroki-jlatexmath:test` with `PASS: ordinary (3830 bytes)` and `PASS: jlatexmath (16696 bytes)`. The stock image returned a 490-byte SVG containing the literal formula. Shell syntax checks and YAML parsing passed; the image was checked for `kroki` user, both executables, and PlantUML version. Cygwin readiness tests timed out despite server startup; WSL passed.
- Remaining: Repeat build and functional checks against the current workspace and record the results; verify shell executable modes in a checkout where relevant.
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
