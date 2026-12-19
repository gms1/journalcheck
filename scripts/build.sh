#!/bin/bash
DN=$(dirname -- "${BASH_SOURCE[0]}")
set -e
cd "${DN}/.."

pip install --upgrade pip
pip install --group dev
python -m build
