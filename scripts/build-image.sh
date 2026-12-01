#!/usr/bin/env bash
# The script contract of factory/shared-workflows, which looks for scripts/; ours is bcc/build-image.sh (bcc/README.md).
# The shared `ci` builds the image with -o on every PR, and `security` scans its BASE= below. Go and crane are installed
# when missing. Keep BASE= the same as in bcc/build-image.sh, which builds with it.
BASE=gcr.io/distroless/static-debian12@sha256:52dcfbabb7457ea47c82f6e13af8c8a4a1d9f7b0145142b3ecab20f2b888411d
set -euo pipefail
repo=$(cd "$(dirname "$0")/.." && pwd)
# shellcheck source=bcc/ci/toolchain.sh
source "$repo/bcc/ci/toolchain.sh"
ensure_go
ensure_crane
grep -qxF "BASE=$BASE" "$repo/bcc/build-image.sh" || { echo "BASE= differs from bcc/build-image.sh" >&2; exit 1; }
exec bash "$repo/bcc/build-image.sh" "$@"
