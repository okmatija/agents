---
name: jai-update
description: >-
  Runbook for updating the local Jai compiler distribution in C:\Dev\jai from a downloaded
  jai-beta-*.zip, archiving the zip in Dropbox\jai-zips, handling any local distro patches,
  and updating the `jai` programming skill in C:\Dev\agents\skills\jai\. Use whenever the user
  downloads a new Jai beta or asks to upgrade the Jai compiler.
---

# Updating the Jai Compiler Distribution & `jai` Skill

## Paths

- **Downloads:** `C:\Users\matij\Downloads\jai-beta-*.zip`
- **Zip archive (flat, zips only):** `C:\Users\matij\Dropbox\jai-zips\`
- **Live compiler install (local git repo):** `C:\Dev\jai\`
- **Skills repo:** `C:\Dev\agents\` (`skills\jai\SKILL.md` and `skills\jai\references\how-to-index.md`)

## Patch Policy

- **Avoid modifying files in `C:\Dev\jai\`** unless patching an important bug while waiting for an upstream compiler/module fix.
- `C:\Dev\jai\` is tracked as a fresh local-only git repo per release specifically so any local edits show up immediately in `git status` / `git diff`.
- **On every update, if any local patches exist in `C:\Dev\jai\`, remind the user to email bug reports for those accumulated patches** before discarding or porting them.

## Procedure

### 1. Audit local patches in the current `C:\Dev\jai`

```powershell
git -C C:\Dev\jai status -s
git -C C:\Dev\jai diff
```

- Record the current version (top line of `C:\Dev\jai\CHANGELOG.txt`).
- If `git status` shows any modified/untracked files:
  - Save the diff to a temporary patch file (e.g., in the conversation scratch folder) before replacing `C:\Dev\jai`.
  - **Remind the user to email bug reports** for any accumulated patches.
  - Plan to check whether each patch is still needed after extracting the new beta — do **not** blindly re-apply patches that upstream has fixed.

### 2. Archive the new zip in `Dropbox\jai-zips`

- Locate the newly downloaded `jai-beta-X-NNN.zip` in `C:\Users\matij\Downloads\`.
- Inspect its top-level entries to confirm it contains a single `jai/` root directory (standard for Jai beta zips).
- Move the zip into `C:\Users\matij\Dropbox\jai-zips\` (flat directory — no `jai-beta-X-NNN` subfolders, no extracted folders or `.git` trees in Dropbox).

### 3. Replace `C:\Dev\jai` and initialize local git tracking

```powershell
# Clear read-only attributes (e.g. .git pack/object files) and remove old install
Get-ChildItem C:\Dev\jai -Recurse -Force -ErrorAction SilentlyContinue | ForEach-Object { $_.Attributes = 'Normal' }
Remove-Item -LiteralPath C:\Dev\jai -Recurse -Force

# Extract new zip to C:\Dev (creates C:\Dev\jai)
Add-Type -AssemblyName System.IO.Compression.FileSystem
[System.IO.Compression.ZipFile]::ExtractToDirectory("C:\Users\matij\Dropbox\jai-zips\<zipname>", "C:\Dev")

# Initialize fresh local-only git repo (NEVER push)
Push-Location C:\Dev\jai
git init
git add .
git commit -m "Initial commit"
Pop-Location
```

- Verify the installed compiler runs and note the exact version string (`compiler_get_version_info(null)` via a tiny `#run` test, since `jai.exe -version` may not flush in redirected shells).
- If there were local patches from Step 1, check whether the new beta fixed them; port **only** patches that are still necessary and important, and reiterate the bug-report email reminder.

### 4. Audit `CHANGELOG.txt`, `how_to/`, and Known Compiler Bugs

1. Read the new entries at the top of `C:\Dev\jai\CHANGELOG.txt` covering everything since the previous version.
2. Check for newly added or modified files in `C:\Dev\jai\how_to\` (compare file count / modification dates or read new tutorials).
3. **Compile AND run** every repro in `C:\Dev\agents\skills\jai\references\bug_repros\*.jai` against the new `C:\Dev\jai\bin\jai.exe` (outputting to a temp dir and deleting any generated `.build/` folder afterward):
   - Always verify **runtime behavior**, not just compilation (fixes sometimes make broken code compile without fixing runtime execution).
   - If a repro now compiles and exits `0`, the bug is fixed — delete the repro file and prune it from `SKILL.md`.
   - If a repro still fails, keep it and note it as still broken in the new version.
4. Also compile and run small scratch tests for any major new language/macro/module features introduced in the release.

### 5. Update the `jai` Programming Skill

Update `C:\Dev\agents\skills\jai\SKILL.md`, `references/how-to-index.md`, and `references/bug_repros/`:

- Bump the compiler version in frontmatter, headings, and prose.
- Add concise documentation and verified snippets for new syntax, directives, deprecations, and module breaking changes.
- Update `references/how-to-index.md` with any new `how_to/` files and append a bullet section for the new beta under `Notable Changes`.
- Prune fixed bugs (and delete their `.jai` files from `references/bug_repros/`), and add minimal standalone repros to `references/bug_repros/` for any newly discovered compiler bugs.
- Commit the updated skill files locally in `C:\Dev\agents` (**never `git push` unless the user explicitly asks**).

### 6. Report Summary to the User

Summarize:
- Installed compiler version and exact `compiler_get_version_info` string (helpful if projects pin `EXPECTED_COMPILER_VERSION_INFO`).
- Whether any local distro patches existed (and bug-report reminder if so).
- Key changes from `CHANGELOG.txt` and verification results for previously tracked compiler bugs.
- Summary of updates made to `C:\Dev\agents\skills\jai\`.
