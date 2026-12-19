#!/bin/bash
DN=$(dirname -- "${BASH_SOURCE[0]}")
set -e
cd "${DN}/.."

ruff format --check src/ tests/
ruff check src/ tests/
mypy src
