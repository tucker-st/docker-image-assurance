#!/usr/bin/env bash
set -Eeuo pipefail
IFS=$'\n\t'
umask 027

IMAGE="${1:-}"
OUT_DIR="${2:-out}"

if [[ -z "${IMAGE}" ]]; then
  echo "Usage: $0 <image> [out_dir]" >&2
  echo "Example: $0 alpine:latest out" >&2
  exit 2
fi

mkdir -p "${OUT_DIR}"

echo "Assessing image: ${IMAGE}"
echo "Output dir     : ${OUT_DIR}"
echo

# Pull target image so both tools have it locally
docker pull "${IMAGE}" >/dev/null

# SBOM via Syft container
echo "Generating SBOM (syft) ..."
docker run --rm \
  -v /var/run/docker.sock:/var/run/docker.sock \
  -v "$(pwd)/${OUT_DIR}":/out \
  anchore/syft:latest \
  "${IMAGE}" -o json > "${OUT_DIR}/sbom.json"

# Vulnerability scan via Grype container
echo "Running vulnerability scan (grype) ..."
docker run --rm \
  -v /var/run/docker.sock:/var/run/docker.sock \
  -v "$(pwd)/${OUT_DIR}":/out \
  anchore/grype:latest \
  "${IMAGE}" -o json > "${OUT_DIR}/vuln.json"

# Minimal summary (counts)
SBOM_PKGS_COUNT="$(python3 - <<'PY'
import json
try:
    data=json.load(open("out/sbom.json"))
    artifacts=data.get("artifacts", [])
    print(len(artifacts))
except Exception:
    print("unknown")
PY
)"

VULN_COUNT="$(python3 - <<'PY'
import json
try:
    data=json.load(open("out/vuln.json"))
    matches=data.get("matches", [])
    print(len(matches))
except Exception:
    print("unknown")
PY
)"

cat > "${OUT_DIR}/summary.md" <<EOF
# Image Assurance Summary

- Image: \`${IMAGE}\`
- SBOM packages (count): \`${SBOM_PKGS_COUNT}\`
- Vulnerability matches (count): \`${VULN_COUNT}\`

Artifacts:
- \`${OUT_DIR}/sbom.json\`
- \`${OUT_DIR}/vuln.json\`
- \`${OUT_DIR}/summary.md\`

Notes:
- This repository produces assessment artifacts for review.
- It does not enforce policy or block deployments.
EOF

echo "Wrote:"
echo "  ${OUT_DIR}/sbom.json"
echo "  ${OUT_DIR}/vuln.json"
echo "  ${OUT_DIR}/summary.md"
