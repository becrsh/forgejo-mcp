#!/usr/bin/env bash
# Sourced by our contract scripts (bcc/ci/*.sh, through the shims in scripts/): Go and crane, which the shared workflows
# don't install. On a developer's machine the installed ones are used. On the in-cluster runner (no root, HTTPS out)
# each is a release binary checked against its sha256, unpacked in the job's temp dir. The same pins as
# .forgejo/workflows/release.yaml.
GO_VERSION=go1.27.4
# sha256 of go1.27.4.linux-amd64.tar.gz, from https://go.dev/dl/?mode=json
GO_SHA256=7226736c2339719cda28fbf3a54d71aa63bcefe376e98cef00034268dab24840
CRANE_VERSION=v0.22.1
# sha256 of go-containerregistry_Linux_x86_64.tar.gz, from the release's checksums.txt
CRANE_SHA256=0ab7a1d6932a213aed964ce97666c3077fe691c8606413674a8b3e0b9ec4cda0

tools_dir=${RUNNER_TEMP:-${TMPDIR:-/tmp}}/forgejo-mcp-tools

ensure_go() {
  if command -v go >/dev/null; then return 0; fi
  echo "Installing $GO_VERSION"
  mkdir -p "$tools_dir"
  curl -fsSL -o "$tools_dir/go.tar.gz" "https://go.dev/dl/$GO_VERSION.linux-amd64.tar.gz"
  echo "$GO_SHA256  $tools_dir/go.tar.gz" | sha256sum -c -
  tar -xzf "$tools_dir/go.tar.gz" -C "$tools_dir"
  export PATH="$tools_dir/go/bin:$PATH"
  # In the temp dir: the job runs unprivileged. A writable module cache, so the runner can remove it after the job.
  # Go's own toolchain, never a newer one a go.mod asks for (as in release.yaml)
  export GOPATH="$tools_dir/gopath" GOCACHE="$tools_dir/gocache" GOFLAGS="${GOFLAGS:+$GOFLAGS }-modcacherw" \
    GOTOOLCHAIN=local
}

ensure_crane() {
  if command -v crane >/dev/null; then return 0; fi
  echo "Installing crane $CRANE_VERSION"
  mkdir -p "$tools_dir/bin"
  curl -fsSL -o "$tools_dir/crane.tar.gz" \
    "https://github.com/google/go-containerregistry/releases/download/$CRANE_VERSION/go-containerregistry_Linux_x86_64.tar.gz"
  echo "$CRANE_SHA256  $tools_dir/crane.tar.gz" | sha256sum -c -
  tar -xzf "$tools_dir/crane.tar.gz" -C "$tools_dir/bin" crane
  export PATH="$tools_dir/bin:$PATH"
}
