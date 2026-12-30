#!/usr/bin/env bash
# Upstream's unit tests and checks, as release.yaml runs them before a release (go mod verify, go vet, go test -short),
# for the script contract (factory/shared-workflows README): from the repo root, exit 0 on success, JUnit in
# reports/unit.xml. govulncheck runs in the shared `security` workflow (go.mod is at the root).
set -euo pipefail
repo=$(cd "$(dirname "$0")/../.." && pwd)
cd "$repo"
# shellcheck source=bcc/ci/toolchain.sh
source bcc/ci/toolchain.sh
ensure_go
rm -rf reports && mkdir -p reports
go mod verify
go vet ./...
# gotestsum writes go test's results as JUnit; through the Go module proxy, so the checksum database verifies it
# Without GITHUB_ACTIONS: with it, gotestsum also prints the output of every test that passes, 500,000 lines here
env -u GITHUB_ACTIONS go run gotest.tools/gotestsum@v1.13.0 --format testname --junitfile reports/unit.xml \
  --junitfile-testsuite-name relative -- -short ./...
