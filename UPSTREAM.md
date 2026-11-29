# Following GNOME: updating EDS, Evolution and evolution-ews

Reference note for integrating new GNOME releases into the monorepo. Read it before every upstream
update. French version: [`UPSTREAM.fr.md`](UPSTREAM.fr.md).

> **Absolute rule: read-only from GNOME.** Only `git fetch` from GNOME. Never `git push` to GNOME, and
> nothing to GitHub without an explicit request. [`tools\sync-upstream.ps1`](tools/sync-upstream.ps1)
> disables pushing on its copies (`pushurl = no_push`).

## 1. Principle

The GNOME sources are vendored in the monorepo (no submodule):

| Project | Folder | GNOME repository |
|---|---|---|
| EDS | `evolution-data-server/` | `gitlab.gnome.org/GNOME/evolution-data-server` |
| Evolution | `evolution/` | `github.com/GNOME/evolution` |
| evolution-ews | `evolution-ews/` | `gitlab.gnome.org/GNOME/evolution-ews` |

Each folder has a local tracking repository `<folder>\.git-upstream` (ignored by Git) holding the full
GNOME history and a `windows-native` branch (the Windows port on top of upstream). The WinUI code
(`winui/`) only depends on the EDS and Camel APIs.

The script works on **copies** of the tracking repository: the original is never modified, except with
`-Promote`.

## 2. Reference state (update at every synchronization)

| Project | GNOME commit integrated | Version | Date |
|---|---|---|---|
| evolution-data-server | `55d9d5a43` | 3.63.1 | 2026-11-28 |
| evolution | `9165406943` | 3.63.1 | 2026-11-28 |
| evolution-ews | `81cee464` | 3.63.1 | 2026-11-28 |

`tools\patches\evolution-data-server.patch` is based on EDS `55d9d5a43` (same value as `$EdsBase` in
`tools\check-prereqs.ps1`).

First synchronization (2026-11-28, `test/upstream-sync` branch): EDS +33 commits, Evolution +24, EWS +7,
**no conflicts**, build, tests (`run-tests.bat`) and manual check OK.

## 3. Procedure

From the repository root, clean tree, on a dedicated branch (e.g. `test/upstream-sync`).

1. **Dry run** (fetches GNOME, merges into copies, does not touch the monorepo):
   ```powershell
   .\tools\sync-upstream.ps1                      # the three projects, target origin/master
   .\tools\sync-upstream.ps1 -Project evolution-ews -Ref 3.62.2   # one project, one tag
   ```
   The summary lists, per project, the commits to integrate, the number of files touched and any
   conflicts. Order: EDS, then EWS (depends on EDS), then Evolution.
2. **Pick the target.** `master` is a development version (3.63.x); stable tags are x.y.z with even y
   (e.g. 3.62.2). Do not go from master to an older tag (downgrade).
3. **Apply** to the monorepo (index + working tree), then commit:
   ```powershell
   .\tools\sync-upstream.ps1 -SkipFetch -Apply
   git commit -m "chore(upstream): fusion de GNOME <ref> dans EDS, Evolution et EWS"
   ```
   On conflict the script stops and names the copy to fix (`<WorkDir>\<project>-wt`): resolve there,
   finish the merge, then rerun with `-SkipFetch -Apply`.
4. **Build and test (see § 4)**, manual check.
5. **Regenerate the EDS patch** (§ 5), update § 2 of this note, `WINDOWS-PORT.md` /
   `WINDOWS-PORT.fr.md` (hashes) and `CHANGELOG.md`.
6. **Promote** the result into the original tracking repository so the next merge starts from it
   (otherwise Git re-merges the old base; conflict-free but pointless):
   ```powershell
   .\tools\sync-upstream.ps1 -SkipFetch -Apply -Promote
   ```
   (on an already up-to-date monorepo, `-Apply` answers "already up to date" and `-Promote` advances
   `windows-native`).
7. Merge the test branch into the version branch when you decide to. **Nothing is pushed** without an
   explicit request.

## 4. Build and test without breaking the environment

`tools\build-eds.bat` runs `cmake --install` into the shared prefix `gtk-build\gtk\x64\release`: it would
**overwrite the EDS in use** by the application. Test first on a **copy of the prefix** (≈ 480 MB):

