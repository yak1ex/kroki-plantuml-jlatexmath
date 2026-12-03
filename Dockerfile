# syntax=docker/dockerfile:1
FROM yuzutech/kroki:0.37.1

ARG PLANTUML_VERSION=1.2026.6
ARG PLANTUML_SHA256=89948f14c93756c7a3fb7b69078ff37e8489fd79dd430c582b931e2f65358690
ARG JLATEXMATH_BUNDLE_SHA256=e041164c6dce5dec3377242a0664c1855d863094dd51c28880888f59820fc7e2

USER root

RUN set -eu; \
    install -d -m 0755 /opt/plantuml-jlatexmath; \
    wget -q "https://github.com/plantuml/plantuml/releases/download/v${PLANTUML_VERSION}/plantuml-${PLANTUML_VERSION}.jar" \
      -O /opt/plantuml-jlatexmath/plantuml.jar; \
    echo "${PLANTUML_SHA256}  /opt/plantuml-jlatexmath/plantuml.jar" | sha256sum -c -; \
    wget -q "http://beta.plantuml.net/plantuml-jlatexmath.zip" -O /tmp/plantuml-jlatexmath.zip; \
    echo "${JLATEXMATH_BUNDLE_SHA256}  /tmp/plantuml-jlatexmath.zip" | sha256sum -c -; \
    unzip -q /tmp/plantuml-jlatexmath.zip -d /opt/plantuml-jlatexmath; \
    rm /tmp/plantuml-jlatexmath.zip; \
    chmod 0644 /opt/plantuml-jlatexmath/*.jar

COPY --chmod=0755 bin/plantuml-jlatexmath /usr/local/bin/plantuml-jlatexmath

ENV KROKI_PLANTUML_BIN_PATH=/usr/local/bin/plantuml-jlatexmath

USER kroki
