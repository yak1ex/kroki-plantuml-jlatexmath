# Tasks

## Project objective

Maintain a small derived Kroki image that restores PlantUML math rendering using JLaTeXMath while preserving ordinary rendering and the official image's native PlantUML executable. Build and test locally, then validate CI and GHCR publication when an authorized GitHub repository is available.

## Scope and constraints

- Use a versioned official Kroki image, aligned PlantUML JAR, pinned artifact hashes, a wrapper, and the supported executable override; do not fork Kroki unnecessarily.
- Restore the unprivileged `kroki` runtime user. Keep dependency updates explicit and avoid automatic merging.
- Do not push, publish, or create or modify external GitHub resources without authorization.

## Current status

The image, test script, README, GitHub Actions workflow, and Dependabot configuration exist. T001 local build/rendering verification and T002 main/PR CI, GHCR publication, anonymous image access, and published-image rendering passed on 2026-12-03. Release-tag execution was not exercised; Dependabot operation remains unverified. Main contains `930eb83`; T002 evidence is on draft PR #1 and has not been merged. The historical conversation was imported into this file and `AGENTS.md` on 2026-12-02; that import did not rerun its results.

## Current plan

1. `T003` — Verify Dependabot operation in the GitHub repository after setup.

T001 and T002 completed on 2026-12-03. Last reviewed: 2026-12-03.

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

- Status: completed
- Objective: Verify pull-request build and test behavior, and successful main/release publication to GHCR after tests.
- Implemented: Workflow builds and tests before GHCR login and publishing on pushes; PRs do not publish.
- Historical verification: YAML parsed locally on 2026-09-06; remote execution and publication were unverified at that time.
- Preflight, 2026-12-03: User authorized proceeding with T002. `git remote -v` returned no remotes; `gh auth status` confirmed an authenticated account with `repo` and `workflow` scopes. `gh repo view <authenticated-owner>/kroki-plantuml-jlatexmath --json nameWithOwner,url,visibility,defaultBranchRef,isEmpty` found no repository. `gh repo list <authenticated-owner> --limit 200 --json name,nameWithOwner,url` filtered for Kroki/PlantUML returned no matching repository in that result set. No remote writes were performed.
- Workflow review, 2026-12-03: `.github/workflows/image.yml` triggers on pull requests and pushes to `main`/`v*`; functional tests precede login and publication, and all publication steps require a push event. This is source inspection only, not evidence of successful GitHub execution.
- Resolved blocker: Initially no configured GitHub target. Asked the user to supply an existing repository or choose a new private/public repository. Classify this setup as part of T002.
- Setup, 2026-12-03: User selected a public repository. `gh repo create <approved-owner>/kroki-plantuml-jlatexmath --public --description ...` succeeded, and `git remote add origin https://github.com/<approved-owner>/kroki-plantuml-jlatexmath.git` configured the approved target. `gh repo view ... --json url,visibility,isEmpty` confirmed a public, empty repository; `gh api repos/<approved-owner>/kroki-plantuml-jlatexmath/actions/permissions` confirmed Actions enabled with all actions allowed. The missing-target blocker is resolved.
- Resolved blocker, 2026-12-03: The GitHub skill prohibits direct main pushes; requested and received an explicit user exception to bootstrap the empty repository with local main through `930eb83`.
- Bootstrap, 2026-12-03: User explicitly approved pushing to main, resolving the skill exception. Initial `git push -u origin main` failed because the default credential helper could not obtain a username; `git -c credential.helper= -c 'credential.helper=!gh auth git-credential' push -u origin main` succeeded without storing a token in Git configuration. Main now contains `930eb83`; push workflow run: https://github.com/yak1ex/kroki-plantuml-jlatexmath/actions/runs/47039701302 (in progress when recorded). A task-evidence draft PR will exercise the pull-request path without merging.
- Main CI/publication, 2026-12-03: `gh run watch 47039701302 --repo <approved-owner>/kroki-plantuml-jlatexmath --interval 15 --exit-status` passed. Run https://github.com/yak1ex/kroki-plantuml-jlatexmath/actions/runs/47039701302 built, passed ordinary (3830 bytes) and math (16696 bytes) rendering tests, logged in with the workflow token, and successfully published `ghcr.io/yak1ex/kroki-jlatexmath:kroki-0.32.1` and `:latest` from `930eb83`.
- PR CI, 2026-12-03: Draft evidence PR https://github.com/yak1ex/kroki-plantuml-jlatexmath/pull/1 exercised the PR event. Run https://github.com/yak1ex/kroki-plantuml-jlatexmath/actions/runs/47039797655 succeeded at `623c0d2`; logs show ordinary (3830 bytes) and math (16696 bytes) passing. `gh run view ... --json status,conclusion,jobs` confirmed login, metadata generation, and publication were skipped. PR remains draft and unmerged; later evidence-only commits may trigger additional runs.
- Published artifact/access, 2026-12-03: `docker --config <empty-temporary-directory> pull ghcr.io/yak1ex/kroki-jlatexmath:kroki-0.32.1` succeeded without credentials. `docker buildx imagetools inspect ghcr.io/yak1ex/kroki-jlatexmath:latest` confirmed both tags point to index digest `sha256:330446fce530bd018baba2f3a8f99b75a3934eec35c9e30620ac989b222cdd32` (linux/amd64 plus provenance attestation). `docker image inspect ... --format '{{json .Config.Labels}}'` confirmed source revision `930eb83b3c07e0020071fd40cbd85022aae27626` and the expected repository source label.
- Published-image rendering, 2026-12-03: In Ubuntu WSL, `./scripts/test-image.sh ghcr.io/yak1ex/kroki-jlatexmath@sha256:330446fce530bd018baba2f3a8f99b75a3934eec35c9e30620ac989b222cdd32` passed ordinary (3830 bytes) and math (16696 bytes), including the literal-formula rejection.
- Permission-check limitation, 2026-12-03: `gh api user/packages/container/kroki-jlatexmath` returned HTTP 403 because the CLI token lacks `read:packages`; no token scopes were changed. Successful workflow publication verifies its token's write access, and the anonymous pull verifies public read access; administrative package settings were not inspected.
- Remaining: None for the main/PR publication verification. Release-tag triggering and Git-tag naming were inspected in source only; no release tag was created. Draft PR #1 remains available for review; merging is a separate user-authorized action. No remote resources were changed in the historical implementation; the current cycle created the approved public repository, initial main push, draft PR, and GHCR image.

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

- None.

## Cancelled items

- None.

## Candidate items

- C001 (2026-12-03): Review GitHub Actions version upgrades. Successful main run 47039701302 warned that `actions/checkout@v4`, `docker/build-push-action@v6`, `docker/login-action@v3`, `docker/metadata-action@v5`, and `docker/setup-buildx-action@v3` target deprecated Node.js 20 and were forced to run on Node.js 24. This is a candidate only; dependency changes require authorization. Existing CI passed and no action versions were changed.
