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

- Task: `T002`
- Current step: Verify main publication, pull-request build/test behavior, and the published image.
- Waiting on: GitHub Actions execution.
- Required action: Agent to inspect runs and verify GHCR image access and rendering.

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
- Preflight, 2026-12-03: User authorized proceeding with T002. `git remote -v` returned no remotes; `gh auth status` confirmed an authenticated account with `repo` and `workflow` scopes. `gh repo view <authenticated-owner>/kroki-plantuml-jlatexmath --json nameWithOwner,url,visibility,defaultBranchRef,isEmpty` found no repository. `gh repo list <authenticated-owner> --limit 200 --json name,nameWithOwner,url` filtered for Kroki/PlantUML returned no matching repository in that result set. No remote writes were performed.
- Workflow review, 2026-12-03: `.github/workflows/image.yml` triggers on pull requests and pushes to `main`/`v*`; functional tests precede login and publication, and all publication steps require a push event. This is source inspection only, not evidence of successful GitHub execution.
- Blocker: No configured GitHub target; repository creation requires a concrete owner/name and visibility decision. Asked the user to supply an existing repository or choose a new private/public repository. Classify this setup as part of T002.
- Setup, 2026-12-03: User selected a public repository. `gh repo create <approved-owner>/kroki-plantuml-jlatexmath --public --description ...` succeeded, and `git remote add origin https://github.com/<approved-owner>/kroki-plantuml-jlatexmath.git` configured the approved target. `gh repo view ... --json url,visibility,isEmpty` confirmed a public, empty repository; `gh api repos/<approved-owner>/kroki-plantuml-jlatexmath/actions/permissions` confirmed Actions enabled with all actions allowed. The missing-target blocker is resolved.
- Current blocker, 2026-12-03: The GitHub skill prohibits direct main pushes; requested an explicit user exception to bootstrap the empty repository with local main through `930eb83`. No code or image has been pushed yet. Remaining verification still requires real pull-request and push workflow runs and checking the published image and access.
- Bootstrap, 2026-12-03: User explicitly approved pushing to main, resolving the skill exception. Initial `git push -u origin main` failed because the default credential helper could not obtain a username; `git -c credential.helper= -c 'credential.helper=!gh auth git-credential' push -u origin main` succeeded without storing a token in Git configuration. Main now contains `930eb83`; push workflow run: https://github.com/yak1ex/kroki-plantuml-jlatexmath/actions/runs/47039701302 (in progress when recorded). A task-evidence draft PR will exercise the pull-request path without merging.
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

- None. T002 repository setup and initial main push are authorized and complete; remote verification is underway.

## Cancelled items

- None.

## Candidate items

- None.
