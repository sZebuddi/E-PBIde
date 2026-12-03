# E-PBIde - Beta

An enhanced build of the [PureBasic](https://www.purebasic.com) IDE, made by **Zeb & Claude** from the open-source
[PureBasic IDE](https://github.com/fantaisie-software/purebasic): a dark theme and a long list of extras.
Not made or supported by Fantaisie Software.

**Download (1.2.5 Beta):** [E-PBIde-1.2.5-Beta-install.zip](https://github.com/sZebuddi/E-PBIde/raw/main/downloads/E-PBIde-1.2.5-Beta-install.zip)

## Before you start

- **It's a beta - keep backups of your sources.**
- **Windows only** for the moment.
- Built with **PureBasic 6.50 beta 8**; also tested over the **PureBasic 6.41** release.
- **No PureBasic licence?** Try the free **[PureBasic demo](https://www.purebasic.com/download.php)** from Fantaisie Software's Download page (limited to small programs). E-PBIde installs over it the same way. If you like PureBasic, please [buy the full version](https://www.purebasic.com/pricing.php) to support its development. Building E-PBIde from the source needs the full version, because the IDE's code is far bigger than the demo allows.
- **Your normal PureBasic settings are safe:** E-PBIde keeps its settings in `%APPDATA%\E-PBIde\`. The first start copies your PureBasic settings in; it never writes to `%APPDATA%\PureBasic\`.

## Install

1. Close PureBasic.
2. In your PureBasic folder, keep a copy of `PureBasic.exe` and `Compilers\PBDebugger.exe` (e.g. rename them to `PureBasic_original.exe` / `PBDebugger_original.exe`).
3. Unzip everything into your PureBasic folder, with its folders, and let it replace those two files.
4. Start `PureBasic.exe` - the title bar shows `[E-PBIde 1.2.5 Beta ...]`.

**Portable:** start it with `PureBasic.exe /PORTABLE` and every setting (PureBasic's and E-PBIde's own) stays in the program folder - nothing goes to `%APPDATA%`.

**Going back:** delete the two files and rename your copies back. Delete `%APPDATA%\E-PBIde\` too if you want it all gone.

## Building it yourself

Everything needed to build E-PBIde is in this repo, the same way it's built for the releases. Click **Code > Download ZIP**, or `git clone` it.

**You need**
- **PureBasic 6.50 beta 8 or later** (Windows x64). The source is merged from Fantaisie's newest code, so older versions can fail on constants they don't have yet.
- **A separate copy of PureBasic to build into.** Copy your PureBasic folder (e.g. to `D:\PB_Dev`) rather than using your main one.
- **Rust is optional.** The fast project search, `ZCSearch\ZCSearch.dll`, comes ready-made. Install Rust only if you want to rebuild it from `ZCSearch\src`.

**Steps**
1. Run **`Setup.cmd`**. It compiles the **E-PBIde Builder** (`ZC_BuildSetup.pb`) with your PureBasic, asking for the folder if it isn't in `Program Files\PureBasic`, and starts it.
2. In the Builder, pick the PureBasic copy to build into, tick the parts you want (the extras are optional), and press **Build**. It builds the IDE, the debugger and the DarkMode library, and puts them into that copy.
3. Start that copy's `PureBasic.exe`. The title bar shows `[E-PBIde ...]`.

`SetupEPBIde.cmd` does the same build in a console window, without the Builder.

The source here can be a little ahead of the last install zip: fixes go in as they're made, and the zip comes with the next release.

## New in 1.2.5

Fixes, most from Michael Vogel's report:

- **Variable Viewer colours** - the whole panel (background, title, legend) follows the Tools panel colours and the colour scheme; names and types keep their syntax colours only where they're readable on that background; the legend is no longer black in light mode
- **Variable Viewer title** - stays on one line at high Windows scaling (150 % and up), the whole of it as a tooltip
- **Preferences window** - always fits the screen (notebooks, scaling up to 200 %): its text is made smaller until it does, with the usual font too
- **Minimap** - Preferences > Editor: the procedure names' size, 7 - 12 pt; darker on light backgrounds; the hover preview only over the code, not the empty strip below it
- **Starting** - with "Run only one instance" on, the IDE sometimes wouldn't start for up to 30 s after closing it, however often you clicked (each waiting start kept the run-once lock alive for the next - also in the official IDE)
- **Closing** - takes about 0.3 s, was 5 - 9 s (Windows emptying the Templates tree item by item)

## New in 1.2.4

- **Compiler > Advanced C Options** - **for advanced programmers only.** Runs PureBasic's own C tools (gcc, lld-link, polink, pbcompilerc), plus ar and clang if you have them, as steps you write with your own flags: static libs for `ImportC`, DLLs for `OpenLibrary`, your own gcc flags on PureBasic's generated C, debug builds with a PDB for x64dbg / WinDbg / Visual Studio, small no-CRT C programs. 9 tested presets built in; each preset remembers its input files; the steps run in a thread. The guide: *Help > Help Files > E-PBIde_Advanced_C_Options_Guide*.
  - It is for programmers who already know C, compilers and linkers. **We fix bugs in the tool itself; we don't teach C, debug your own C code or work out flags for your project.** Not supported by Fantaisie Software - please report its problems to us, not to them.
  - The window shows its warnings the first time it opens after each IDE start, until you tick *"I understand, and use it at my own risk - don't show this again"*.
  - Optional: untick it in the E-PBIde Builder to leave it out.
- **Toolbar pictures from .ico files show again** (Preferences > Toolbar > Icon File), and the Icon File's path is shown whole (le_magn's report)

## New in 1.2.3

- **The ZC Studio tools are in the zip** (`ZC_Studio\`): Designer 2.5, Constant Finder 1.8, Icon Maker 6 and MD Viewer 1.2.1 - add them with *Tools > Configure Tools*. Newer versions come out on [ZC Studio](https://github.com/sZebuddi/ZC-Studio) between E-PBIde releases. They're separate programs under the ZC Non-Commercial Licence (in each tool's folder), not the GPL.
- **One Fonts page** (Preferences > Editor > Fonts): every font in one place, each with a sample showing its name and size
- **Global font**: one font and size for every row in a single click (tick it to include the code editor too)
- **Menu font** and **Toolbar font** of their own; the menu bar follows the menu font
- No more freeze / white title bars when changing fonts - Apply takes about a second
- The Preferences window never grows bigger than the screen

## New in 1.2.2

- **Windows font** (Preferences > Tools panel): a font and size for the dialogs, Preferences, the debugger windows and the drop-down menus - for big / 4K screens
- **Toolbar icon styles**: Classic, Modern (sharp at any size) or ZC Vector (our own colour icons) - right-click the toolbar or Preferences > Toolbar
- **An icon for every menu item**, and your Configure Tools programs show their own icon in the Tools menu
- **Variable Viewer: decimal and hex together**, e.g. `255 ($FF)`
- Preferences > Apply is much quicker (the tool panels are only rebuilt when something they show changed)
- Minimap: procedure names in yellow

## Some of what's new

- Dark theme for the whole IDE, minimap, sticky procedure line, colour swatches, multi-cursor editing
- Hover info, parameter hints, live error check, change bars
- Go to Definition (Ctrl+F12), Peek (Alt+F12), Find All References (Shift+F12), Rename Symbol (Ctrl+Alt+R), Go to Symbol (Ctrl+Alt+T)
- Linter / rules checker (Ctrl+Alt+L) with quick fixes, Garbage Cleaner, Extract Procedure, Code Styler, Format Code
- Flow Chart with a full-screen presentation view, Call Map, Command Palette (Ctrl+Shift+P)
- Snippets with tab stops, spell check, Replace in Files, a real console in the log area
- Menus and Preferences in German, French, Italian, Russian and Spanish

The full list: [E-PBIde-Additions.md](E-PBIde-Additions.md) (with the source). Reports: the E-PBIde thread on the PureBasic forum - **Help > Report a Problem...** makes a report ready to paste.

## Licence

Based on the PureBasic IDE source by Fantaisie Software (dual licensed GPL / Fantaisie Software licence).
The changes are released under the **GNU GPL v3** with an extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see `ZC-NOTICE.txt`.
The full source of each build is in this repository.
