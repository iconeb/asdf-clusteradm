#!/usr/bin/env bash

set -euo pipefail

GH_REPO="https://github.com/open-cluster-management-io/clusteradm"
TOOL_NAME="clusteradm"

fail() {
  echo -e "asdf-$TOOL_NAME: $*" >&2
  exit 1
}

curl_opts=(-fsSL)

# Optional: set GITHUB_API_TOKEN to authenticate GitHub requests made while
# listing versions and downloading releases (avoids low rate limits).
if [ -n "${GITHUB_API_TOKEN:-}" ]; then
  curl_opts+=(-H "Authorization: token $GITHUB_API_TOKEN")
fi

# Map the running system to the OS part of the release asset names:
# clusteradm_<os>_<arch>.tar.gz
detect_os() {
  local kernel
  kernel="$(uname -s)"
  case "$kernel" in
  Linux) echo "linux" ;;
  Darwin) echo "darwin" ;;
  *)
    fail "Unsupported operating system: $kernel (clusteradm ships binaries for linux and darwin)"
    ;;
  esac
}

# Map the running system to the architecture part of the release asset names.
detect_arch() {
  local machine
  machine="$(uname -m)"
  case "$machine" in
  x86_64 | amd64) echo "amd64" ;;
  aarch64 | arm64) echo "arm64" ;;
  ppc64le) echo "ppc64le" ;;
  s390x) echo "s390x" ;;
  *)
    fail "Unsupported architecture: $machine"
    ;;
  esac
}

# Sort semver-ish tags: numeric triples first, pre-releases (e.g. 1.2.2-rc.1)
# before their corresponding stable release, pre-release suffixes alphabetical.
sort_versions() {
  awk '
    {
      tag = $0
      sub(/^v/, "", tag)
      split(tag, semver, /[.-]/)
      key = sprintf("%08d.%08d.%08d", semver[1], semver[2], semver[3])
      stable = (tag ~ /-/) ? 0 : 1
      printf "%s %d %s\n", key, stable, tag
    }' |
    LC_ALL=C sort -k 1,1 -k 2,2 | awk '{print $3}'
}

list_github_tags() {
  git ls-remote --tags --refs "$GH_REPO" |
    grep -o 'refs/tags/.*' | cut -d/ -f3- |
    sed 's/^v//' | grep '^[0-9]'
}

list_all_versions() {
  list_github_tags | sort_versions
}

download_release() {
  local version filename os arch
  version="${1#v}"
  filename="$2"
  os="$(detect_os)"
  arch="$(detect_arch)"

  local url
  url="${GH_REPO}/releases/download/v${version}/${TOOL_NAME}_${os}_${arch}.tar.gz"

  echo "* Downloading $TOOL_NAME $version (${os}/${arch})..."
  curl "${curl_opts[@]}" -o "$filename" -C - "$url" || fail "Could not download $url"
}

install_version() {
  local install_type="$1"
  local version="$2"
  local install_path="${3%/bin}/bin"

  if [ "$install_type" != "version" ]; then
    fail "asdf-$TOOL_NAME supports release installs only"
  fi

  (
    mkdir -p "$install_path"

    local binary
    binary="${ASDF_DOWNLOAD_PATH}/${TOOL_NAME}"
    [ -f "$binary" ] || fail "Expected $binary to exist in the downloaded release."

    cp "$binary" "${install_path}/${TOOL_NAME}"
    chmod +x "${install_path}/${TOOL_NAME}"

    # Smoke test the binary to catch, e.g., platform or architecture mismatches.
    "${install_path}/${TOOL_NAME}" version >/dev/null 2>&1 ||
      fail "The downloaded $TOOL_NAME binary failed to run on this system."

    echo "$TOOL_NAME $version installation was successful!"
  ) || (
    rm -rf "$install_path"
    fail "An error occurred while installing $TOOL_NAME $version."
  )
}
