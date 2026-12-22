# PureBasic IDE – Dark Mode Edition

An **unofficial** modified version of the open-source PureBasic IDE and debugger, with a full Windows dark theme and a set of extra features.

- Based on [fantaisie-software/purebasic](https://github.com/fantaisie-software/purebasic), branch `devel`, commit `edb9c0e` (8 October 2026)
- By Zebuddi ([github.com/sZebuddi](https://github.com/sZebuddi)) – written by Zeb & Claude
- **Not made or supported by Fantaisie Software.** Please report problems here, not to Fantaisie Software.
- Windows 10 / 11. Tested with PureBasic 6.50 (x64)

Every changed spot in the code is marked with a `[ZC-...]` comment (ZC = Zeb & Claude). Every change is listed in [`CHANGES-DarkMode.txt`](CHANGES-DarkMode.txt).

---

## Features

### Dark mode
- Full dark theme for the IDE, the standalone debugger and the Form Designer: menus, title bars, toolbars, panels, lists, trees, combo boxes, scroll bars and requesters
- Switched on in **Preferences › General › "Enable Dark Mode appearance"**; the change needs an IDE restart
- **"Dark mode application"** option in Compiler Options: your own programs get the dark theme when they are built
- The **DarkMode user library** (`DarkModeLib\`) lets any program go dark with one call: `DarkModeEnable()`

### Find / Replace window
- Stays open after Find Next / Find Previous
- Goes 50 % see-through when you click back into the code, and solid again when you click on it, like Notepad++. This can be switched off.
- **Search in:** Current file / Selection / Project files / Folder
- **Find in Files is now part of this window.** Choose "Folder" and fill in the folder, file types and sub folders. Ctrl+Shift+F opens the window with "Folder" already chosen.
- **Find All** lists every match in the log panel, grouped per file. Double-click a row to open the file and select the match.
- **Live count while you type.** It runs in a background thread, so the window never freezes, and typing again cancels the old count. The count line shows how long the search took, for example:
  `Count: 57 match(es) in 12 file(s) (340 searched)  -  18 ms`
- Regular expressions (PCRE2) with the MultiLine / AnyNewLine / DotAll / Extended flags, a live valid / error display, and a list of ready-made patterns plus your own
- Shows how many matches "Don't search in Comments / Strings" left out
- "Whole Words Only" also works for searches that start or end with a symbol (for example `\[ZC-`)
- Window size and all settings are remembered in `PureBasic.prefs`

### Fast search engine in Rust – `ZCSearch.dll`
- Project and folder searches run on every CPU core at once (see [below](#zcsearchdll--the-rust-search-engine))

### Editor and panels
- **Split view**, like Notepad++: two files side by side, the same file in both views ("clone"), or an overview. Tabs can be dragged between the views.
- **Variable Viewer panel** docked on the left. It shows types, scope, line, uses and procedure, with colours by type, and is sortable. Hovering opens boxes that cascade like submenus to open structures, and it has Microsoft Learn links for API types.
- **Splitters drag as a grey line** and resize once when you let go, so the IDE doesn't smear while you drag. This covers the Tools panel, the Variable Viewer bar and the split-view divider.
- Find / Replace in the editor's right-click menu
- A build stamp in the title bar

### General
- All dialog windows open centred on the IDE window, and requesters are centred on their window
- All dialogs can be resized
- Speed work across the IDE:
  - an optimised C-backend build (`/OPTIMIZER`)
  - less repainting while typing and scrolling
  - faster filling of lists
  - project files cached between searches

---

## Requirements

| What | Why |
|---|---|
| Windows 10 or 11 | the dark theme uses Windows 10+ APIs |
| A **separate** PureBasic 6.x installation (x64) | the build replaces its IDE. Don't use your everyday install. |
| The C backend (`Compilers\pbcompilerc.exe`) | needed for the DarkMode library; optional for the IDE |
| [7-Zip](https://www.7-zip.org) | only for `PackageDarkIDE.cmd` |
| Rust | **only** if you want to rebuild `ZCSearch.dll`. A ready-built DLL is included. |

---

## Building

### Everything in one go

Double-click **`SetupEPBIde.cmd`**. It asks once for your separate PureBasic folder, then:
1. turns `PureBasicIDE\dialogs\*.xml` into code (`Build\*.pb`)
2. builds and installs the IDE, the debugger and the dark module (`BuildDarkIDE.cmd`), and copies `ZCSearch.dll` next to `PureBasic.exe`
3. builds and installs the DarkMode user library (`DarkModeLib\BuildDarkModeLib.cmd`)

From a command prompt:

```
SetupEPBIde.cmd                    asks for the PureBasic folder
SetupEPBIde.cmd D:\PureBasic       uses this folder
SetupEPBIde.cmd D:\PureBasic C     ...and builds the IDE with the C backend (or ASM)
```

### The IDE only

Double-click **`BuildDarkIDE.cmd`**.
- Choose **1** for the ASM backend or **2** for the C backend. The C backend adds `/OPTIMIZER`, which makes a faster IDE.
- The PureBasic folder it installs into is remembered in `BuildDarkIDE.path`.
- The built files are in `Build\DarkIDE\`. The old ones in your PureBasic folder are kept as `PureBasic_original.exe` / `PureBasic_previous.exe`, so you can always go back.

Close the PureBasic IDE and any debugger before building.

Afterwards start `PureBasic.exe` in that folder and tick **Preferences › General › "Enable Dark Mode appearance"**, then restart the IDE.

---

## ZCSearch.dll – the Rust search engine

`ZCSearch.dll` is a small DLL written in [Rust](https://www.rust-lang.org). It does the heavy part of the project and folder searches:
- It searches every file on all CPU cores at once.
- It reads folders itself: sub folders first, file-type wildcards like `*.pb, *.pbi`, and links / junctions are not followed.
- It caches project files until their date or size changes.
- It stops as soon as you type again, by watching the IDE's own count number.
- It gives exactly the same results as the IDE's PureBasic search:
  - Case Sensitive and Whole Words Only
  - Don't search in Comments / Strings, including `'x'` character constants and `~"..."` escapes
  - Regular expressions with lookbehind and backreferences (through `fancy-regex`)
  - line and column numbers in characters, like PureBasic strings
- It reads UTF-8, UTF-16 (with a BOM) and old ANSI (Windows-1252) files. Binary files are skipped.

**It is optional.** When the DLL isn't next to `PureBasic.exe`, or it can't handle an expression, the IDE uses its own PureBasic search, so nothing breaks. It is Windows x64 only; the code that calls it is inside `CompilerIf #CompileWindows And #PB_Compiler_Processor = #PB_Processor_x64`.

### What you need

**Nothing**, to use it. `ZCSearch\ZCSearch.dll` is included ready-built and only uses DLLs that are part of Windows (no Visual C++ runtime). `BuildDarkIDE.cmd` copies it next to `PureBasic.exe`.

To rebuild it after changing the Rust code:
- [rustup](https://rustup.rs) (any current Rust; the included DLL was built with Rust 1.97)
- **No Visual Studio needed.** It is built with Rust's GNU toolchain, which brings its own linker.

### How to build it

Double-click **`ZCSearch\Build.cmd`**. It:
1. installs the `stable-x86_64-pc-windows-gnu` toolchain (only the first time)
2. runs the tests
3. builds the DLL in release mode
4. copies it to `ZCSearch\ZCSearch.dll`

Then run `BuildDarkIDE.cmd` again to copy it next to `PureBasic.exe`.

By hand:

```
cd ZCSearch
rustup toolchain install stable-x86_64-pc-windows-gnu --profile minimal
cargo +stable-x86_64-pc-windows-gnu test --release
cargo +stable-x86_64-pc-windows-gnu build --release
copy target\release\ZCSearch.dll ZCSearch.dll
```

<details>
<summary>Cross-compiling from Linux (how the included DLL was built)</summary>

```
rustup target add x86_64-pc-windows-gnu
# the MinGW import libraries from Rust's own rust-mingw package (no MinGW install needed):
curl -LO https://static.rust-lang.org/dist/rust-mingw-<version>-x86_64-pc-windows-gnu.tar.xz
tar xf rust-mingw-*.tar.xz
# a linker wrapper using clang + lld (mingw-cc):
#   exec clang --target=x86_64-w64-mingw32 -fuse-ld=lld -L<rust-mingw>/lib/rustlib/x86_64-pc-windows-gnu/lib/self-contained "$@"
CARGO_TARGET_X86_64_PC_WINDOWS_GNU_LINKER=./mingw-cc \
RUSTFLAGS="-C link-self-contained=yes" \
cargo build --release --target x86_64-pc-windows-gnu
```
</details>

### Files

| File | What |
|---|---|
| `ZCSearch\src\lib.rs` | the source |
| `ZCSearch\tests\rules.rs` | tests: the search rules, folders, ANSI files, stopping |
| `ZCSearch\Cargo.toml`, `Cargo.lock` | crates: `regex`, `fancy-regex` (pure Rust, no C compiler needed) |
| `ZCSearch\Build.cmd` | rebuild on Windows |
| `ZCSearch\ZCSearch.dll` | the built DLL (version 1.10) |
| `PureBasicIDE\FindWindow.pb` | loads the DLL (`bZCS_Ready()`), project / folder search and count |
| `PureBasicIDE\GrepWindow.pb` | the old Find in Files window's search through the DLL |

### The DLL's functions

All strings are UTF-16 (PureBasic's string format); the calling convention is `PrototypeC`.

| Function | What it does |
|---|---|
| `ZCS_Version()` | version, 110 = 1.10 |
| `ZCS_New()` | a new, empty search job |
| `ZCS_AddFile(*Job, sFile, *Text, iLength)` | add a file; `*Text = 0` reads it from disk, otherwise it is the editor's text |
| `ZCS_AddFolder(*Job, sFolder, sTypes, bSub, *Gen, iGen)` | add the files of a folder; returns the number of files |
| `ZCS_Run(*Job, sFind, iFlags, *Gen, iGen)` | search; returns the number of matches, `-1` nothing to search for, `-2` expression not usable (the IDE searches itself), `-3` stopped |
| `ZCS_Info(*Job, iWhat)` | 0 files searched, 1 files with matches, 2 matches left out (comments / strings), 3 files in the job |
| `ZCS_FileCount(*Job, iFile)` | matches in one file |
| `ZCS_Hit(*Job, iFile, iHit, *Line, *Col, *Len)` | one match (0 based, in characters) |
| `ZCS_Line(*Job, iFile, iLine)` / `ZCS_FileName(*Job, iFile)` | a line / a file name; `PeekS()` it straight away |
| `ZCS_Free(*Job)` | free the job |
| `ZCS_ClearCache()` | empty the file cache |

`*Gen` / `iGen`: the DLL stops as soon as `PeekI(*Gen) <> iGen` (pass 0 to never stop).

Flags: 1 regex, 2 case, 4 whole words, 8 no comments, 16 no strings, 32 MultiLine, 64 AnyNewLine, 128 DotAll, 256 Extended, 512 count only, 1024 don't cache.

---

## Linux and macOS

The dark theme and `ZCSearch.dll` are Windows only. Linux and macOS builds have not been tested yet. Most Windows-only code is inside `CompilerIf #CompileWindows`; the Variable Viewer panel still needs some guards before the IDE compiles on Linux.

---

## Finding the changes

Every changed spot is marked `[ZC-...]`, for example `[ZC-FindIn]` or `[ZC-RustSearch]`, so you can find them with the IDE's Find window (Search in: Folder), or with:

```
findstr /S /N /C:"[ZC-" *.pb *.pbi *.xml *.cmd
```

`CHANGES-DarkMode.txt` explains each change and lists the files it touched.

## Packaging

`PackageDarkIDE.cmd` packs the source into `Build\Package\PureBasic-IDE-DarkMode-src-YYYY-MM-DD.7z`, with a `.sha256` file next to it.

For GitHub, a `.gitignore` with these lines keeps build output out:

```
Build/
PureBasicIDE/Build/
ZCSearch/target/
BuildDarkIDE.path
DarkModeLib/BuildDarkModeLib.path
```

---

## Licence

- The original PureBasic source is dual licensed under the GPL and the Fantaisie Software licence; see [`LICENSE`](LICENSE) and [`LICENSE-FANTAISIE`](LICENSE-FANTAISIE). Both are unchanged.
- The original copyright headers are kept in every file. Each modified file has a "MODIFIED FILE" notice and date, and new files have a copyright + GPL v3 header.
- **All changes and new files (including `ZCSearch`) are released under the GNU GPL v3, with one extra term (GPL v3 section 7b/7c): the "Zeb & Claude" credit must be kept in the source and shown in any program that uses this code - see [`ZC-NOTICE.txt`](ZC-NOTICE.txt).** [ZC-Credit]
- **Exception:** ZC Icon Maker (`ZC_Tools/ZC_IconMaker.pb` / `.xml`) is not GPL. It uses the Zeb & Claude Non-Commercial Licence ([`ZC_Tools/ZC-NC-LICENCE.txt`](ZC_Tools/ZC-NC-LICENCE.txt)): free for non-commercial use with credit; commercial use only with Zeb's written permission. [ZC-NCLicence]
- Pull requests sent to the official PureBasic repo also come under [`LICENSE-FANTAISIE`](LICENSE-FANTAISIE) (Fantaisie Software may use them in its products).
- See `ZC-LICENCE-AUDIT.txt` for the licence check.

## Credits

- [Fantaisie Software](https://www.purebasic.com) and the PureBasic open-source contributors, for the IDE source
- The [`regex`](https://crates.io/crates/regex) and [`fancy-regex`](https://crates.io/crates/fancy-regex) crates (MIT / Apache-2.0)
- Zeb & Claude for the changes
