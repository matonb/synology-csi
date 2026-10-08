#!/usr/bin/env bash
# Generate a syft SBOM for a built image and upload it to Dependency-Track
# under the image's own tag, so each build has its own project version.
#
# Usage: DT_URL=https://dt.example DT_API_KEY=... scripts/upload-sbom.sh <image:tag>
# Needs: syft, curl. The API key needs BOM_UPLOAD (and PROJECT_CREATION_UPLOAD
# if the project may not exist yet).
set -euo pipefail

image="${1:?usage: $0 <image:tag>}"
: "${DT_URL:?set DT_URL}" "${DT_API_KEY:?set DT_API_KEY}"
project="${DT_PROJECT:-synology-csi}"
version="${image##*:}"
sbom="$(mktemp --suffix=.cdx.json)"
trap 'rm -f "$sbom"' EXIT

syft "$image" -o cyclonedx-json="$sbom"
curl -fsS -X POST "$DT_URL/api/v1/bom" \
    -H "X-Api-Key: $DT_API_KEY" \
    -F "autoCreate=true" \
    -F "projectName=$project" \
    -F "projectVersion=$version" \
    -F "bom=@$sbom"
echo "uploaded SBOM for $project $version"
