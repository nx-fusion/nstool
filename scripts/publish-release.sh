#!/usr/bin/env bash
# Create the release if needed, then upload this platform's assets.
# Called by each build job so a slow runner cannot hold back the others.
set -euo pipefail

tag="${1:?usage: publish-release.sh <tag> <file>...}"
shift
repo="${GITHUB_REPOSITORY:?GITHUB_REPOSITORY is not set}"

notes='nstool 1.9.2 plus the nx-fusion fix for update NCAs whose BKTR patch info
has an empty AesCtrEx subsection table. Upstream 1.9.2 segfaults on that
layout; hactool treats it as plain AES-CTR.

The only change on top of v1.9.2:
https://github.com/nx-fusion/libpietendo/commit/478b65a365e3a3b5b5e028f0308ec1d64a4c1b3b'

if ! gh release view "$tag" --repo "$repo" >/dev/null 2>&1; then
  # Another job may create it at the same moment; either way the upload below wins.
  gh release create "$tag" --repo "$repo" \
    --title "nstool $tag (nx-fusion build)" \
    --notes "$notes" \
    --verify-tag || true
fi

gh release upload "$tag" --repo "$repo" --clobber "$@"
