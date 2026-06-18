# heic2jpg

Small macOS Finder Quick Actions for converting selected HEIC images to JPG.

## What it adds

After install, Finder gets two actions for selected image files:

- **HEIC → JPG here** — writes JPG files next to the original HEIC files.
- **HEIC → JPG folder** — writes JPG files into a sibling `jpg/` subfolder.

The original HEIC files are not modified. Existing JPG files are not overwritten; outputs become `name_1.jpg`, `name_2.jpg`, etc.

## Install

```bash
git clone https://github.com/petrpopov/heic2jpg.git
cd heic2jpg
./install.zsh
```

If the actions do not appear immediately, relaunch Finder or log out/in.

## Use

1. Open Finder.
2. Select one or more `.heic` / `.HEIC` files.
3. Right click → **Quick Actions** or **Services**.
4. Choose **HEIC → JPG here** or **HEIC → JPG folder**.

## Requirements

- macOS with Automator/Finder Services support.
- Built-in `/usr/bin/sips` utility; no third-party dependencies.

## Test

```bash
zsh tests/run-tests.zsh
```
