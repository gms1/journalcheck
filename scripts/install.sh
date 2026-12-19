#!/bin/bash
DN=$(dirname -- "${BASH_SOURCE[0]}")
set -e
cd "${DN}/.."

if command -v apt-get &> /dev/null; then
    dpkg -s libsystemd-dev libsqlite3-dev &> /dev/null || sudo apt-get install -y libsystemd-dev libsqlite3-dev
elif command -v dnf &> /dev/null; then
    rpm -q systemd-devel sqlite-devel &> /dev/null || sudo dnf install -y systemd-devel sqlite-devel
fi

pip install --upgrade pip

if command -v pyenv &> /dev/null; then
    pyenv install -s
    pyenv local
fi

pip install -e . --group dev
