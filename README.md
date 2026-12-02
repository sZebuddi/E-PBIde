# E-PBIde - Beta

An enhanced build of the [PureBasic](https://www.purebasic.com) IDE, made by **Zeb & Claude** from the open-source
[PureBasic IDE](https://github.com/fantaisie-software/purebasic): a dark theme and a long list of extras.
Not made or supported by Fantaisie Software.

**Download (1.2.3 Beta):** [E-PBIde-1.2.3-Beta-install.zip](https://github.com/sZebuddi/E-PBIde/raw/main/downloads/E-PBIde-1.2.3-Beta-install.zip)

## Before you start

- **It's a beta - keep backups of your sources.**
- **Windows only** for the moment.
- Built with **PureBasic 6.50 beta 8**; also tested over the **PureBasic 6.41** release.
- **Your normal PureBasic settings are safe:** E-PBIde keeps its settings in `%APPDATA%\E-PBIde\`. The first start copies your PureBasic settings in; it never writes to `%APPDATA%\PureBasic\`.

## Install

1. Close PureBasic.
2. In your PureBasic folder, keep a copy of `PureBasic.exe` and `Compilers\PBDebugger.exe` (e.g. rename them to `PureBasic_original.exe` / `PBDebugger_original.exe`).
3. Unzip everything into your PureBasic folder, with its folders, and let it replace those two files.
4. Start `PureBasic.exe` - the title bar shows `[E-PBIde 1.2.3 Beta ...]`.

**Portable:** start it with `PureBasic.exe /PORTABLE` and every setting (PureBasic's and E-PBIde's own) stays in the program folder - nothing goes to `%APPDATA%`.

**Going back:** delete the two files and rename your copies back. Delete `%APPDATA%\E-PBIde\` too if you want it all gone.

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
