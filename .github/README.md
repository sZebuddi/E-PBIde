# E-PBIde

An **unofficial**, enhanced version of the open-source PureBasic IDE, with a modern Windows 11 look, dark mode, a linter and nearly 90 extra features.

- By Zebuddi ([github.com/sZebuddi](https://github.com/sZebuddi)), written by Zeb & Claude
- Based on the open-source PureBasic IDE: [fantaisie-software/purebasic](https://github.com/fantaisie-software/purebasic)
- **Not made or supported by Fantaisie Software.** Please report problems here, not to Fantaisie Software.
- Windows 10 / 11, PureBasic 6.50 (x64)
- Current version: **1.2.7 Beta**

## Download

Get the latest version from **[Releases](https://github.com/sZebuddi/E-PBIde/releases)**. The README inside the ZIP explains how to set it up.

E-PBIde keeps its own settings, so it never changes the settings of your normal PureBasic IDE.

## Highlights

**Editor**
- Modern flat look, dark or light, with a matching dark colour scheme
- Command Palette (Ctrl+Shift+P), fuzzy AutoComplete, multi-cursor editing
- Minimap, dual view, sticky procedure line, change bars, colour swatches
- Hover info, parameter hints, live error check, spell check in comments and strings
- Snippets with tab stops

**Navigation**
- Go to Definition (Ctrl+F12), Peek Definition (Alt+F12), Find All References (Shift+F12)
- Rename Symbol (Ctrl+Alt+R), Go to Symbol (Ctrl+Alt+T), Go Back / Forward
- Use counts after each Procedure line, globals shown in gold

**Code tools**
- **Linter** (Ctrl+Alt+L): leaks, risks, name clashes, style and speed, with one-click quick fixes
- Garbage Cleaner: writes the missing Free lines the Linter finds
- Extract Procedure, Replace in Files with preview, Code Styler, Format Code
- Flow Chart that follows the debugger, Call Map, Dialog XML Preview, Translate
- Advanced C Options: your own gcc / linker steps and flags

**Panels and settings**
- Log tabs with a real Console, panel zones, Variable panel
- Preferences search, a Fonts page, toolbar and menu icons
- Portable mode (/PORTABLE)
- Menus and Preferences in German, French, Italian, Russian and Spanish

**Standalone tools**
- Code Styler, Flow Chart, Translate, Garbage Inspector, Icon Maker

The full list is in [E-PBIde-Features.md](E-PBIde-Features.md). What changed in each version is in [E-PBIde-Additions.md](E-PBIde-Additions.md).

## Building from source

The source in this repository builds the IDE with PureBasic 6.50 (x64). See [BUILD.md](BUILD.md) for the PureBasic build steps. `ZC_BuildSetup.pb` is the E-PBIde Builder, which builds the IDE with each addition on or off.

Every changed spot in the code is marked with a `[ZC-...]` comment (ZC = Zeb & Claude).

## Licence

- The original PureBasic source keeps its own licences: GPL v3 and the Fantaisie Software licence ([LICENSE](LICENSE), [LICENSE-FANTAISIE](LICENSE-FANTAISIE)).
- The Zeb & Claude code is GPL v3 with an extra credit term ([ZC-NOTICE.txt](ZC-NOTICE.txt)): keep the credits in the source, show "Contains code by Zeb & Claude (E-PBIde)" in any program that uses it, and mark changed versions.
- The standalone Icon Maker uses its own non-commercial licence ([ZC_Tools/ZC-NC-LICENCE.txt](ZC_Tools/ZC-NC-LICENCE.txt)).

## Contact

Issues here on GitHub, or Zebuddi on the [PureBasic forum](https://www.purebasic.fr/english/).
