#!/usr/bin/env bash
set -euo pipefail

ORG="${ORG:-Nox-OS}"
OUT_DIR="${OUT_DIR:-dist}"
INSTALL_REF="${INSTALL_REF:-pre-release}"

components=(
  "NoxOS-Gateway:noxos-gateway"
  "NoxOS-UserService:noxos-user-service"
  "NoxOS-LocalStorage:noxos-local-storage"
  "NoxOS-MessageBus:noxos-message-bus"
  "NoxOS-AppManagement:noxos-app-management"
  "NoxOS-Core:noxos"
)

arches=(amd64 arm64 arm-7 riscv64)

get_latest_tag() {
  local repo="$1"
  local releases_api="https://api.github.com/repos/${ORG}/${repo}/releases?per_page=30"
  local tags_api="https://api.github.com/repos/${ORG}/${repo}/tags?per_page=1"
  local tag=""

  tag="$(curl -fsSL "${releases_api}" | sed -n 's/.*"tag_name":[[:space:]]*"\([^"]*\)".*/\1/p' | head -n1)"

  if [[ -z "${tag}" ]]; then
    tag="$(curl -fsSL "${tags_api}" | sed -n 's/.*"name":[[:space:]]*"\([^"]*\)".*/\1/p' | head -n1)"
  fi

  echo "${tag}"
}

assert_asset_exists() {
  local repo="$1"
  local tag="$2"
  local asset="$3"
  local url="https://github.com/${ORG}/${repo}/releases/download/${tag}/${asset}"
  if ! curl -fsI "${url}" >/dev/null; then
    echo "Missing release asset: ${url}" >&2
    exit 1
  fi
}

mkdir -p "${OUT_DIR}"

declare -A TAGS
declare -A PROJECTS

echo "Resolving release tags..."
for item in "${components[@]}"; do
  repo="${item%%:*}"
  project="${item##*:}"
  tag="$(get_latest_tag "${repo}")"
  if [[ -z "${tag}" ]]; then
    echo "Failed to resolve a tag for ${repo}" >&2
    exit 1
  fi
  version_no_v="${tag#v}"
  echo "- ${repo}: ${tag}"
  for arch in "${arches[@]}"; do
    asset="linux-${arch}-${project}-v${version_no_v}.tar.gz"
    assert_asset_exists "${repo}" "${tag}" "${asset}"
  done
  assert_asset_exists "${repo}" "${tag}" "checksums.txt"
  TAGS["${repo}"]="${tag}"
  PROJECTS["${repo}"]="${project}"
done

install_file="${OUT_DIR}/install.sh"
{
  cat <<EOF
#!/usr/bin/env bash
set -euo pipefail

ORG="\${NOXOS_GH_ORG:-${ORG}}"
TMP_DIR="\$(mktemp -d)"
trap 'rm -rf "\${TMP_DIR}"' EXIT

if [[ "\${EUID}" -ne 0 ]]; then
  SUDO="sudo"
else
  SUDO=""
fi

detect_arch() {
  case "\$(uname -m)" in
    x86_64|amd64) echo "amd64" ;;
    aarch64|arm64) echo "arm64" ;;
    armv7l|armv7|armhf) echo "arm-7" ;;
    riscv64) echo "riscv64" ;;
    *)
      echo "Unsupported architecture: \$(uname -m)" >&2
      exit 1
      ;;
  esac
}

ARCH="\$(detect_arch)"

declare -A COMPONENT_TAGS=(
EOF
  for item in "${components[@]}"; do
    repo="${item%%:*}"
    echo "  [\"${repo}\"]=\"${TAGS[${repo}]}\""
  done
  cat <<'EOF'
)

declare -A COMPONENT_PROJECTS=(
EOF
  for item in "${components[@]}"; do
    repo="${item%%:*}"
    project="${item##*:}"
    echo "  [\"${repo}\"]=\"${project}\""
  done
  cat <<'EOF'
)

component_order=(
  "NoxOS-Gateway"
  "NoxOS-UserService"
  "NoxOS-LocalStorage"
  "NoxOS-MessageBus"
  "NoxOS-AppManagement"
  "NoxOS-Core"
)

require_cmd() {
  command -v "$1" >/dev/null 2>&1 || {
    echo "Missing required command: $1" >&2
    exit 1
  }
}

download_component() {
  local repo="$1"
  local project="$2"
  local tag="$3"
  local version_no_v="${tag#v}"
  local asset="linux-${ARCH}-${project}-v${version_no_v}.tar.gz"
  local base_url="https://github.com/${ORG}/${repo}/releases/download/${tag}"
  local work_dir="${TMP_DIR}/${repo}"
  local archive_path="${work_dir}/${asset}"
  local checksums_path="${work_dir}/checksums.txt"

  mkdir -p "${work_dir}"
  echo "Downloading ${repo} ${tag} (${ARCH})..."
  curl -fL "${base_url}/${asset}" -o "${archive_path}"
  curl -fsSL "${base_url}/checksums.txt" -o "${checksums_path}"

  local expected_line
  expected_line="$(grep -E "[[:space:]]${asset}$" "${checksums_path}" || true)"
  if [[ -z "${expected_line}" ]]; then
    echo "Checksum entry not found for ${asset}" >&2
    exit 1
  fi

  local expected_sha actual_sha
  expected_sha="$(echo "${expected_line}" | awk '{print $1}')"
  actual_sha="$(sha256sum "${archive_path}" | awk '{print $1}')"
  if [[ "${expected_sha}" != "${actual_sha}" ]]; then
    echo "Checksum mismatch for ${asset}" >&2
    exit 1
  fi

  tar -xzf "${archive_path}" -C "${work_dir}"
  if [[ ! -d "${work_dir}/build/sysroot" ]]; then
    echo "Missing build/sysroot in ${asset}" >&2
    exit 1
  fi

  echo "Installing ${repo}..."
  ${SUDO} rsync -a "${work_dir}/build/sysroot/" "/"
  if [[ -f "${work_dir}/build/scripts/setup/script.d/03-setup-noxos.sh" ]]; then
    ${SUDO} bash "${work_dir}/build/scripts/setup/script.d/03-setup-noxos.sh"
  fi
}

main() {
  require_cmd curl
  require_cmd tar
  require_cmd rsync
  require_cmd sha256sum

  for repo in "${component_order[@]}"; do
    download_component "${repo}" "${COMPONENT_PROJECTS[$repo]}" "${COMPONENT_TAGS[$repo]}"
  done

  ${SUDO} systemctl daemon-reload
  ${SUDO} systemctl enable --now \
    noxos-gateway.service \
    noxos-user-service.service \
    noxos-local-storage.service \
    noxos-message-bus.service \
    noxos-app-management.service \
    noxos.service

  echo "NoxOS installation complete."
}

main "$@"
EOF
} > "${install_file}"

cat > "${OUT_DIR}/update.sh" <<EOF
#!/usr/bin/env bash
set -euo pipefail
bash -c "\$(curl -fsSL https://raw.githubusercontent.com/${ORG}/get/${INSTALL_REF}/install.sh)"
EOF

cat > "${OUT_DIR}/uninstall.sh" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
if command -v noxos-uninstall >/dev/null 2>&1; then
  if [[ "${EUID}" -ne 0 ]]; then
    sudo noxos-uninstall
  else
    noxos-uninstall
  fi
else
  echo "noxos-uninstall command not found." >&2
  exit 1
fi
EOF

chmod +x "${OUT_DIR}/install.sh" "${OUT_DIR}/update.sh" "${OUT_DIR}/uninstall.sh"
echo "Installer scripts generated in ${OUT_DIR}/"
