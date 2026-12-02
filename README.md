# Kroki with PlantUML JLaTeXMath

This repository builds a small overlay on the official Kroki image that restores
PlantUML mathematical formula rendering. It leaves Kroki and its bundled native
PlantUML executable unchanged, and directs only Kroki's PlantUML calls to a Java
wrapper with JLaTeXMath on its class path.

## Pinned versions

- Kroki: `0.32.1`
- PlantUML: `1.2026.6`
- PlantUML JLaTeXMath bundle: the four-jar bundle currently linked by the
  PlantUML math documentation (`batik-all-1.7.jar`,
  `jlatexmath-minimal-1.0.3.jar`, `jlm_cyrillic.jar`, and `jlm_greek.jar`)

Kroki 0.32.1 itself pins PlantUML 1.2026.6, so switching execution mechanisms is
the intended PlantUML behavioral difference. Both downloaded artifacts are
checked against pinned SHA-256 digests during the build.

## Why an overlay

[Kroki issue #1623](https://github.com/yuzutech/kroki/issues/1623) records the
2023 workaround: replace `/usr/bin/plantuml` with a script invoking a PlantUML
JAR placed beside the JLaTeXMath libraries. Current Kroki packaging differs in
two important ways:

- Kroki downloads PlantUML's upstream native executable rather than packaging a
  PlantUML JAR.
- Kroki officially supports selecting the executable with
  `KROKI_PLANTUML_BIN_PATH`.

The image therefore adds `/usr/local/bin/plantuml-jlatexmath`, sets that supported
configuration variable, and preserves `/usr/bin/plantuml` for diagnosis. The
temporary root user used during installation is changed back to Kroki's original
`kroki` runtime user. No Kroki source fork is needed.

These statements were verified against the Kroki 0.32.1 Dockerfile and current
PlantUML math documentation. The historical issue supplied the original idea,
not the current packaging assumptions.

## Build and test locally

Requirements are Docker and a POSIX shell with `curl` (the test container itself
contains everything needed to render diagrams).

```sh
docker build -t kroki-jlatexmath:test .
./scripts/test-image.sh kroki-jlatexmath:test
```

The test starts the real server, waits for `/health`, submits an ordinary
sequence diagram and the documented standalone `@startlatex` example over HTTP,
validates both HTTP responses as non-empty SVG, and verifies that the math SVG
does not contain the unrendered formula literal. It prints diagnostics on failure
and always removes its container. Docker chooses a free loopback port; set
`KROKI_TEST_PORT` to force a particular one.

## Run

```sh
docker run --rm -p 8000:8000 kroki-jlatexmath:test
```

For published builds, prefer the Kroki-specific tag:

```sh
docker run --rm -p 8000:8000 ghcr.io/OWNER/kroki-jlatexmath:kroki-0.32.1
```

Replace `OWNER` with this repository's GitHub owner. Main-branch builds also
publish `latest`, and release-tag builds publish the Git tag, but the explicit
Kroki tag is recommended for reproducible deployments.

## Updating Kroki

Dependabot proposes changes to the Docker `FROM` tag but does not auto-merge.
For each Kroki update:

1. Read the new release's `server/ops/docker/Dockerfile` and note its
   `PLANTUML_VERSION`.
2. Update the Dockerfile's Kroki tag, `PLANTUML_VERSION`, and PlantUML JAR digest
   together. GitHub release assets expose a SHA-256 digest.
3. If PlantUML changes its documented JLaTeXMath bundle, update its digest and
   review the included libraries.
4. Update `KROKI_VERSION` in `.github/workflows/image.yml` and this README.
5. Build and run both functional tests before merging.

Keeping these values explicit makes the synchronization visible during review;
there is intentionally no custom updater or automatic merge policy.

## CI and publication

Pull requests build and functionally test without publishing. Pushes to `main`
and `v*` tags must pass the same tests before GitHub Actions logs in with
`GITHUB_TOKEN` and publishes to GHCR. No Docker Hub credential is required.

## Limitations

- The JLaTeXMath bundle is served from PlantUML's HTTP `beta.plantuml.net` host.
  Its pinned digest provides integrity and prevents silent content changes, but
  the host is not a versioned artifact archive.
- The Java PlantUML process starts per Kroki render request and can be slower and
  use more memory than the native executable.
- Published-image availability and repository package permissions depend on the
  GitHub repository where this workflow is run.
