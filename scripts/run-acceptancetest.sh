#!/usr/bin/env bash
# The script contract of factory/shared-workflows, which looks for scripts/; ours is in bcc/ci/run-acceptancetest.sh (bcc/README.md)
exec bash "$(dirname "$0")/../bcc/ci/run-acceptancetest.sh" "$@"
