#!/bin/sh
set -eu

image=${1:-kroki-jlatexmath:test}
container="kroki-jlatexmath-test-$$"
tmp_dir=$(mktemp -d)

cleanup() {
  docker rm -f "$container" >/dev/null 2>&1 || true
  rm -rf "$tmp_dir"
}
trap cleanup EXIT HUP INT TERM

fail() {
  echo "ERROR: $*" >&2
  echo "Container logs:" >&2
  docker logs "$container" >&2 || true
  exit 1
}

if [ -n "${KROKI_TEST_PORT:-}" ]; then
  publish="127.0.0.1:${KROKI_TEST_PORT}:8000"
else
  publish="127.0.0.1::8000"
fi
docker run --detach --name "$container" --publish "$publish" "$image" >/dev/null
port=$(docker port "$container" 8000/tcp | sed 's/.*://')
[ -n "$port" ] || fail "Docker did not publish Kroki's port"
base_url="http://127.0.0.1:${port}"

attempt=0
until curl --fail --silent --output /dev/null "$base_url/health"; do
  attempt=$((attempt + 1))
  [ "$attempt" -lt 60 ] || fail "Kroki did not become ready within 60 seconds"
  sleep 1
done

render() {
  name=$1
  source_file=$2
  forbidden_literal=${3:-}
  output="$tmp_dir/$name.svg"
  status=$(curl --silent --show-error --output "$output" --write-out '%{http_code}' \
    --header 'Content-Type: text/plain' \
    --data-binary "@$source_file" \
    "$base_url/plantuml/svg") || fail "$name request failed"

  [ "$status" = 200 ] || fail "$name returned HTTP $status: $(head -c 500 "$output")"
  [ -s "$output" ] || fail "$name returned an empty response"
  grep -qi '<svg[ >]' "$output" || fail "$name did not return SVG"
  if grep -Eqi '(syntax error|cannot execute|classnotfoundexception|no diagram found)' "$output"; then
    fail "$name returned a PlantUML error diagram"
  fi
  if [ -n "$forbidden_literal" ] && grep -Fqi "$forbidden_literal" "$output"; then
    fail "$name left the formula as literal text (JLaTeXMath was not used)"
  fi
  echo "PASS: $name ($(wc -c < "$output" | tr -d ' ') bytes)"
}

render ordinary test/ordinary.puml
render jlatexmath test/math.puml '\sum_'
