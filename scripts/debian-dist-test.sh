#!/bin/bash
DN=$(dirname -- "${BASH_SOURCE[0]}")
set -e
cd "${DN}/.."

# Install the built Debian package into several distributions and verify that
# it installs, runs and ships its man pages. Distributions below the Python
# requirement declared in debian/control must refuse the package instead.

IMAGES=(
  "ubuntu:22.04"       # python 3.10 - must be rejected by the dependency
  "ubuntu:24.04"       # python 3.12 - minimum supported
  "ubuntu:26.04"       # python 3.14
  "debian:bookworm-slim"  # python 3.11 - below the declared minimum
  "debian:trixie-slim"    # python 3.13
)

# Images whose python3 is below the minimum from debian/control
REJECT_IMAGES=(
  "ubuntu:22.04"
  "debian:bookworm-slim"
)

if ! command -v docker &> /dev/null; then
  echo "ERROR: docker is required" >&2
  exit 1
fi

# Build the package when no artifact is present
DEB=$(find dist -maxdepth 1 -name 'journalcheck_*_all.deb' -print -quit 2>/dev/null)
if [ -z "${DEB}" ]; then
  echo "No package in dist/, building it ..."
  ./scripts/debian.sh
  DEB=$(find dist -maxdepth 1 -name 'journalcheck_*_all.deb' -print -quit 2>/dev/null)
fi

if [ -z "${DEB}" ]; then
  echo "ERROR: no built package found and the build produced none" >&2
  exit 1
fi

DEB="$(cd "$(dirname "${DEB}")" && pwd)/$(basename "${DEB}")"
VERSION=$(dpkg-deb -f "${DEB}" Version)

echo "Testing ${DEB} (version ${VERSION})"

FAILED=
for IMAGE in "${IMAGES[@]}"; do
  echo
  echo "===== ${IMAGE}"

  REJECT=
  for R in "${REJECT_IMAGES[@]}"; do
    if [ "${R}" = "${IMAGE}" ]; then REJECT=1; fi
  done

  RESULT=$(docker run --rm --volume "${DEB}:/tmp/journalcheck.deb:ro" "${IMAGE}" \
    sh -c '
      export DEBIAN_FRONTEND=noninteractive
      apt-get update -qq > /dev/null 2>&1

      # The slim container images drop documentation via dpkg path-exclude.
      # Remove that config to test the man pages. adduser and systemd are
      # dependencies of the package, so apt has to pull them in.
      rm -f /etc/dpkg/dpkg.cfg.d/docker /etc/dpkg/dpkg.cfg.d/excludes
      apt-get install -y -qq man-db > /dev/null 2>&1

      if ! apt-get install -y -qq /tmp/journalcheck.deb > /tmp/install.log 2>&1; then
        # A dependency rejection happens before unpacking, so dpkg never
        # learns about the package. Anything later is a real failure.
        if ! dpkg -l journalcheck 2>/dev/null | grep -q "^ii "; then
          echo "REJECTED"
        else
          echo "FAILED"
          echo "--- install log:"
          tail -20 /tmp/install.log
        fi
        exit 0
      fi

      if [ "$(dpkg -l journalcheck | awk "END { print \$1 }")" != "ii" ]; then
        echo "FAILED"
        echo "--- package not fully configured"
        exit 0
      fi

      if ! dpkg -V journalcheck > /dev/null 2>&1; then
        echo "FAILED"
        echo "--- files missing:"
        dpkg -V journalcheck
        exit 0
      fi

      if ! journalcheck --show-config > /dev/null 2>&1; then
        echo "FAILED"
        echo "--- journalcheck --show-config:"
        journalcheck --show-config 2>&1 | tail -5
        exit 0
      fi

      if ! journalcheck --help > /dev/null 2>&1; then
        echo "FAILED"
        echo "--- journalcheck --help failed"
        exit 0
      fi

      for PAGE in journalcheck.1 journalcheck.yaml.5 journalcheck.service.8; do
        if ! man -w "${PAGE}" > /dev/null 2>&1; then
          echo "FAILED"
          echo "--- man page missing: ${PAGE}"
          exit 0
        fi
      done

      echo "PASSED"
    ')

  case "${RESULT}" in
    PASSED)
      if [ -n "${REJECT}" ]; then
        echo "FAILED: package installed although the python version is too old"
        FAILED=1
      else
        echo "ok: installed, runs and ships its man pages"
      fi
      ;;
    REJECTED)
      if [ -n "${REJECT}" ]; then
        echo "ok: rejected because of the python version"
      else
        echo "FAILED: package could not be installed"
        FAILED=1
      fi
      ;;
    *)
      echo "${RESULT}"
      FAILED=1
      ;;
  esac
done

if [ -n "${FAILED}" ]; then
  echo
  echo "ERROR: ${DEB} does not install correctly on all tested distributions" >&2
  exit 1
fi

echo
echo "All distributions passed"
