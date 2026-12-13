#!/usr/bin/env bash
# Static analysis with cppcheck.
# SPDX-FileCopyrightText: 2021-2026 Jens A. Koch
# SPDX-License-Identifier: MIT
# This file is part of https://github.com/jakoch/wikifolio_universe_converter.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="${SCRIPT_DIR}/.."
cd "$REPO_ROOT"

# Keep this in sync with the project's QA expectations. The PyPI wheel
# cppcheck-wheel 1.5.1 bundles upstream cppcheck 2.17.1.
if [[ -n "${CPPCHECK:-}" ]]; then
  read -r -a CPPCHECK_CMD <<< "${CPPCHECK}"
elif command -v uv >/dev/null 2>&1; then
  CPPCHECK_CMD=(uv tool run --from cppcheck==1.5.1 cppcheck)
else
  CPPCHECK_CMD=(cppcheck)
fi

echo "Cppcheck version: $("${CPPCHECK_CMD[@]}" --version)"

status=0
# The project builds as C++23, but cppcheck 2.17 has no --std=c++23 yet;
# c++20 parses this codebase.
# --check-level=exhaustive suppresses the "Limiting analysis of branches"
# information messages, which would otherwise trip --error-exitcode.
"${CPPCHECK_CMD[@]}" \
    --enable=warning,style,performance,portability \
    --std=c++20 \
    --check-level=exhaustive \
    --quiet \
    --inline-suppr \
    --error-exitcode=1 \
    src tests > cppcheck.log 2> cppcheck_error.log || status=$?

echo "Cppcheck exit code: ${status} (details in cppcheck.log / cppcheck_error.log)"
exit "${status}"
