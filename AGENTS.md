# Zeb's Coding Rules

Author: Zebuddi
Last updated: 25/10/2026

These rules apply to all work anywhere under this folder (Zeb's whole PureBasic stack:
the modified PureBasic IDE, the DarkMode library, debugger, dialog manager, docs, etc.)
and to any folder beneath it. They are PureBasic-specific and take priority over generic
defaults.

---

## PureBasic naming

- Variables use camelCase with a lowercase type prefix, e.g. iIndex, bByte, lLong, sName.
- The .type suffix (.i, .b, .l, .s etc.) goes on a variable's first declaration only, and is
  left off when it's used again.
- Procedures that return a value get a type prefix too, e.g. sHexQ() returns a string.
- Variable, constant and procedure names must never match a PB keyword or built-in
  constant/function (PB names are case-insensitive). For example, no "list" variable
  (List keyword), and no #WHITE or #BLACK (#White and #Black already exist).

## Layout and indentation

- IDE tab width is 4. Indent with TABS.
- Use TABS for alignment padding too: lining up = signs, arguments, + sNL columns, trailing
  comments, and generated header/comment text.
- Put a blank line before and after anything nested (blocks inside other blocks), so nested
  structures stand out.
- Line up parameters/arguments vertically across adjacent lines, in tabulated columns.
- On adjacent lines of string concatenation (e.g. sHeader + "..." + sNL), line up the
  trailing + operators in one column.
- In any list pairing a description with a value, pad every description to the longest one so
  all the values line up in one column.

## Code habits

- In Debug statements and other string concatenation, wrap maths in Str() rather than
  brackets, e.g. Debug "Core clock: " + Str(value / 1000)
- Learning examples: no pointer variables. Use real structured variables, because the PB
  debugger can't expand pointers.
- Always clean up: free whatever is created when done (FreeList(), FreeArray(), FreeMap(),
  FreeMemory(), etc.).
- Every code change or addition is annotated with [ZC-...] comments at every changed spot,
  not just in new files. Attribution wording in existing files is "Zeb & Claude".

## GUIs

- Build GUIs with the PB Dialog library, writing the XML directly.
- Keep the XML in its own file (e.g. MainWindow.xml), loaded with IncludeBinary + CatchXML(),
  so it can still be opened in DialogDesign0R or n++.
- Dark theme: call DarkModeEnable() from the DarkMode user library (no include, no special
  combo flags). ChrisR's ObjectTheme is no longer used.

## Patches and delivery

- When suggesting changes to existing code, put the original file's line number on each
  snippet line (e.g. "77. If ..."), counted from the real file including its header comment
  lines.
- As a GUI grows, give changed lines with line numbers, or the whole file if the changes are
  big.
- When delivering files, show each file's "last updated" date/time.
- Offer copy-to-clipboard as well as download, with copy-to-clipboard as the default.

## Testing on Zeb's PC

- Before recompiling after any code change, exit the running program AND close its debugger,
  so no old debug versions are left running.
- Before writing a source file into Zeb's folders, close the PureBasic IDE (or ask Zeb to) so
  it doesn't save its open copy over the new one.

## General

- Typos and misspellings in Zeb's messages are to be read through, not queried: work out the
  intended meaning and carry on. Only ask if the intent is genuinely ambiguous.
- An API name pasted with an opening bracket (e.g. "SetWindowPos(") means: explain that API
  (parameters, usage, gotchas, examples).
- An instruction marked with "!" is for the AI agent: just act on it, no comment needed.
- Wherever the account name "asifmatey" would appear (author, byline etc.), use "Zebuddi"
  instead.
- Notepad++ is "n++". 7-Zip for all archives.
- Keep token use sensible, so the weekly usage limit lasts the week.

---

## Multi-agent layout

Each AI agent works on its **own separate copy** of the IDE tree, so no two agents can
overwrite each other's files. Zeb merges what he wants by comparing the folders.

- `PureBasicIDE\` + `PureBasic\` etc. in this folder - **Zeb's own working copy**
- `DeepSeek-purebasic-devel\` - DeepSeek's copy, main window title shows `-DeepSeek`
- `Claude-purebasic-devel\` - Claude's copy, main window title shows `-Claude`

Rules for agents:

- Never read from, compare against, or write into another agent's folder.
- Each copy's main window title always ends the product name with the agent's suffix
  (`#ZC_AgentName$` in `PureBasicIDE\UserInterface.pb`), so any running IDE is identifiable.
- Feature tags (`[ZC-DualView]`, `[ZC-FileHeader]`, …) keep the same vocabulary in every copy
  so the copies stay comparable; attribution names the agent that wrote that line.
- These are separate products, not upstream contributions - nothing is pushed to Fantaisie
  Software.

---

## Project notes

- PureBasic stack layout, one folder per part: `PureBasicIDE\` (the IDE source, modified),
  `PureBasic\`, `PureBasicDebugger\`, `DarkModeLib\`, `DialogManager\`, `Documentation\`,
  `Residents\`, `CollectLanguage\`. Build scripts and packaging live in this folder.
- In the IDE source, new/added files use a `ZC_` filename prefix.
- IDE source files start with the `[ZC-Licence]` block, then a `[ZC-<Tag>]` history block.
- New IDE code is hooked into the IDE files under a matching tag, e.g. `[ZC-FileHeader]`,
  `[ZC-FileHistory]`, `[ZC-DualView]`.
