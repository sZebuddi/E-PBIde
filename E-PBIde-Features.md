# E-PBIde - what's in it (one line each)

Written by Zeb & Claude. Shown on the Welcome page (built in) [ZC-ModernWelcome].
Last updated: 10/12/2026 UK. One plain line per feature: name - what it does. Key / menu.
No versions here: the history is in E-PBIde-Additions.md.

## Editor

- **Modern look** - flat Windows 11 style theme, dark or light. Preferences > General > Modern look
- **E-PBIde Modern colours** - a dark editor colour scheme to go with the Modern look. Preferences > Colors
- **Dark mode** - the whole IDE in dark colours. Preferences > General
- **Welcome page** - recent files, New / Open, and this list. Help > Welcome page
- **Command Palette** - every command, open file and procedure by name. Ctrl+Shift+P
- **Fuzzy AutoComplete** - finds names from the letters you type, in any order
- **Multi-cursor editing** - several cursors that type at once
- **Colour swatches** - the colour shown beside RGB() and $ values
- **Sticky procedure line** - the current procedure's name stays in view
- **Web links** - open a link in the code. Ctrl+click
- **Hover info** - tips for names, structure fields and values. Hover the mouse
- **Live error check** - errors found while you type, shown in the status bar
- **Parameter hints** - a procedure's parameters while you type
- **Change bars** - changed lines marked in the margin until you save
- **Minimap** - the whole file in miniature beside the editor
- **File header** - a header with date, versions and save history in new files
- **Dual view** - the same file in two views. Right-click a file tab
- **Spell check** - misspelt words in comments and strings underlined. Right-click for suggestions
- **Whole Words skips type suffixes** - "i" no longer matches the .i of x.i. Find / Replace
- **Find All matches coloured** - each match highlighted in the Find All results
- **Find results page** - Find All's matches grouped by file, with a filter box; click one to go there. Modern look, Find All
- **Linter page** - the Linter's notes in full, by kind or line, with filters and a Fix button. Modern look, Linter tab
- **Snippets with tab stops** - type a keyword, then Ctrl+J. Ctrl+Alt+J for the menu

## Navigation

- **Go to Definition** - jump to where a name is made. Ctrl+F12
- **Peek Definition** - the definition in a tip. Alt+F12
- **Find All References** - every use of a name, in the References tab. Shift+F12
- **Rename Symbol** - rename a name everywhere or in this file only; the files it changes are listed first, each with a tick box. Ctrl+Alt+R
- **Go Back / Forward** - back to where you were. Alt+Left / Alt+Right
- **Go to Symbol** - find any procedure, structure or constant. Ctrl+Alt+T
- **Highlight All** - every copy of a word in the file and minimap. Ctrl+Alt+H
- **Globals in gold** - global variables coloured gold where they are used
- **Use counts** - "used 5 times" / "not used" after each Procedure line
- **Find in Files** - search all files for the word. Right-click the word
- **More menu** - Flow Chart, Structure Viewer, Watchlist and more. Right-click > More

## Code tools

- **Linter** - checks for leaks, risks, clashes, style and speed. Ctrl+Alt+L
- **Linter list** - all notes in a sortable list. The Linter tab
- **Quick fixes** - fix a Linter note in one click. Right-click a note
- **Light bulb** - the fixes for the line at the cursor. Ctrl+.
- **Show the faster way** - a slow loop and its faster version side by side. Right-click a Speed note
- **Garbage Cleaner** - writes the missing Free lines the Linter finds. Ctrl+Alt+G
- **Linter Self-Test** - checks the Linter against test files. Tools > Linter Self-Test
- **Extract Procedure** - selected lines become a new procedure. Ctrl+Alt+E
- **Replace in Files** - replace across files or a folder, with a preview. Ctrl+Shift+H
- **Code Styler** - renames to your naming style and tidies the layout. Ctrl+Alt+Y
- **Format Code** - tidies the layout only. Ctrl+Alt+F
- **Translate** - translates strings and comments. Tools menu
- **Flow Chart** - a chart of the code, follows the debugger. Ctrl+Shift+G
- **Flow Chart web and presentation views** - smooth zoom, full screen tour. Web / Present buttons, F11
- **Call Map** - who calls whom. Tools menu
- **Dialog XML Preview** - see a dialog XML as a window. Tools menu
- **Advanced C Options** - your own gcc / linker steps and flags. Compiler > Advanced C Options
- **ZC Studio Designer** - starts the GUI designer. Tools > ZC Studio GUI Designer
- **Trace** - runs step by step on its own. Shift+F8
- **Report a Problem** - a bug report ready to paste. Help > Report a Problem
- **Update check** - tells you when a new E-PBIde is out

## Panels and layout

- **Tool strips** - choose a tool from the strip down the side (modern look)
- **Log tabs** - Log, Linter, Console and References as tabs. Click the open tab to fold the log
- **Console** - a real command prompt in the log's place. The Console tab
- **Panel zones** - put panels left, right or at the bottom. Preferences
- **Variable panel** - the program's variables beside the editor
- **Procedure Browser filter** - filter with text, wildcards or a regex
- **Explorer search** - regex search, Copy Path / Insert Path. Explorer panel
- **Explorer shell menu** - the Windows right-click menu. Explorer panel
- **Module templates** - a folder per module with its procedures. Templates panel
- **Flow Chart docked** - the Flow Chart in the Tools panel
- **Status bar** - click Line/Col, Tabs, encoding, Linter or version (modern look)
- **Progress bar** - shows the Linter, searches, Replace in Files and the Code Styler working. In the status bar
- **Preferences search** - find any setting. Ctrl+F in Preferences

## Settings

- **Portable mode** - all settings stay in the program folder. Start with /PORTABLE
- **Decimal + hex in the debugger** - 255 ($FF). Preferences > Debugger > Variable Viewer
- **Toolbar icons** - Classic, Modern or ZC Vector icons. Right-click the toolbar
- **Menu icons** - an icon for every menu item, matching the toolbar
- **Tool icons** - your Configure Tools entries show their program's icon
- **Fonts page** - every font in one place, with samples. Preferences > Editor > Fonts
- **Global font** - one font and size for everything. Preferences > Editor > Fonts
- **Menu, toolbar and windows fonts** - their own fonts. Preferences > Editor > Fonts
- **Quick Apply** - font changes apply in about a second
- **Its own settings folder** - never changes a normal PureBasic IDE's settings
- **Settings safety copy** - E-PBIde.prefs beside PureBasic.prefs

## Languages

- **Translated menus and Preferences** - German, French, Italian, Russian, Spanish. Preferences > General
- **Translated windows and messages** - our own windows and messages in your language

## Building

- **E-PBIde Builder** - builds the IDE, with each addition on or off
- **Copy command line** - the pbcompiler command line for your settings, for build scripts. Compiler > Compiler Options
- **Version numbers** - every addition shows its version in its title bar or tooltip
- **ZCSearch.dll** - fast project search (optional)

## Standalone tools

- **Code Styler tool** - the Code Styler outside the IDE
- **Flow Chart tool** - the Flow Chart outside the IDE
- **Translate tool** - Translate outside the IDE
- **Garbage Inspector** - finds what a program never frees
- **Icon Maker** - makes icons
