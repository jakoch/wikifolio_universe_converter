#!/usr/bin/env bash
# Produce an LLVM source-based coverage report for the test executables.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

PRESET="clang22-x64-linux-dbg-cov"
BINARY_DIR="$ROOT/out/build/$PRESET"
PROFILE_DIR="$BINARY_DIR/coverage"
REPORT_DIR="$ROOT/out/coverage/$PRESET"
PROFDATA="$PROFILE_DIR/coverage.profdata"

# The repo has one executable per test suite instead of a single all_tests
# binary, so llvm-cov gets all of them. wiuc is included because the
# end-to-end tests run it as a subprocess.
TEST_BINS=(
  "$BINARY_DIR/wiuc"
  "$BINARY_DIR/csv_format_test"
  "$BINARY_DIR/paths_test"
  "$BINARY_DIR/convert_fixture_test"
  "$BINARY_DIR/error_paths_test"
)
BUILD_TARGETS=(wiuc csv_format_test paths_test convert_fixture_test error_paths_test)

rm -rf "$PROFILE_DIR" "$REPORT_DIR"
mkdir -p "$PROFILE_DIR" "$REPORT_DIR"

# The tests are opt-in, so enable them for the coverage build.
cmake --preset "$PRESET" -DBUILD_TESTS=ON -DVCPKG_MANIFEST_FEATURES=tests

# %p keeps one profile per process. A bare %m would overwrite the profile of
# every previous run of the same binary, losing coverage from the many wiuc
# subprocesses started by the end-to-end tests.
export LLVM_PROFILE_FILE="$PROFILE_DIR/%m-%p.profraw"
cmake --build --preset "$PRESET" --target "${BUILD_TARGETS[@]}"
ctest --test-dir "$BINARY_DIR" --output-on-failure

mapfile -d '' raw_profiles < <(find "$PROFILE_DIR" -maxdepth 1 -name '*.profraw' -print0)
if (( ${#raw_profiles[@]} == 0 )); then
  echo "coverage: no .profraw profiles were produced" >&2
  exit 1
fi

llvm-profdata-22 merge -sparse "${raw_profiles[@]}" -o "$PROFDATA"

echo "=== llvm-cov-22 report ($PRESET) ==="
# The "Branches" column is the gating metric; lines/functions are report-only.
llvm-cov-22 report "${TEST_BINS[@]}" -instr-profile="$PROFDATA"

# Machine-readable export (per-file segment detail) for scripting or a
# future coverage gate.
llvm-cov-22 export "${TEST_BINS[@]}" -instr-profile="$PROFDATA" \
  > "$REPORT_DIR/coverage.json"

llvm-cov-22 show "${TEST_BINS[@]}" -instr-profile="$PROFDATA" \
  -format=html -output-dir="$REPORT_DIR"

echo "coverage: HTML report written to $REPORT_DIR"
echo "coverage: JSON export written to $REPORT_DIR/coverage.json"
