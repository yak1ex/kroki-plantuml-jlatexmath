# Agent instructions

## Project

This repository builds a small Docker overlay on official Kroki to enable PlantUML JLaTeXMath. Read `TASKS.md` and inspect the working tree before changes. Preserve unrelated work. Keep changes small and update task evidence in the same work cycle.

## Constraints

- Preserve the upstream native PlantUML executable and configure the Java wrapper through `KROKI_PLANTUML_BIN_PATH`. Restore the `kroki` runtime user after installation.
- Keep the PlantUML JAR version aligned with the version in the selected Kroki image. Pin and verify artifact checksums. Follow the update procedure in `README.md`.
- Preserve ordinary and math rendering; an HTTP 200 alone is insufficient because stock Kroki can return the formula as literal SVG text.
- Prefer existing shell and Docker capabilities. Obtain user authorization before adding, replacing, or changing dependencies, unless the user has already authorized the specific change.
- Do not commit, rewrite history, push, publish, or modify external GitHub resources without authorization. Never include credentials or personal data in repository files.

## Verification

- Build: `docker build -t kroki-jlatexmath:test .`
- Functional tests from the repository root in a POSIX shell: `./scripts/test-image.sh kroki-jlatexmath:test`
- Shell syntax: `sh -n bin/plantuml-jlatexmath scripts/test-image.sh`
- Review workflow and Dependabot YAML when changed; a local YAML parse does not prove GitHub Actions or GHCR works.
- On this Windows host, prior Cygwin HTTP readiness checks timed out although the server started; the WSL test succeeded. Use a working Linux/WSL environment for the full test and report actual results.
- Record dates, commands, failures, and remaining verification in `TASKS.md`. Do not describe historical results as newly run. Distinguish local checks from GitHub execution and publication.

## Task management

`TASKS.md` is the project work record. Maintain stable task and decision IDs, an ordered current plan, and at most one active task pointer. Use statuses `pending`, `in progress`, `blocked`, `completed`, and `cancelled`; do not reuse IDs. Classify newly discovered work as part of an existing task, a newly accepted task, a candidate, or no action. Candidates do not authorize implementation. Record concrete blockers and required actions. Completion requires appropriate verification; user-dependent verification remains in progress until confirmed.

`.agentic-template.yml` records template provenance. Review future template changes against the recorded revision; merge applicable changes without overwriting local project rules or task evidence.

## Handoff

Report changes, relevant verification and failures, outstanding work, and any concrete user decision or action required. Avoid claiming publication or successful integration until verified.
