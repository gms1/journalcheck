#!/bin/bash
DN=$(dirname -- "${BASH_SOURCE[0]}")
set -e
cd "${DN}/.."

PYENV_UPDATE=0

usage() {
    cat <<EOF
Usage: $(basename "${BASH_SOURCE[0]}") [options]

Upgrade the development environment:
  - upgrade the pyenv-managed Python to the latest patch release of the
    version pinned in .python-version
  - upgrade pip and the Python dependencies

Options:
  -p, --pyenv   also update pyenv itself (requires the pyenv-update plugin)
  -h, --help    show this help and exit
EOF
}

while [[ $# -gt 0 ]]; do
    case "${1}" in
        -p|--pyenv)
            PYENV_UPDATE=1
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "Unknown option: ${1}" >&2
            usage >&2
            exit 1
            ;;
    esac
done

latest_patch_version() {
    local prefix="${1}"
    if pyenv commands | grep -qx latest; then
        pyenv latest -k "${prefix}"
    else
        pyenv install --list |
            sed -n "s/^[[:space:]]*\(${prefix//./\\.}\.[0-9][0-9]*\)[[:space:]]*\$/\1/p" |
            sort -V |
            tail -n 1
    fi
}

install_system_dependencies() {
    if command -v apt-get &> /dev/null; then
        dpkg -s libsystemd-dev libsqlite3-dev &> /dev/null ||
            sudo apt-get install -y libsystemd-dev libsqlite3-dev
    elif command -v dnf &> /dev/null; then
        rpm -q systemd-devel sqlite-devel &> /dev/null ||
            sudo dnf install -y systemd-devel sqlite-devel
    fi
}

if command -v pyenv &> /dev/null; then
    if [[ ${PYENV_UPDATE} -eq 1 ]]; then
        if pyenv commands | grep -qx update; then
            pyenv update
        else
            echo "pyenv-update plugin not installed, skipping pyenv update." >&2
            echo "See https://github.com/pyenv/pyenv-update" >&2
        fi
    fi

    if [[ ! -f .python-version ]]; then
        echo "No .python-version file found, skipping Python upgrade." >&2
    else
        CURRENT_VERSION=$(head -n 1 .python-version | tr -d '[:space:]')
        if [[ ${CURRENT_VERSION} =~ ^([0-9]+)\.([0-9]+)\.[0-9]+$ ]]; then
            PREFIX="${BASH_REMATCH[1]}.${BASH_REMATCH[2]}"
            NEW_VERSION=$(latest_patch_version "${PREFIX}")
            if [[ -z ${NEW_VERSION} ]]; then
                echo "No Python ${PREFIX}.x release found, skipping Python upgrade." >&2
            elif [[ ${NEW_VERSION} == "${CURRENT_VERSION}" ]]; then
                echo "Python ${CURRENT_VERSION} is already the latest ${PREFIX} patch release."
            else
                echo "Upgrading Python ${CURRENT_VERSION} -> ${NEW_VERSION} ..."
                install_system_dependencies
                pyenv install -s "${NEW_VERSION}"
                sed -i -E "s/^([[:space:]]*)${CURRENT_VERSION//./\\.}([[:space:]]*)\$/\1${NEW_VERSION}\2/" .python-version
                pyenv rehash
                echo "Updated .python-version to ${NEW_VERSION}."
            fi
        else
            echo "No numeric Python version in .python-version (got '${CURRENT_VERSION}'), skipping Python upgrade." >&2
        fi
    fi
else
    echo "pyenv not found, skipping Python upgrade." >&2
fi

echo "Upgrading pip ..."
pip install --upgrade pip

echo "Upgrading journalcheck and its dependencies ..."
pip install --upgrade -e . --group dev

echo "Done."
