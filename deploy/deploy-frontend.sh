#!/usr/bin/env bash
# RETIRED 2026-12-07 (DECISIONS.md D-048): the production platform was taken
# down. Cloud Run, Artifact Registry, the source bucket and every Secret
# Manager secret were deleted and billing was unlinked; the two Hosting sites
# only redirect (302) to the successor chat. Running this script would fail or,
# for the frontend, undo that redirect. Kept for history only.
echo "deploy/$(basename "$0") is retired (DECISIONS.md D-048) -- nothing to deploy." >&2
exit 1

# Builds the SPA and deploys it to Firebase Hosting. Run from the repo root
# or from anywhere (this script cds correctly either way). Requires
# `firebase login` and `.firebaserc` to already exist (see DEPLOYMENT.md).
set -euo pipefail

cd "$(dirname "$0")/../frontend"
npm ci
npm run build
cd ..
firebase deploy --only hosting
