#!/bin/bash
DN=$(dirname -- "${BASH_SOURCE[0]}")
set -e
cd "${DN}/.."

CHANGELOG="CHANGELOG.md"

usage() {
    cat <<EOT
Usage: $(basename -- "$0") <tag>

Prints the release notes for <tag> from the matching section of ${CHANGELOG}
to standard output. Use 'unreleased' for the [Unreleased] section.

The script fails when the section does not exist or contains no entries, so it
can be used to validate the notes before a release.

Example: $(basename -- "$0") v1.0.6 > release-notes.md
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

TAG="${1:-}"
if [ -z "${TAG}" ]; then
    usage
    exit 1
fi

if [ "${TAG}" = "unreleased" ]; then
    VERSION="Unreleased"
else
    if [[ ! "${TAG}" =~ ^v?[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
        die "tag must look like v1.2.3 (got '${TAG}')"
    fi
    VERSION="${TAG#v}"
fi

if [ ! -f "${CHANGELOG}" ]; then
    die "${CHANGELOG} not found"
fi

HEADING="## [${VERSION}]"

NOTES=$(awk -v heading="${HEADING}" '
    function is_heading(line) {
        return substr(line, 1, length(heading)) == heading \
            && (length(line) == length(heading) || substr(line, length(heading) + 1, 1) == " ")
    }
    is_heading($0) { found = 1 }
    found && (/^## / || /^\[/) && !is_heading($0) { exit }
    found { print }
' "${CHANGELOG}" | sed -e :a -e '/^[[:space:]]*$/{ $d; N; ba' -e '}')

if [ -z "${NOTES}" ]; then
    die "no section '${HEADING}' found in ${CHANGELOG}"
fi

if ! printf '%s\n' "${NOTES}" | grep -q '^- '; then
    die "section '${HEADING}' in ${CHANGELOG} has no entries"
fi

printf '%s\n' "${NOTES}"
