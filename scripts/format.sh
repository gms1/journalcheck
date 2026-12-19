#!/bin/bash
DN=$(dirname -- "${BASH_SOURCE[0]}")
set -e
cd "${DN}/.."

ruff format src/ tests/
ruff check --fix src/ tests/
