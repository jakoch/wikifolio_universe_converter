# Changelog

All changes to the project will be documented in this file.

- The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
  The project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).
- The date format is `YYYY-MM-DD`.
- The versions are linked to their Git tags via the reference section at the end of the document.
- The upcoming release `vNext` links to the changes between the latest version tag and git HEAD.

## [vNext] - unreleased

- "It was a bright day in April, and the clocks were striking thirteen." - 1984

## [1.2.0] - 2026-12-13

## Added

- LLVM source-based coverage report (`build-tools/coverage.sh`), producing an HTML and JSON report
  for all test executables
- cppcheck static analysis (`build-tools/cppcheck.sh`)
- compiler setup options for AddressSanitizer, ThreadSanitizer, UndefinedBehaviorSanitizer and Clang CFI
- clang-tidy now restricts diagnostics to the project headers (`HeaderFilterRegex`) and applies
  `.clang-format` when fixing

## Fixes

- warning, hardening and sanitizer flags are applied per target instead of through global
  `CMAKE_CXX_FLAGS`
- the MSVC runtime library is derived from the vcpkg triplet
- fixed the stale build directory in `build-tools/tidy.sh`
- test scratch-directory helpers initialize their path in the constructor's initializer list
  (cppcheck `useInitializationList`)

## Changes

- **the project now builds as C++23** (was C++20, with C++23 only for MSVC)
- `cmake/SetupCompiler.cmake` is now a self-contained, reusable module that can be copied into other
  projects (usage is documented at the top of the file)
- vcpkg setup improvements: app-local dependencies and the CRT selection from the triplet
- updated the vcpkg baseline
- Dependabot ignores patch-level GitHub Actions updates
- updated the devcontainer image

## [1.1.0] - 2026-09-30

## Added

- the conversion now verifies the column count and aborts, reporting the found and the expected count

## Fixes

- Wikifolio introduced 2 new database columns "Anlageuniversum (Gruppe) 4" and "Anlageuniversum 4"
- values containing commas, e.g. the Euronext price notation "EO -,01", were split into multiple fields
- fixed the command line option `-o` / `--out`, which was ignored
- an unknown command line option now reports the option and exits with a failure
- the conversion no longer appends a spurious empty line at the end of the CSV file
- a value containing a newline no longer breaks the conversion. RFC 4180 allows a line break inside a
  quoted field, which makes a record span several lines of the CSV, but the reader split the input on line
  boundaries and rejected such a record. The CSV is now read as a character stream, so these values survive
  the round trip into the database

## Changes

- **the generated CSV files are now formatted as described by RFC 4180**: every field is enclosed in double
  quotes and embedded double quotes are doubled. Consumers of the published CSV files need to be aware of
  this change
- the CSV is read as a character stream instead of line by line. The error messages for a malformed
  record and a wrong column count now name the record number instead of the line number
- values are escaped for SQL when the `INSERT` statement is built, so the CSV files contain the values as
  published by Wikifolio

## [1.0.10] - 2026-02-21

## Added

- enabled compilation using Clang-21 on Linux and VC18 on Windows

## Fixes

- removed linker directives from compiler flags, added them to linker flags

## Changes

- altered clang-tidy settings to be more strict
  - refactored the code accordingly, fixed warnings and added missing includes

## [1.0.9] - 2025-07-05

### Bugfix

- Wikifolio introduced 2 new database columns "Anlageuniversum (Gruppe) 3" and "Anlagegruppe 3"

## [1.0.8] - 2025-02-23

### Added

- compilation on ubuntu-24.04-arm, disabled because runner is never available

## [1.0.7] - 2024-04-28

### Changed

- updated the download URL of the Investment_Universe
- small fixes to cpplint and format.sh
- updated devcontainer version
- added missing includes to main.cpp to satisfiy cpplint

## [1.0.6] - 2024-04-28

### Bugfix

- Wikifolio introduced 2 new database columns "Anlageuniversum (Gruppe) 2" and "Anlagegruppe 2" to reflect that Kontron is listed in TecDax and SDax

## [1.0.5] - 2023-03-17

### Added

- added specify an output folder for content generation (wiuc -c -o data), close #3
- CLI color output

## [1.0.4] - 2023-03-14

### Added

- CLI options (-h,-V,-Vj,-Vo,-c)
  - help, version, version-only, version-json, convert

### Changed

- Project Cleanup
  - added EditorConfig and clang-format config
  - applied clang-format to source
- Simplified the Timer class, its no longer a template taking a chrono resolution
- reworked app_version
- added automatic Github Releases on tag

## [1.0.3] - 2022-05-21

## [1.0.2] - 2022-04-16

## [1.0.1] - 2022-01-27

## [0.2.0] - 2022-01-24

## [0.1.0] - 2021-09-03

<!-- Section for Reference Links -->

[vNext]: https://github.com/jakoch/wikifolio_universe_converter/compare/v1.2.0...HEAD
[1.2.0]: https://github.com/jakoch/wikifolio_universe_converter/compare/v1.1.0...v1.2.0
[1.1.0]: https://github.com/jakoch/wikifolio_universe_converter/compare/v1.0.10...v1.1.0
[1.0.10]: https://github.com/jakoch/wikifolio_universe_converter/compare/v1.0.9...v1.0.10
[1.0.9]: https://github.com/jakoch/wikifolio_universe_converter/compare/v1.0.8...v1.0.9
[1.0.8]: https://github.com/jakoch/wikifolio_universe_converter/compare/v1.0.7...v1.0.8
[1.0.7]: https://github.com/jakoch/wikifolio_universe_converter/compare/v1.0.6...v1.0.7
[1.0.6]: https://github.com/jakoch/wikifolio_universe_converter/compare/v1.0.5...v1.0.6
[1.0.5]: https://github.com/jakoch/wikifolio_universe_converter/compare/v1.0.4...v1.0.5
[1.0.4]: https://github.com/jakoch/wikifolio_universe_converter/compare/v1.0.3...v1.0.4
[1.0.3]: https://github.com/jakoch/wikifolio_universe_converter/compare/v1.0.2...v1.0.3
[1.0.2]: https://github.com/jakoch/wikifolio_universe_converter/compare/v1.0.1...v1.0.2
[1.0.1]: https://github.com/jakoch/wikifolio_universe_converter/compare/v0.2.0...v1.0.1
[0.2.0]: https://github.com/jakoch/wikifolio_universe_converter/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/jakoch/wikifolio_universe_converter/compare/7223ede99...v0.1.0
