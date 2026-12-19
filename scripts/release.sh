#!/bin/bash
DN=$(dirname -- "${BASH_SOURCE[0]}")
set -e
cd "${DN}/.."

REPO_URL="https://github.com/gms1/journalcheck"
CHANGELOG="CHANGELOG.md"
CHANGELOG_LATEST="CHANGELOG-latest.md"
VERSION_FILE="src/journalcheck/__init__.py"
DATE=$(date +%Y-%m-%d)

usage() {
    cat <<EOT
Usage: $(basename -- "$0") <version tag>

Prepares a release: bumps the version, finalizes the changelog, and creates
the release commit and the annotated tag. Pushing is left to you.

The [Unreleased] section of ${CHANGELOG} must already contain the release
notes and the working tree must be clean, so commit your notes first.

Example: $(basename -- "$0") v1.0.6
EOT
}

die() {
    echo "ERROR: $*" >&2
    exit 1
}

case "${1:-}" in
    -h | --help)
        usage
        exit 0
        ;;
esac

NEW_VERSION_TAG="${1:-}"
if [ -z "${NEW_VERSION_TAG}" ]; then
    usage
    exit 1
fi

if [[ ! "${NEW_VERSION_TAG}" =~ ^v?[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    die "version tag must look like v1.2.3 (got '${NEW_VERSION_TAG}')"
fi
NEW_VERSION_TAG="v${NEW_VERSION_TAG#v}"
NEW_VERSION="${NEW_VERSION_TAG#v}"

CURRENT_VERSION=$(sed -n 's/^__version__ = "\(.*\)"$/\1/p' "${VERSION_FILE}")
if [ -z "${CURRENT_VERSION}" ]; then
    die "could not read the current version from ${VERSION_FILE}"
fi

if [ "${NEW_VERSION}" = "${CURRENT_VERSION}" ]; then
    die "${VERSION_FILE} already declares version ${NEW_VERSION}"
fi

if [ "$(printf '%s\n%s\n' "${CURRENT_VERSION}" "${NEW_VERSION}" | sort -V | tail -n 1)" != "${NEW_VERSION}" ]; then
    die "${NEW_VERSION} is not greater than the current version ${CURRENT_VERSION}"
fi

if git rev-parse -q --verify "refs/tags/${NEW_VERSION_TAG}" >/dev/null; then
    die "tag ${NEW_VERSION_TAG} already exists"
fi

if [ -n "$(git status --porcelain --untracked-files=no)" ]; then
    git status --short --untracked-files=no >&2
    die "the working tree has uncommitted changes, commit or stash them first"
fi

if ! grep -q '^## \[Unreleased\]' "${CHANGELOG}"; then
    die "no [Unreleased] section found in ${CHANGELOG}"
fi

UNRELEASED_BODY=$(awk '/^## \[Unreleased\]/{ found = 1; next } /^## /{ found = 0 } found' "${CHANGELOG}")
if [ -z "$(printf '%s' "${UNRELEASED_BODY}" | tr -d '[:space:]')" ]; then
    die "the [Unreleased] section of ${CHANGELOG} is empty, add the release notes and commit them first"
fi

sed -i "s/^__version__ = .*/__version__ = \"${NEW_VERSION}\"/" "${VERSION_FILE}"

# Replace '## [Unreleased]' with the release heading and keep a fresh
# '## [Unreleased]' above it.
sed -i "s/^## \[Unreleased\]$/## [Unreleased]\n\n## [${NEW_VERSION}] - ${DATE}/" "${CHANGELOG}"

NEW_TAG_LINK="[${NEW_VERSION}]: ${REPO_URL}/releases/tag/${NEW_VERSION_TAG}"

if grep -qxF "${NEW_TAG_LINK}" "${CHANGELOG}"; then
    die "${CHANGELOG} already links ${NEW_VERSION}"
fi

if grep -q '^\[Unreleased\]: ' "${CHANGELOG}"; then
    sed -i "s|^\[Unreleased\]: .*|[Unreleased]: ${REPO_URL}/compare/${NEW_VERSION_TAG}...HEAD|" "${CHANGELOG}"
    sed -i "/^\[Unreleased\]: /a ${NEW_TAG_LINK}" "${CHANGELOG}"
else
    printf '\n[Unreleased]: %s/compare/%s...HEAD\n%s\n' \
        "${REPO_URL}" "${NEW_VERSION_TAG}" "${NEW_TAG_LINK}" >>"${CHANGELOG}"
fi

awk '/^## /{ c+=1 }; c == 2 { print $0 } c>2 { exit }' "${CHANGELOG}" >"${CHANGELOG_LATEST}"

if ! grep -q '^- ' "${CHANGELOG_LATEST}"; then
    die "generated ${CHANGELOG_LATEST} has no entries, the release notes are missing"
fi

echo "Committing and tagging ${NEW_VERSION_TAG}..."
git add "${CHANGELOG}" "${CHANGELOG_LATEST}" "${VERSION_FILE}"
git commit -m "Prepare release ${NEW_VERSION_TAG}"
git tag -a "${NEW_VERSION_TAG}" -m "Release ${NEW_VERSION_TAG}"

cat <<EOT

Release ${NEW_VERSION_TAG} prepared locally:
  - ${VERSION_FILE} bumped from ${CURRENT_VERSION} to ${NEW_VERSION}
  - ${CHANGELOG} moved [Unreleased] to [${NEW_VERSION}]
  - ${CHANGELOG_LATEST} regenerated (GitHub release body)

Nothing has been pushed. Review the result with:

  git show --stat ${NEW_VERSION_TAG}

When you are happy, publish the commit and the tag:

  git push origin main --tags

Pushing the tag triggers .github/workflows/release.yml, which lints, tests,
publishes to PyPI, builds the Debian package, updates the APT repository and
creates the GitHub release.

To undo the local commit and tag before pushing:

  git tag -d ${NEW_VERSION_TAG} && git reset --hard HEAD~1

EOT
