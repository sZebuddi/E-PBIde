; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-Features] New file - added by Zeb & Claude, 2026-11-09
;  Last updated : 25/11/2026 08:07 UK   (+ Spell check [ZC-Spell]);  25/11/2026 08:02 UK   (+ Replace in Files [ZC-ReplFiles]);  25/11/2026 02:50 UK   (+ Snippets [ZC-Snippets]);  25/11/2026 02:10 UK   (+ Extract Procedure [ZC-Extract]);  24/11/2026 23:32 UK   (+ Go to Definition / References / Rename / Back / Go to Symbol [ZC-Navigate]);  24/11/2026 14:15 UK   (+ the console [ZC-Console]);  23/11/2026 23:59 UK   (+ Windows right-click menu in the Explorer panel [ZC-ShellMenu]); 17/11/2026 06:10 UK   ([ZC-Switches] each new extra also has an on/off switch in Preferences > Editor; Build Setup v25 ticks them); 16/11/2026 23:20 UK   (+ Structure peek [ZC-StructPeek], Dialog XML Preview [ZC-XmlPreview], docked Flow Chart [ZC-FlowDock]); 16/11/2026 22:40 UK   (+ Sticky procedure line [ZC-Sticky]); 15/11/2026 22:52 UK   (+ Command Palette [ZC-Palette]); 15/11/2026 23:40 UK   (+ Fuzzy AutoComplete [ZC-Fuzzy], + Rules checker [ZC-Rules], + Colour swatches [ZC-Swatch], + Multi-cursor [ZC-MultiCursor]); 13/11/2026 UK   ([ZC-RetType] comment: sZC_EditorNL; + #ZC_DebugBuild [ZC-Versions]; stage 5: + Module templates [ZC-ModTpl]; stage 4: + Variable panel [ZC-OptVar]; stage 3: + Flow Chart; stage 2: + File header and save history)  (09/11 stage 1: Translate, Code Styler, Web links)
;
;  Which of our extras are built into this IDE. Each is 1 (built in) unless the compile line switches it off:
;      Windows:        pbcompiler PureBasic.pb ... /CONSTANT ZC_Translate=0
;      Linux / macOS:  pbcompiler PureBasic.pb ... --constant ZC_Translate=0
;  The Build Setup app does that from its "Extras" tick boxes (DARKIDE_FEATURES, added to the compile line by
;  BuildDarkIDE.cmd / SetupDarkIDE.sh). Compiled any other way (from the PureBasic IDE, or the scripts on their
;  own) everything is in, as before.
;
;  A switched-off extra isn't compiled in: no menu item, no code. Its menu number (#MENU_...) stays, so no keyboard
;  shortcut moves, and its controls in Preferences are only hidden (that window is made from XML at build time).
;  Included by PureBasic.pb straight after CompilerFlags.pb, before everything that looks at these.
; --------------------------------------------------------------------------------------------

CompilerIf Defined(ZC_Translate, #PB_Constant) = #False
	#ZC_Translate	= 1		; Tools > Translate Strings and Comments (ZC_Translate.pb)
CompilerEndIf

CompilerIf Defined(ZC_CodeStyle, #PB_Constant) = #False
	#ZC_CodeStyle	= 1		; Edit > Code Styler, Ctrl+Shift+Y, its Preferences button (ZC_CodeStyle.pb)
CompilerEndIf

CompilerIf Defined(ZC_Links, #PB_Constant) = #False
	#ZC_Links		= 1		; web links in the editor, Ctrl+click (ScintillaHighlighting.pb)
CompilerEndIf

; [ZC-Features] stage 2. ZC_FileHeader.pb itself stays compiled in (the Code Styler uses its sZC_EditorNL(), Preferences
; reads its options into stZCHeadOpt): switched off, its hooks in SourceManagement.pb are left out, so no header is
; put in or updated and no save history is written, and its Preferences controls are hidden.
CompilerIf Defined(ZC_FileHeader, #PB_Constant) = #False
	#ZC_FileHeader	= 1		; the new file header, its Amended lines and the save history (ZC_FileHeader.pb)
CompilerEndIf

; [ZC-Features] stage 3: the Flow Chart window (ZC_FlowChart.pb) and everything that feeds it (the debugger's line, the
; editor's tab, auto-open). The debugger's Trace (Shift+F8, the orange box) is its own thing and stays in.
CompilerIf Defined(ZC_FlowChart, #PB_Constant) = #False
	#ZC_FlowChart	= 1		; Tools > Flow Chart / Flow Chart at Variable, following the debugger (ZC_FlowChart.pb)
CompilerEndIf

; ZC_CodeStyle.pb is needed by the Code Styler, and by Translate (its tokenizer and editor text)
CompilerIf #ZC_CodeStyle Or #ZC_Translate
	#ZC_CodeStyleCore = 1
CompilerElse
	#ZC_CodeStyleCore = 0
CompilerEndIf

; [ZC-OptVar] stage 4: our docked Variable panel (VariableViewer.pb, [ZC-VarDock]): its columns, hover boxes, structure menu,
; picking a variable from the editor / Flow Chart, and its Left / Right choice in Preferences. The stock Variable Viewer
; in the Tools panel stays in either way.
CompilerIf Defined(ZC_VarPanel, #PB_Constant) = #False
	#ZC_VarPanel	= 1		; the Variable panel beside the editor (VariableViewer.pb)
CompilerEndIf

; [ZC-ModTpl] stage 5, added 11/11/2026: your module files shown in the Templates panel (ZC_ModuleTemplates.pb).
; Switched off, the panel shows only your own templates and the "Module templates..." button in Preferences is hidden.
CompilerIf Defined(ZC_ModTemplates, #PB_Constant) = #False
	#ZC_ModTemplates	= 1		; Templates panel: a folder per module with XIncludeFile, UseModule and each procedure (ZC_ModuleTemplates.pb)
CompilerEndIf

; [ZC-Versions] added 11/11/2026: a debug build keeps our test aids in (e.g. the module templates timing log) and shows
; "[DEBUG]" after the version in the title bar; a release build leaves them out completely. Release unless the compile
; line says otherwise (Build Setup: "Debug build" -> /CONSTANT ZC_DebugBuild=1). Versions: ZC_Version.pbi.
CompilerIf Defined(ZC_DebugBuild, #PB_Constant) = #False
	#ZC_DebugBuild	= 0		; 1 = debug build (logs, [DEBUG] in the title)
CompilerEndIf

; [ZC-Fuzzy] added 15/11/2026: AutoComplete shows the names close to the typed word when none start with it
; ("OpnWindw" -> OpenWindow). Switched off, AutoComplete is exactly the stock one.
CompilerIf Defined(ZC_Fuzzy, #PB_Constant) = #False
	#ZC_Fuzzy		= 1		; Fuzzy AutoComplete (ZC_FuzzyComplete.pb, hooks in AutoComplete.pb)
CompilerEndIf

; [ZC-Rules] added 15/11/2026: on save, an orange arrow and a note under each line breaking Zeb's code rules
; (prefix = return type, no PureBasic names, free what is made, tabs). Switched off, saving is as before.
CompilerIf Defined(ZC_Rules, #PB_Constant) = #False
	#ZC_Rules		= 1		; Rules checker (ZC_Rules.pb, hook in SourceManagement.pb)
CompilerEndIf

; [ZC-Swatch] added 15/11/2026: colour values (RGB(...), $BBGGRR) boxed in their own colour; Ctrl+click picks a new one
CompilerIf Defined(ZC_Swatches, #PB_Constant) = #False
	#ZC_Swatches		= 1		; Colour swatches (ScintillaHighlighting.pb)
CompilerEndIf

; [ZC-MultiCursor] added 15/11/2026: Ctrl+click adds cursors, typing goes into all; Alt+drag column selection
CompilerIf Defined(ZC_MultiCursor, #PB_Constant) = #False
	#ZC_MultiCursor	= 1		; Multi-cursor editing (ScintillaHighlighting.pb)
CompilerEndIf

; [ZC-Palette] added 16/11/2026: Edit > Command Palette (Ctrl+Shift+P) - type a few letters, Enter runs the command
CompilerIf Defined(ZC_Palette, #PB_Constant) = #False
	#ZC_Palette		= 1		; Command Palette (ZC_Palette.pb + ZC_Palette.xml)
CompilerEndIf

; [ZC-Sticky] added 16/11/2026: the Procedure line in the status bar when scrolled down inside it (off the top)
CompilerIf Defined(ZC_Sticky, #PB_Constant) = #False
	#ZC_Sticky		= 1		; Sticky procedure line (ScintillaHighlighting.pb, status bar field in UserInterface.pb)
CompilerEndIf

; [ZC-Minimap] added 20/11/2026: the code minimap on the right of the editor
CompilerIf Defined(ZC_Minimap, #PB_Constant) = #False
	#ZC_Minimap		= 1		; Code minimap beside the editor (ZC_Minimap.pb, laid out in UserInterface.pb)
CompilerEndIf

; [ZC-StructPeek] added 16/11/2026: the hover tip of a structured variable lists the structure's fields
CompilerIf Defined(ZC_StructPeek, #PB_Constant) = #False
	#ZC_StructPeek	= 1		; Structure peek (ZC_HoverInfo.pb)
CompilerEndIf

; [ZC-LiveAssist] added 22/11/2026: helpers while typing (ZC_LiveAssist.pb)
CompilerIf Defined(ZC_LiveCheck, #PB_Constant) = #False
	#ZC_LiveCheck	= 1		; Live error check while typing
CompilerEndIf
CompilerIf Defined(ZC_ParamHint, #PB_Constant) = #False
	#ZC_ParamHint	= 1		; Parameter hints while typing
CompilerEndIf
CompilerIf Defined(ZC_ChangeBars, #PB_Constant) = #False
	#ZC_ChangeBars	= 1		; Change bars in the margin
CompilerEndIf

; [ZC-XmlPreview] added 16/11/2026: Tools > Dialog XML Preview - the Dialog XML being edited shown as the real window
CompilerIf Defined(ZC_Toolchain, #PB_Constant) = #False
	#ZC_Toolchain	= 1		; [ZC-Toolchain] added 03/12/2026 - Compiler > Advanced C Options (ZC_Toolchain.pb + ZC_Toolchain.xml; Windows only)
CompilerEndIf

CompilerIf Defined(ZC_XmlPreview, #PB_Constant) = #False
	#ZC_XmlPreview	= 1		; Dialog XML Preview (ZC_XmlPreview.pb + ZC_XmlPreview.xml)
CompilerEndIf

; [ZC-Console] added 24/11/2026: a console (cmd / PowerShell, Linux: $SHELL) right of the Linter notes and the log
CompilerIf Defined(ZC_Console, #PB_Constant) = #False
	#ZC_Console	= 1		; the console in the log's place (ZC_Console.pb)
CompilerEndIf

; [ZC-Navigate] added 24/11/2026: Go to Definition (Ctrl+F12), Find All References (Shift+F12, the References tab),
; Rename Symbol (Ctrl+Alt+R), Go Back / Forward (Alt+Left / Alt+Right), Go to Symbol (Ctrl+Alt+T)
CompilerIf Defined(ZC_Navigate, #PB_Constant) = #False
	#ZC_Navigate	= 1		; code navigation (ZC_Navigate.pb + ZC_Navigate.xml, the References tab)
CompilerEndIf

; [ZC-Extract] added 25/11/2026: Edit > Extract Procedure (Ctrl+Alt+E) - the selected lines become a new procedure
; (needs #ZC_Navigate and #ZC_Rules: off when either is)
CompilerIf Defined(ZC_Extract, #PB_Constant) = #False
	CompilerIf #ZC_Navigate And #ZC_Rules
		#ZC_Extract	= 1		; Extract Procedure (ZC_Extract.pb)
	CompilerElse
		#ZC_Extract	= 0
	CompilerEndIf
CompilerEndIf

; [ZC-Spell] added 25/11/2026: spell check in comments and strings (Edit > Spell Check Comments) - ZC_Spell.pb, its
; word list ZC_SpellWords.txt (in the IDE: IncludeBinary)
CompilerIf Defined(ZC_Spell, #PB_Constant) = #False
	#ZC_Spell	= 1
CompilerEndIf

; [ZC-ReplFiles] added 25/11/2026: Edit > Replace in Files (Ctrl+Shift+H) with a preview (needs #ZC_Navigate)
CompilerIf Defined(ZC_ReplFiles, #PB_Constant) = #False
	CompilerIf #ZC_Navigate
		#ZC_ReplFiles	= 1		; Replace in Files (ZC_ReplaceFiles.pb + .xml)
	CompilerElse
		#ZC_ReplFiles	= 0
	CompilerEndIf
CompilerEndIf

; [ZC-Snippets] added 25/11/2026: snippets with tab stops - a keyword + Tab writes it out (needs #ZC_Navigate)
CompilerIf Defined(ZC_Snippets, #PB_Constant) = #False
	CompilerIf #ZC_Navigate
		#ZC_Snippets	= 1		; Snippets (ZC_Snippets.pb, ZC_Snippets.txt in the settings folder)
	CompilerElse
		#ZC_Snippets	= 0
	CompilerEndIf
CompilerEndIf

; [ZC-ShellMenu] added 23/11/2026: the Windows shell's own right-click menu in the Explorer panel (Windows only)
CompilerIf Defined(ZC_ShellMenu, #PB_Constant) = #False
	#ZC_ShellMenu	= 1		; Windows right-click menu in the Explorer panel (ZC_ExpShellMenu.pb)
CompilerEndIf

; [ZC-CallMap] added 20/11/2026: Tools > Call Map - a procedure's callers and the procedures it calls, on a canvas
CompilerIf Defined(ZC_CallMap, #PB_Constant) = #False
	#ZC_CallMap		= 1		; Call Map (ZC_CallMap.pb + ZC_CallMap.xml)
CompilerEndIf

; [ZC-Cleanup] added 22/11/2026: Tools > Garbage Cleaner - writes the missing Free...() lines the Linter finds, after showing them (needs #ZC_Rules)
CompilerIf Defined(ZC_Cleanup, #PB_Constant) = #False
	#ZC_Cleanup		= 1		; Garbage Cleaner (ZC_Cleanup.pb + ZC_Cleanup.xml)
CompilerEndIf

; [ZC-FlowDock] added 16/11/2026: the Flow Chart docked in the Tools panel (Windows; needs #ZC_FlowChart)
CompilerIf Defined(ZC_FlowDock, #PB_Constant) = #False
	#ZC_FlowDock		= 1		; docked Flow Chart (ZC_FlowDock.pb)
CompilerEndIf
