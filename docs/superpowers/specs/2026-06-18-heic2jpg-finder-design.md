# HEIC to JPG Finder Quick Actions Design

## Goal
Create two macOS Finder context-menu Quick Actions for converting selected HEIC images to JPG files.

## User-facing behavior
- `HEIC → JPG here` converts selected `.heic` / `.HEIC` files into `.jpg` files in the same directory.
- `HEIC → JPG folder` converts selected files into a sibling `jpg/` subdirectory, creating it if needed.
- Source files are never modified.
- Existing JPG outputs are not overwritten; new names use `_1`, `_2`, etc.
- Non-HEIC selected files are skipped.

## Architecture
Use Automator `.workflow` bundles installed into `~/Library/Services` so actions appear in Finder Quick Actions / Services. The workflows call small zsh scripts installed to `~/Library/Application Support/heic2jpg`. The scripts use macOS built-in `/usr/bin/sips`, so no third-party dependencies are required.

## Components
- `bin/heic2jpg-common.zsh`: shared conversion, extension filtering, output path collision handling.
- `bin/heic2jpg-here.zsh`: converts into the source directory.
- `bin/heic2jpg-folder.zsh`: converts into a `jpg` subdirectory.
- `install.zsh`: installs scripts and Finder workflows.
- `workflows/*.workflow`: ready-to-copy Automator Quick Action bundles.
- `tests/run-tests.zsh`: shell regression tests with a fake `sips` binary.

## Error handling
The converter skips invalid selections and continues converting other files. `sips` errors are reported to stderr and the script exits non-zero if any conversion fails.