```powershell
robocopy gtk-build\gtk\x64\release C:\evo-test\gtk-build\gtk\x64\release /E /MT:8
$env:GTK_BUILD='C:\evo-test\gtk-build'; $env:BUILD_DIR='C:\evo-test\build'
$env:BUILD_INTERMEDIATE='C:\evo-test\build\intermediate'
tools\build-eds.bat            # builds and installs into the copy
tools\build-winui-core.bat
tools\build-winui-app.bat
tools\run-tests.bat            # 100% required
```

The scripts honour `GTK_BUILD`, `BUILD_DIR` and `BUILD_INTERMEDIATE` (see `tools\env.bat`). Then start the
test application with the same variables:

```powershell
$env:GTK_BUILD='C:\evo-test\gtk-build'; $env:BUILD_DIR='C:\evo-test\build'
.\tools\run-winui.bat
```

Running `EvolutionWin.exe` directly (double-click) **does not start and shows no error**: it needs the
GLib and EDS DLLs in the `PATH`, which `run-winui.bat` provides.

## 5. Regenerate the EDS patch

The patch = difference between the base GNOME commit and the result (Windows port included). Using the
script's copies (`<WorkDir>`, default `%TEMP%\evo-upstream-sync`):

```powershell
git --git-dir=$env:TEMP\evo-upstream-sync\evolution-data-server.git diff <GNOME commit> HEAD > tools\patches\evolution-data-server.patch
```

Update `$EdsBase` in `tools\check-prereqs.ps1` with the same commit. Check: on a clean extraction of the
GNOME commit, `git apply --check --ignore-whitespace tools\patches\evolution-data-server.patch`.

## 6. Pitfalls met

- **Line endings.** The monorepo uses `core.autocrlf=true` (CRLF working copies), the upstream repos use
  LF. Without `core.autocrlf=input` in the copy you get hundreds of "modified" files and fake conflicts.
  The script sets it; do not merge by hand in the monorepo tree.
- **Tracking repo behind.** `windows-native` in `.git-upstream` lacks the Windows changes added to the
  monorepo after the import (e.g. OpenPGP, secret store). The script first commits the real monorepo state
  ("Sync") so nothing is lost, hence the value of `-Promote`.
- **Applying to the monorepo.** `git apply --cached` then `git checkout` of the files: do not use
  `git apply --index` (CRLF in the working tree breaks the context).
- **Compiler pinned by CMake.** Each `build\intermediate\<project>` folder remembers its compiler in
  `CMakeCache.txt`. A folder configured under Visual Studio 2022 stays there, while `env.bat` picks Visual
  Studio 2026 by default: a test copy in a fresh folder therefore builds with a different toolchain than
  the repository (DLLs of different sizes, and the MSI bundles the runtime of the toolchain used). Before
  an update, check `CMAKE_C_COMPILER` in the caches; to switch toolchain, delete `eds`, `ews`, `evo-core`,
  `winui-app-obj` (and `msi-*`) in `build\intermediate`, then rebuild everything. Reference toolchain
  since 1.3.9: Visual Studio 2026 (MSVC 14.51).
- **Shared profile.** The test application reads the same profile as the regular install
  (`%LOCALAPPDATA%\EvolutionWin`, EDS sources and caches, credentials). A new EDS may migrate that data
  irreversibly: test with the test mailbox, do not delete any existing account.

## 7. Checks specific to an update

Review the upstream history before building:

- API changes in `src/camel/` and `src/libedataserver/` used by `winui/core/evo-core-*.c` (the ABI check
  of `run-tests.bat` and `evo-core-test` help spot them);
- OAuth2 (`e-oauth2-service-*.c`), TLS/certificates (`camel-certdb.c`), IMAP (`camel-imapx-*.c`), MIME;
- files the Windows port also changed: EDS `CMakeLists.txt`, `camel-enums.h`, `camel-mime-utils.c`,
  `camel-imapx-utils.c`, `e-secret-store.c`, `camel-gpg-context.c`; Evolution `mail-vfolder.c`,
  CalDAV/CardDAV modules;
- new minimum dependency versions (GLib, libsoup, libical) versus the gvsbuild stack in `deps/`;
- manual check: IMAP (read, send), OAuth2 (Google / Microsoft 365), EWS/M365 account, contacts and
  calendar.
