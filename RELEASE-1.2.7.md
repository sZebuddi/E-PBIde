# E-PBIde 1.2.7 Beta

Windows 10 / 11, PureBasic 6.50 (x64). Unofficial - not made or supported by Fantaisie Software.

## Fixed

- **Closing the IDE**: a "Memory page error" could appear now and then while closing. Not seen again since the fix.
- **Freezes on save or compile**: with no project open, a file in a folder with hundreds of other PureBasic files could stop the IDE for 5 to 10 seconds.
- **Live check in include files**: no more false "not found" errors for things made in another file. The status bar shows how far the file could be checked.
- **Rename Symbol**: every changed file is read again at once, so renaming back or Find References straight after finds everything.
- **Languages**: the German, French, Italian, Russian and Spanish texts for E-PBIde's own menus and windows were missing from the download. They are in the ZIP now.

## Linter

- **No more notes about freeing lists, maps and arrays** - PureBasic frees them itself. Thanks to Fred for pointing it out.
- **Far fewer false [Leak] notes**: nothing for objects with a fixed number, or for anything kept in a Global, Static, list or structure field, handed to a gadget or thread, or freed another way. The Garbage Cleaner follows the same rules.
- **New [Risk] note**: `NewList` inside a loop, where the list's old items stay in memory. `ClearList()` at the end of the loop avoids it.
- Procedure parameters written over several lines are read properly.

## New

- **Split view: one tab bar across both views**, so the tabs need fewer rows.
- **Split view: each view its own files** (option, off): the right view gets its own tab bar. Drag a tab across to move a file; Ctrl+Tab stays within the view you are in.
- **Tab row limit** (option): at most 2, 3, 4 or 6 rows of file tabs. The mouse wheel scrolls the rest, and the active file always stays in view.
- **Rename Symbol window** (Ctrl+Alt+R): choose the whole program or this file only, and see every file it will change, with a tick box for each.
- **Close files from the project**: right-click in the Project Files list or the Project panel.
- **Project Files list**: an "Open" column, click a column title to sort, and columns that fit their contents.
- **Live check errors are easier to see**: a thicker line, a red tint and a short pulse. The tint and pulse can be switched off.
- **Preferences > Editor** is sorted into groups.

The split view and tab options are in Preferences > Editor > File selection.
