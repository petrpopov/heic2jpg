# HEIC to JPG Finder Quick Actions Implementation Plan

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a small GitHub repo with installable Finder Quick Actions that convert selected HEIC files to JPG either in-place or into a `jpg/` subfolder.

**Architecture:** Automator workflow bundles live in `workflows/` and call zsh scripts installed under the user's Library Application Support directory. Shared conversion logic is in one common zsh file and tested with a fake `sips` executable.

**Tech Stack:** zsh, macOS `sips`, Automator `.workflow` plist bundles, shell tests, GitHub CLI.

---

## Chunk 1: Converter scripts and tests

### Task 1: Add red tests

**Files:**
- Create: `/Users/petrpopov/Developer/projects/main/heic2jpg/tests/run-tests.zsh`

- [x] **Step 1: Write tests first**
  Cover conversion to same folder, conversion to `jpg/`, collision-safe output names, and skipping non-HEIC files.

- [x] **Step 2: Run tests to verify they fail**
  Run: `zsh tests/run-tests.zsh`
  Expected: FAIL because production scripts do not exist yet.

### Task 2: Implement converter scripts

**Files:**
- Create: `/Users/petrpopov/Developer/projects/main/heic2jpg/bin/heic2jpg-common.zsh`
- Create: `/Users/petrpopov/Developer/projects/main/heic2jpg/bin/heic2jpg-here.zsh`
- Create: `/Users/petrpopov/Developer/projects/main/heic2jpg/bin/heic2jpg-folder.zsh`

- [x] **Step 1: Implement minimal shared conversion logic**
- [x] **Step 2: Run tests and fix until green**

## Chunk 2: Finder integration and docs

### Task 3: Add installer and workflows

**Files:**
- Create: `/Users/petrpopov/Developer/projects/main/heic2jpg/install.zsh`
- Create: `/Users/petrpopov/Developer/projects/main/heic2jpg/workflows/HEIC → JPG here.workflow/Contents/Info.plist`
- Create: `/Users/petrpopov/Developer/projects/main/heic2jpg/workflows/HEIC → JPG here.workflow/Contents/document.wflow`
- Create: `/Users/petrpopov/Developer/projects/main/heic2jpg/workflows/HEIC → JPG folder.workflow/Contents/Info.plist`
- Create: `/Users/petrpopov/Developer/projects/main/heic2jpg/workflows/HEIC → JPG folder.workflow/Contents/document.wflow`

- [x] **Step 1: Create installer that copies scripts and workflows**
- [x] **Step 2: Validate workflow plist files with `plutil -lint`**

### Task 4: Add README and publish

**Files:**
- Create: `/Users/petrpopov/Developer/projects/main/heic2jpg/README.md`

- [x] **Step 1: Document install and usage**
- [x] **Step 2: Run verification**
- [x] **Step 3: Commit and create GitHub repository with `gh repo create`**
