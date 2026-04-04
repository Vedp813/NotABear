#!/usr/bin/env bash
set -euo pipefail

# Wrapper to run `serve` safely on platforms like Railway.
# Uses the platform-provided PORT (defaults to 8080 if not set).
PORT="${PORT:-8080}"

exec npx --yes serve docs -c "${PWD}/serve.json" -p "${PORT}"
