; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-CodeStyle] New file - added by Zeb & Claude, 2026-11-04
;  Last updated : 10/12/2026 UK   (version 53 - [ZC-ModernOpts] the options window is a page in the modern look: ZC_OptPage.pb);  10/12/2026 UK   (version 52: [ZC-StylerKey] its key is now Ctrl+Alt+Y);  10/12/2026 UK   (version 51 - [ZC-ModernStyler] the modern look: its window a page, ZC_StylePage.pb);  10/12/2026 UK   (version 50 - [ZC-CSFreeName] a taken new name gets a number, sURL2);  10/12/2026 UK   (version 49 - [ZC-CSProgress] the progress bar in the status bar);  10/12/2026 UK   (version 48 - [ZC-CSAudit] the faults the Everything test found: a label in the middle of a line kept its line (it lost its colon), gsA_B / b1_names named right, parameters and declarations over several lines all read, the = of If / For ... and of multi-variable lines not lined up, => =< kept);  10/12/2026 UK   (version 47 - [ZC-CSKinds] lists, arrays and maps named by their kind as the Linter asks: ll_ / arr_ / mp_, globals gll_ / garr_ / gmp_ (were li / a / m));  03/12/2026 20:20 UK   (version 46 - [ZC-CSArgsAssign] the arguments of calls after "x = " line up too, even different calls);  04/12/2026 10:00 UK   (version 45 - [ZC-CSPlusEnd] the last + of lines that go on to the next line, in one column; [ZC-CSComments] the Code Styler lines up the ; comments too);  25/11/2026 09:14 UK   ([ZC-DlgLang] version 44 the window's texts in the IDE's language);  25/11/2026 00:38 UK   (version 43 - [ZC-FormatNoNames] Format Code opens its own windows (csapplyfmt,
;                 csprojectfmt): no names list, no Tick all / Untick all; the files list gets the room);
;                 25/11/2026 00:24 UK   (version 42 - [ZC-Format] the layout-only profile for Edit > Format Code (ZC_CodeFormat.pb): nothing
;                 renamed in it (gbZCCSFormatMode); new layout options: indent with tabs or spaces, a space after commas, no
;                 spaces inside brackets, no spaces at line ends, end-of-line comments and one-line Cases' colons in columns,
;                 at most N blank lines in a row; [ZC-CSFast] the column pass splits and joins the text in one go (it was
;                 slow on big files));  25/11/2026 00:04 UK   (version 41 - [ZC-CSSplit] one statement per line: a line is split at its colons (Layout
;                 options: on by default; a Case with one simple statement stays, a short If ... EndIf on one line can stay),
;                 the IDE's Auto Indent puts the indents right);  22/11/2026 21:50 UK   (version 40 - [ZC-CSPThread] Whole project: the syntax check runs in its own thread, "checking ..." with
;                 Stop check, the IDE never waits for the compiler; [ZC-CSTiming3] Apply timed inside (ZC_CodeStyleProject.pbi));
;                 22/11/2026 22:10 UK   (version 39 - [ZC-CSPtrDef2] "Protected.i *p.Integer, x" is left as it is: a pointer with its
;                 own type doesn't take the keyword's type, PureBasic accepts it (only untyped pointers are fixed);
;                 [ZC-CSTiming] each stage timed (analyse, rebuild, layout, apply ...), summed into %TEMP%\ZC_CodeStyle_Timing.txt
;                 when the window opens and after Apply - to find what makes a big file slow - [ZC-CSTiming2] debug builds only);
;                 21:50 (version 38 - [ZC-CSAsmPtr]) "mov *mem, rax" in an EnableASM line: the "*" after an instruction starts a
;                 pointer name (it became "mov * mem, rax" - a syntax error, and *mem wasn't renamed); a line already spaced apart
;                 that way is put back together);
;                 22/11/2026 18:50 UK   (version 37 - [ZC-CSPtrDef] "Protected.i *cmpr, bpos" - the keyword's type on a pointer, which
;                 PureBasic refuses ("Native types can't be used with pointers") - is fixed: "Protected *cmpr, bpos.i"));
;                 18:20 (version 36 - [ZC-CSPtrType]) a *pointer declared without a type gets .Integer there
;                 (Protected *Mem -> Protected *pMem.Integer, Procedure X(*pMem.Integer)) - its own tick box, on by default;
;                 not on Shared lines)); 20/11/2026 22:45 UK   (version 35 - [ZC-CSGlobalKeep] a name with the Global prefix already
;                 (giHeight) is never given a second one (iGiHeight)); 22:30 (version 34 - [ZC-CSAsmLocal] a local is only kept for inline assembly when
;                 a ! line of its own procedure names it); 22:00 (version 33 - [ZC-CSIdeScope2] the IDE's parser data (what the Variable Viewer
;                 reads) is the authority on every name's scope, in a single file and in the whole project; [ZC-CSLocal]
;                 a Protected / Static local / parameter is only checked against its own procedure: a Declare's or a
;                 Macro's parameter names, and iValue in another procedure, no longer keep it (Value.i in
;                 _URL_HexToVal was left); 19/11/2026 08:00 (version 32 - [ZC-CSCase2] one-line Cases get the blank lines too (Case #BtnOpen :
;                 ... had none); keeping them together is now a tick box, off by default); 07:30 (version 31 - [ZC-CSArgsNum] in the argument columns, a column where every
;                 argument is a number is right-justified: spaces in front of the shorter ones, so the commas line up
;                 (10, under 118,) - its own tick box in the options); 07:00 (version 30 - [ZC-CSCase] blank lines round the Case / Default blocks of a
;                 Select: before each Case, and before EndSelect after the last one (one-line Cases - Case 1 : x = 2 -
;                 stay together); its own row in the options); 06:00 (version 29 - [ZC-CSArgs] adjacent calls of the same procedure with the same
;                 number of arguments get their arguments (and trailing comments) lined up in columns with tabs;
;                 [ZC-CSGlobalPfx] Global / Threaded names get a scope prefix before the type letter (giFolder, gliFiles);
;                 [ZC-CSIdeScope] inside E-PBIde the IDE's own parser (what the Variable Viewer reads) also says which
;                 names are Global; [ZC-CSPBType] a name that is one of PureBasic's types (Folder is a Windows
;                 interface) is only kept when the file uses it as a type (SizeOf(Folder) ...) - "Folder" was skipped);
;                 15/11/2026 17:30 (version 28 - [ZC-CSAsm] a variable an inline assembly line names (!mov
;                 [p.v_IsThemed]) keeps its name; [ZC-CSDollarProc] a Name$ not declared in the file gets .s at its first use
;                 in each procedure - a file shared with another program (the debugger) may not see the IDE's Global); 15:45 (version 27 - [ZC-CSModProto] a Prototype / Structure / Interface in a
;                 DeclareModule block is known as a type (a Prototype variable pGetText was renamed, its calls
;                 pGetText(...) weren't - ZC_FlowChart.pb); 15:30 (version 26 - [ZC-CSModType] a list / array / map declared with a module's type
;                 (List llNew.ZCModTpl::TEMPLATEITEM()) is found at its declaration too - it kept llNew there); 15:15 (version 25 - [ZC-CSKeyType] "Read.l *ColorScheme\x": the * after a keyword with
;                 a type starts a pointer name (it was read as "times": "Read.l * ColorScheme\x" - syntax error); 15:00 (version 24 - [ZC-CSDollarFirst] a Name$ that is never declared (just used:
;                 MainFileName$ = ...) gets ".s" at its first use when the $ is taken off - it became an integer); 14:40 (version 23 - [ZC-CSParenKey] an array / list / map and a plain variable with
;                 the same name are two names (NewList Img() + img.s: img.s became liImg - "a string into a numerical
;                 variable", codeviewer.pb)); 14:20 (version 22 - [ZC-CSScopeNew] the "another name becomes X too" check kept
;                 only the first taker of a new name, so a second procedure could give X to two of its locals: sel_start and
;                 selstart both became iSelStart (grid.pbi) - now checked per procedure); 14:00 (version 21 - [ZC-CSBareType] a "name.type" alone as a statement keeps its type
;                 ("clipboard.s" became "sClipboard" alone - a syntax error in grid.pbi); 13:45 (version 20 - [ZC-CSReDim] a bare Dim / NewList / NewMap in a procedure of a
;                 Global's name re-dims the Global (it was taken as a new local: renamed aAPIFunctions there while the
;                 Global kept its name - "APIFunctions() is not a function, array ..."); 13:25 (version 19 - [ZC-CSData] a procedure used in a DataSection (Data.i @Proc(), a
;                 table of procedures) keeps its name: the block is left as it is, so WinPipe_GetInfo() became
;                 sWinPipe_GetInfo() while "Data.i @WinPipe_GetInfo()" stayed; [ZC-CSRuntime] a Runtime procedure / Global
;                 keeps its name - found by name at run time - and a Runtime Procedure's body is read as one); 13:10 (version 18 - [ZC-CSModPub] a procedure / variable a DeclareModule block makes
;                 public keeps its name: the block is left as it is, so Procedure.l Shade() became lShade() while
;                 "Declare.l Shade()" stayed - "declared but not defined"); 12:50 (version 17 - [ZC-CSTypeName] a procedure / variable with the same name as a
;                 structure, interface or prototype (the source's or PureBasic's) keeps its name: TabBarGadget() returning .i
;                 became iTabBarGadget() and ClearStructure(*p, TabBarGadget) with it); 12:30 (version 16 - [ZC-CSAltPfx] another spelling of the same kind's prefix is swapped
;                 for the styler's: llParams -> liParams (was liLlParams), mapNames -> mNames, arrItems -> aItems ...); 12:10 (version 15 - [ZC-CSKeyVar] "Protected NewList a(), NewList b()" made a list
;                 variable named NewList (and NewMap): every NewList / NewMap line became liNewList ...; a keyword is never
;                 taken as a variable now); 11:45 (version 14 - [ZC-CSPOpts] "Whole project...": the syntax check compiles with the
;                 target's own options, see ZC_CodeStyleProject.pbi); 11:30 (version 13 - [ZC-PBNames] a new name that is one of PureBasic's own (a command,
;                 structure, interface, API function - ZC_PBNames.pbi) is left as it was, the reason shown); 10:00 (version 12 - [ZC-CSPWarn] "Whole project...": Apply asks first when the syntax
;                 check failed before styling, see ZC_CodeStyleProject.pbi); 14/11 15:45 (version 11 - [ZC-CSMacro] a name used inside a Macro is left as it is everywhere: the
;                 Macro's text isn't renamed, so Win0test / _offset in "Macro inbox" became other, empty names);
;                 15:20 (version 10 - [ZC-CSCall] a variable's name with "(" after it is left alone: it is a
;                 call (a parameter windowID.i turned PB's WindowID(...) into iWindowID(...)); 15:00 (version 9 - [ZC-CSPOnce] "Whole project..." reads each file once, see
;                 ZC_CodeStyleProject.pbi); 14:30 (version 8 - [ZC-CSProject] "Whole project...": every file of the project (or the
;                 source and its includes) styled together - Globals and procedures renamed in every file, PureBasic's
;                 syntax check before and after, a .bak copy of each file written (ZC_CodeStyleProject.pbi); the text
;                 is split into lines in one pass and the other files' names are read in one pass (both were slow on
;                 big files); 14/11/2026 11:00 UK (version 7 - [ZC-VerTitle] the version in both window titles; 13/11/2026 (version 6): [ZC-AlignEq3] = and + columns, re-lined after Auto Indent; [ZC-BlankGroups] blank lines round comments and statement groups; [ZC-RetType] calls sZC_EditorNL()) (04/11/2026 18:05: (version 6 - [ZC-StylerIndent] Select All + Auto Indent after Apply, in the same Undo step)
;  Earlier      : 04/11/2026 17:45 UK   (version 5 - [ZC-StylerFix] junk at the start of the file after Apply: own text buffer)
;  Earlier      : 04/11/2026 14:45 UK   (version 4 - [ZC-StylerPairs] blank lines before / after set per kind of block)
;  Earlier      : 04/11/2026 14:20 UK   (version 3 - [ZC-Styler] named "Code Styler" (was Apply My Code Style), in the editor's right-click menu too)
;  Earlier      : 04/11/2026 14:00 UK   (version 2 - [ZC-CodeStyle2] layout: spaces round = + ..., blank lines)
;  Earlier      : 04/11/2026 10:30 UK   (version 1 - stage 1: names)
;
;  Edit > Code Styler (Ctrl+Alt+Y, also in the editor's right-click menu): renames the variables (and the procedures that
;  return a value) of the active source to Zeb's naming style - the type letter in front and
;  camelCase (iCount, sName, fSize, stPoint, *pItem, aNodes, liFiles, mNames, sHexQ() ...).
;
;  Nothing changes until it has been seen: a window lists every rename with a tick box, "Show
;  differences" opens the IDE's Compare window on the result, and Apply changes the text in one
;  Undo step (or writes Name_styled.pb, if that option is on).
;
;  How it works: the source is split into tokens (names, strings, comments, the rest), so strings
;  and comments are never touched, nor structure fields (\field), types (.Type), constants (#X)
;  or Module:: names. Declarations are read from Global / Protected / Static / Shared / Threaded /
;  Define / Dim / NewList / NewMap, procedure parameters and typed first uses (x.i = 0), each in
;  its scope: a procedure's locals are renamed only inside it, Globals everywhere. A name is left
;  as it is (and the reason shown) when the new name is already used in the file, is a keyword,
;  or - for Globals, main code names and procedures - when the old name is also used in another
;  open source or project file (renaming it here only would break that file).
;  Lines inside Structure / Interface / Enumeration / DataSection / Import / DeclareModule / Macro
;  blocks are left alone; Declare / Prototype lines only get procedure renames.
;
;  The options are in Preferences > Editor > "Code styler..." (saved in [CodeStyle]); Structure
;  ZC_CSOpts and Global stZCCS are in Common.pb.
;  [ZC-CodeStyle2] stage 2 started - layout rules, each on / off in the options:
;    - one space either side of = + - * / < > <> <= >= % & | (not a unary -1, not inside strings or
;      comments, and tabs used to line things up are left as they are)
;    - 2 blank lines before a Procedure (before the comments right above it), and 2 after an
;      EndProcedure that isn't followed by another Procedure
;    - 1 blank line before If / For / ForEach / While / Repeat / Select / With (before the comments
;      right above it) and 1 after EndIf / Next / Wend / Until / ForEver / EndSelect / EndWith
;      (a block written on one line, If x : y : EndIf, counts as a plain line)
;  [ZC-StylerPairs] the blank lines are now set per kind of block in the options (a tick box and two spin
;  gadgets each: lines before / after, exactly that many): Procedure, If, For / ForEach, While, Repeat,
;  Select, With, Structure, Interface, Enumeration, Macro, DataSection, (Declare)Module, Import, CompilerIf.
;  The table of kinds is sZC_CS_Pair() below.
;
;  Hooks elsewhere (all marked [ZC-CodeStyle]):
;    Common.pb             - #MENU_ZCCodeStyle, #GADGET_Preferences_CodeStyle, Structure ZC_CSOpts, Global stZCCS
;    Declarations.pb       - Declares of the procedures called from earlier files
;    ShortcutManagement.pb - #SHORTCUT_ZCCodeStyle (Ctrl+Alt+Y) and its Data line
;    Language.pb           - menu item and button texts
;    UserInterface.pb      - Edit menu item and its event
;    dialogs\Preferences.xml, Preferences.pb - the "Code styler..." button, load / save [CodeStyle]
;    SourceManagement.pb   - the status bar note after a file is opened
;    PureBasic.pb          - XIncludeFile of this file
;    ZC_PBNames.pbi        - [ZC-PBNames] PureBasic's own names (included at the top of this file)
; --------------------------------------------------------------------------------------------

XIncludeFile #PB_Compiler_FilePath + "ZC_PBNames.pbi"	; [ZC-PBNames] PureBasic's commands, constants, structures, interfaces, API names

#ZC_Ver_CodeStyle$ = "53"		; [ZC-ModernOpts] 53 the modern options window; [ZC-StylerKey] 52 Ctrl+Alt+Y; [ZC-ModernStyler] 51 the modern window; [ZC-CSFreeName] 50 a taken new name gets a number (sURL2); [ZC-CSProgress] 49 the progress bar; [ZC-CSAudit] 48 label, names, continued lines, columns; [ZC-CSKinds] 47 ll_ / arr_ / mp_ names; [ZC-CSArgsAssign] 46 the arguments of "x = Call(...)" lines in columns; [ZC-CSPlusEnd] [ZC-CSComments] 45 the last + of continued lines in one column; the Styler lines up the ; comments too; [ZC-DlgLang] 44 the window texts in the IDE language; [ZC-VerTitle] [ZC-FormatNoNames] 43 Format Code's windows without the names list; [ZC-Format] 42 Format Code: the layout options without renaming; [ZC-CSSplit] 41 one statement per line (split at the colons); [ZC-CSPThread] 40 the Whole project syntax check in its own thread; [ZC-CSPtrDef2] 39 typed pointers left alone; [ZC-CSAsmPtr] 38 mov *mem in asm lines; [ZC-CSPtrDef] 37 Protected.i *p lines fixed; [ZC-CSPtrType] 36 (was 35) an untyped *pointer gets .Integer where declared; [ZC-CSGlobalKeep] 35 (was 34) the Code Styler's version (+ 1 each change); 9 [ZC-CSPOnce] the whole project reads each file once;
								; 10 [ZC-CSCall] a name with "(" after it is a call, not a variable of that name;
								; 11 [ZC-CSMacro] a name used inside a Macro keeps its name everywhere;
								; 12 [ZC-CSPWarn] whole project: Apply asks first when the check failed before styling
								; 13 [ZC-PBNames] a new name is never one of PureBasic's (command, constant, structure, interface, API)
								; 14 [ZC-CSPOpts] whole project: the syntax check uses the target's compiler options (threadsafe, constants ...)
								; 15 [ZC-CSKeyVar] "NewList a(), NewList b()": the second NewList isn't a variable; no keyword ever is
								; 16 [ZC-CSAltPfx] another spelling of the same prefix is swapped: llParams -> liParams (was liLlParams)
								; 17 [ZC-CSTypeName] a name that is also a structure / interface / prototype keeps its name
								; 18 [ZC-CSModPub] a name a DeclareModule block makes public keeps its name
								; 19 [ZC-CSData] a name used in a DataSection (Data.i @Proc()) keeps its name;
								;    [ZC-CSRuntime] a Runtime procedure / Global keeps its name, its body is read as a procedure
								; 20 [ZC-CSReDim] Dim / NewList / NewMap in a procedure of a Global's name is the Global, not a local
								; 21 [ZC-CSBareType] "name.s" alone as a statement keeps its .type
								; 22 [ZC-CSScopeNew] two names in one procedure never get the same new name
								; 23 [ZC-CSParenKey] an array / list / map and a plain variable of the same name are kept apart
								; 24 [ZC-CSDollarFirst] a Name$ never declared gets .s at its first use when its $ goes
								; 25 [ZC-CSKeyType] "Read.l *p": the * after a keyword's type starts a pointer name
								; 26 [ZC-CSModType] "List l.Module::Type()" is a list too (a module's type)
								; 27 [ZC-CSModProto] a Prototype / Interface in a DeclareModule block counts (its variables keep their names)
								; 28 [ZC-CSAsm] variables named in ! lines keep their names; [ZC-CSDollarProc] Name$ .s per procedure
								; 29 [ZC-CSArgs] arguments of adjacent calls in columns; [ZC-CSGlobalPfx] giName for Globals;
								;    [ZC-CSIdeScope] the IDE's parser says which names are Global; [ZC-CSPBType] a PB type name is kept only when used as a type
								; 30 [ZC-CSCase] blank lines round the Case / Default blocks of a Select
								; 31 [ZC-CSArgsNum] a column of numbers in the argument columns is right-justified
								; 32 [ZC-CSCase2] one-line Cases get blank lines too, unless "stay together" is ticked
								; 33 [ZC-CSIdeScope2] the parser's scope data in project mode too; [ZC-CSLocal] locals checked in their own procedure
								; 34 [ZC-CSAsmLocal] inline assembly keeps a local only in its own procedure
								; 35 [ZC-CSGlobalKeep] giName is never renamed to iGiName
								; 40 [ZC-CSPThread] the Whole project syntax check runs in its own thread (Stop check); [ZC-CSTiming3] Apply timed inside

; [ZC-VerTitle] the version, shown in the window's title (Zeb's rule: every addition / tool shows its version)
CompilerIf Defined(ZC_ToolVersion$, #PB_Constant)				; the standalone tool: its own number too
	#ZC_CS_TitleTail$ = "  v" + #ZC_Ver_CodeStyle$ + "  (tool v" + #ZC_ToolVersion$ + ")"
CompilerElseIf Defined(ZC_BuildKind$, #PB_Constant)				; inside E-PBIde: + "  [DEBUG]" in a debug build
	#ZC_CS_TitleTail$ = "  v" + #ZC_Ver_CodeStyle$ + #ZC_BuildKind$
CompilerElse
	#ZC_CS_TitleTail$ = "  v" + #ZC_Ver_CodeStyle$
CompilerEndIf

#ZC_CS_Ident	= 1		; token kinds
#ZC_CS_String	= 2
#ZC_CS_Comment	= 3
#ZC_CS_Other	= 4
#ZC_CS_Space	= 5
#ZC_CS_Number	= 6

#ZC_CS_Plain	= 0		; what a name token is
#ZC_CS_Type		= 1		; after "."  (a type)
#ZC_CS_Field	= 2		; after "\"  (a structure field)
#ZC_CS_Module	= 3		; Module::  or  ::member

#ZC_CS_Keywords$ = "|if|else|elseif|endif|for|next|to|step|foreach|while|wend|repeat|until|forever|select|case|default|endselect|and|or|xor|not|global|protected|static|shared|threaded|define|dim|redim|newlist|newmap|procedure|endprocedure|procedurereturn|declare|structure|endstructure|interface|endinterface|with|endwith|break|continue|goto|gosub|return|end|debug|macro|endmacro|module|endmodule|list|map|array|data|read|restore|enumeration|endenumeration|swap|true|false|"

Structure ZC_CSTok
	sText.s
	iKind.i
	iCtx.i
EndStructure

Structure ZC_CSLine
	List lTok.ZC_CSTok()
	sProc.s		; procedure the line is in, lower case ("" = main code)
	iMode.i		; 0 = normal, 1 = Declare / Prototype line (only procedure names), 2 = inside a Structure ... block (left alone)
	iFile.i		; [ZC-CSProject] which file the line is from (0 = the only one when it is one source)
EndStructure

Structure ZC_CSVar
	sName.s		; as written where it is declared: "count", "*Item", "name$"
	sType.s		; lower case: "i", "s", "s{10}", "point", "" (none)
	iKind.i		; 0 = variable, 1 = array, 2 = list, 3 = map
	bGlobal.b	; seen in procedures (Global / Threaded)
	sScope.s	; "" = main code, else the procedure (lower case)
	iLine.i		; first declaration (0-based)
	sNew.s		; the new name, "" = no change
	sWhy.s		; why it is left as it is
	bUse.b		; ticked in the window
	bAddType.b	; name$ declared without a type: ".s" is added there
	iCount.i	; how often it is in the file
EndStructure

Structure ZC_CSProc
	sName.s
	sRet.s		; return type, lower case
	iLine.i
	sNew.s
	sWhy.s
	bUse.b
	iCount.i
EndStructure

Structure ZC_CSRow			; one row of the window
	sKey.s
	bProc.b
	iLine.i
EndStructure

Global NewList ZCCSLines.ZC_CSLine()
Global NewMap ZCCSVars.ZC_CSVar()		; key: scope + "|" + LCase(name)
Global NewMap ZCCSProcs.ZC_CSProc()		; key: LCase(name)
Global NewMap ZCCSDeclPos.s()			; "line:token" -> var key (where a name is declared)
Global NewMap ZCCSShared.i()			; procedure + "|" + name, for Shared
Global NewMap ZCCSSkipType.i()			; Prototype / Interface names (variables of these types are left alone)
Global NewMap ZCCSIdents.i()			; every name in the file, lower case
Global NewMap ZCCSOther.s()				; every name in the other open / project files -> one file it is in
Global NewList ZCCSRows.ZC_CSRow()
Global iZCCSTypeDrops.i					; ".type" suffixes the last rebuild took off
Global iZCCSPtrTypes.i					; [ZC-CSPtrType] untyped *pointers the last rebuild gave .Integer
Global iZCCSPtrFixes.i					; [ZC-CSPtrDef] "Protected.i *p, x" lines fixed (the keyword's type moved onto the names that can take it)
Global iZCCSLayoutLines.i				; [ZC-CodeStyle2] lines the layout rules changed in the last rebuild
Global iZCCSSplits.i					; [ZC-CSSplit] lines split at their colons in the last rebuild
Global gbZCCSFormatMode.b				; [ZC-Format] added 25/11/2026 - Format Code is running: layout only, nothing renamed
Prototype ZC_CSOptionsHook(iParentWin.i)
Global gfZCCSOptions.ZC_CSOptionsHook	; [ZC-Format] the Options button's window in Format Code (0 = the Code Styler's)
Global sZCCSOriginal.s					; the text as it was
Global iZCCSFiles.i = 1					; [ZC-CSProject] how many files ZCCSLines() holds (1 = one source, as before)
Global Dim ZCCSOut.s(0)					; [ZC-CSProject] the rebuilt text of each file (sZC_CS_Rebuild())
Global Dim ZCCSNL.s(0)					; [ZC-CSProject] each file's line end (one source: the sNL given to sZC_CS_Rebuild())
Global NewMap ZCCSBareDim.i()			; [ZC-CSReDim] scope|name of each bare Dim / NewList / NewMap in a procedure
Global bZCCSBare.b						; [ZC-CSReDim] set while ZC_CS_Pass1() reads one
Global NewMap ZCCSAsmNames.i()			; [ZC-CSAsm] every variable an inline assembly (!) line names (lower case, no v_ / p_)
Global NewMap ZCCSRuntimeNames.i()		; [ZC-CSRuntime] every name on a Runtime line (lower case): left as it is
Global NewMap ZCCSDataNames.i()			; [ZC-CSData] every name in a DataSection block (lower case): left as it is
Global NewMap ZCCSPublicNames.i()		; [ZC-CSModPub] every name in a DeclareModule block (lower case): left as it is
Global NewMap ZCCSTypeNames.i()		; [ZC-CSTypeName] every Structure / Interface / Prototype name (lower case)
Global NewMap ZCCSMacroNames.i()		; [ZC-CSMacro] every name used inside a Macro (its text is left as it is, so they keep theirs)
Global NewMap ZCCSUseIn.i()				; [ZC-CSProject] "v:key@file" / "p:name@file": the name is in that file (whole project only)
Global NewMap ZCCSTypeUses.i()			; [ZC-CSPBType] every plain name inside SizeOf() / OffsetOf() / ClearStructure() ... (lower case)
Global NewMap ZCCSIdeGlobal.i()			; [ZC-CSIdeScope] names the IDE's parser saw declared Global / Threaded (lower case, E-PBIde only)
Global NewMap ZCCSIdeScope.i()			; [ZC-CSIdeScope2] "procedure|name" (lower case, "" = main code) -> the parser's #SCOPE_ for it (E-PBIde only)
Global NewMap ZCCSProcIdents.i()		; [ZC-CSLocal] "procedure|name": every plain name used in that procedure (its header too), lower case
Global NewMap ZCCSMacroParams.i()		; [ZC-CSLocal] the open Macro's own parameter names (they are only names inside it)

; [ZC-CSTiming] how long each stage takes (Zeb's rule: measure first) - summed per stage, written to
; %TEMP%\ZC_CodeStyle_Timing.txt when the window opens and after Apply (ZC_CS_TimeReport()), so a slow file shows
; where the time goes
; [ZC-CSTiming2] debug builds only (#ZC_DebugBuild, Build Setup "Debug build"): in a release build the procedures below
; are empty, so nothing is summed or written
CompilerIf Defined(ZC_DebugBuild, #PB_Constant)
	#ZC_CS_Timing = #ZC_DebugBuild
CompilerElse
	#ZC_CS_Timing = 0							; (the standalone tool: no debug build switch)
CompilerEndIf

Global NewMap gmZCCSTimeSum.i()					; [ZC-CSTiming] stage -> ms, summed
Global NewMap gmZCCSTimeCalls.i()				; [ZC-CSTiming] stage -> how many times it ran
Global gsZCCSTimeOrder.s						; [ZC-CSTiming] the stages in the order they first ran (LF between)
Global giZCCSTimeStart.i						; [ZC-CSTiming] ElapsedMilliseconds() at the start of the run
Global gbZCCSTimeFirst.b						; [ZC-CSTiming] the next report starts the file again

; [ZC-CSTiming] a new run: the sums start from 0
; [ZC-CSProgress] added 10/12/2026 - the status bar's progress bar (ZC_Progress.pb); not in the standalone tool, and not
; for the quick look on each save (gbZCCSQuick)
Global gbZCCSQuick.b

Procedure ZC_CS_Prog(iPercent.i)	; 0 - 99 = working, 100 = done

	CompilerIf Defined(ZC_Tool, #PB_Constant) = #False
		Protected sWhat.s

		If gbZCCSQuick = #False
			sWhat = sZC_Tr("Code Styler")

			If gbZCCSFormatMode
				sWhat = sZC_Tr("Format Code")
			EndIf

			If iPercent >= 100
				ZC_Progress_Done(sWhat)
			Else
				ZC_Progress(sWhat, iPercent, 100)
			EndIf

		EndIf

	CompilerEndIf

EndProcedure

Procedure ZC_CS_TimeReset()
	CompilerIf #ZC_CS_Timing		; [ZC-CSTiming2]

		ClearMap(gmZCCSTimeSum())
		ClearMap(gmZCCSTimeCalls())
		gsZCCSTimeOrder		= ""
		giZCCSTimeStart		= ElapsedMilliseconds()
		gbZCCSTimeFirst		= #True

	CompilerEndIf
EndProcedure

; [ZC-CSTiming] the time since iSince added to stage sWhat
Procedure ZC_CS_TimeAdd(sWhat.s, iSince.i)
	CompilerIf #ZC_CS_Timing		; [ZC-CSTiming2]

		If FindMapElement(gmZCCSTimeSum(), sWhat) = 0
			gsZCCSTimeOrder + sWhat + #LF$
		EndIf

		gmZCCSTimeSum(sWhat)	+ (ElapsedMilliseconds() - iSince)
		gmZCCSTimeCalls(sWhat)	+ 1

	CompilerEndIf
EndProcedure

; [ZC-CSTiming] the sums so far into %TEMP%\ZC_CodeStyle_Timing.txt (the first report of a run starts the file, the
; next ones are added under it), the total in the status bar
Procedure ZC_CS_TimeReport(sWhen.s, bStatus.b = #True)		; bStatus #False: the status bar keeps its message
	CompilerIf #ZC_CS_Timing		; [ZC-CSTiming2]

		Protected sFile.s = GetTemporaryDirectory() + "ZC_CodeStyle_Timing.txt", iFile.i, iIdx.i, sStage.s, iTotal.i

		iTotal = ElapsedMilliseconds() - giZCCSTimeStart

		If gbZCCSTimeFirst
			iFile = CreateFile(#PB_Any, sFile)
		Else
			iFile = OpenFile(#PB_Any, sFile)

			If iFile
				FileSeek(iFile, Lof(iFile))
			EndIf

		EndIf

		gbZCCSTimeFirst = #False

		If iFile
			WriteStringN(iFile, "Code Styler v" + #ZC_Ver_CodeStyle$ + " timing - " + sWhen + " - " + FormatDate("%dd/%mm/%yyyy %hh:%ii:%ss", Date()) + " - " + Str(ListSize(ZCCSLines())) + " line(s), " + Str(iZCCSFiles) + " file(s)")
			WriteStringN(iFile, "      ms   runs   stage")

			For iIdx = 1 To CountString(gsZCCSTimeOrder, #LF$)
				sStage = StringField(gsZCCSTimeOrder, iIdx, #LF$)
				WriteStringN(iFile, RSet(Str(gmZCCSTimeSum(sStage)), 8) + "  " + RSet(Str(gmZCCSTimeCalls(sStage)), 5) + "   " + sStage)
			Next

			WriteStringN(iFile, RSet(Str(iTotal), 8) + "          total since the Code Styler started (the stages above + the rest)")
			WriteStringN(iFile, "")
			CloseFile(iFile)		; cleanup
		EndIf

		CompilerIf Defined(ZC_Tool, #PB_Constant) = #False

			If bStatus = #False
				ProcedureReturn
			EndIf

			ChangeStatus("Code Styler timing (" + sWhen + "): " + Str(iTotal) + " ms - the stages are in " + sFile, 8000)
		CompilerEndIf

	CompilerEndIf
EndProcedure

; [ZC-CSIdeScope2] the parser's scopes (DebuggerCommon.pb's #SCOPE_); the standalone tool has no parser, so there
; ZCCSIdeScope() stays empty and these are never met
CompilerIf Defined(ZC_Tool, #PB_Constant) = #False
	#ZC_CS_ScopeLocal	= #SCOPE_LOCAL		; Protected, or a procedure's parameter
	#ZC_CS_ScopeStatic	= #SCOPE_STATIC
	#ZC_CS_ScopeUnknown	= #SCOPE_UNKNOWN	; Define / Dim without a scope keyword
CompilerElse
	#ZC_CS_ScopeLocal	= 1
	#ZC_CS_ScopeStatic	= 2
	#ZC_CS_ScopeUnknown	= -1
CompilerEndIf

Declare ZC_CodeStyleProject()			; [ZC-CSProject] ZC_CodeStyleProject.pbi, included at the end of this file


; --------------------------------------------------------------------------------------------
; Tokens
; --------------------------------------------------------------------------------------------

Procedure.b bZC_CS_IdStart(iC.i)	; [ZC-RetType] .b - a yes/no answer, to match the b prefix (was .i)
	ProcedureReturn Bool((iC >= 'A' And iC <= 'Z') Or (iC >= 'a' And iC <= 'z') Or iC = '_')
EndProcedure

Procedure.b bZC_CS_IdChar(iC.i)	; [ZC-RetType] .b - a yes/no answer, to match the b prefix (was .i)
	ProcedureReturn Bool((iC >= 'A' And iC <= 'Z') Or (iC >= 'a' And iC <= 'z') Or iC = '_' Or (iC >= '0' And iC <= '9'))
EndProcedure

Procedure.b bZC_CS_HexChar(iC.i)	; [ZC-RetType] .b - a yes/no answer, to match the b prefix (was .i)
	ProcedureReturn Bool((iC >= '0' And iC <= '9') Or (iC >= 'A' And iC <= 'F') Or (iC >= 'a' And iC <= 'f'))
EndProcedure

; [ZC-CSAsmPtr] an x86 / x64 instruction (EnableASM lines without "!": "mov *mem, rax") - a "*" right after it starts a
; pointer name, it doesn't multiply. Families by their start (mov..., cmov..., j..), the rest by name.
Procedure.b bZC_CS_AsmOp(sLow.s)

	If Left(sLow, 3) = "mov" Or Left(sLow, 4) = "cmov" Or (Left(sLow, 1) = "j" And Len(sLow) <= 4)
		ProcedureReturn #True
	EndIf

	Select sLow
		Case "lea", "add", "adc", "sub", "sbb", "and", "or", "xor", "not", "neg", "inc", "dec", "cmp", "test", "xchg",
		     "push", "pop", "mul", "imul", "div", "idiv", "shl", "shr", "sal", "sar", "rol", "ror", "rcl", "rcr",
		     "bt", "bts", "btr", "btc", "bsf", "bsr", "call", "loop", "xadd", "cmpxchg", "lock", "fld", "fst", "fstp",
		     "fild", "fistp", "pxor", "por", "pand", "paddd", "psubd", "addps", "addpd", "mulps", "mulpd", "subps"
			ProcedureReturn #True
	EndSelect

	ProcedureReturn #False
EndProcedure

; one line -> tokens. Joined back together they give the line exactly as it was.
Procedure ZC_CS_Tokenize(sLine.s, List lTok.ZC_CSTok())
	Protected iLen.i = Len(sLine), iPos.i = 1, iStart.i, iC.i, iN.i, iKind.i
	Protected sPrev.s, iPrevKind.i, bOperand.i, sChar.s
	Protected sPrev2.s, sPrev3.s		; [ZC-CSKeyType] the two real tokens before sPrev
	Protected iReal.i, bAsmPtr.b, iSkip.i	; [ZC-CSAsmPtr] real tokens since the statement began; a "*" after its asm instruction

	While iPos <= iLen
		iC		= Asc(Mid(sLine, iPos, 1))
		iN		= 0
		iStart	= iPos

		If iPos < iLen
			iN = Asc(Mid(sLine, iPos + 1, 1))
		EndIf

		; was the last real token something a "*" or "%" after it would multiply / divide?
		bOperand = Bool(iPrevKind = #ZC_CS_Number Or iPrevKind = #ZC_CS_String Or sPrev = ")" Or sPrev = "]")

		If iPrevKind = #ZC_CS_Ident And FindString(#ZC_CS_Keywords$, "|" + LCase(sPrev) + "|") = 0
			bOperand = #True

			; [ZC-CSKeyType] "Read.l *p\x": a keyword with a type - the "*" after it starts a pointer name, it doesn't
			; multiply (it became "Read.l * p\x", the name left as it was - a syntax error, ColorSchemes.pb)
			If sPrev2 = "." And FindString(#ZC_CS_Keywords$, "|" + LCase(sPrev3) + "|")
				bOperand = #False
			EndIf

		EndIf

		; [ZC-CSAsmPtr] "mov *mem, rax" (an EnableASM line): the instruction is the statement's first word, so the "*" after it
		; starts a pointer name (it became "mov * mem, rax", the name not renamed - a syntax error)
		bAsmPtr = Bool(iPrevKind = #ZC_CS_Ident And iReal = 1 And bZC_CS_AsmOp(LCase(sPrev)))

		If bAsmPtr
			bOperand = #False
		EndIf

		If iC = ';'
			iPos	= iLen + 1
			iKind	= #ZC_CS_Comment
		ElseIf iC = '"'
			iPos + 1

			While iPos <= iLen And Mid(sLine, iPos, 1) <> #DQUOTE$
				iPos + 1
			Wend

			iPos + 1
			iKind = #ZC_CS_String
		ElseIf iC = '~' And iN = '"'			; escaped string: \" does not end it
			iPos + 2

			While iPos <= iLen
				sChar = Mid(sLine, iPos, 1)

				If sChar = "\"
					iPos + 2
					Continue
				ElseIf sChar = #DQUOTE$
					Break
				EndIf

				iPos + 1
			Wend

			iPos + 1
			iKind = #ZC_CS_String
		ElseIf iC = 39							; 'a' character constant
			iPos + 1

			While iPos <= iLen And Asc(Mid(sLine, iPos, 1)) <> 39
				iPos + 1
			Wend

			iPos + 1
			iKind = #ZC_CS_String
		ElseIf iC = ' ' Or iC = 9
			While iPos <= iLen And (Mid(sLine, iPos, 1) = " " Or Mid(sLine, iPos, 1) = #TAB$)
				iPos + 1
			Wend

			iKind = #ZC_CS_Space
		ElseIf bZC_CS_IdStart(iC)
			While iPos <= iLen And bZC_CS_IdChar(Asc(Mid(sLine, iPos, 1)))
				iPos + 1
			Wend

			If iPos <= iLen And Mid(sLine, iPos, 1) = "$"
				iPos + 1
			EndIf

			iKind = #ZC_CS_Ident
		ElseIf iC = '#' And bZC_CS_IdStart(iN)	; a constant - never renamed
			iPos + 1

			While iPos <= iLen And bZC_CS_IdChar(Asc(Mid(sLine, iPos, 1)))
				iPos + 1
			Wend

			If iPos <= iLen And Mid(sLine, iPos, 1) = "$"
				iPos + 1
			EndIf

			iKind = #ZC_CS_Other
		ElseIf iC >= '0' And iC <= '9'
			While iPos <= iLen And (bZC_CS_IdChar(Asc(Mid(sLine, iPos, 1))) Or Mid(sLine, iPos, 1) = ".")
				iPos + 1
			Wend

			iKind = #ZC_CS_Number
		ElseIf iC = '$' And bZC_CS_HexChar(iN)	; $FF
			iPos + 1

			While iPos <= iLen And bZC_CS_HexChar(Asc(Mid(sLine, iPos, 1)))
				iPos + 1
			Wend

			iKind = #ZC_CS_Number
		ElseIf iC = '%' And (iN = '0' Or iN = '1') And bOperand = #False	; %1010
			iPos + 1

			While iPos <= iLen And (Mid(sLine, iPos, 1) = "0" Or Mid(sLine, iPos, 1) = "1")
				iPos + 1
			Wend

			iKind = #ZC_CS_Number
		ElseIf iC = '*' And bAsmPtr And bZC_CS_IdStart(iN) = #False		; [ZC-CSAsmPtr] "mov * mem" - spaced apart by an older
			iSkip = iPos + 1													; styling: the blanks go and it is one name again

			While iSkip <= iLen And (Mid(sLine, iSkip, 1) = " " Or Mid(sLine, iSkip, 1) = #TAB$)
				iSkip + 1
			Wend

			If iSkip <= iLen And bZC_CS_IdStart(Asc(Mid(sLine, iSkip, 1)))
				sLine	= Left(sLine, iPos) + Mid(sLine, iSkip)		; (the blanks taken out of the line)
				iLen	= Len(sLine)
				iPos + 1

				While iPos <= iLen And bZC_CS_IdChar(Asc(Mid(sLine, iPos, 1)))
					iPos + 1
				Wend

				iKind = #ZC_CS_Ident
			Else
				iPos + 1
				iKind = #ZC_CS_Other
			EndIf

		ElseIf iC = '*' And bZC_CS_IdStart(iN) And bOperand = #False	; a pointer name *Item (not a multiply)
			iPos + 1

			While iPos <= iLen And bZC_CS_IdChar(Asc(Mid(sLine, iPos, 1)))
				iPos + 1
			Wend

			iKind = #ZC_CS_Ident
		ElseIf iC = ':' And iN = ':'
			iPos + 2
			iKind = #ZC_CS_Other
		Else
			iPos + 1
			iKind = #ZC_CS_Other
		EndIf

		AddElement(lTok())
		lTok()\sText = Mid(sLine, iStart, iPos - iStart)
		lTok()\iKind = iKind

		If iKind <> #ZC_CS_Space And iKind <> #ZC_CS_Comment
			sPrev3		= sPrev2					; [ZC-CSKeyType]

			If lTok()\sText = ":"		; [ZC-CSAsmPtr] a new statement starts after a colon
				iReal = 0
			Else
				iReal + 1
			EndIf

			sPrev2		= sPrev
			sPrev		= lTok()\sText
			iPrevKind	= iKind
		EndIf

	Wend

	; what each name is: a type after ".", a field after "\", a module name / member next to "::"
	sPrev = ""

	ForEach lTok()

		If lTok()\iKind = #ZC_CS_Ident

			Select sPrev
				Case "."	: lTok()\iCtx = #ZC_CS_Type
				Case "\"	: lTok()\iCtx = #ZC_CS_Field
				Case "::"	: lTok()\iCtx = #ZC_CS_Module
			EndSelect

			If NextElement(lTok())

				If lTok()\sText = "::"
					PreviousElement(lTok())
					lTok()\iCtx = #ZC_CS_Module
				Else
					PreviousElement(lTok())
				EndIf

			EndIf

		EndIf

		sPrev = lTok()\sText
	Next

EndProcedure

; the next token from i on that isn't a space (-1 = none before iEnd)
Procedure.i iZC_CS_Next(Array aT.ZC_CSTok(1), i.i, iEnd.i)

	While i < iEnd

		If aT(i)\iKind <> #ZC_CS_Space And aT(i)\iKind <> #ZC_CS_Comment
			ProcedureReturn i
		EndIf

		i + 1
	Wend

	ProcedureReturn -1
EndProcedure


; --------------------------------------------------------------------------------------------
; Reading the declarations (pass 1)
; --------------------------------------------------------------------------------------------

Procedure ZC_CS_AddVar(sScope.s, sName.s, sType.s, iKind.i, bGlobal.i, iLine.i, iTok.i)
	Protected sKey.s = sScope + "|" + LCase(sName)

	; [ZC-CSParenKey] an array / list / map is another name from a plain variable (PureBasic keeps them apart):
	; NewList Img() and img.s in one procedure - both were one entry, so img.s became liImg (a string in a list name)
	If iKind >= 1 And iKind <= 3
		sKey + "()"
	EndIf

	If FindString(#ZC_CS_Keywords$, "|" + LCase(LTrim(sName, "*")) + "|")		; [ZC-CSKeyVar] a keyword is never a variable
		ProcedureReturn
	EndIf

	ZCCSDeclPos(Str(iLine) + ":" + Str(iTok)) = sKey

	If bZCCSBare And FindMapElement(ZCCSVars(), sKey) = 0	; [ZC-CSReDim] first seen in a bare Dim / NewList / NewMap in a procedure
		ZCCSBareDim(sKey) = 1							; (not after a Protected / Static of it: that local is real)
	EndIf

	If FindMapElement(ZCCSVars(), sKey) = 0
		AddMapElement(ZCCSVars(), sKey)
		ZCCSVars()\sName	= sName
		ZCCSVars()\sType	= sType
		ZCCSVars()\iKind	= iKind
		ZCCSVars()\bGlobal	= bGlobal
		ZCCSVars()\sScope	= sScope
		ZCCSVars()\iLine	= iLine
	Else

		If bGlobal
			ZCCSVars()\bGlobal = #True
		EndIf

		If ZCCSVars()\sType = "" And sType <> ""
			ZCCSVars()\sType = sType
		EndIf

		If ZCCSVars()\iKind = 0 And iKind <> 0
			ZCCSVars()\iKind = iKind
		EndIf

	EndIf

EndProcedure

; a list of names from i to iEnd: [List|Map|Array] [*]name[.type][{n}][(...)][= ...], ...
Procedure ZC_CS_ParseDeclList(Array aT.ZC_CSTok(1), i.i, iEnd.i, sScope.s, bGlobal.i, sDefType.s, iKindSet.i, iLine.i)
	Protected iKind.i, iName.i, j.i, sType.s, iDepth.i, sWord.s

	Repeat
		i = iZC_CS_Next(aT(), i, iEnd)

		If i < 0
			Break
		EndIf

		iKind = iKindSet

		If aT(i)\iKind = #ZC_CS_Ident
			sWord = LCase(aT(i)\sText)

			; [ZC-CSKeyVar] "Protected NewList a(), NewList b()": the second NewList / NewMap / Dim starts its own item (it was
			; taken as a list named NewList - renamed liNewList on every NewList line of the project)
			If (sWord = "newlist" Or sWord = "newmap" Or sWord = "dim") And iZC_CS_Next(aT(), i + 1, iEnd) >= 0

				Select sWord
					Case "dim"		: iKind = 1
					Case "newlist"	: iKind = 2
					Case "newmap"	: iKind = 3
				EndSelect

				i = iZC_CS_Next(aT(), i + 1, iEnd)
			ElseIf (sWord = "list" Or sWord = "map" Or sWord = "array") And iZC_CS_Next(aT(), i + 1, iEnd) >= 0	; procedure parameters

				Select sWord
					Case "array"	: iKind = 1
					Case "list"		: iKind = 2
					Case "map"		: iKind = 3
				EndSelect

				i = iZC_CS_Next(aT(), i + 1, iEnd)
			EndIf

		EndIf

		If aT(i)\iKind = #ZC_CS_Ident And aT(i)\iCtx = #ZC_CS_Plain
			iName	= i
			sType	= ""
			j		= i + 1

			If j + 1 < iEnd And aT(j)\sText = "." And aT(j + 1)\iKind = #ZC_CS_Ident
				sType	= LCase(aT(j + 1)\sText)
				j		+ 2

				If j < iEnd And aT(j)\sText = "{"		; s{10}

					While j < iEnd And aT(j)\sText <> "}"
						sType + aT(j)\sText
						j + 1
					Wend

					sType + "}"
				EndIf

			EndIf

			If sType = "" And Right(aT(iName)\sText, 1) <> "$"
				sType = sDefType
			EndIf

			ZC_CS_AddVar(sScope, aT(iName)\sText, sType, iKind, bGlobal, iLine, iName)
		EndIf

		; on to the next "," at the top level
		iDepth = 0

		While i < iEnd

			Select aT(i)\sText
				Case "(", "["	: iDepth + 1
				Case ")", "]"	: iDepth - 1
				Case ","

					If iDepth <= 0
						Break
					EndIf

			EndSelect

			i + 1
		Wend

		If i >= iEnd
			Break
		EndIf

		i + 1
	ForEver

EndProcedure

; Global / Protected / Static / Threaded / Define [.type] [Dim | NewList | NewMap] list
Procedure ZC_CS_ParseKeyword(Array aT.ZC_CSTok(1), i.i, iEnd.i, sScope.s, bGlobal.i, iLine.i)
	Protected sDefType.s, j.i = i + 1, k.i, sWord.s

	If j + 1 < iEnd And aT(j)\sText = "." And aT(j + 1)\iKind = #ZC_CS_Ident	; Define.s a, b
		sDefType	= LCase(aT(j + 1)\sText)
		j			+ 2
	EndIf

	k = iZC_CS_Next(aT(), j, iEnd)

	If k < 0
		ProcedureReturn
	EndIf

	sWord = LCase(aT(k)\sText)

	Select sWord
		Case "dim"		: ZC_CS_ParseDeclList(aT(), k + 1, iEnd, sScope, bGlobal, sDefType, 1, iLine)
		Case "newlist"	: ZC_CS_ParseDeclList(aT(), k + 1, iEnd, sScope, bGlobal, sDefType, 2, iLine)
		Case "newmap"	: ZC_CS_ParseDeclList(aT(), k + 1, iEnd, sScope, bGlobal, sDefType, 3, iLine)
		Default			: ZC_CS_ParseDeclList(aT(), k, iEnd, sScope, bGlobal, sDefType, 0, iLine)
	EndSelect

EndProcedure

; which variable a name means at this place ("" = none we know)
Procedure.s sZC_CS_KeyFor(sProc.s, sLow.s)

	If sProc <> ""

		If FindMapElement(ZCCSVars(), sProc + "|" + sLow)
			ProcedureReturn sProc + "|" + sLow
		EndIf

		If FindMapElement(ZCCSShared(), sProc + "|" + RemoveString(sLow, "()")) And FindMapElement(ZCCSVars(), "|" + sLow)	; [ZC-CSParenKey] Shared names have no ()
			ProcedureReturn "|" + sLow
		EndIf

		If FindMapElement(ZCCSVars(), "|" + sLow) And ZCCSVars()\bGlobal
			ProcedureReturn "|" + sLow
		EndIf

		ProcedureReturn ""
	EndIf

	If FindMapElement(ZCCSVars(), "|" + sLow)
		ProcedureReturn "|" + sLow
	EndIf

	ProcedureReturn ""
EndProcedure

; [ZC-CSPBType] added - every plain name inside SizeOf() / OffsetOf() / ClearStructure() / InitializeStructure() /
; ResetStructure() / CopyStructure() / Defined() goes into ZCCSTypeUses(): there it can be a type, so a variable
; that shares PureBasic's type name (Folder, Point ...) is only left alone when the file really uses it like that
; [ZC-CSLocal] + every plain name used in each procedure (its header line too) goes into ZCCSProcIdents("proc|name"):
; a local's new name only clashes with a name in its own procedure
Procedure ZC_CS_CollectTypeUses()
	Protected iCount.i, i.i, j.i, iDepth.i, sLow.s
	Protected Dim aT.ZC_CSTok(0)

	ForEach ZCCSLines()
		iCount = ListSize(ZCCSLines()\lTok())

		If iCount = 0
			Continue
		EndIf

		ReDim aT(iCount - 1)
		i = 0

		ForEach ZCCSLines()\lTok()
			aT(i)	= ZCCSLines()\lTok()
			i		+ 1
		Next

		For i = 0 To iCount - 1

			If aT(i)\iKind <> #ZC_CS_Ident Or aT(i)\iCtx <> #ZC_CS_Plain
				Continue
			EndIf

			sLow = LCase(aT(i)\sText)

			If ZCCSLines()\sProc <> ""							; [ZC-CSLocal]
				ZCCSProcIdents(ZCCSLines()\sProc + "|" + sLow) = 1
			EndIf

			If FindString("|sizeof|offsetof|clearstructure|initializestructure|resetstructure|copystructure|defined|", "|" + sLow + "|") = 0
				Continue
			EndIf

			j = iZC_CS_Next(aT(), i + 1, iCount)

			If j < 0 Or aT(j)\sText <> "("
				Continue
			EndIf

			iDepth = 1
			j + 1

			While j < iCount And iDepth > 0

				Select aT(j)\sText
					Case "(", "["
						iDepth + 1
					Case ")", "]"
						iDepth - 1
					Default

						If iDepth = 1 And aT(j)\iKind = #ZC_CS_Ident And aT(j)\iCtx = #ZC_CS_Plain
							ZCCSTypeUses(LCase(aT(j)\sText)) = 1
						EndIf

				EndSelect

				j + 1
			Wend

		Next

	Next

	FreeArray(aT())
EndProcedure

; every line: its procedure, its mode, and the declarations in it
Procedure ZC_CS_Pass1()
	Protected sProcNow.s, iBlock.i, sBlockEnd.s, iLine.i, n.i, i.i, iA.i, iB.i, sWord.s, j.i, sName.s, sRet.s
	Protected iFileNow.i					; [ZC-CSProject]
	Protected k.i							; [ZC-CSMacro]
	Protected iMacDepth.i, bMacDone.b		; [ZC-CSLocal] the Macro's parameter brackets
	Protected iMore.i, iMoreDepth.i, iMoreKind.i, bMoreGlobal.b, sMoreScope.s, sMoreType.s, sMoreLast.s	; [ZC-CSAudit] a declaration that goes on on the next line: 1 = a procedure's parameters, 2 = Protected ...
	Protected Dim aT.ZC_CSTok(0)

	ForEach ZCCSLines()
		iLine	= ListIndex(ZCCSLines())

		If iLine & 63 = 0		; [ZC-CSProgress] 5 - 45 %: reading the declarations
			ZC_CS_Prog(5 + iLine * 40 / ListSize(ZCCSLines()))
		EndIf

		If ZCCSLines()\iFile <> iFileNow		; [ZC-CSProject] a new file: no procedure or block goes on into it
			iFileNow	= ZCCSLines()\iFile
			sProcNow	= ""
			iBlock		= #False
			iMore		= 0		; [ZC-CSAudit]
		EndIf

		n		= ListSize(ZCCSLines()\lTok())
		ReDim aT(n)
		i		= 0

		ForEach ZCCSLines()\lTok()
			aT(i) = ZCCSLines()\lTok()

			If aT(i)\iKind = #ZC_CS_Ident And aT(i)\iCtx = #ZC_CS_Plain
				ZCCSIdents(LCase(aT(i)\sText)) + 1
			EndIf

			i + 1
		Next

		; [ZC-CSAsm] an inline assembly line ("!mov [p.v_IsThemed], rax") names variables as v_Name / p.v_Name /
		; p.p_Name: those keep their names (the ! text is left as it is - WindowsExtensions.pb didn't assemble)
		k = iZC_CS_Next(aT(), 0, n)

		If k >= 0 And aT(k)\sText = "!"
			For k = k + 1 To n - 1

				If aT(k)\iKind = #ZC_CS_Ident And Len(aT(k)\sText) > 2 And (LCase(Left(aT(k)\sText, 2)) = "v_" Or LCase(Left(aT(k)\sText, 2)) = "p_")
					ZCCSAsmNames(LCase(Mid(aT(k)\sText, 3))) = 1
					ZCCSAsmNames(sProcNow + "|" + LCase(Mid(aT(k)\sText, 3))) = 1	; [ZC-CSAsmLocal] and in which procedure
				EndIf

			Next

			ZCCSLines()\sProc	= sProcNow
			ZCCSLines()\iMode	= 2				; nothing on it renamed or respaced
			Continue
		EndIf

		ZCCSLines()\sProc = sProcNow

		; inside a Structure / Interface ... block: left alone until its end
		If iBlock
			ZCCSLines()\iMode = 2

			If sBlockEnd = "endmacro"				; [ZC-CSMacro] the names a Macro uses
				For k = 0 To n - 1

					; [ZC-CSLocal] changed - not its own parameters: they are only names inside it (Macro M(Value) kept every Value)
					If aT(k)\iKind = #ZC_CS_Ident And aT(k)\iCtx = #ZC_CS_Plain And FindMapElement(ZCCSMacroParams(), LCase(aT(k)\sText)) = 0
						ZCCSMacroNames(LCase(aT(k)\sText)) = 1
					EndIf

				Next
			EndIf

			If sBlockEnd = "enddeclaremodule"		; [ZC-CSModPub] the names a module makes public (Declare, Global ...)
				For k = 0 To n - 1

					If aT(k)\iKind = #ZC_CS_Ident And aT(k)\iCtx = #ZC_CS_Plain
						ZCCSPublicNames(LCase(aT(k)\sText)) = 1
					EndIf

				Next

				; [ZC-CSModProto] a Prototype / Structure / Interface made public here is a type like any other: a
				; variable of a Prototype type is called like a procedure (pGetText(...)), so it keeps its name
				; (ZC_FlowChart.pb: its Global was renamed, its calls weren't)
				i = iZC_CS_Next(aT(), 0, n)

				If i >= 0
					sWord = LCase(aT(i)\sText)

					If sWord = "prototype" Or sWord = "prototypec" Or sWord = "structure" Or sWord = "interface"
						j = iZC_CS_Next(aT(), i + 1, n)

						If j >= 0 And aT(j)\sText = "."		; Prototype.i Name(...)
							j = iZC_CS_Next(aT(), j + 2, n)
						EndIf

						If j >= 0 And aT(j)\iKind = #ZC_CS_Ident
							ZCCSTypeNames(LCase(aT(j)\sText)) = 1

							If sWord <> "structure"
								ZCCSSkipType(LCase(aT(j)\sText)) = 1
							EndIf

						EndIf

					EndIf

				EndIf
			EndIf

			If sBlockEnd = "enddatasection"			; [ZC-CSData] the names a DataSection uses (Data.i @Proc(): a table of procedures)
				For k = 0 To n - 1

					If aT(k)\iKind = #ZC_CS_Ident And aT(k)\iCtx = #ZC_CS_Plain
						ZCCSDataNames(LCase(aT(k)\sText)) = 1
					EndIf

				Next
			EndIf

			i = iZC_CS_Next(aT(), 0, n)

			If i >= 0 And LCase(aT(i)\sText) = sBlockEnd
				iBlock = #False
			EndIf

			Continue
		EndIf

		; each statement of the line (split at ":")
		iA = 0

		; [ZC-CSAudit] added 10/12/2026 - the line above ended with a comma in the middle of a procedure's parameters, or of a
		; Protected / Global ... list: this one goes on with it (the first parameters weren't read at all)
		If iMore

			If iZC_CS_Next(aT(), 0, n) < 0 Or aT(iZC_CS_Next(aT(), 0, n))\iKind = #ZC_CS_Comment		; a blank or comment line
				Continue
			EndIf

			iB = 0

			While iB < n

				If aT(iB)\iKind = #ZC_CS_Other

					If aT(iB)\sText = "(" Or aT(iB)\sText = "["
						iMoreDepth + 1
					ElseIf aT(iB)\sText = ")" Or aT(iB)\sText = "]"
						iMoreDepth - 1

						If iMore = 1 And iMoreDepth = 0
							Break
						EndIf

					ElseIf aT(iB)\sText = ":"
						Break
					EndIf

				EndIf

				iB + 1
			Wend

			ZC_CS_ParseDeclList(aT(), 0, iB, sMoreScope, bMoreGlobal, sMoreType, iMoreKind, iLine)

			If iMore = 1

				If iMoreDepth <= 0
					iMore = 0
				EndIf

			Else
				sMoreLast = ""

				For k = 0 To iB - 1

					If aT(k)\iKind <> #ZC_CS_Space And aT(k)\iKind <> #ZC_CS_Comment
						sMoreLast = aT(k)\sText
					EndIf

				Next

				If sMoreLast <> ","
					iMore = 0
				EndIf

			EndIf

			iA = iB + 1
		EndIf

		While iA < n
			iB = iA

			While iB < n And Not (aT(iB)\iKind = #ZC_CS_Other And aT(iB)\sText = ":")
				iB + 1
			Wend

			i = iZC_CS_Next(aT(), iA, iB)

			If i >= 0 And aT(i)\iKind = #ZC_CS_Ident And aT(i)\iCtx = #ZC_CS_Plain
				sWord = LCase(aT(i)\sText)

				; [ZC-CSRuntime] "Runtime Procedure / Global / Enumeration ...": its names are found by name at run time
				; (Dialog XML events, GetRuntimeInteger() ...) so they keep them; the rest of the line is read as usual
				; (a Runtime Procedure's body was taken as main code before)
				If sWord = "runtime"
					j = iZC_CS_Next(aT(), i + 1, iB)

					If j >= 0
						For k = j To iB - 1

							If aT(k)\iKind = #ZC_CS_Ident And aT(k)\iCtx = #ZC_CS_Plain
								ZCCSRuntimeNames(LCase(aT(k)\sText)) = 1
							EndIf

						Next

						i		= j
						sWord	= LCase(aT(i)\sText)
					EndIf

				EndIf

				Select sWord
					Case "structure", "interface", "enumeration", "enumerationbinary", "datasection", "import", "importc", "declaremodule", "macro"

						Select sWord
							Case "enumerationbinary"	: sBlockEnd = "endenumeration"
							Case "importc"				: sBlockEnd = "endimport"
							Default						: sBlockEnd = "end" + sWord
						EndSelect

						If sWord = "interface"
							j = iZC_CS_Next(aT(), i + 1, iB)

							If j >= 0
								ZCCSSkipType(LCase(aT(j)\sText)) = 1
							EndIf

						EndIf

						If sWord = "structure" Or sWord = "interface"		; [ZC-CSTypeName] its name: never given to a variable / procedure
							j = iZC_CS_Next(aT(), i + 1, iB)

							If j >= 0
								ZCCSTypeNames(LCase(aT(j)\sText)) = 1
							EndIf

						EndIf

						iBlock				= #True
						ZCCSLines()\iMode	= 2

						If sWord = "macro"					; [ZC-CSMacro] its first line (or all of it, on one line)
							; [ZC-CSLocal] changed - the names in its ( ) are its parameters: noted, not kept
							ClearMap(ZCCSMacroParams())
							iMacDepth	= 0
							bMacDone	= #False

							For k = i + 1 To n - 1

								If bMacDone = #False And aT(k)\sText = "("
									iMacDepth + 1
									Continue
								ElseIf bMacDone = #False And iMacDepth > 0 And aT(k)\sText = ")"
									iMacDepth - 1

									If iMacDepth = 0
										bMacDone = #True
									EndIf

									Continue
								EndIf

								If aT(k)\iKind = #ZC_CS_Ident And aT(k)\iCtx = #ZC_CS_Plain

									If iMacDepth > 0 And bMacDone = #False
										ZCCSMacroParams(LCase(aT(k)\sText)) = 1
									ElseIf FindMapElement(ZCCSMacroParams(), LCase(aT(k)\sText)) = 0
										ZCCSMacroNames(LCase(aT(k)\sText)) = 1
									EndIf

								EndIf

							Next
						EndIf

						; the whole block on one line (Macro X : ... : EndMacro): nothing more to skip
						For j = i + 1 To n - 1

							If aT(j)\iKind = #ZC_CS_Ident And LCase(aT(j)\sText) = sBlockEnd
								iBlock = #False
								Break
							EndIf

						Next

						Break

					Case "procedure", "procedurec", "proceduredll", "procedurecdll"
						sRet	= ""
						j		= i + 1

						If j + 1 < iB And aT(j)\sText = "."
							sRet	= LCase(aT(j + 1)\sText)
							j		+ 2
						EndIf

						j = iZC_CS_Next(aT(), j, iB)

						If j >= 0 And aT(j)\iKind = #ZC_CS_Ident
							sName				= aT(j)\sText
							sProcNow			= LCase(sName)
							ZCCSLines()\sProc	= sProcNow

							If FindMapElement(ZCCSProcs(), sProcNow) = 0
								AddMapElement(ZCCSProcs(), sProcNow)
								ZCCSProcs()\sName	= sName
								ZCCSProcs()\sRet	= sRet
								ZCCSProcs()\iLine	= iLine
							EndIf

							; the parameters, up to the closing ")"
							j = iZC_CS_Next(aT(), j + 1, iB)

							If j >= 0 And aT(j)\sText = "("
								iA			= j + 1
								iMoreDepth	= 1		; [ZC-CSAudit] the ) that closes them (was the last one on the line)
								j			= iA

								While j < iB

									If aT(j)\iKind = #ZC_CS_Other

										If aT(j)\sText = "(" Or aT(j)\sText = "["
											iMoreDepth + 1
										ElseIf aT(j)\sText = ")" Or aT(j)\sText = "]"
											iMoreDepth - 1

											If iMoreDepth = 0
												Break
											EndIf

										EndIf

									EndIf

									j + 1
								Wend

								If iMoreDepth > 0	; [ZC-CSAudit] not closed here: they go on on the next line
									iMore		= 1
									sMoreScope	= sProcNow
									bMoreGlobal	= #False
									sMoreType	= ""
									iMoreKind	= 0
								EndIf

								ZC_CS_ParseDeclList(aT(), iA, j, sProcNow, #False, "", 0, iLine)
							EndIf

						EndIf

					Case "endprocedure"
						sProcNow = ""

					Case "declare", "declarec", "declaredll", "declarecdll"
						ZCCSLines()\iMode = 1

					Case "prototype", "prototypec"
						j = i + 1

						If j + 1 < iB And aT(j)\sText = "."
							j + 2
						EndIf

						j = iZC_CS_Next(aT(), j, iB)

						If j >= 0
							ZCCSSkipType(LCase(aT(j)\sText)) = 1
							ZCCSTypeNames(LCase(aT(j)\sText)) = 1		; [ZC-CSTypeName]
						EndIf

						ZCCSLines()\iMode = 1

					Case "global", "threaded"
						ZC_CS_ParseKeyword(aT(), i, iB, "", #True, iLine)
						sMoreScope	= ""		; [ZC-CSAudit]
						bMoreGlobal	= #True
						iMore		= -1

					Case "protected", "static", "define"
						ZC_CS_ParseKeyword(aT(), i, iB, sProcNow, #False, iLine)
						sMoreScope	= sProcNow	; [ZC-CSAudit]
						bMoreGlobal	= #False
						iMore		= -1

					Case "shared"
						j = i + 1

						Repeat
							j = iZC_CS_Next(aT(), j, iB)

							If j < 0
								Break
							EndIf

							If aT(j)\iKind = #ZC_CS_Ident And aT(j)\iCtx = #ZC_CS_Plain
								ZCCSShared(sProcNow + "|" + LCase(aT(j)\sText)) = 1
							EndIf

							j + 1
						ForEver

					Case "dim"
						bZCCSBare = Bool(sProcNow <> "")		; [ZC-CSReDim]
						ZC_CS_ParseDeclList(aT(), i + 1, iB, sProcNow, #False, "", 1, iLine)
						bZCCSBare = #False

					Case "newlist"
						bZCCSBare = Bool(sProcNow <> "")		; [ZC-CSReDim]
						ZC_CS_ParseDeclList(aT(), i + 1, iB, sProcNow, #False, "", 2, iLine)
						bZCCSBare = #False

					Case "newmap"
						bZCCSBare = Bool(sProcNow <> "")		; [ZC-CSReDim]
						ZC_CS_ParseDeclList(aT(), i + 1, iB, sProcNow, #False, "", 3, iLine)
						bZCCSBare = #False

					Default
						; a typed first use:  x.i = 0  (only when the name isn't known here yet)
						If FindString(#ZC_CS_Keywords$, "|" + sWord + "|") = 0 And i + 2 < iB And aT(i + 1)\sText = "." And aT(i + 2)\iKind = #ZC_CS_Ident

							If sZC_CS_KeyFor(sProcNow, sWord) = ""
								j = iZC_CS_Next(aT(), i + 3, iB)

								If j >= 0 And aT(j)\sText = "="
									ZC_CS_ParseDeclList(aT(), i, j, sProcNow, #False, "", 0, iLine)
								EndIf

							EndIf

						EndIf

				EndSelect

			EndIf

			; [ZC-CSAudit] does that Global / Protected ... go on on the next line?
			If iMore = -1
				iMore		= 0
				iMoreDepth	= 0
				iMoreKind	= 0
				sMoreType	= ""
				sMoreLast	= ""

				For k = i To iB - 1

					If aT(k)\iKind <> #ZC_CS_Space And aT(k)\iKind <> #ZC_CS_Comment
						sMoreLast = aT(k)\sText
					EndIf

				Next

				If sMoreLast = ","
					iMore = 2
					k = i + 1

					If k + 1 < iB And aT(k)\sText = "." And aT(k + 1)\iKind = #ZC_CS_Ident		; Protected.s a,
						sMoreType	= LCase(aT(k + 1)\sText)
						k			+ 2
					EndIf

					k = iZC_CS_Next(aT(), k, iB)

					If k >= 0

						Select LCase(aT(k)\sText)
							Case "dim"		: iMoreKind = 1
							Case "newlist"	: iMoreKind = 2
							Case "newmap"	: iMoreKind = 3
						EndSelect

					EndIf

				EndIf

			EndIf

			iA = iB + 1
		Wend

	Next

	FreeArray(aT())
	ZC_CS_CollectTypeUses()				; [ZC-CSPBType] the names used where a type can go
EndProcedure


; --------------------------------------------------------------------------------------------
; The new names
; --------------------------------------------------------------------------------------------

; does sBase start with sPrefix followed by a capital (or a digit)?
Procedure.b bZC_CS_HasPrefix(sBase.s, sPrefix.s)	; [ZC-RetType] .b - a yes/no answer, to match the b prefix (was .i)
	Protected sNext.s

	If sPrefix = "" Or Len(sBase) <= Len(sPrefix) Or Left(sBase, Len(sPrefix)) <> sPrefix
		ProcedureReturn #False
	EndIf

	sNext = Mid(sBase, Len(sPrefix) + 1, 1)
	ProcedureReturn Bool((sNext >= "A" And sNext <= "Z") Or (sNext >= "0" And sNext <= "9"))
EndProcedure

; my_count -> myCount
Procedure.s sZC_CS_JoinWords(sBase.s)
	Protected sOut.s, iPos.i, bUp.i, sChar.s

	For iPos = 1 To Len(sBase)
		sChar = Mid(sBase, iPos, 1)

		If sChar = "_"
			bUp = Bool(sOut <> "")		; a leading "_" is just dropped
		ElseIf bUp
			sOut	+ UCase(sChar)
			bUp		= #False
		Else
			sOut + sChar
		EndIf

	Next

	If sOut = ""
		ProcedureReturn sBase
	EndIf

	ProcedureReturn sOut
EndProcedure

; prefix + camelCase, or "" when the name is right already. sPrefix = "" = not handled.
Procedure.s sZC_CS_Restyle(sBase.s, sPrefix.s)
	Protected sKnown.s, iIdx.i, sP.s

	If sPrefix = "" Or sBase = ""
		ProcedureReturn ""
	EndIf

	If bZC_CS_HasPrefix(sBase, sPrefix) And (stZCCS\bUnderscore = #False Or FindString(sBase, "_") = 0)
		ProcedureReturn ""		; right already
	EndIf

	; a "b" (yes / no) name in an integer type is fine too: bDone.i, bIsOpen() returning .i
	If FindString(",i,l,q,w,", "," + sPrefix + ",") And bZC_CS_HasPrefix(sBase, "b") And (stZCCS\bUnderscore = #False Or FindString(sBase, "_") = 0)
		ProcedureReturn ""
	EndIf

	If stZCCS\bUnderscore And FindString(sBase, "_")
		sBase = sZC_CS_JoinWords(sBase)

		If bZC_CS_HasPrefix(sBase, sPrefix)
			ProcedureReturn sBase
		EndIf

	EndIf

	; [ZC-CSAltPfx] another spelling of the same kind's prefix (+ a capital) is swapped, not kept: llParams -> liParams
	; (was liLlParams), listFiles -> liFiles, mapNames -> mNames, arrItems -> aItems, ptrNode -> pNode, strName -> sName
	If stZCCS\bFixWrong
		sKnown = ""

		If sPrefix = stZCCS\sPfxList
			sKnown = "list,lst,ll"
		ElseIf sPrefix = stZCCS\sPfxMap
			sKnown = "map,mp"
		ElseIf sPrefix = stZCCS\sPfxArray
			sKnown = "arr,ary"
		ElseIf sPrefix = stZCCS\sPfxPtr
			sKnown = "ptr"
		ElseIf sPrefix = "s"
			sKnown = "str,sz"
		EndIf

		For iIdx = 1 To CountString(sKnown, ",") + 1
			sP = StringField(sKnown, iIdx, ",")

			If sP <> "" And sP <> sPrefix And bZC_CS_HasPrefix(sBase, sP) And Len(sBase) > Len(sP)
				ProcedureReturn sPrefix + UCase(Mid(sBase, Len(sP) + 1, 1)) + Mid(sBase, Len(sP) + 2)
			EndIf

		Next

	EndIf

	; a wrong prefix (another type's letter + a capital): take it off first, longest first
	If stZCCS\bFixWrong
		sKnown = stZCCS\sPfxList + "," + stZCCS\sPfxStruct + "," + stZCCS\sPfxMap + "," + stZCCS\sPfxArray + "," + stZCCS\sPfxPtr + ",b,a,c,w,u,l,i,q,f,d,s"

		For iIdx = 1 To CountString(sKnown, ",") + 1
			sP = StringField(sKnown, iIdx, ",")

			If sP <> "" And sP <> sPrefix And bZC_CS_HasPrefix(sBase, sP) And (Mid(sBase, Len(sP) + 1, 1) < "0" Or Mid(sBase, Len(sP) + 1, 1) > "9")	; [ZC-CSAudit] b1Name: no prefix
				sBase = Mid(sBase, Len(sP) + 1)
				Break
			EndIf

		Next

	EndIf

	ProcedureReturn sPrefix + UCase(Left(sBase, 1)) + Mid(sBase, 2)
EndProcedure

; the prefix a variable should have ("" = leave it, and why in *V\sWhy)
Procedure.s sZC_CS_PrefixFor(*V.ZC_CSVar, bPointer.i, bDollar.i)
	Protected sType.s = *V\sType

	Select *V\iKind
		Case 1 : If stZCCS\bArrays : ProcedureReturn stZCCS\sPfxArray : EndIf : ProcedureReturn ""
		Case 2 : If stZCCS\bLists  : ProcedureReturn stZCCS\sPfxList  : EndIf : ProcedureReturn ""
		Case 3 : If stZCCS\bMaps   : ProcedureReturn stZCCS\sPfxMap   : EndIf : ProcedureReturn ""
	EndSelect

	If bPointer
		If stZCCS\bPointers : ProcedureReturn stZCCS\sPfxPtr : EndIf
		ProcedureReturn ""
	EndIf

	If bDollar
		If stZCCS\bDollar : ProcedureReturn "s" : EndIf
		ProcedureReturn ""
	EndIf

	If stZCCS\bVars = #False
		ProcedureReturn ""
	EndIf

	If Left(sType, 2) = "s{"
		ProcedureReturn "s"
	ElseIf Len(sType) = 1 And FindString("bacwuliqfds", sType)
		ProcedureReturn sType
	ElseIf sType = ""

		If stZCCS\bUntyped
			ProcedureReturn "i"
		EndIf

		*V\sWhy = "no type"
		ProcedureReturn ""
	ElseIf FindMapElement(ZCCSSkipType(), sType)
		*V\sWhy = "a Prototype / Interface type"
		ProcedureReturn ""
	EndIf

	If stZCCS\bStructs
		ProcedureReturn stZCCS\sPfxStruct
	EndIf

	ProcedureReturn ""
EndProcedure

; [ZC-CSTypeName] a structure / interface / prototype name - the source's own or PureBasic's (sLow: lower case)
Procedure.b bZC_CS_IsTypeName(sLow.s)

	If FindMapElement(ZCCSTypeNames(), sLow)
		ProcedureReturn #True
	EndIf

	; [ZC-CSPBType] changed - one of PureBasic's types (Folder is a Windows shell interface, Point a structure) counts
	; only when this file uses the name where a type can go (SizeOf(Folder) ...): "Global Folder, File" kept Folder
	; while File became iFile. A variable of that name can be renamed safely otherwise.
	If FindMapElement(sZCPBNames(), sLow) And (sZCPBNames() = "s" Or sZCPBNames() = "i") And FindMapElement(ZCCSTypeUses(), sLow)
		ProcedureReturn #True
	EndIf

	ProcedureReturn #False
EndProcedure

; [ZC-CSGlobalPfx] added - a Global's new name: the scope prefix (g), then the type letter + camelCase (giFolder,
; gliFiles, gsName, *gpNode), or "" when it is right already. A lone g + capital (gFolder) or g_ (g_count) is taken
; off first, so it isn't doubled (giGFolder).
Procedure.s sZC_CS_GlobalName(sBase.s, sPrefix.s)
	Protected sG.s = stZCCS\sPfxGlobal, sCore.s = sBase, sRest.s

	; [ZC-CSAudit] added 10/12/2026 - right already but for its underscores: gsB2_Good -> gsB2Good (was gsGsB2Good)
	If stZCCS\bUnderscore And FindString(sCore, "_") And bZC_CS_HasPrefix(sZC_CS_JoinWords(sCore), sG + sPrefix)
		ProcedureReturn sZC_CS_JoinWords(sCore)
	EndIf

	If bZC_CS_HasPrefix(sCore, sG + sPrefix) And (stZCCS\bUnderscore = #False Or FindString(sCore, "_") = 0)
		ProcedureReturn ""		; right already: giCount
	EndIf

	; a "b" (yes / no) name in an integer type is fine too: gbDone.i
	If FindString(",i,l,q,w,", "," + sPrefix + ",") And bZC_CS_HasPrefix(sCore, sG + "b") And (stZCCS\bUnderscore = #False Or FindString(sCore, "_") = 0)
		ProcedureReturn ""
	EndIf

	If Left(sCore, Len(sG) + 1) = sG + "_" And Len(sCore) > Len(sG) + 1		; g_count -> count
		sCore = Mid(sCore, Len(sG) + 2)
	ElseIf bZC_CS_HasPrefix(sCore, sG)										; gFolder -> Folder
		sCore = Mid(sCore, Len(sG) + 1)
	EndIf

	sRest = sZC_CS_Restyle(sCore, sPrefix)

	If sRest = ""
		sRest = sCore			; the type letter is right already: iFile -> giFile
	EndIf

	ProcedureReturn sG + sRest
EndProcedure

; [ZC-CSKinds] added 10/12/2026 - a list's, array's or map's new name when its prefix ends in _ (ll_ / arr_ / mp_; a
; global's gll_ / garr_ / gmp_): liFiles -> ll_Files, sPaths -> ll_Paths, ll_Files as a Global -> gll_Files.
; "" = right already. The Linter asks for the same names (sZC_Rules_VarPrefix()).
Procedure.s sZC_CS_ContName(sBase.s, sPrefix.s, iKind.i, bGlobal.b)
	Protected sWant.s, sG.s = stZCCS\sPfxGlobal, sKnown.s, sP.s, sBare.s = sBase, iIdx.i, iPos.i, bDone.b

	sWant = sPrefix

	If bGlobal
		sWant = sG + sPrefix
	ElseIf sG <> "" And Len(sBase) > Len(sG + sPrefix) And Left(sBase, Len(sG + sPrefix)) = sG + sPrefix
		ProcedureReturn ""			; gll_Files is right wherever it is seen (its Global line may be in another file)
	EndIf

	If Len(sBase) > Len(sWant) And Left(sBase, Len(sWant)) = sWant
		ProcedureReturn ""
	EndIf

	Select iKind
		Case 1	: sKnown = "arr,ary,a"
		Case 2	: sKnown = "list,lst,ll,li"
		Default	: sKnown = "map,mp,m"
	EndSelect

	; an old kind prefix off, with or without g in front: ll_ / gll_ / li + a capital / gli + a capital ...

	For iIdx = 1 To CountString(sKnown, ",") + 1
		sP = StringField(sKnown, iIdx, ",")

		For iPos = 1 To 2

			If iPos = 2
				sP = "g" + sP
			EndIf

			If LCase(Left(sBare, Len(sP) + 1)) = sP + "_" And Len(sBare) > Len(sP) + 1
				sBare	= Mid(sBare, Len(sP) + 2)
				bDone	= #True
				Break 2
			ElseIf bZC_CS_HasPrefix(sBare, sP) And (Mid(sBare, Len(sP) + 1, 1) < "0" Or Mid(sBare, Len(sP) + 1, 1) > "9")	; [ZC-CSAudit] not a1_grid
				sBare	= Mid(sBare, Len(sP) + 1)
				bDone	= #True
				Break 2
			EndIf

		Next

	Next

	If bDone = #False

		If Left(sBare, 2) = "g_" And Len(sBare) > 2			; g_files -> files
			sBare = Mid(sBare, 3)
		ElseIf bZC_CS_HasPrefix(sBare, "g") And (Mid(sBare, 2, 1) < "0" Or Mid(sBare, 2, 1) > "9")	; gFiles -> Files [ZC-CSAudit] not g1_files
			sBare = Mid(sBare, 2)
		EndIf

	EndIf

	; a type letter off (with g, or alone): what it holds isn't part of the name - sPaths, gsPaths -> Paths

	For iIdx = 1 To 11
		sP = Mid("bilwqfdacus", iIdx, 1)

		If Mid(sBare, 2, 1) >= "0" And Mid(sBare, 2, 1) <= "9"	; [ZC-CSAudit] b1_names: "b1" is part of the name (was gll_1Names)
			Break
		EndIf

		If bZC_CS_HasPrefix(sBare, "g" + sP)
			sBare = Mid(sBare, 3)
			Break
		ElseIf bZC_CS_HasPrefix(sBare, sP)
			sBare = Mid(sBare, 2)
			Break
		EndIf

	Next

	If stZCCS\bUnderscore And FindString(sBare, "_")
		sBare = sZC_CS_JoinWords(sBare)
	EndIf

	ProcedureReturn sWant + UCase(Left(sBare, 1)) + Mid(sBare, 2)
EndProcedure

; [ZC-CSFreeName] added 10/12/2026 - the next name to try when one is taken: sURL -> sURL2 -> sURL3
Procedure.s sZC_CS_NextName(sName.s)
	Protected sDigits.s

	While Len(sName) > 1 And FindString("0123456789", Right(sName, 1))
		sDigits	= Right(sName, 1) + sDigits
		sName	= Left(sName, Len(sName) - 1)
	Wend

	If Val(sDigits) >= 2
		ProcedureReturn sName + Str(Val(sDigits) + 1)
	EndIf

	ProcedureReturn sName + "2"
EndProcedure

Procedure ZC_CS_MakeNames()
	Protected iTry.i					; [ZC-CSFreeName]
	Protected sBase.s, bPointer.i, bDollar.i, sPrefix.s, sNew.s, sLow.s, sOldLow.s
	Protected bScopeG.b				; [ZC-CSGlobalPfx] this name gets the Global prefix
	Protected bLocal.b				; [ZC-CSLocal] a procedure's own name (Protected / Static / parameter): only its procedure counts
	Protected sScopeKey.s			; [ZC-CSLocal] "procedure|name" (lower case)
	Protected NewMap mNew.s()		; [ZC-CSScopeNew] scope|new name (lower case) -> key of the one that took it there
	Protected NewMap mAny.i()		; [ZC-CSScopeNew] every new name taken, in any scope (lower case)

	; [ZC-Format] Format Code: no names change at all
	If gbZCCSFormatMode

		ForEach ZCCSVars()
			ZCCSVars()\sNew		= ""
			ZCCSVars()\sWhy		= ""
			ZCCSVars()\bAddType	= #False
			ZCCSVars()\bUse		= #True
		Next

		ForEach ZCCSProcs()
			ZCCSProcs()\sNew	= ""
			ZCCSProcs()\sWhy	= ""
			ZCCSProcs()\bUse	= #True
		Next

		FreeMap(mNew())
		FreeMap(mAny())
		ProcedureReturn
	EndIf

	ZC_PBN_Load()					; [ZC-PBNames] PureBasic's own names (once): none of them is given to a variable / procedure

	; [ZC-CSReDim] "Dim APIFunctions.x(n)" in a procedure, of a Global array, re-dims the Global - it isn't a new local:
	; the local was renamed, the Global wasn't (its new name was taken), so the other procedures' uses broke
	ForEach ZCCSBareDim()

		If FindMapElement(ZCCSVars(), "|" + StringField(MapKey(ZCCSBareDim()), 2, "|"))
			DeleteMapElement(ZCCSVars(), MapKey(ZCCSBareDim()))
		EndIf

	Next

	ForEach ZCCSVars()
		ZCCSVars()\sNew		= ""
		ZCCSVars()\sWhy		= ""
		ZCCSVars()\bAddType	= #False
		ZCCSVars()\bUse		= #True
		sBase				= ZCCSVars()\sName
		bPointer			= Bool(Left(sBase, 1) = "*")
		bDollar				= Bool(Right(sBase, 1) = "$")

		If bPointer
			sBase = Mid(sBase, 2)
		EndIf

		If bDollar
			sBase = Left(sBase, Len(sBase) - 1)
		EndIf

		If stZCCS\bKeepShort And Len(sBase) = 1
			Continue
		EndIf

		sPrefix = sZC_CS_PrefixFor(@ZCCSVars(), bPointer, bDollar)

		; [ZC-CSGlobalPfx] a Global / Threaded name (declared in the main code): g before the type letter. Which names
		; are Global comes from the styler's own reading, and in E-PBIde also from the IDE's parser ([ZC-CSIdeScope])
		bScopeG = #False

		If stZCCS\bGlobalPfx And stZCCS\sPfxGlobal <> "" And sPrefix <> "" And ZCCSVars()\sScope = ""

			If ZCCSVars()\bGlobal Or FindMapElement(ZCCSIdeGlobal(), LCase(ZCCSVars()\sName))
				bScopeG = #True
			EndIf

		EndIf

		If ZCCSVars()\iKind >= 1 And ZCCSVars()\iKind <= 3 And Right(sPrefix, 1) = "_"	; [ZC-CSKinds] a list, array or map: ll_ / arr_ / mp_
			sNew = sZC_CS_ContName(sBase, sPrefix, ZCCSVars()\iKind, bScopeG)
		ElseIf bScopeG
			sNew = sZC_CS_GlobalName(sBase, sPrefix)
		ElseIf stZCCS\bGlobalPfx And stZCCS\sPfxGlobal <> "" And sPrefix <> "" And bZC_CS_HasPrefix(sBase, stZCCS\sPfxGlobal + sPrefix)
			sNew = ""				; [ZC-CSGlobalKeep] giHeight is right already wherever it is seen (it became iGiHeight)
		Else
			sNew = sZC_CS_Restyle(sBase, sPrefix)
		EndIf

		If sNew = "" And bDollar And sPrefix <> ""
			sNew = sBase				; sName$ -> sName (the prefix was right already)
		EndIf

		If sNew = ""
			Continue
		EndIf

		If bPointer
			sNew = "*" + sNew
		EndIf

		If sNew = ZCCSVars()\sName
			Continue
		EndIf

		sLow	= LCase(sNew)
		sOldLow	= LCase(ZCCSVars()\sName)

		; [ZC-CSLocal] a local of a procedure? The IDE's parser says (#SCOPE_LOCAL = Protected / a parameter,
		; #SCOPE_STATIC); without it (the standalone tool) the styler's own reading: declared inside the procedure
		; and not Shared there
		sScopeKey	= ZCCSVars()\sScope + "|" + sOldLow
		bLocal		= Bool(ZCCSVars()\sScope <> "" And FindMapElement(ZCCSShared(), sScopeKey) = 0)

		If bLocal And FindMapElement(ZCCSIdeScope(), sScopeKey)

			If ZCCSIdeScope() <> #ZC_CS_ScopeLocal And ZCCSIdeScope() <> #ZC_CS_ScopeStatic And ZCCSIdeScope() <> #ZC_CS_ScopeUnknown
				bLocal = #False							; Shared / Global: the checks for the whole file apply
			EndIf

		EndIf

		; [ZC-CSFreeName] added 10/12/2026 - the new name is taken (URL and url$ both want sURL; PureBasic has it): the next free one,
		; sURL2 (it was left as it is, and the Linter then noted it)
		iTry = 0

		While iTry < 50

			If sLow <> sOldLow And ((bLocal = #False And FindMapElement(ZCCSIdents(), sLow)) Or (bLocal And FindMapElement(ZCCSProcIdents(), ZCCSVars()\sScope + "|" + sLow)))
			ElseIf FindString(#ZC_CS_Keywords$, "|" + LTrim(sLow, "*") + "|") Or sZC_PBN_Kind(LTrim(sNew, "*")) <> ""
			ElseIf (ZCCSVars()\sScope = "" And FindMapElement(mAny(), sLow)) Or FindMapElement(mNew(), "|" + sLow) Or FindMapElement(mNew(), ZCCSVars()\sScope + "|" + sLow)
			Else
				Break
			EndIf

			sNew = sZC_CS_NextName(sNew)
			sLow = LCase(sNew)
			iTry + 1
		Wend

		; is it safe?
		; [ZC-CSLocal] changed - a local's new name only clashes with a name used in its own procedure (iValue in
		; another procedure, or a Global it doesn't use, is no clash: Protected hides it there)
		If sLow <> sOldLow And ((bLocal = #False And FindMapElement(ZCCSIdents(), sLow)) Or (bLocal And FindMapElement(ZCCSProcIdents(), ZCCSVars()\sScope + "|" + sLow)))

			If bLocal
				ZCCSVars()\sWhy = "the name " + sNew + " is already used in this procedure"
			Else
				ZCCSVars()\sWhy = "the name " + sNew + " is already used in this file"
			EndIf

		ElseIf FindString(#ZC_CS_Keywords$, "|" + LTrim(sLow, "*") + "|")
			ZCCSVars()\sWhy = sNew + " is a keyword"
		ElseIf sZC_PBN_Kind(LTrim(sNew, "*")) <> ""				; [ZC-PBNames]
			ZCCSVars()\sWhy = LTrim(sNew, "*") + " is " + sZC_PBN_Kind(LTrim(sNew, "*"))
		ElseIf FindMapElement(ZCCSMacroNames(), sOldLow)		; [ZC-CSMacro]
			ZCCSVars()\sWhy = "used inside a Macro (a Macro's text is left as it is)"
		ElseIf bZC_CS_IsTypeName(sOldLow)						; [ZC-CSTypeName] (a pointer's * makes it another name)
			ZCCSVars()\sWhy = "also a structure name (SizeOf(), ClearStructure() ... would change too)"
		ElseIf bLocal = #False And FindMapElement(ZCCSPublicNames(), sOldLow)		; [ZC-CSModPub] [ZC-CSLocal] not for a local (a Declare's parameter names are only names)
			ZCCSVars()\sWhy = "public in a module (its DeclareModule block is left as it is)"
		ElseIf bLocal = #False And FindMapElement(ZCCSDataNames(), sOldLow)			; [ZC-CSData] [ZC-CSLocal] (a local is never in a DataSection)
			ZCCSVars()\sWhy = "used in a DataSection (its text is left as it is)"
		; [ZC-CSAsmLocal] changed - a local only when a ! line of its own procedure names it (iBSWAPLong's v_Value kept
		; _URL_HexToVal's Value too); anything else when any ! line does
		ElseIf (bLocal And FindMapElement(ZCCSAsmNames(), ZCCSVars()\sScope + "|" + RemoveString(LTrim(sOldLow, "*"), "$"))) Or (bLocal = #False And FindMapElement(ZCCSAsmNames(), RemoveString(LTrim(sOldLow, "*"), "$")))		; [ZC-CSAsm]
			ZCCSVars()\sWhy = "used in inline assembly (a ! line names it as v_" + LTrim(ZCCSVars()\sName, "*") + ")"
		ElseIf FindMapElement(ZCCSRuntimeNames(), sOldLow) And ZCCSVars()\sScope = ""		; [ZC-CSRuntime] (its parameters are only names)
			ZCCSVars()\sWhy = "Runtime (found by its name when the program runs)"
		ElseIf ZCCSVars()\sScope = "" And FindMapElement(ZCCSOther(), sOldLow)
			ZCCSVars()\sWhy = "also used in " + ZCCSOther()
		; [ZC-CSScopeNew] taken already: a Global's new name by anything, a local's by a Global or in its own procedure
		; (only the first taker was kept: sel_start and selstart both became iSelStart in grid_DoRedraw - "already declared")
		ElseIf (ZCCSVars()\sScope = "" And FindMapElement(mAny(), sLow)) Or FindMapElement(mNew(), "|" + sLow) Or FindMapElement(mNew(), ZCCSVars()\sScope + "|" + sLow)
			ZCCSVars()\sWhy = "another name becomes " + sNew + " too"
		EndIf

		ZCCSVars()\sNew = sNew

		If ZCCSVars()\sWhy = ""
			mNew(ZCCSVars()\sScope + "|" + sLow)	= MapKey(ZCCSVars())
			mAny(sLow)								= 1
			ZCCSVars()\bAddType = Bool(bDollar And ZCCSVars()\sType = "")
		EndIf

	Next

	; procedures that return a value: the return type's letter in front
	ForEach ZCCSProcs()
		ZCCSProcs()\sNew	= ""
		ZCCSProcs()\sWhy	= ""
		ZCCSProcs()\bUse	= #True

		If stZCCS\bProcs = #False Or ZCCSProcs()\sRet = ""
			Continue
		EndIf

		If Len(ZCCSProcs()\sRet) = 1 And FindString("bacwuliqfds", ZCCSProcs()\sRet)
			sNew = sZC_CS_Restyle(ZCCSProcs()\sName, ZCCSProcs()\sRet)
		Else
			Continue					; returns a structure / pointer type: left alone
		EndIf

		If sNew = "" Or sNew = ZCCSProcs()\sName
			Continue
		EndIf

		sLow	= LCase(sNew)
		iTry	= 0

		While iTry < 50 And (FindMapElement(ZCCSIdents(), sLow) Or FindMapElement(mAny(), sLow) Or sZC_PBN_Kind(sNew) <> "")	; [ZC-CSFreeName] taken: the next free one
			sNew	= sZC_CS_NextName(sNew)
			sLow	= LCase(sNew)
			iTry	+ 1
		Wend

		If FindMapElement(ZCCSIdents(), sLow)
			ZCCSProcs()\sWhy = "the name " + sNew + " is already used in this file"
		ElseIf sZC_PBN_Kind(sNew) <> ""								; [ZC-PBNames]
			ZCCSProcs()\sWhy = sNew + " is " + sZC_PBN_Kind(sNew)
		ElseIf FindMapElement(ZCCSMacroNames(), LCase(ZCCSProcs()\sName))		; [ZC-CSMacro]
			ZCCSProcs()\sWhy = "used inside a Macro (a Macro's text is left as it is)"
		ElseIf bZC_CS_IsTypeName(LCase(ZCCSProcs()\sName))		; [ZC-CSTypeName]
			ZCCSProcs()\sWhy = "also a structure name (SizeOf(), ClearStructure() ... would change too)"
		ElseIf FindMapElement(ZCCSPublicNames(), LCase(ZCCSProcs()\sName))		; [ZC-CSModPub]
			ZCCSProcs()\sWhy = "public in a module (Declare in DeclareModule, called as Module::Name())"
		ElseIf FindMapElement(ZCCSDataNames(), LCase(ZCCSProcs()\sName))		; [ZC-CSData]
			ZCCSProcs()\sWhy = "used in a DataSection (Data.i @Name() - its text is left as it is)"
		ElseIf FindMapElement(ZCCSRuntimeNames(), LCase(ZCCSProcs()\sName))		; [ZC-CSRuntime]
			ZCCSProcs()\sWhy = "Runtime (found by its name when the program runs - Dialog XML, GetRuntimeInteger() ...)"
		ElseIf FindMapElement(ZCCSOther(), LCase(ZCCSProcs()\sName))
			ZCCSProcs()\sWhy = "also used in " + ZCCSOther()
		ElseIf FindMapElement(mAny(), sLow)						; [ZC-CSScopeNew] a procedure is seen everywhere
			ZCCSProcs()\sWhy = "another name becomes " + sNew + " too"
		Else
			mNew("|" + sLow)	= "proc"
			mAny(sLow)			= 1
		EndIf

		ZCCSProcs()\sNew = sNew
	Next

	FreeMap(mNew())
	FreeMap(mAny())						; [ZC-CSScopeNew]
EndProcedure


; --------------------------------------------------------------------------------------------
; Putting it back together (pass 2) - also counts the uses
; --------------------------------------------------------------------------------------------

; [ZC-CodeStyle2] is the token before i (spaces skipped) a value - so a "-" / "+" after it is a sum, not a sign?
Procedure.b bZC_CS_Operand(Array aT.ZC_CSTok(1), i.i)	; [ZC-RetType] .b - a yes/no answer, to match the b prefix (was .i)
	Protected j.i = i - 1

	While j >= 0 And aT(j)\iKind = #ZC_CS_Space
		j - 1
	Wend

	If j < 0
		ProcedureReturn #False
	EndIf

	Select aT(j)\iKind
		Case #ZC_CS_Number, #ZC_CS_String
			ProcedureReturn #True
		Case #ZC_CS_Ident

			If aT(j)\iCtx = #ZC_CS_Plain And FindString(#ZC_CS_Keywords$, "|" + LCase(aT(j)\sText) + "|")
				ProcedureReturn #False		; If -x, ProcedureReturn -1 ...
			EndIf

			ProcedureReturn #True
		Case #ZC_CS_Other
			ProcedureReturn Bool(aT(j)\sText = ")" Or aT(j)\sText = "]" Or Left(aT(j)\sText, 1) = "#")	; ) ] or a #Constant
	EndSelect

	ProcedureReturn #False
EndProcedure

; [ZC-StylerPairs] 2026-11-04 added - the kinds of block with blank line rules. iField:
;   0 = prefs key, 1 = name shown, 2 = first-line words, 3 = last-line words ("|a|b|"),
;   4 = blank lines before (default), 5 = after (default), 6 = on (default), 7 = 1 if its lines are inside
;   a "left alone" block (Structure ...) - only its own first / last line gets the rule then
Procedure.s sZC_CS_Pair(iPair.i, iField.i)
	Protected sRow.s

	Select iPair
		Case 0 : sRow = "Procedure~Procedure ... EndProcedure~|procedure|procedurec|proceduredll|procedurecdll|~|endprocedure|~2~2~1~0"
		Case 1 : sRow = "If~If ... EndIf~|if|~|endif|~1~1~1~0"
		Case 2 : sRow = "For~For / ForEach ... Next~|for|foreach|~|next|~1~1~1~0"
		Case 3 : sRow = "While~While ... Wend~|while|~|wend|~1~1~1~0"
		Case 4 : sRow = "Repeat~Repeat ... Until / ForEver~|repeat|~|until|forever|~1~1~1~0"
		Case 5 : sRow = "Select~Select ... EndSelect~|select|~|endselect|~1~1~1~0"
		Case 6 : sRow = "With~With ... EndWith~|with|~|endwith|~1~1~1~0"
		Case 7 : sRow = "Structure~Structure ... EndStructure~|structure|~|endstructure|~1~1~1~1"
		Case 8 : sRow = "Interface~Interface ... EndInterface~|interface|~|endinterface|~1~1~1~1"
		Case 9 : sRow = "Enumeration~Enumeration ... EndEnumeration~|enumeration|enumerationbinary|~|endenumeration|~1~1~1~1"
		Case 10 : sRow = "Macro~Macro ... EndMacro~|macro|~|endmacro|~1~1~1~1"
		Case 11 : sRow = "DataSection~DataSection ... EndDataSection~|datasection|~|enddatasection|~1~1~1~1"
		Case 12 : sRow = "Module~(Declare)Module ... End(Declare)Module~|module|declaremodule|~|endmodule|enddeclaremodule|~1~1~1~1"
		Case 13 : sRow = "Import~Import ... EndImport~|import|importc|~|endimport|~1~1~1~1"
		Case 14 : sRow = "CompilerIf~CompilerIf ... CompilerEndIf~|compilerif|~|compilerendif|~1~1~0~0"
		Case 15 : sRow = "Case~Case / Default (inside Select)~||~||~1~1~1~0"	; [ZC-CSCase] no words here: ZC_CS_BlankLines() does it
	EndSelect

	ProcedureReturn StringField(sRow, iField + 1, "~")
EndProcedure

; [ZC-StylerPairs] read (bSave = 0) / write (1) the table's settings in the open [CodeStyle] preference group
; [ZC-CSArgs] [ZC-CSGlobalPfx] also the argument columns and the Global prefix: both Preferences.pb and the standalone
; tool (ZC_ToolStyler.pbi) call this inside [CodeStyle], so the new options need no change in either
Procedure ZC_CS_PairsPrefs(bSave.i)
	Protected iPair.i, sKey.s

	If bSave										; [ZC-CSArgs] [ZC-CSGlobalPfx]
		WritePreferenceLong  ("AlignArgs",		stZCCS\bAlignArgs)
		WritePreferenceLong  ("AlignComments",	stZCCS\bAlignComments)	; [ZC-CSComments]
		WritePreferenceLong  ("AlignArgsWidth",	stZCCS\iArgsWidth)
		WritePreferenceLong  ("AlignArgsNumRight",	stZCCS\bArgsNumRight)	; [ZC-CSArgsNum]
		WritePreferenceLong  ("CaseOneTogether",	stZCCS\bCaseOneTogether)	; [ZC-CSCase2]
		WritePreferenceLong  ("SplitColons",		stZCCS\bSplitColons)		; [ZC-CSSplit]
		WritePreferenceLong  ("SplitKeepCase",	stZCCS\bSplitKeepCase)		; [ZC-CSSplit]
		WritePreferenceLong  ("SplitKeepShort",	stZCCS\bSplitKeepShort)	; [ZC-CSSplit]
		WritePreferenceLong  ("GlobalPrefixOn",	stZCCS\bGlobalPfx)
		WritePreferenceString("PrefixGlobal",	stZCCS\sPfxGlobal)
	Else
		stZCCS\bAlignArgs	= ReadPreferenceLong  ("AlignArgs",			1)
		stZCCS\bAlignComments	= ReadPreferenceLong  ("AlignComments",	1)	; [ZC-CSComments] on unless switched off
		stZCCS\iArgsWidth	= ReadPreferenceLong  ("AlignArgsWidth",	160)
		stZCCS\bArgsNumRight	= ReadPreferenceLong  ("AlignArgsNumRight",	1)	; [ZC-CSArgsNum]
		stZCCS\bCaseOneTogether	= ReadPreferenceLong  ("CaseOneTogether",	0)	; [ZC-CSCase2]
		stZCCS\bSplitColons		= ReadPreferenceLong  ("SplitColons",		1)	; [ZC-CSSplit]
		stZCCS\bSplitKeepCase	= ReadPreferenceLong  ("SplitKeepCase",	1)	; [ZC-CSSplit]
		stZCCS\bSplitKeepShort	= ReadPreferenceLong  ("SplitKeepShort",	0)	; [ZC-CSSplit]
		stZCCS\bGlobalPfx	= ReadPreferenceLong  ("GlobalPrefixOn",	1)
		stZCCS\sPfxGlobal	= ReadPreferenceString("PrefixGlobal",		"g")
	EndIf

	For iPair = 0 To #ZC_CS_Pairs - 1
		sKey = sZC_CS_Pair(iPair, 0)

		If bSave
			WritePreferenceLong("Blank" + sKey + "On",		stZCCS\bPairOn[iPair])
			WritePreferenceLong("Blank" + sKey + "Before",	stZCCS\iPairBefore[iPair])
			WritePreferenceLong("Blank" + sKey + "After",	stZCCS\iPairAfter[iPair])
		Else
			stZCCS\bPairOn[iPair]		= ReadPreferenceLong("Blank" + sKey + "On",		Val(sZC_CS_Pair(iPair, 6)))
			stZCCS\iPairBefore[iPair]	= ReadPreferenceLong("Blank" + sKey + "Before",	Val(sZC_CS_Pair(iPair, 4)))
			stZCCS\iPairAfter[iPair]	= ReadPreferenceLong("Blank" + sKey + "After",	Val(sZC_CS_Pair(iPair, 5)))
		EndIf

	Next

EndProcedure

; [ZC-AlignEq] 2026-11-13 added  [ZC-AlignEq3] v3: the = and + columns and the blank line groups
; ------------------------------------------------------------------------------------------------------------
; Lining up, in each paragraph (lines between two blank lines):
;  - the first = of every line that has one outside brackets and strings (iA = 1, *P\iX = 2, #NAME = $10,
;    Until iEvent = #PB_Event_CloseWindow ...), whatever its indent, all in one column
;  - the + of lines next to each other that start with the same word (AddGadgetItem(0, -1, "PB" + Chr(10) + ...)),
;    the 1st + of each line in one column, then the 2nd, ...
; padded with tabs (tab width 4). The IDE's Auto Indent changes the indents after the styling, so
; ZC_CS_ReplaceText() lines them up once more afterwards (sZC_CS_AlignText() on the editor's text).
; Blank lines (in ZC_CS_BlankLines()): before and after comment lines, and between groups of different
; statements (ListIconGadget() / iH = ... / AddGadgetColumn() x 2 ...); lines that use the same variable stay
; together (hditem.HD_ITEM, hditem\mask = ..., SendMessage_(..., @hditem)).
; ------------------------------------------------------------------------------------------------------------

; how wide a line's start is on screen (a tab goes to the next multiple of 4)
Procedure.i iZC_CS_ScreenWidth(sText.s)
	Protected iPos.i, iCol.i

	For iPos = 1 To Len(sText)

		If Mid(sText, iPos, 1) = #TAB$
			iCol = (iCol / 4 + 1) * 4
		Else
			iCol + 1
		EndIf

	Next

	ProcedureReturn iCol
EndProcedure

; tabs from the end of sHead to the first tab stop at or after column iCol
Procedure.s sZC_CS_TabsTo(sHead.s, iCol.i)
	Protected iAt.i = iZC_CS_ScreenWidth(sHead), sPad.s

	While iAt < iCol
		iAt		= (iAt / 4 + 1) * 4
		sPad	+ #TAB$
	Wend

	If sPad = ""
		sPad = #TAB$
	EndIf

	ProcedureReturn sPad
EndProcedure

; spaces and tabs off the end / the start
Procedure.s sZC_CS_TrimEnd(sText.s)

	While Right(sText, 1) = " " Or Right(sText, 1) = #TAB$
		sText = Left(sText, Len(sText) - 1)
	Wend

	ProcedureReturn sText
EndProcedure

Procedure.s sZC_CS_TrimStart(sText.s)

	While Left(sText, 1) = " " Or Left(sText, 1) = #TAB$
		sText = Mid(sText, 2)
	Wend

	ProcedureReturn sText
EndProcedure

; walks a line's code (strings, 'c' and the comment skipped): fills aPos() / aDepth() with each = or +
; outside strings (sWhich: "=" or "+"), returns how many. *iCodeEnd = the last character before the comment.
Procedure.i iZC_CS_ScanOps(sLine.s, sWhich.s, Array aPos.i(1), Array aDepth.i(1), *iCodeEnd.Integer)
	Protected iPos.i = 1, iLen.i = Len(sLine), iDepth.i, iCount.i, sChar.s

	*iCodeEnd\i = iLen

	While iPos <= iLen
		sChar = Mid(sLine, iPos, 1)

		Select sChar
			Case ";"
				*iCodeEnd\i = iPos - 1
				Break
			Case #DQUOTE$

				If iPos > 1 And Mid(sLine, iPos - 1, 1) = "~"	; ~"..." with \" inside
					iPos + 1

					While iPos <= iLen And Mid(sLine, iPos, 1) <> #DQUOTE$
						If Mid(sLine, iPos, 1) = "\" : iPos + 1 : EndIf
						iPos + 1
					Wend

				Else
					iPos = FindString(sLine, #DQUOTE$, iPos + 1)
					If iPos = 0 : ProcedureReturn -1 : EndIf		; a string that doesn't end: leave the line
				EndIf

			Case "'"
				iPos = FindString(sLine, "'", iPos + 1)
				If iPos = 0 : ProcedureReturn -1 : EndIf
			Case "(", "["
				iDepth + 1
			Case ")", "]"
				iDepth - 1
			Default

				If sChar = sWhich

					If iCount > ArraySize(aPos())
						ReDim aPos.i(iCount + 16)
						ReDim aDepth.i(iCount + 16)
					EndIf

					aPos(iCount)	= iPos
					aDepth(iCount)	= iDepth
					iCount + 1
				EndIf

		EndSelect

		iPos + 1
	Wend

	ProcedureReturn iCount
EndProcedure

; where the line's = to line up is (0 = none): the first one outside brackets and strings, not part of <= >= <> =< =>
Declare.s sZC_CS_LineWord(sLine.s)		; [ZC-CSAudit] further down

Procedure.i iZC_CS_EqPos(sLine.s)
	Protected Dim aPos.i(8)
	Protected Dim aDepth.i(8)
	Protected iCount.i, iCodeEnd.i, iIdx.i, iEq.i, sPrev.s, sNext.s, iComma.i

	; [ZC-CSAudit] added 10/12/2026 - the = of an If, a For ... isn't an assignment to line up
	Select sZC_CS_LineWord(sLine)
		Case "if", "elseif", "while", "until", "for", "select", "case", "compilerif", "compilerelseif", "compilerselect", "compilercase", "procedurereturn", "procedure", "procedurec", "proceduredll", "procedurecdll", "declare", "declarec", "declaredll", "declarecdll"
			FreeArray(aPos())
			FreeArray(aDepth())
			ProcedureReturn 0
	EndSelect

	; ... nor one after a comma: "Protected iA.i, iB.i = 2" (the column went far out to the right)
	iCount = iZC_CS_ScanOps(sLine, ",", aPos(), aDepth(), @iCodeEnd)

	For iIdx = 0 To iCount - 1

		If aDepth(iIdx) = 0
			iComma = aPos(iIdx)
			Break
		EndIf

	Next

	iCount = iZC_CS_ScanOps(sLine, "=", aPos(), aDepth(), @iCodeEnd)

	For iIdx = 0 To iCount - 1

		If aDepth(iIdx) = 0
			sPrev = Mid(sLine, aPos(iIdx) - 1, 1)
			sNext = Mid(sLine, aPos(iIdx) + 1, 1)

			If aPos(iIdx) > 1 And (iComma = 0 Or aPos(iIdx) < iComma) And sPrev <> "<" And sPrev <> ">" And sNext <> "<" And sNext <> ">" And sZC_CS_TrimEnd(Left(sLine, aPos(iIdx) - 1)) <> ""
				iEq = aPos(iIdx)
			EndIf

			Break													; only the first one counts
		EndIf

	Next

	FreeArray(aPos())
	FreeArray(aDepth())
	ProcedureReturn iEq
EndProcedure

; where the line's iNth + to line up is (0 = none): the + at the line's shallowest bracket depth that joins two
; things (not a sign: +5, (+1, = +2)
Procedure.i iZC_CS_PlusPos(sLine.s, iNth.i, *iCount.Integer = 0)
	Protected Dim aPos.i(16)
	Protected Dim aDepth.i(16)
	Protected iCount.i, iCodeEnd.i, iIdx.i, iMin.i = 9999, iFound.i, iAt.i, sBefore.s

	iCount = iZC_CS_ScanOps(sLine, "+", aPos(), aDepth(), @iCodeEnd)

	For iIdx = 0 To iCount - 1
		If aDepth(iIdx) < iMin : iMin = aDepth(iIdx) : EndIf
	Next

	For iIdx = 0 To iCount - 1

		If aDepth(iIdx) = iMin
			sBefore = Right(sZC_CS_TrimEnd(Left(sLine, aPos(iIdx) - 1)), 1)

			If sBefore <> "" And FindString("(,=+-*/<>&|!~[", sBefore) = 0	; something before it: it joins two things
				iFound + 1

				If iFound = iNth
					iAt = aPos(iIdx)
				EndIf

			EndIf

		EndIf

	Next

	If *iCount
		*iCount\i = iFound
	EndIf

	FreeArray(aPos())
	FreeArray(aDepth())
	ProcedureReturn iAt
EndProcedure

; [ZC-CSPlusEnd] added 04/12/2026 - where the + that ends the code of a line is (the expression goes on on the next
; line: "..." +  or  x = a +   ; comment), 0 = the line's code doesn't end with a +
Procedure.i iZC_CS_EndPlus(sLine.s)
	Protected Dim aPos.i(16)
	Protected Dim aDepth.i(16)
	Protected iCount.i, iCodeEnd.i, iAt.i

	iCount = iZC_CS_ScanOps(sLine, "+", aPos(), aDepth(), @iCodeEnd)

	If iCount > 0
		iAt = aPos(iCount - 1)

		If Trim(Trim(Mid(sLine, iAt + 1, iCodeEnd - iAt), #TAB$)) <> ""	; more code after it: not the end
			iAt = 0
		EndIf

	EndIf

	FreeArray(aPos())
	FreeArray(aDepth())
	ProcedureReturn iAt
EndProcedure

; the first word of a line, lower case ("" for none): iA, hditem, addgadgetitem, #lvm_first, *p ...
Procedure.s sZC_CS_LineWord(sLine.s)
	Protected sText.s = sZC_CS_TrimStart(sLine), iPos.i = 1, sChar.s

	If Left(sText, 1) = "*" Or Left(sText, 1) = "#"
		iPos = 2
	EndIf

	While iPos <= Len(sText)
		sChar = Mid(sText, iPos, 1)
		If FindString("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_$", sChar) = 0 : Break : EndIf
		iPos + 1
	Wend

	ProcedureReturn LCase(Left(sText, iPos - 1))
EndProcedure

; is sWord in sLine as a whole word (not part of a longer name)?
Procedure.b bZC_CS_HasWord(sLine.s, sWord.s)
	Protected sLow.s = LCase(sLine), iPos.i = 1, sBefore.s, sAfter.s, sChars.s = "abcdefghijklmnopqrstuvwxyz0123456789_$"

	If sWord = ""
		ProcedureReturn #False
	EndIf

	Repeat
		iPos = FindString(sLow, sWord, iPos)

		If iPos = 0
			ProcedureReturn #False
		EndIf

		sBefore	= Mid(sLow, iPos - 1, 1)
		sAfter	= Mid(sLow, iPos + Len(sWord), 1)

		If (iPos = 1 Or FindString(sChars, sBefore) = 0) And (sAfter = "" Or FindString(sChars, sAfter) = 0)
			ProcedureReturn #True
		EndIf

		iPos + 1
	ForEver

EndProcedure

; ------------------------------------------------------------------------------------------------------------
; [ZC-CSArgs] 2026-11-19 added - the arguments of adjacent calls in columns
; ------------------------------------------------------------------------------------------------------------
; A run = 2 or more lines next to each other, the same indent, the same call at the start (TreePlus::AddNode),
; the same number of arguments (2 or more). In each run every argument starts at the same tab stop:
;     TreePlus::AddNode(#Tree,	0,	1,		"Documents",		Folder)
;     TreePlus::AddNode(#Tree,	2,	10,		"to the bank.txt",	File)
; and the trailing ; comments line up one tab stop past the longest code. Only the white space between the
; arguments changes (tabs, tab width 4) - never the code. Left as they are: a line that goes on onto the next
; (or follows one that does), a call with a comment or an open string inside it, more after its ")" than a
; comment, an argument that has a tab inside it already (the + columns), Macro and DataSection lines, and a run
; that would go past the width set in the options (stZCCS\iArgsWidth, 160 by default).
; ------------------------------------------------------------------------------------------------------------

Declare.b bZC_CS_GoesOn(sLine.s)		; [ZC-CSArgs] further down (the blank line rules use it too)

; tabs from screen column iFrom to the tab stop iTo (at least one)
Procedure.s sZC_CS_TabRun(iFrom.i, iTo.i)
	Protected sPad.s

	While iFrom < iTo
		iFrom	= (iFrom / 4 + 1) * 4
		sPad	+ #TAB$
	Wend

	If sPad = ""
		sPad = #TAB$
	EndIf

	ProcedureReturn sPad
EndProcedure

; a line that is just one call: Name(...) or Module::Name(...), maybe a ; comment after it. Returns how many
; arguments it has (0 = not such a line, or fewer than 2), *stIndent / *stName / *stTail = its parts, *stArgs =
; its arguments trimmed, joined with #LF$ (commas split only outside strings, 'c', ( ) [ ] { })
Procedure.i iZC_CS_CallParts(sLine.s, *stIndent.String, *stName.String, *stArgs.String, *stTail.String)
	Protected iLen.i = Len(sLine), iPos.i = 1, iStart.i, iDepth.i, iArgStart.i, iCount.i, sChar.s, sArg.s, sRest.s

	While iPos <= iLen And (Mid(sLine, iPos, 1) = " " Or Mid(sLine, iPos, 1) = #TAB$)
		iPos + 1
	Wend

	*stIndent\s	= Left(sLine, iPos - 1)
	iStart		= iPos

	Repeat															; Name, or Module::Name

		If iPos > iLen Or bZC_CS_IdStart(Asc(Mid(sLine, iPos, 1))) = #False
			ProcedureReturn 0
		EndIf

		While iPos <= iLen And bZC_CS_IdChar(Asc(Mid(sLine, iPos, 1)))
			iPos + 1
		Wend

		If Mid(sLine, iPos, 2) = "::"
			iPos + 2
		Else
			Break
		EndIf

	ForEver

	If Mid(sLine, iPos, 1) <> "("
		ProcedureReturn 0
	EndIf

	*stName\s = Mid(sLine, iStart, iPos - iStart)

	If FindString(#ZC_CS_Keywords$, "|" + LCase(*stName\s) + "|")		; If(, Data( ... never
		ProcedureReturn 0
	EndIf

	iPos		+ 1
	iDepth		= 1
	iArgStart	= iPos
	*stArgs\s	= ""

	While iPos <= iLen
		sChar = Mid(sLine, iPos, 1)

		Select sChar
			Case #DQUOTE$

				If Mid(sLine, iPos - 1, 1) = "~"							; ~"..." with \" inside
					iPos + 1

					While iPos <= iLen And Mid(sLine, iPos, 1) <> #DQUOTE$

						If Mid(sLine, iPos, 1) = "\"
							iPos + 1
						EndIf

						iPos + 1
					Wend

				Else
					iPos = FindString(sLine, #DQUOTE$, iPos + 1)
				EndIf

				If iPos = 0 Or iPos > iLen									; a string that doesn't end
					ProcedureReturn 0
				EndIf

			Case "'"
				iPos = FindString(sLine, "'", iPos + 1)

				If iPos = 0
					ProcedureReturn 0
				EndIf

			Case "(", "[", "{"
				iDepth + 1
			Case ")", "]", "}"
				iDepth - 1

				If iDepth = 0
					Break													; the call's own ")"
				EndIf

			Case ","

				If iDepth = 1
					sArg = sZC_CS_TrimEnd(sZC_CS_TrimStart(Mid(sLine, iArgStart, iPos - iArgStart)))

					If sArg = "" Or FindString(sArg, #TAB$)
						ProcedureReturn 0
					EndIf

					If iCount
						*stArgs\s + #LF$
					EndIf

					*stArgs\s	+ sArg
					iCount		+ 1
					iArgStart	= iPos + 1
				EndIf

			Case ";"														; a comment inside the call: it goes on
				ProcedureReturn 0
		EndSelect

		iPos + 1
	Wend

	If iDepth <> 0 Or iPos > iLen											; not closed on this line
		ProcedureReturn 0
	EndIf

	sArg = sZC_CS_TrimEnd(sZC_CS_TrimStart(Mid(sLine, iArgStart, iPos - iArgStart)))	; the last one

	If sArg = "" Or FindString(sArg, #TAB$) Or iCount = 0
		ProcedureReturn 0
	EndIf

	*stArgs\s	+ #LF$ + sArg
	iCount		+ 1
	sRest		= sZC_CS_TrimEnd(sZC_CS_TrimStart(Mid(sLine, iPos + 1)))

	If sRest <> "" And Left(sRest, 1) <> ";"								; more code after the call
		ProcedureReturn 0
	EndIf

	*stTail\s = sRest
	ProcedureReturn iCount
EndProcedure

; [ZC-CSArgsNum] added - is the argument just a number: 10, -5, 3.14, $FF, %1010 (a + or - in front allowed)?
Procedure.b bZC_CS_IsNumber(sArg.s)
	Protected iPos.i = 1, iLen.i = Len(sArg), sChar.s, iDigits.i, iDots.i, sDigits.s = "0123456789"

	If Left(sArg, 1) = "-" Or Left(sArg, 1) = "+"
		iPos + 1
	EndIf

	If Mid(sArg, iPos, 1) = "$"					; hex
		sDigits	= "0123456789ABCDEFabcdef"
		iPos	+ 1
	ElseIf Mid(sArg, iPos, 1) = "%"				; binary
		sDigits	= "01"
		iPos	+ 1
	EndIf

	While iPos <= iLen
		sChar = Mid(sArg, iPos, 1)

		If FindString(sDigits, sChar)
			iDigits + 1
		ElseIf sChar = "." And sDigits = "0123456789" And iDots = 0
			iDots + 1
		Else
			ProcedureReturn #False
		EndIf

		iPos + 1
	Wend

	ProcedureReturn Bool(iDigits > 0)
EndProcedure

; [ZC-CSArgsAssign] added 03/12/2026 - "Protected sFile.s	= " in front of a call: the part up to and with the
; = and the white space after it ("" = none). Only a plain name or Protected/Define/Global/Static/Shared/Threaded
; in front (never If, While, Case ...), and nothing before the = that could hide one (a "(", a string, a comment)
Procedure.s sZC_CS_AssignHead(sLine.s)
	Protected sWord.s = sZC_CS_LineWord(sLine), iLen.i = Len(sLine), iPos.i = 1, sChar.s

	If sWord = ""
		ProcedureReturn ""
	EndIf

	If FindString(#ZC_CS_Keywords$, "|" + sWord + "|") And FindString("|protected|define|global|static|shared|threaded|", "|" + sWord + "|") = 0
		ProcedureReturn ""
	EndIf

	While iPos <= iLen
		sChar = Mid(sLine, iPos, 1)

		Select sChar
			Case "(", #DQUOTE$, "'", ";", ":"
				ProcedureReturn ""
			Case "="

				If Mid(sLine, iPos - 1, 1) = "<" Or Mid(sLine, iPos - 1, 1) = ">" Or Mid(sLine, iPos + 1, 1) = "<" Or Mid(sLine, iPos + 1, 1) = ">"
					ProcedureReturn ""
				EndIf

				iPos + 1

				While iPos <= iLen And (Mid(sLine, iPos, 1) = " " Or Mid(sLine, iPos, 1) = #TAB$)
					iPos + 1
				Wend

				ProcedureReturn Left(sLine, iPos - 1)
		EndSelect

		iPos + 1
	Wend

	ProcedureReturn ""
EndProcedure

; the runs of a text's lines (aKind(): 0 = code, 1 = blank, 2 = comment only) lined up in place
Procedure ZC_CS_AlignArgs(Array aLine.s(1), Array aKind.i(1), iCount.i)
	Protected iIdx.i, iJdx.i, iRow.i, iCol.i, iArgs.i, iMax.i, iAt.i, iCodeMax.i, iTailCol.i, bSkip.b
	Protected sWord.s, sOut.s, sPiece.s, sLast.s
	Protected stIndent.String, stName.String, stArgs.String, stTail.String

	If iCount < 2
		ProcedureReturn
	EndIf

	Protected Dim aN.i(iCount - 1)				; arguments of the line's call (0 = not in a run)
	Protected Dim aIndW.i(iCount - 1)			; its indent's screen width
	Protected Dim aIndent.s(iCount - 1)
	Protected Dim aName.s(iCount - 1)
	Protected Dim aArgs.s(iCount - 1)			; joined with #LF$
	Protected Dim aTail.s(iCount - 1)			; its ; comment, "" = none
	Protected Dim aCol.i(0)						; the screen column each argument starts at
	Protected Dim aNumW.i(0)					; [ZC-CSArgsNum] per column: the widest number (0 = not all numbers)
	Protected sArg.s							; [ZC-CSArgsNum]
	Protected Dim aHead.b(iCount - 1)			; [ZC-CSArgsAssign] an "x = " in front of the call
	Protected sHead.s, bSame.b, iFrom.i			; [ZC-CSArgsAssign]

	; each line: is it a call that can be lined up?
	For iIdx = 0 To iCount - 1
		sWord = sZC_CS_LineWord(aLine(iIdx))

		If sWord = "macro" Or sWord = "datasection"						; their lines are left as they are

			If bZC_CS_HasWord(aLine(iIdx), "end" + sWord) = #False			; (not a one-line Macro ... : EndMacro)
				bSkip = #True
			EndIf

			Continue
		ElseIf sWord = "endmacro" Or sWord = "enddatasection"
			bSkip = #False
			Continue
		EndIf

		If bSkip Or aKind(iIdx) <> 0
			Continue
		EndIf

		If iIdx > 0 And aKind(iIdx - 1) = 0 And bZC_CS_GoesOn(aLine(iIdx - 1))	; the rest of the line above
			Continue
		EndIf

		sHead		= sZC_CS_AssignHead(aLine(iIdx))									; [ZC-CSArgsAssign]
		aN(iIdx)	= iZC_CS_CallParts(Mid(aLine(iIdx), Len(sHead) + 1), @stIndent, @stName, @stArgs, @stTail)	; [ZC-CSArgsAssign] was aLine(iIdx)

		If aN(iIdx)
			aIndent(iIdx)	= sHead + stIndent\s											; [ZC-CSArgsAssign] + sHead
			aIndW(iIdx)		= iZC_CS_ScreenWidth(aIndent(iIdx))							; [ZC-CSArgsAssign] (the = columns already line the heads up)
			aHead(iIdx)		= Bool(sHead <> "")											; [ZC-CSArgsAssign]
			aName(iIdx)		= stName\s
			aArgs(iIdx)		= stArgs\s
			aTail(iIdx)		= stTail\s
		EndIf

	Next

	; the runs
	iIdx = 0

	While iIdx < iCount

		If aN(iIdx) = 0
			iIdx + 1
			Continue
		EndIf

		iJdx = iIdx

		bSame = #True																	; [ZC-CSArgsAssign] after an "x = " the calls may differ
		While iJdx + 1 < iCount And aN(iJdx + 1) = aN(iIdx) And aIndW(iJdx + 1) = aIndW(iIdx) And (LCase(aName(iJdx + 1)) = LCase(aName(iIdx)) Or (aHead(iJdx + 1) And aHead(iIdx)))
			If LCase(aName(iJdx + 1)) <> LCase(aName(iIdx)) : bSame = #False : EndIf
			iJdx + 1
		Wend

		If iJdx > iIdx
			iArgs = aN(iIdx)
			ReDim aCol(iArgs - 1)
			ReDim aNumW(iArgs - 1)
			aCol(0) = aIndW(iIdx) + Len(aName(iIdx)) + 1						; just after the "("

			; [ZC-CSArgsNum] a column where every argument is a number: right-justified, as wide as the widest
			For iCol = 0 To iArgs - 1
				aNumW(iCol) = 0

				If stZCCS\bArgsNumRight And (bSame Or iCol > 0)						; [ZC-CSArgsAssign] different calls: their first arguments start at different columns

					For iRow = iIdx To iJdx
						sArg = StringField(aArgs(iRow), iCol + 1, #LF$)

						If bZC_CS_IsNumber(sArg) = #False
							aNumW(iCol) = 0
							Break
						EndIf

						If Len(sArg) > aNumW(iCol) : aNumW(iCol) = Len(sArg) : EndIf
					Next

				EndIf

			Next

			For iCol = 0 To iArgs - 2											; the next tab stop past the widest "argument,"
				iMax = 0

				For iRow = iIdx To iJdx
					iFrom = aCol(iCol)
					If iCol = 0 : iFrom = aIndW(iRow) + Len(aName(iRow)) + 1 : EndIf	; [ZC-CSArgsAssign] each call's own "("
					iAt = iFrom + Len(StringField(aArgs(iRow), iCol + 1, #LF$)) + 1
					If iAt > iMax : iMax = iAt : EndIf
				Next

				If aNumW(iCol) And aCol(iCol) + aNumW(iCol) + 1 > iMax		; [ZC-CSArgsNum] (the same, really)
					iMax = aCol(iCol) + aNumW(iCol) + 1
				EndIf

				aCol(iCol + 1) = (iMax / 4 + 1) * 4
			Next

			iCodeMax = 0

			For iRow = iIdx To iJdx												; the widest code (the comments line up past it)
				iAt = aCol(iArgs - 1) + Len(StringField(aArgs(iRow), iArgs, #LF$)) + 1

				If aNumW(iArgs - 1)												; [ZC-CSArgsNum] a right-justified last column
					iAt = aCol(iArgs - 1) + aNumW(iArgs - 1) + 1
				EndIf

				If iAt > iCodeMax : iCodeMax = iAt : EndIf
			Next

			If stZCCS\iArgsWidth <= 0 Or iCodeMax <= stZCCS\iArgsWidth				; (wider than the limit: the run is left as it is)
				iTailCol = (iCodeMax / 4 + 1) * 4

				For iRow = iIdx To iJdx
					sOut = aIndent(iRow) + aName(iRow) + "("

					For iCol = 0 To iArgs - 2
						sPiece = StringField(aArgs(iRow), iCol + 1, #LF$) + ","

						If aNumW(iCol)												; [ZC-CSArgsNum] spaces in front: the commas line up
							sPiece = Space(aNumW(iCol) + 1 - Len(sPiece)) + sPiece
						EndIf

						iFrom = aCol(iCol)
						If iCol = 0 : iFrom = aIndW(iRow) + Len(aName(iRow)) + 1 : EndIf	; [ZC-CSArgsAssign]
						sOut + sPiece + sZC_CS_TabRun(iFrom + Len(sPiece), aCol(iCol + 1))
					Next

					sLast = StringField(aArgs(iRow), iArgs, #LF$)

					If aNumW(iArgs - 1)												; [ZC-CSArgsNum]
						sLast = Space(aNumW(iArgs - 1) - Len(sLast)) + sLast
					EndIf

					sOut + sLast + ")"

					If aTail(iRow) <> ""
						sOut + sZC_CS_TabRun(aCol(iArgs - 1) + Len(sLast) + 1, iTailCol) + aTail(iRow)
					EndIf

					aLine(iRow) = sOut
				Next

			EndIf

		EndIf

		iIdx = iJdx + 1
	Wend

	FreeArray(aN())
	FreeArray(aIndW())
	FreeArray(aIndent())
	FreeArray(aName())
	FreeArray(aArgs())
	FreeArray(aTail())
	FreeArray(aCol())
	FreeArray(aNumW())		; [ZC-CSArgsNum]
	FreeArray(aHead())		; [ZC-CSArgsAssign]
EndProcedure

; [ZC-CSFast] added 25/11/2026 - a text's lines into aLine(0 ...) in one pass (the CR taken off); returns how many
Procedure.i iZC_CS_SplitText(sText.s, Array aLine.s(1))
	Protected iCount.i, iLine.i, iLen.i, *pStart, *pChar.Character

	iCount = CountString(sText, #LF$) + 1
	ReDim aLine(iCount - 1)
	*pStart	= @sText
	*pChar	= *pStart

	For iLine = 0 To iCount - 1

		While *pChar\c <> 0 And *pChar\c <> #LF
			*pChar + SizeOf(Character)
		Wend

		iLen = (*pChar - *pStart) / SizeOf(Character)

		If iLen > 0
			aLine(iLine) = RTrim(PeekS(*pStart, iLen), #CR$)
		Else
			aLine(iLine) = ""
		EndIf

		If *pChar\c = #LF
			*pChar + SizeOf(Character)
		EndIf

		*pStart = *pChar
	Next

	ProcedureReturn iCount
EndProcedure

; [ZC-CSFast] added 25/11/2026 - lines joined with sNL in one go ([ZC-Format] iMaxBlank: no more blank lines in a row than
; that, 0 = any; bTrim: no spaces / tabs at the line ends). (sOut + ... per line copied the growing text every time.)
Procedure.s sZC_CS_JoinText(Array aLine.s(1), iCount.i, sNL.s, iMaxBlank.i = 0, bTrim.b = #False)
	Protected iLine.i, iChars.i, *pBuf, *pPos, sOut.s, iBlank.i, bFirst.b = #True

	For iLine = 0 To iCount - 1

		If bTrim		; spaces and tabs off the end, in any order

			While Right(aLine(iLine), 1) = " " Or Right(aLine(iLine), 1) = #TAB$
				aLine(iLine) = Left(aLine(iLine), Len(aLine(iLine)) - 1)
			Wend

		EndIf

		iChars + Len(aLine(iLine)) + Len(sNL)
	Next

	*pBuf = AllocateMemory((iChars + 1) * SizeOf(Character))

	If *pBuf = 0
		ProcedureReturn ""
	EndIf

	*pPos = *pBuf
	PokeS(*pBuf, "")

	For iLine = 0 To iCount - 1

		If Trim(Trim(aLine(iLine)), #TAB$) = ""
			iBlank + 1

			If iMaxBlank > 0 And iBlank > iMaxBlank
				Continue
			EndIf

		Else
			iBlank = 0
		EndIf

		If bFirst
			CopyMemoryString(aLine(iLine), @*pPos)
			bFirst = #False
		Else
			CopyMemoryString(sNL)
			CopyMemoryString(aLine(iLine))
		EndIf

	Next

	sOut = PeekS(*pBuf)
	FreeMemory(*pBuf)	; cleanup
	ProcedureReturn sOut
EndProcedure

; [ZC-Format] added 25/11/2026 - where a one-line Case's statement starts: the first ":" outside strings and comments
; (not a module's ::), 0 = none
Procedure.i iZC_CS_ColonPos(sLine.s)
	Protected iPos.i = 1, iLen.i = Len(sLine), sChar.s

	While iPos <= iLen
		sChar = Mid(sLine, iPos, 1)

		Select sChar
			Case ";"
				ProcedureReturn 0
			Case #DQUOTE$

				If iPos > 1 And Mid(sLine, iPos - 1, 1) = "~"
					iPos + 1

					While iPos <= iLen And Mid(sLine, iPos, 1) <> #DQUOTE$
						If Mid(sLine, iPos, 1) = "\" : iPos + 1 : EndIf
						iPos + 1
					Wend

				Else
					iPos = FindString(sLine, #DQUOTE$, iPos + 1)
					If iPos = 0 : ProcedureReturn 0 : EndIf
				EndIf

			Case "'"
				iPos = FindString(sLine, "'", iPos + 1)
				If iPos = 0 : ProcedureReturn 0 : EndIf
			Case ":"

				If Mid(sLine, iPos + 1, 1) = ":"
					iPos + 1
				Else
					ProcedureReturn iPos
				EndIf

		EndSelect

		iPos + 1
	Wend

	ProcedureReturn 0
EndProcedure

; [ZC-Format] added 25/11/2026 - a code line's spacing tidied: one space after a comma and none before ([ZC-Format]
; bCommaSpace), none just inside ( ) and [ ] (bTidyParens). Strings and the comment are left as they are.
Procedure.s sZC_CS_TidyLine(sLine.s)
	Protected NewList lTok.ZC_CSTok(), sIndent.s, sOut.s, bSkipSpace.b

	sIndent = Left(sLine, Len(sLine) - Len(sZC_CS_TrimStart(sLine)))
	ZC_CS_Tokenize(sZC_CS_TrimStart(sLine), lTok())

	ForEach lTok()

		If lTok()\iKind = #ZC_CS_Space

			If bSkipSpace
				Continue
			EndIf

			sOut + lTok()\sText
			Continue
		EndIf

		bSkipSpace = #False

		If lTok()\iKind = #ZC_CS_Other

			Select lTok()\sText
				Case ","

					If stZCCS\bCommaSpace
						sOut = sZC_CS_TrimEnd(sOut) + ","
						bSkipSpace = #True

						If NextElement(lTok())

							While lTok()\iKind = #ZC_CS_Space
								If NextElement(lTok()) = 0 : Break : EndIf
							Wend

							If lTok()\iKind <> #ZC_CS_Space
								sOut + " "
							EndIf

							PreviousElement(lTok())
						EndIf

						Continue
					EndIf

				Case "(", "["

					If stZCCS\bTidyParens
						sOut + lTok()\sText
						bSkipSpace = #True
						Continue
					EndIf

				Case ")", "]"

					If stZCCS\bTidyParens And Right(sZC_CS_TrimEnd(sOut), 1) <> ","
						sOut = sZC_CS_TrimEnd(sOut)
					EndIf

			EndSelect

		EndIf

		sOut + lTok()\sText
	Next

	FreeList(lTok())	; cleanup
	ProcedureReturn sIndent + sOut
EndProcedure

; [ZC-Format] added 25/11/2026 - the indents in tabs or spaces: each line's leading white space measured with the IDE's
; tab width (iTab), then written as that many levels of a tab (iMode 1) or iWidth spaces (iMode 2)
Procedure.s sZC_CS_Reindent(sText.s, sNL.s, iMode.i, iWidth.i, iTab.i)
	Protected Dim aLine.s(0), iCount.i, iLine.i, iPos.i, iCol.i, sChar.s, iLevel.i, iRest.i

	If iTab < 1 : iTab = 4 : EndIf
	If iWidth < 1 : iWidth = 4 : EndIf

	iCount = iZC_CS_SplitText(sText, aLine())

	For iLine = 0 To iCount - 1
		iPos = 1
		iCol = 0

		While iPos <= Len(aLine(iLine))
			sChar = Mid(aLine(iLine), iPos, 1)

			If sChar = #TAB$
				iCol = (iCol / iTab + 1) * iTab
			ElseIf sChar = " "
				iCol + 1
			Else
				Break
			EndIf

			iPos + 1
		Wend

		If iPos > Len(aLine(iLine))		; a blank line: nothing on it
			aLine(iLine) = ""
			Continue
		EndIf

		iLevel	= iCol / iTab
		iRest	= iCol % iTab

		If iMode = 1
			aLine(iLine) = LSet("", iLevel, #TAB$) + Space(iRest) + Mid(aLine(iLine), iPos)
		Else
			aLine(iLine) = Space(iLevel * iWidth + iRest) + Mid(aLine(iLine), iPos)
		EndIf

	Next

	sText = sZC_CS_JoinText(aLine(), iCount, sNL)
	FreeArray(aLine())	; cleanup
	ProcedureReturn sText
EndProcedure

; lines up the = (paragraphs) and the + (lines next to each other starting with the same word) of a whole text
; [ZC-CSArgs] + the arguments of adjacent calls (step 3)
; [ZC-Format] + the end-of-line comments (step 4) and the : of one-line Cases (step 5); the blank lines in a row and the
; line ends (when joined)
Procedure.s sZC_CS_AlignText(sText.s, sNL.s)
	Protected iCount.i, iIdx.i, iJdx.i, iStart.i, iEnd.i, iPos.i, iMax.i, iCol.i, iNth.i, iMost.i, iPlus.i, iAt.i
	Protected sOut.s, sWord.s, sHead.s, sRest.s, bCode.b
	Protected NewList liLines.s()
	Protected Dim aLine.s(0)
	Protected Dim aKind.i(0)										; 0 = code, 1 = blank, 2 = comment only

	; the lines (any line end) [ZC-CSFast] in one pass (was FindString / Mid per line: slow on big files)
	iCount = iZC_CS_SplitText(sText, aLine())
	ReDim aKind.i(iCount - 1)
	iIdx = 0

	For iIdx = 0 To iCount - 1
		sWord		= sZC_CS_TrimStart(aLine(iIdx))

		If sWord = ""
			aKind(iIdx) = 1
		ElseIf Left(sWord, 1) = ";"
			aKind(iIdx) = 2
		EndIf

	Next

	FreeList(liLines())

	; 1. the = of each paragraph
	If stZCCS\bAlignEq
		iIdx = 0

		While iIdx < iCount

			If aKind(iIdx) = 1
				iIdx + 1
				Continue
			EndIf

			iStart = iIdx												; a paragraph: up to the next blank line

			While iIdx < iCount And aKind(iIdx) <> 1
				iIdx + 1
			Wend

			iEnd	= iIdx - 1
			iMax	= -1
			iMost	= 0

			For iJdx = iStart To iEnd

				If aKind(iJdx) = 0
					iPos = iZC_CS_EqPos(aLine(iJdx))

					If iPos
						iMost + 1
						iAt = iZC_CS_ScreenWidth(sZC_CS_TrimEnd(Left(aLine(iJdx), iPos - 1)))
						If iAt > iMax : iMax = iAt : EndIf
					EndIf

				EndIf

			Next

			If iMost >= 2
				iCol = (iMax / 4 + 1) * 4								; the first tab stop after the longest left side

				For iJdx = iStart To iEnd

					If aKind(iJdx) = 0
						iPos = iZC_CS_EqPos(aLine(iJdx))

						If iPos
							sHead	= sZC_CS_TrimEnd(Left(aLine(iJdx), iPos - 1))
							sRest	= sZC_CS_TrimStart(Mid(aLine(iJdx), iPos + 1))

							If sRest = ""
								aLine(iJdx) = sHead + sZC_CS_TabsTo(sHead, iCol) + "="
							Else
								aLine(iJdx) = sHead + sZC_CS_TabsTo(sHead, iCol) + "= " + sRest
							EndIf

						EndIf

					EndIf

				Next

			EndIf

		Wend

	EndIf

	; 2. the + of lines next to each other that start with the same word
	If stZCCS\bAlignPlus
		iIdx = 0

		While iIdx < iCount

			If aKind(iIdx) <> 0 Or iZC_CS_PlusPos(aLine(iIdx), 1) = 0
				iIdx + 1
				Continue
			EndIf

			iStart	= iIdx
			sWord	= sZC_CS_LineWord(aLine(iIdx))
			iIdx + 1

			While iIdx < iCount And aKind(iIdx) = 0 And sZC_CS_LineWord(aLine(iIdx)) = sWord And iZC_CS_PlusPos(aLine(iIdx), 1) And Bool(iZC_CS_EqPos(aLine(iIdx)) > 0) = Bool(iZC_CS_EqPos(aLine(iStart)) > 0)	; [ZC-CSAudit] not iA + 1 beside iA = iB + 1
				iIdx + 1
			Wend

			iEnd = iIdx - 1

			If iEnd > iStart And sWord <> ""
				iMost = 0

				For iJdx = iStart To iEnd
					iZC_CS_PlusPos(aLine(iJdx), 1, @iPlus)
					If iPlus > iMost : iMost = iPlus : EndIf
				Next

				For iNth = 1 To iMost										; the 1st + of each line, then the 2nd ...
					iMax = -1

					For iJdx = iStart To iEnd
						iPos = iZC_CS_PlusPos(aLine(iJdx), iNth)

						If iPos
							iAt = iZC_CS_ScreenWidth(sZC_CS_TrimEnd(Left(aLine(iJdx), iPos - 1)))
							If iAt > iMax : iMax = iAt : EndIf
						EndIf

					Next

					If iMax < 0
						Continue
					EndIf

					iCol = (iMax / 4 + 1) * 4

					For iJdx = iStart To iEnd
						iPos = iZC_CS_PlusPos(aLine(iJdx), iNth)

						If iPos
							sHead		= sZC_CS_TrimEnd(Left(aLine(iJdx), iPos - 1))
							sRest		= sZC_CS_TrimStart(Mid(aLine(iJdx), iPos + 1))
							aLine(iJdx)	= sHead + sZC_CS_TabsTo(sHead, iCol) + "+ " + sRest
						EndIf

					Next

				Next

			EndIf

		Wend

	EndIf

	; 2b. [ZC-CSPlusEnd] added 04/12/2026 - a long expression over several lines: the + that ends each line in one column,
	;     a tab after the longest of them. Rule 2 needs the lines to start with the same word, so lines that start with a
	;     string (~"..." +) were left as they were (Zeb's ZC_MCP_Server.pb)
	If stZCCS\bAlignPlus
		iIdx = 0

		While iIdx < iCount

			If aKind(iIdx) <> 0 Or iZC_CS_EndPlus(aLine(iIdx)) = 0
				iIdx + 1
				Continue
			EndIf

			iStart = iIdx

			While iIdx < iCount And aKind(iIdx) = 0 And iZC_CS_EndPlus(aLine(iIdx))
				iIdx + 1
			Wend

			iEnd = iIdx - 1

			If iEnd > iStart
				iMax = -1

				For iJdx = iStart To iEnd
					iPos	= iZC_CS_EndPlus(aLine(iJdx))
					iAt		= iZC_CS_ScreenWidth(sZC_CS_TrimEnd(Left(aLine(iJdx), iPos - 1)))
					If iAt > iMax : iMax = iAt : EndIf
				Next

				iCol = (iMax / 4 + 1) * 4

				For iJdx = iStart To iEnd
					iPos	= iZC_CS_EndPlus(aLine(iJdx))
					sHead	= sZC_CS_TrimEnd(Left(aLine(iJdx), iPos - 1))
					sRest	= Trim(Trim(Mid(aLine(iJdx), iPos + 1), #TAB$))			; a ; comment, or nothing

					If sRest = ""
						aLine(iJdx) = sHead + sZC_CS_TabsTo(sHead, iCol) + "+"
					Else
						aLine(iJdx) = sHead + sZC_CS_TabsTo(sHead, iCol) + "+" + #TAB$ + sRest
					EndIf

				Next

			EndIf

		Wend

	EndIf

	; 3. [ZC-CSArgs] the arguments of adjacent calls of the same procedure, in columns (after the + columns: a run
	; with tabs inside an argument already is left alone)
	If stZCCS\bAlignArgs
		ZC_CS_AlignArgs(aLine(), aKind(), iCount)
	EndIf

	; 4. [ZC-Format] the : of one-line Cases next to each other (Case 1 : ... / Case 22 : ...), in one column
	If stZCCS\bAlignCaseColon
		iIdx = 0

		While iIdx < iCount
			sWord = sZC_CS_LineWord(aLine(iIdx))

			If aKind(iIdx) <> 0 Or (sWord <> "case" And sWord <> "default") Or iZC_CS_ColonPos(aLine(iIdx)) = 0
				iIdx + 1
				Continue
			EndIf

			iStart = iIdx

			While iIdx < iCount And aKind(iIdx) = 0 And (sZC_CS_LineWord(aLine(iIdx)) = "case" Or sZC_CS_LineWord(aLine(iIdx)) = "default") And iZC_CS_ColonPos(aLine(iIdx))
				iIdx + 1
			Wend

			iEnd = iIdx - 1

			If iEnd > iStart
				iMax = -1

				For iJdx = iStart To iEnd
					iAt = iZC_CS_ScreenWidth(sZC_CS_TrimEnd(Left(aLine(iJdx), iZC_CS_ColonPos(aLine(iJdx)) - 1)))
					If iAt > iMax : iMax = iAt : EndIf
				Next

				iCol = (iMax / 4 + 1) * 4

				For iJdx = iStart To iEnd
					iPos		= iZC_CS_ColonPos(aLine(iJdx))
					sHead		= sZC_CS_TrimEnd(Left(aLine(iJdx), iPos - 1))
					sRest		= sZC_CS_TrimStart(Mid(aLine(iJdx), iPos + 1))
					aLine(iJdx)	= sHead + sZC_CS_TabsTo(sHead, iCol) + ": " + sRest
				Next

			EndIf

		Wend

	EndIf

	; 5. [ZC-Format] the ; comments at the ends of code lines, per paragraph (between blank lines), in one column - lines
	;    whose code is wider than the argument width limit (iArgsWidth) are left out, so one long line doesn't push them all
	If stZCCS\bAlignComments
		Protected Dim aOp.i(0)
		Protected Dim aDp.i(0)
		Protected Dim aCodeEnd.i(iCount - 1)
		Protected iCodeEnd.i, iWide.i = stZCCS\iArgsWidth

		If iWide <= 0 : iWide = 120 : EndIf

		For iIdx = 0 To iCount - 1		; where each code line's comment starts (-1 = none)
			aCodeEnd(iIdx) = -1

			If aKind(iIdx) = 0 And FindString(aLine(iIdx), ";")

				If iZC_CS_ScanOps(aLine(iIdx), Chr(1), aOp(), aDp(), @iCodeEnd) >= 0 And iCodeEnd < Len(aLine(iIdx)) And Trim(Trim(Left(aLine(iIdx), iCodeEnd)), #TAB$) <> ""

					If iZC_CS_ScreenWidth(sZC_CS_TrimEnd(Left(aLine(iIdx), iCodeEnd))) <= iWide
						aCodeEnd(iIdx) = iCodeEnd
					EndIf

				EndIf

			EndIf

		Next

		iIdx = 0

		While iIdx < iCount

			If aKind(iIdx) = 1
				iIdx + 1
				Continue
			EndIf

			iStart = iIdx

			While iIdx < iCount And aKind(iIdx) <> 1
				iIdx + 1
			Wend

			iEnd	= iIdx - 1
			iMax	= -1
			iMost	= 0

			For iJdx = iStart To iEnd

				If aCodeEnd(iJdx) >= 0
					iMost + 1
					iAt = iZC_CS_ScreenWidth(sZC_CS_TrimEnd(Left(aLine(iJdx), aCodeEnd(iJdx))))
					If iAt > iMax : iMax = iAt : EndIf
				EndIf

			Next

			If iMost >= 2
				iCol = (iMax / 4 + 1) * 4

				For iJdx = iStart To iEnd

					If aCodeEnd(iJdx) >= 0
						sHead		= sZC_CS_TrimEnd(Left(aLine(iJdx), aCodeEnd(iJdx)))
						sRest		= Mid(aLine(iJdx), aCodeEnd(iJdx) + 1)
						aLine(iJdx)	= sHead + sZC_CS_TabsTo(sHead, iCol) + sRest
					EndIf

				Next

			EndIf

		Wend

		FreeArray(aOp()) : FreeArray(aDp()) : FreeArray(aCodeEnd())
	EndIf

	; back together, with the editor's line end [ZC-CSFast] in one go [ZC-Format] + blank lines in a row, line ends
	sOut = sZC_CS_JoinText(aLine(), iCount, sNL, stZCCS\iMaxBlank, stZCCS\bTrimEnd)

	FreeArray(aLine())
	FreeArray(aKind())
	ProcedureReturn sOut
EndProcedure

; [ZC-BlankGroups] for ZC_CS_BlankLines(): how a code line joins the statements before it.
; Returns 0 = a block's own line (If, Case, EndIf ...: the block rules decide), 1 = a declaration
; (Protected / Global ...), 2 = a line that sets a value, 3 = any other statement (a call ...)
Procedure.i iZC_CS_StatementKind(sLine.s)
	Protected sWord.s = sZC_CS_LineWord(sLine)

	Select sWord
		Case "if", "elseif", "else", "endif", "for", "foreach", "next", "while", "wend", "repeat", "until", "forever",
		     "select", "case", "default", "endselect", "with", "endwith", "procedure", "procedurec", "proceduredll",
		     "procedurecdll", "endprocedure", "procedurereturn", "break", "continue", "end", "goto", "gosub", "return",
		     "structure", "endstructure", "structureunion", "endstructureunion", "interface", "endinterface",
		     "enumeration", "enumerationbinary", "endenumeration", "macro", "endmacro", "module", "endmodule",
		     "declaremodule", "enddeclaremodule", "usemodule", "unusemodule", "datasection", "enddatasection", "data",
		     "import", "importc", "endimport", "compilerif", "compilerelse", "compilerelseif", "compilerendif",
		     "compilerselect", "compilercase", "compilerdefault", "compilerendselect", "declare", "declarec",
		     "declaredll", "declarecdll", "prototype", "prototypec", "xincludefile", "includefile", "includebinary",
		     "includepath", "enableexplicit", "disableexplicit", "enabledebugger", "disabledebugger", "enableasm",
		     "disableasm", "calldebugger", "debuglevel", ""
			ProcedureReturn 0
		Case "protected", "global", "define", "static", "shared", "threaded", "dim", "redim", "newlist", "newmap"
			ProcedureReturn 1
	EndSelect

	If iZC_CS_EqPos(sLine)
		ProcedureReturn 2
	EndIf

	ProcedureReturn 3
EndProcedure

; does the line go on onto the next one? (its code ends with , + - * / | & ( = or And / Or)
Procedure.b bZC_CS_GoesOn(sLine.s)
	Protected Dim aPos.i(4)
	Protected Dim aDepth.i(4)
	Protected iCodeEnd.i, sCode.s, sLast.s, sLow.s

	iZC_CS_ScanOps(sLine, ";", aPos(), aDepth(), @iCodeEnd)		; only *iCodeEnd is wanted
	FreeArray(aPos())
	FreeArray(aDepth())
	sCode	= sZC_CS_TrimEnd(Left(sLine, iCodeEnd))
	sLast	= Right(sCode, 1)
	sLow	= LCase(sCode)

	If sLast <> "" And FindString(",+-*/|&(=", sLast)
		ProcedureReturn #True
	EndIf

	ProcedureReturn Bool(Right(sLow, 4) = " and" Or Right(sLow, 3) = " or")
EndProcedure

; [ZC-BlankGroups] the blank line wishes (aWant(), as ZC_CS_BlankLines() keeps them: -1 = no rule, else that
; many blank lines before the line) for comment lines and groups of statements
Procedure ZC_CS_BlankWants(Array aLine.s(1), Array aKind.i(1), Array aWant.i(1), n.i)
	Protected k.i, iKind.i, iGroup.i = -1, sKeys.s, sWord.s, sKey.s, bJoin.b, bNearAlone.b, iKey.i

	For k = 0 To n - 1

		Select aKind(k)

			Case 2												; a comment line
				bNearAlone = Bool((k > 0 And aKind(k - 1) = 3) Or (k + 1 < n And aKind(k + 1) = 3))	; in a Structure ...: left alone

				If stZCCS\bBlankComments And bNearAlone = #False

					If k > 0 And aKind(k - 1) = 0 And aWant(k) < 1		; code right above the comment run
						aWant(k) = 1
					EndIf

					; the end of the comment run, code next: a blank line - unless that code is a block's first line
					; (If, Procedure ...), which the comments belong to
					If k + 1 < n And aKind(k + 1) = 0 And iZC_CS_StatementKind(aLine(k + 1)) <> 0 And aWant(k + 1) < 1
						aWant(k + 1) = 1
					EndIf

				EndIf

				iGroup	= -1
				sKeys	= ""

			Case 0												; code
				iKind = iZC_CS_StatementKind(aLine(k))
				sWord = sZC_CS_LineWord(aLine(k))

				If iKind = 0									; a block's own line: the block rules decide
					iGroup	= -1
					sKeys	= ""
					Continue
				EndIf

				If iGroup < 0									; the first statement of a group
					iGroup	= iKind
					sKeys	= "|" + sWord + "|"
					Continue
				EndIf

				If k > 0 And aKind(k - 1) = 0 And bZC_CS_GoesOn(aLine(k - 1))
					Continue									; the line before goes on onto this one: the same statement
				EndIf

				; the same group: declarations together, lines that set a value together, the same first word,
				; or a line that uses a name the group starts with (SendMessage_(..., @hditem) after hditem\mask = ...)
				bJoin = Bool((iKind = iGroup And iKind <> 3) Or FindString(sKeys, "|" + sWord + "|"))

				If bJoin = #False

					For iKey = 2 To CountString(sKeys, "|")
						sKey = StringField(sKeys, iKey, "|")

						If sKey <> "" And bZC_CS_HasWord(aLine(k), sKey)
							bJoin = #True
							Break
						EndIf

					Next

				EndIf

				If bJoin

					If FindString(sKeys, "|" + sWord + "|") = 0
						sKeys + sWord + "|"
					EndIf

					iGroup = iKind
				Else

					If stZCCS\bBlankGroups And aKind(k - 1) = 0 And aWant(k) < 1
						aWant(k) = 1									; a new group of statements
					EndIf

					iGroup	= iKind
					sKeys	= "|" + sWord + "|"
				EndIf

			Default												; blank, or inside a Structure ... block
				iGroup	= -1
				sKeys	= ""

		EndSelect

	Next

EndProcedure

; [ZC-CSCase] added - is it a one-line Case (Case 1 : sRow = "..."): a ":" after it, outside strings and comments
; (not a Module:: name)? Those stay together, with no blank lines between them.
Procedure.b bZC_CS_OneLineCase(sLine.s)
	Protected iPos.i = 1, iLen.i = Len(sLine), sChar.s

	While iPos <= iLen
		sChar = Mid(sLine, iPos, 1)

		Select sChar
			Case ";"
				Break
			Case #DQUOTE$

				If iPos > 1 And Mid(sLine, iPos - 1, 1) = "~"				; ~"..." with \" inside
					iPos + 1

					While iPos <= iLen And Mid(sLine, iPos, 1) <> #DQUOTE$

						If Mid(sLine, iPos, 1) = "\"
							iPos + 1
						EndIf

						iPos + 1
					Wend

				Else
					iPos = FindString(sLine, #DQUOTE$, iPos + 1)
				EndIf

				If iPos = 0
					Break
				EndIf

			Case "'"
				iPos = FindString(sLine, "'", iPos + 1)

				If iPos = 0
					Break
				EndIf

			Case ":"

				If Mid(sLine, iPos + 1, 1) = ":"
					iPos + 1												; Module::Name
				Else
					ProcedureReturn #True
				EndIf

		EndSelect

		iPos + 1
	Wend

	ProcedureReturn #False
EndProcedure

; [ZC-CodeStyle2] the blank lines: lOut() -> the same lines with the blank line rules applied
Procedure ZC_CS_BlankLines(List lOut.s(), List lFirst.s(), List lKind.i())
	Protected n.i = ListSize(lOut()), k.i, p.i, iBlanks.i, bFirst.i, iWant.i, iPair.i	; [ZC-StylerPairs] + iPair
	Protected iSelDepth.i						; [ZC-CSCase] how many Selects deep line k is
	Protected Dim aSelMulti.b(16)				; [ZC-CSCase] per open Select: has it a Case of more than one line?
	Protected Dim aLine.s(n)
	Protected Dim aFirst.s(n)
	Protected Dim aKind.i(n)
	Protected Dim aWant.i(n)
	Protected NewList lNew.s()

	; aKind: 0 = code, 1 = blank, 2 = comment only, 3 = inside a Structure ... block (left alone)
	k = 0
	ResetList(lFirst())
	ResetList(lKind())

	ForEach lOut()
		NextElement(lFirst())
		NextElement(lKind())
		aLine(k)	= lOut()
		aFirst(k)	= lFirst()
		aKind(k)	= lKind()
		aWant(k)	= -1		; -1 = no rule, 1 = at least one blank line before, 2 = exactly two
		k + 1
	Next

	; [ZC-StylerPairs] changed - the table decides (was fixed: 2 round procedures, 1 round If / For ...);
	; each rule asks for exactly that many blank lines, and where two meet the bigger one wins
	For k = 0 To n - 1

		If (aKind(k) <> 0 And aKind(k) <> 3) Or aFirst(k) = ""
			Continue
		EndIf

		For iPair = 0 To #ZC_CS_Pairs - 1

			If stZCCS\bPairOn[iPair] = 0
				Continue
			EndIf

			If aKind(k) = 3 And sZC_CS_Pair(iPair, 7) <> "1"
				Continue			; inside a Structure / Macro ...: only those blocks' own first / last lines
			EndIf

			If FindString(sZC_CS_Pair(iPair, 2), "|" + aFirst(k) + "|")
				; the block's first line - the comments right above it belong to it
				p = k

				While p > 0 And aKind(p - 1) = 2
					p - 1
				Wend

				If stZCCS\iPairBefore[iPair] > aWant(p)
					aWant(p) = stZCCS\iPairBefore[iPair]
				EndIf

				Break
			ElseIf FindString(sZC_CS_Pair(iPair, 3), "|" + aFirst(k) + "|")
				; the block's last line - the next line that isn't blank gets the blank lines before it
				p = k + 1

				While p < n And aKind(p) = 1
					p + 1
				Wend

				If p < n And stZCCS\iPairAfter[iPair] > aWant(p)
					aWant(p) = stZCCS\iPairAfter[iPair]
				EndIf

				Break
			EndIf

		Next

		; [ZC-CSCase] the Case / Default blocks of a Select: "before" blank lines above each Case (the comments right
		; above it belong to it), "after" blank lines above the EndSelect, after the last Case. One-line Cases are left
		; together, and a Select with only those gets no blank line before its EndSelect either.
		If aKind(k) = 0

			Select aFirst(k)
				Case "select"
					iSelDepth + 1

					If iSelDepth > ArraySize(aSelMulti())
						ReDim aSelMulti(iSelDepth + 16)
					EndIf

					aSelMulti(iSelDepth) = #False
				Case "case", "default"

					If iSelDepth > 0 And (stZCCS\bCaseOneTogether = #False Or bZC_CS_OneLineCase(aLine(k)) = #False)	; [ZC-CSCase2] one-liners too, unless ticked
						aSelMulti(iSelDepth) = #True

						If stZCCS\bPairOn[#ZC_CS_PairCase]
							p = k

							While p > 0 And aKind(p - 1) = 2
								p - 1
							Wend

							If stZCCS\iPairBefore[#ZC_CS_PairCase] > aWant(p)
								aWant(p) = stZCCS\iPairBefore[#ZC_CS_PairCase]
							EndIf

						EndIf

					EndIf

				Case "endselect"

					If iSelDepth > 0

						If stZCCS\bPairOn[#ZC_CS_PairCase] And aSelMulti(iSelDepth) And stZCCS\iPairAfter[#ZC_CS_PairCase] > aWant(k)
							aWant(k) = stZCCS\iPairAfter[#ZC_CS_PairCase]
						EndIf

						iSelDepth - 1
					EndIf

			EndSelect

		EndIf

	Next

	; [ZC-BlankGroups] blank lines round comment lines and between groups of different statements
	If stZCCS\bBlankComments Or stZCCS\bBlankGroups
		ZC_CS_BlankWants(aLine(), aKind(), aWant(), n)
	EndIf

	; put it together: the blank lines in front of each line as wanted
	iBlanks	= 0
	bFirst	= #True
	iZCCSLayoutLines = 0

	For k = 0 To n - 1

		If aKind(k) = 1
			iBlanks + 1
			Continue
		EndIf

		iWant = iBlanks

		If bFirst = #False And aWant(k) >= 0
			iWant = aWant(k)		; [ZC-StylerPairs] exactly as many as the rule says (was: 2 exactly / at least 1)
		EndIf

		If iWant <> iBlanks
			iZCCSLayoutLines + 1
		EndIf

		While iWant > 0
			AddElement(lNew())
			lNew() = ""
			iWant - 1
		Wend

		AddElement(lNew())
		lNew()	= aLine(k)
		iBlanks	= 0
		bFirst	= #False
	Next

	While iBlanks > 0		; the blank lines at the end stay
		AddElement(lNew())
		lNew() = ""
		iBlanks - 1
	Wend

	CopyList(lNew(), lOut())
	FreeList(lNew())
	FreeArray(aLine())
	FreeArray(aFirst())
	FreeArray(aKind())
	FreeArray(aWant())
	FreeArray(aSelMulti())		; [ZC-CSCase]
EndProcedure

; [ZC-CSProject] the line end for one file: its own in a whole project, else the one given
Procedure.s sZC_CS_FileNL(iFile.i, sNL.s)

	If iZCCSFiles > 1 And iFile <= ArraySize(ZCCSNL()) And ZCCSNL(iFile) <> ""
		ProcedureReturn ZCCSNL(iFile)
	EndIf

	ProcedureReturn sNL
EndProcedure

; [ZC-CSProject] one file's rebuilt lines -> its text: the blank line rules, joined, the = and + columns
; (iZCCSLayoutLines holds this file's blank line changes afterwards)
Procedure.s sZC_CS_PartText(List lPartOut.s(), List lPartFirst.s(), List lPartKind.i(), sPartNL.s)
	Protected sOut.s, i.i, iT.i

	iT = ElapsedMilliseconds()		; [ZC-CSTiming]
	ZC_CS_BlankLines(lPartOut(), lPartFirst(), lPartKind())		; [ZC-CodeStyle2] [ZC-StylerPairs] always: each kind has its own on / off
	ZC_CS_TimeAdd("   layout: blank lines", iT)
	iT = ElapsedMilliseconds()

	; joined in one go (adding line by line to one big string gets slow on long files)
	; [ZC-CSFast] joined in one go (sOut + ... per line was slow on big files)
	Protected Dim aJoin.s(ListSize(lPartOut()))
	i = 0

	ForEach lPartOut()
		aJoin(i) = lPartOut()
		i + 1
	Next

	sOut = sZC_CS_JoinText(aJoin(), i, sPartNL)
	FreeArray(aJoin())
	ZC_CS_TimeAdd("   layout: lines joined into one text", iT)		; [ZC-CSTiming]
	iT = ElapsedMilliseconds()

	If stZCCS\bAlignEq Or stZCCS\bAlignPlus Or stZCCS\bAlignArgs Or stZCCS\bAlignComments Or stZCCS\bAlignCaseColon Or stZCCS\iMaxBlank Or stZCCS\bTrimEnd		; [ZC-AlignEq3] the = and + columns (done once more after the Auto Indent) [ZC-CSArgs] + the argument columns [ZC-Format] + comments, Case colons, blank lines, line ends
		sOut = sZC_CS_AlignText(sOut, sPartNL)
	EndIf
	ZC_CS_TimeAdd("   layout: = + and argument columns", iT)		; [ZC-CSTiming]

	ProcedureReturn sOut
EndProcedure

; [ZC-CSSplit] added 25/11/2026 - a line split at its colons into lStmt(), one statement each (a comment stays on the last
; one), each indented: the first as the line was, then one tab more after an If / For / Case ... and one less at an
; EndIf / Next / Else ... (the IDE's Auto Indent puts them right after Apply anyway). Returns how many; 1 = left as it is:
; no colon, a label (Name:), an asm line (!), or kept by the options (a Case with one simple statement, a short block)
Procedure.i iZC_CS_SplitColons(sLine.s, List lStmt.s())
	Protected NewList lTok.ZC_CSTok(), NewList lPart.s(), NewList sWord.s()
	Protected sIndent.s, sCur.s, iLevel.i, iCount.i, sFirst.s, sLast.s, sRest.s
	Protected sOpen.s	= "|if|for|foreach|while|repeat|select|with|case|default|else|elseif|compilerif|compilerelse|compilerelseif|compilerselect|compilercase|"
	Protected sClose.s	= "|endif|next|wend|until|forever|endselect|endwith|else|elseif|case|default|compilerendif|compilerelse|compilerelseif|compilerendselect|compilercase|"
	Protected sBlock.s	= "|if|for|foreach|while|repeat|select|with|"

	ClearList(lStmt())
	sIndent = Left(sLine, Len(sLine) - Len(sZC_CS_TrimStart(sLine)))

	If FindString(sLine, ":") = 0 Or Left(sZC_CS_TrimStart(sLine), 1) = "!"
		FreeList(lTok()) : FreeList(lPart()) : FreeList(sWord())
		ProcedureReturn 1
	EndIf

	; the statements: the text between the colons (":" tokens - "::" is a token of its own, strings and comments are
	; whole tokens, so a colon inside them is never seen)
	ZC_CS_Tokenize(sZC_CS_TrimStart(sLine), lTok())

	ForEach lTok()

		; [ZC-CSAudit] added 10/12/2026 - a label after something else ("r = 5 : Skip: : r + 1"): splitting took its colon away,
		; so the line stays as it is
		If lTok()\iKind = #ZC_CS_Other And lTok()\sText = ":" And ListSize(lPart()) > 0 And Trim(Trim(sCur), #TAB$) <> ""
			sLast = LCase(Trim(Trim(sCur), #TAB$))

			If sLast = sZC_CS_LineWord(sCur) And Left(sLast, 1) <> "*" And Left(sLast, 1) <> "#" And FindString(sLast, "$") = 0 And FindString(#ZC_CS_Keywords$, "|" + sLast + "|") = 0
				FreeList(lTok()) : FreeList(lPart()) : FreeList(sWord())
				ProcedureReturn 1
			EndIf

			sLast = ""
		EndIf

		If lTok()\iKind = #ZC_CS_Other And lTok()\sText = ":"
			AddElement(lPart())
			lPart() = Trim(sCur)
			sCur = ""
		Else
			sCur + lTok()\sText
		EndIf

	Next

	AddElement(lPart())
	lPart() = Trim(sCur)

	; empty ones out (Case 1 :  ... "a :: b" can't happen: :: is one token)
	ForEach lPart()

		If lPart() = ""
			DeleteElement(lPart())
		EndIf

	Next

	iCount = ListSize(lPart())

	If iCount < 2
		FreeList(lTok()) : FreeList(lPart()) : FreeList(sWord())
		ProcedureReturn 1
	EndIf

	ForEach lPart()
		AddElement(sWord())
		sWord() = sZC_CS_LineWord(lPart())
	Next

	FirstElement(lPart())
	FirstElement(sWord())
	sFirst = sWord()

	; a label: Name: (a word that isn't a keyword, alone before the first colon)
	If FindString(#ZC_CS_Keywords$, "|" + sFirst + "|") = 0 And FindString(sFirst, "$") = 0 And LCase(lPart()) = sFirst
		FreeList(lTok()) : FreeList(lPart()) : FreeList(sWord())
		ProcedureReturn 1
	EndIf

	; a Case / Default with one simple statement stays on its line
	If stZCCS\bSplitKeepCase And (sFirst = "case" Or sFirst = "default") And iCount = 2
		LastElement(sWord())

		If FindString(sBlock, "|" + sWord() + "|") = 0
			FreeList(lTok()) : FreeList(lPart()) : FreeList(sWord())
			ProcedureReturn 1
		EndIf

	EndIf

	; a short block on one line stays (If x : y = 1 : EndIf) - after a Case too: the Case on its line, the block on the next
	If stZCCS\bSplitKeepShort
		LastElement(sWord())
		sLast = sWord()

		If iCount <= 4 And FindString(sBlock, "|" + sFirst + "|") And FindString(sClose, "|" + sLast + "|") And sLast <> "case" And sLast <> "default"
			FreeList(lTok()) : FreeList(lPart()) : FreeList(sWord())
			ProcedureReturn 1
		EndIf

		If (sFirst = "case" Or sFirst = "default") And iCount >= 3 And iCount <= 5
			SelectElement(sWord(), 1)

			If FindString(sBlock, "|" + sWord() + "|") And FindString(sClose, "|" + sLast + "|")
				FirstElement(lPart())
				AddElement(lStmt())
				lStmt() = sIndent + lPart()

				While NextElement(lPart())

					If sRest <> ""
						sRest + " : "
					EndIf

					sRest + lPart()
				Wend

				AddElement(lStmt())
				lStmt() = sIndent + #TAB$ + sRest
				FreeList(lTok()) : FreeList(lPart()) : FreeList(sWord())
				ProcedureReturn 2
			EndIf

		EndIf

	EndIf

	; one statement per line, indented by the blocks they open and close
	FirstElement(sWord())

	ForEach lPart()

		If ListIndex(lPart()) > 0
			SelectElement(sWord(), ListIndex(lPart()) - 1)

			If FindString(sOpen, "|" + sWord() + "|")	; the one before opens a block
				iLevel + 1
			EndIf

			SelectElement(sWord(), ListIndex(lPart()))

			If FindString(sClose, "|" + sWord() + "|") And iLevel > 0	; this one closes it
				iLevel - 1
			EndIf

		EndIf

		AddElement(lStmt())
		lStmt() = sIndent + LSet("", iLevel, #TAB$) + lPart()
	Next

	FreeList(lTok())
	FreeList(lPart())
	FreeList(sWord())
	ProcedureReturn ListSize(lStmt())
EndProcedure

Procedure.s sZC_CS_Rebuild(sNL.s)
	Protected sOut.s, iLine.i, iT.i, n.i, i.i, j.i, sText.s, sLow.s, sKey.s, bDecl.i, bDone.i, sLine.s, iMode.i, sProc.s
	Protected *V.ZC_CSVar
	Protected Dim aT.ZC_CSTok(0)
	Protected NewMap mDeclared.i()
	Protected NewMap mRealDecl.i()		; [ZC-CSDollarProc] declared in this file
	Protected NewMap mDollarSeen.i()	; [ZC-CSDollarProc] procedure@key: its .s given in that procedure
	Protected NewList lOut.s()
	Protected NewList lFirst.s()		; [ZC-CodeStyle2] each line's first word (lower case)
	Protected NewList lKind.i()			; [ZC-CodeStyle2] 0 = code, 1 = blank, 2 = comment only, 3 = left alone
	Protected sOp.s, iCut.i, iFirst.i, iK.i, bOneLine.i, sWord.s
	Protected NewList lFile.i()			; [ZC-CSProject] each line's file
	Protected NewList lPartOut.s()		; [ZC-CSProject] one file's part of lOut(), lFirst(), lKind()
	Protected NewList lPartFirst.s()
	Protected NewList lPartKind.i()
	Protected iFile.i, iLayout.i
	Protected sLineFirst.s				; [ZC-CSPtrType] the line's first word (lower case)
	Protected NewList lSplit.s()		; [ZC-CSSplit] the line's statements

	iZCCSTypeDrops = 0
	iZCCSPtrTypes  = 0				; [ZC-CSPtrType]
	iZCCSSplits    = 0				; [ZC-CSSplit]
	ClearMap(ZCCSUseIn())				; [ZC-CSProject]

	ForEach ZCCSVars()
		ZCCSVars()\iCount = 0
	Next

	ForEach ZCCSProcs()
		ZCCSProcs()\iCount = 0
	Next

	iT = ElapsedMilliseconds()		; [ZC-CSTiming]

	ForEach ZCCSLines()

		If ListIndex(ZCCSLines()) & 63 = 0		; [ZC-CSProgress] 60 - 95 %: writing the lines
			ZC_CS_Prog(60 + ListIndex(ZCCSLines()) * 35 / ListSize(ZCCSLines()))
		EndIf

		iLine	= ListIndex(ZCCSLines())
		iMode	= ZCCSLines()\iMode
		sProc	= ZCCSLines()\sProc
		n		= ListSize(ZCCSLines()\lTok())
		ReDim aT(n)
		i		= 0

		ForEach ZCCSLines()\lTok()
			aT(i) = ZCCSLines()\lTok()
			i + 1
		Next

		; [ZC-CSPtrType] the line's first word: a Shared line gets no .Integer
		sLineFirst = ""

		For j = 0 To n - 1

			If aT(j)\iKind = #ZC_CS_Ident
				sLineFirst = LCase(aT(j)\sText)
				Break
			EndIf

		Next

		sLine	= ""
		i		= 0

		While i < n
			sText = aT(i)\sText

			If aT(i)\iKind = #ZC_CS_Ident And aT(i)\iCtx = #ZC_CS_Plain And iMode <> 2
				sLow	= LCase(sText)
				bDone	= #False

				If iMode = 0
					; [ZC-CSParenKey] "name(" (or "name.type(" where declared) is an array / list / map - looked up as name()
					; first; a plain name without "(" never finds one
					j = i + 1

					If j + 1 < n And aT(j)\sText = "." And aT(j + 1)\iKind = #ZC_CS_Ident
						j + 2

						; [ZC-CSModType] a module's type: "List llNew.ZCModTpl::TEMPLATEITEM()" (it stopped at the module
						; name, so the declaration kept llNew while its uses became liNew - ZC_ModuleTemplates.pb)
						Repeat

							If j + 1 < n And aT(j)\sText = "::" And aT(j + 1)\iKind = #ZC_CS_Ident
								j + 2
							ElseIf j + 2 < n And aT(j)\sText = ":" And aT(j + 1)\sText = ":" And aT(j + 2)\iKind = #ZC_CS_Ident
								j + 3
							Else
								Break
							EndIf

						ForEver

					EndIf

					While j < n And aT(j)\iKind = #ZC_CS_Space
						j + 1
					Wend

					sKey = ""

					If j < n And aT(j)\sText = "("
						sKey = sZC_CS_KeyFor(sProc, sLow + "()")
					EndIf

					If sKey = ""
						sKey = sZC_CS_KeyFor(sProc, sLow)
					EndIf

					; [ZC-CSCall] a plain variable's name with "(" after it is a call, not the variable: PB names don't
					; care about case, so a parameter windowID.i made WindowID(...) - PB's own function - iWindowID(...)
					If sKey <> ""
						*V	= FindMapElement(ZCCSVars(), sKey)
						j	= i + 1

						While j < n And aT(j)\iKind = #ZC_CS_Space
							j + 1
						Wend

						If *V\iKind = 0 And j < n And aT(j)\sText = "("
							sKey = ""
						EndIf

					EndIf

					If sKey <> ""
						*V		= FindMapElement(ZCCSVars(), sKey)
						bDecl	= Bool(FindMapElement(ZCCSDeclPos(), Str(iLine) + ":" + Str(i)) <> 0)
						bDone	= #True
						*V\iCount + 1

						If iZCCSFiles > 1			; [ZC-CSProject] which files use it
							ZCCSUseIn("v:" + sKey + "@" + Str(ZCCSLines()\iFile)) = 1
						EndIf


						If *V\bUse And *V\sNew <> "" And *V\sWhy = ""
							sText = *V\sNew
						EndIf

						; [ZC-CSDollarFirst] a Name$ never declared (MainFileName$ = ...) loses its $: its first use gets the
						; .s instead, or it turns into an integer ("a string into a numerical variable", CompilerWindow.pb)
						; [ZC-CSDollarProc] ... and once in each procedure when it isn't declared in this file: a Global
						; SourcePath$ of the IDE is an implicit (integer) local in the standalone debugger, which uses the
						; same file without it (PureBasicDebugger\Misc.pb: "a string into a numerical variable")
						If bDecl Or (*V\bAddType And *V\bUse And *V\sWhy = "" And FindMapElement(mRealDecl(), sKey) = 0 And FindMapElement(mDollarSeen(), sProc + "@" + sKey) = 0)

							If bDecl
								mRealDecl(sKey) = 1
							Else
								mDollarSeen(sProc + "@" + sKey) = 1
							EndIf

							mDeclared(sKey) = 1

							If *V\bUse And *V\sWhy = "" And *V\bAddType
								sText + ".s"
							EndIf

							; [ZC-CSPtrType] a *pointer declared without a type gets .Integer here (Protected *pMem.Integer), procedure
							; parameters too (tested: Declare Foo(*p) still matches Procedure Foo(*p.Integer) - only the other way round
							; fails). Not a Shared line: Shared *p.Integer next to an untyped Global *p is "declared with another type"
							If bDecl And stZCCS\bPtrType And iMode = 0 And *V\iKind = 0 And *V\sType = "" And Left(*V\sName, 1) = "*" And sLineFirst <> "shared"

								If i + 1 >= n Or aT(i + 1)\sText <> "."
									sText			+ ".Integer"
									iZCCSPtrTypes	+ 1
								EndIf

							EndIf

						ElseIf stZCCS\bTypeOnce And FindMapElement(mDeclared(), sKey) And i + 2 < n

							; a ".type" after the name where it isn't being declared: taken off
							If aT(i + 1)\sText = "." And aT(i + 2)\iKind = #ZC_CS_Ident And aT(i + 2)\iCtx = #ZC_CS_Type
								j = i + 3

								If j < n And aT(j)\sText = "{"

									While j < n And aT(j)\sText <> "}"
										j + 1
									Wend

									j + 1
								EndIf

								; [ZC-CSBareType] "clipboard.s" alone as a statement: the type is all there is - without it,
								; "sClipboard" on its own is a syntax error (grid.pbi), so it stays
								iK = i - 1

								While iK >= 0 And aT(iK)\iKind = #ZC_CS_Space
									iK - 1
								Wend

								iFirst = j

								While iFirst < n And aT(iFirst)\iKind = #ZC_CS_Space
									iFirst + 1
								Wend

								If (iK < 0 Or aT(iK)\sText = ":") And (iFirst >= n Or aT(iFirst)\sText = ":" Or aT(iFirst)\iKind = #ZC_CS_Comment)
									sLine	+ sText
									i		+ 1
									Continue
								EndIf

								sLine	+ sText
								i		= j
								iZCCSTypeDrops + 1
								Continue
							EndIf

						EndIf

					EndIf

				EndIf

				If bDone = #False And FindMapElement(ZCCSProcs(), sLow)
					ZCCSProcs()\iCount + 1

					If iZCCSFiles > 1					; [ZC-CSProject]
						ZCCSUseIn("p:" + sLow + "@" + Str(ZCCSLines()\iFile)) = 1
					EndIf


					If ZCCSProcs()\bUse And ZCCSProcs()\sNew <> "" And ZCCSProcs()\sWhy = ""
						sText = ZCCSProcs()\sNew
					EndIf

				EndIf

			EndIf

			; [ZC-CodeStyle2] one space either side of an operator (a sum, not a sign: -1, a = -x)
			If stZCCS\bSpaceOps And iMode <> 2 And aT(i)\iKind = #ZC_CS_Other And FindString("=+-*/<>%&|", aT(i)\sText) And Len(aT(i)\sText) = 1
				sOp = aT(i)\sText

				If (sOp = "<" Or sOp = ">") And i + 1 < n And aT(i + 1)\iKind = #ZC_CS_Other And (aT(i + 1)\sText = "=" Or aT(i + 1)\sText = ">" Or aT(i + 1)\sText = sOp)
					sOp + aT(i + 1)\sText		; <> <= >= << >>
				ElseIf sOp = "=" And i + 1 < n And aT(i + 1)\iKind = #ZC_CS_Other And (aT(i + 1)\sText = ">" Or aT(i + 1)\sText = "<")
					sOp + aT(i + 1)\sText		; [ZC-CSAudit] => =< (were = > and = <)
				EndIf

				; "=" is always one; + - only after a value; a float 1.5e-3 keeps its sign
				If sOp = "=" Or Left(sOp, 1) = "<" Or Left(sOp, 1) = ">" Or bZC_CS_Operand(aT(), i)

					If (sOp = "-" Or sOp = "+") And i > 0 And aT(i - 1)\iKind = #ZC_CS_Number And LCase(Right(aT(i - 1)\sText, 1)) = "e" And FindString("0123456789", Left(aT(i - 1)\sText, 1))
						; 1.5e-3
					Else
						; the spaces before it: one (tabs that line things up are left as they are)
						iCut = Len(sLine)

						While iCut > 0 And Mid(sLine, iCut, 1) = " "
							iCut - 1
						Wend

						If iCut > 0 And Mid(sLine, iCut, 1) = #TAB$
							; lined up with tabs: leave it
						Else
							sLine = Left(sLine, iCut)

							If sLine <> ""
								sLine + " "
							EndIf

						EndIf

						sLine + sOp
						i + Len(sOp)

						; the spaces after it: one (unless the line ends or tabs follow)
						While i < n And aT(i)\iKind = #ZC_CS_Space And FindString(aT(i)\sText, #TAB$) = 0
							i + 1
						Wend

						If i < n And aT(i)\iKind <> #ZC_CS_Comment And Not (aT(i)\iKind = #ZC_CS_Space)
							sLine + " "
						ElseIf i < n And aT(i)\iKind = #ZC_CS_Comment
							sLine + " "
						EndIf

						Continue
					EndIf

				EndIf

			EndIf

			sLine + sText
			i + 1
		Wend

		; [ZC-CodeStyle2] what kind of line it is, for the blank line rules
		iFirst = -1

		For iK = 0 To n - 1

			If aT(iK)\iKind <> #ZC_CS_Space
				iFirst = iK
				Break
			EndIf

		Next

		AddElement(lFirst())
		AddElement(lKind())

		; [ZC-StylerPairs] changed - blank and comment lines count as such inside Structure ... blocks too,
		; and those blocks' lines get their first word (for the Structure / EndStructure rules)
		If iFirst < 0
			lKind() = 1
		ElseIf aT(iFirst)\iKind = #ZC_CS_Comment
			lKind() = 2
		Else

			If iMode = 2
				lKind() = 3
			Else
				lKind() = 0
			EndIf

			If aT(iFirst)\iKind = #ZC_CS_Ident
				sWord		= LCase(aT(iFirst)\sText)
				bOneLine	= #False

				; a block on one line (If x : y : EndIf) is a plain line
				For iK = iFirst + 1 To n - 1

					If aT(iK)\iKind = #ZC_CS_Ident And FindString("|endprocedure|endif|next|wend|until|forever|endselect|endwith|endstructure|endinterface|endenumeration|endmacro|enddatasection|endmodule|enddeclaremodule|endimport|compilerendif|", "|" + LCase(aT(iK)\sText) + "|")	; [ZC-StylerPairs] every kind's last-line words
						bOneLine = #True
						Break
					EndIf

				Next

				If bOneLine = #False
					lFirst() = sWord
				EndIf

			EndIf

		EndIf

		; [ZC-Format] added 25/11/2026 - spacing tidied (commas, brackets)
		If (stZCCS\bCommaSpace Or stZCCS\bTidyParens) And iMode = 0 And lKind() = 0
			sLine = sZC_CS_TidyLine(sLine)
		EndIf

		; [ZC-CSSplit] added 25/11/2026 - one statement per line: the line's statements each a line of its own
		If stZCCS\bSplitColons And iMode = 0 And lKind() = 0 And iZC_CS_SplitColons(sLine, lSplit()) > 1
			iZCCSSplits + 1

			ForEach lSplit()

				If ListIndex(lSplit()) > 0		; the first one uses the line's own lFirst() / lKind()
					AddElement(lFirst())
					AddElement(lKind())
					lKind() = 0
				EndIf

				lFirst() = sZC_CS_LineWord(lSplit())
				AddElement(lOut())
				lOut() = lSplit()
				AddElement(lFile())
				lFile() = ZCCSLines()\iFile
			Next

		Else
			AddElement(lOut())
			lOut() = sLine
			AddElement(lFile())					; [ZC-CSProject]
			lFile() = ZCCSLines()\iFile
		EndIf

	Next

	ZC_CS_TimeAdd("rebuild: renames, token by token", iT)		; [ZC-CSTiming]
	iT = ElapsedMilliseconds()

	; [ZC-CSProject] each file on its own: blank lines, joined, = and + columns -> ZCCSOut(file)
	; (one source: one file, the same as before)
	If ArraySize(ZCCSOut()) <> iZCCSFiles - 1
		ReDim ZCCSOut(iZCCSFiles - 1)
	EndIf

	For iFile = 0 To ArraySize(ZCCSOut())		; a file with no lines stays ""
		ZCCSOut(iFile) = ""
	Next

	iLayout	= 0
	iFile	= -1
	ResetList(lFirst())
	ResetList(lKind())
	ResetList(lFile())

	ForEach lOut()								; the lines are in file order: a new file number ends a part
		NextElement(lFirst())
		NextElement(lKind())
		NextElement(lFile())

		If lFile() <> iFile

			If iFile >= 0 And iFile <= ArraySize(ZCCSOut())
				ZCCSOut(iFile)	= sZC_CS_PartText(lPartOut(), lPartFirst(), lPartKind(), sZC_CS_FileNL(iFile, sNL))
				iLayout			+ iZCCSLayoutLines
			EndIf

			iFile = lFile()
			ClearList(lPartOut())
			ClearList(lPartFirst())
			ClearList(lPartKind())
		EndIf

		AddElement(lPartOut())		: lPartOut()	= lOut()
		AddElement(lPartFirst())	: lPartFirst()	= lFirst()
		AddElement(lPartKind())		: lPartKind()	= lKind()
	Next

	If iFile >= 0 And iFile <= ArraySize(ZCCSOut())
		ZCCSOut(iFile)	= sZC_CS_PartText(lPartOut(), lPartFirst(), lPartKind(), sZC_CS_FileNL(iFile, sNL))
		iLayout			+ iZCCSLayoutLines
	EndIf

	ZC_CS_TimeAdd("rebuild: layout (blank lines, joined, columns)", iT)		; [ZC-CSTiming]
	iZCCSLayoutLines = iLayout

	FreeArray(aT())
	FreeMap(mDeclared())
	FreeMap(mRealDecl())				; [ZC-CSDollarProc]
	FreeMap(mDollarSeen())				; [ZC-CSDollarProc]
	FreeList(lOut())
	FreeList(lFirst())		; [ZC-CodeStyle2]
	FreeList(lKind())		; [ZC-CodeStyle2]
	FreeList(lFile())		; [ZC-CSProject]
	FreeList(lPartOut())
	FreeList(lPartFirst())
	FreeList(lPartKind())
	FreeList(lSplit())		; [ZC-CSSplit]

	ZC_CS_Prog(100)		; [ZC-CSProgress] done
	ProcedureReturn ZCCSOut(0)
EndProcedure


; --------------------------------------------------------------------------------------------
; Reading a source
; --------------------------------------------------------------------------------------------

Procedure.s sZC_CS_EditorText(*Source.SourceFile)
	Protected iLength.i, *Buffer, sText.s

	If *Source = 0 Or *Source\EditorGadget = 0
		ProcedureReturn ""
	EndIf

	iLength	= ScintillaSendMessage(*Source\EditorGadget, #SCI_GETLENGTH, 0, 0)
	*Buffer	= AllocateMemory(iLength + 1)

	If *Buffer
		ScintillaSendMessage(*Source\EditorGadget, #SCI_GETTEXT, iLength + 1, *Buffer)

		If *Source\Parser\Encoding = 0
			sText = PeekS(*Buffer, iLength, #PB_Ascii)
		Else
			sText = PeekS(*Buffer, iLength, #PB_UTF8 | #PB_ByteLength)
		EndIf

		FreeMemory(*Buffer)
	EndIf

	ProcedureReturn sText
EndProcedure

; the names (not in strings / comments) of a text -> mNames(lower case) = sTag
; [ZC-CSProject] changed - one pass over the text with a pointer (it was Mid() / FindString() from the start for
; each character, which measures the whole text every time: slow on big project files)
Procedure ZC_CS_CollectNames(sText.s, Map mNames.s(), sTag.s)
	Protected *pChar.Character = @sText, *pStart.Character, sName.s

	If *pChar = 0
		ProcedureReturn
	EndIf

	While *pChar\c

		If *pChar\c = ';'								; comment: to the end of the line

			While *pChar\c And *pChar\c <> #LF
				*pChar + SizeOf(Character)
			Wend

		ElseIf *pChar\c = '"'							; a string: to its closing quote (or the end of the line)
			*pChar + SizeOf(Character)

			While *pChar\c And *pChar\c <> '"' And *pChar\c <> #LF
				*pChar + SizeOf(Character)
			Wend

			If *pChar\c = '"'
				*pChar + SizeOf(Character)
			EndIf

		ElseIf bZC_CS_IdStart(*pChar\c)
			*pStart = *pChar

			If *pChar > @sText And PeekC(*pChar - SizeOf(Character)) = '*'
				*pStart - SizeOf(Character)				; *pointer: with its star
			EndIf

			While *pChar\c And bZC_CS_IdChar(*pChar\c)
				*pChar + SizeOf(Character)
			Wend

			If *pChar\c = '$'
				*pChar + SizeOf(Character)
			EndIf

			sName = LCase(PeekS(*pStart, (*pChar - *pStart) / SizeOf(Character)))

			If FindMapElement(mNames(), sName) = 0
				mNames(sName) = sTag
			EndIf

		Else
			*pChar + SizeOf(Character)
		EndIf

	Wend

EndProcedure

; the names used in every other open source and project file (a Global renamed here would break them)
Procedure ZC_CS_CollectOthers(*Source.SourceFile)
	Protected *Keep, iFile.i, sText.s
	Protected NewMap mOpen.i()

	ClearMap(ZCCSOther())
	*Keep = @FileList()

	ForEach FileList()

		If @FileList() <> *Source And @FileList() <> *ProjectInfo And FileList()\IsCode
			ZC_CS_CollectNames(sZC_CS_EditorText(@FileList()), ZCCSOther(), GetFilePart(FileList()\FileName$))

			If FileList()\FileName$ <> ""
				mOpen(LCase(FileList()\FileName$)) = 1
			EndIf

		EndIf

	Next

	If *Keep
		ChangeCurrentElement(FileList(), *Keep)
	EndIf

	If IsProject

		ForEach ProjectFiles()

			If FindMapElement(mOpen(), LCase(ProjectFiles()\FileName$)) Or LCase(ProjectFiles()\FileName$) = LCase(*Source\FileName$)
				Continue
			EndIf

			iFile = ReadFile(#PB_Any, ProjectFiles()\FileName$, #PB_File_SharedRead)

			If iFile
				ReadStringFormat(iFile)
				sText = ReadString(iFile, #PB_UTF8 | #PB_File_IgnoreEOL)
				CloseFile(iFile)
				ZC_CS_CollectNames(sText, ZCCSOther(), GetFilePart(ProjectFiles()\FileName$))
			EndIf

		Next

	EndIf

	FreeMap(mOpen())
EndProcedure

Procedure ZC_CS_Clear()
	ClearList(ZCCSLines())
	ClearMap(ZCCSVars())
	ClearMap(ZCCSProcs())
	ClearMap(ZCCSDeclPos())
	ClearMap(ZCCSShared())
	ClearMap(ZCCSSkipType())
	ClearMap(ZCCSIdents())
	ClearMap(ZCCSOther())
	ClearList(ZCCSRows())
	ClearMap(ZCCSUseIn())				; [ZC-CSProject]
	ClearMap(ZCCSMacroNames())			; [ZC-CSMacro]
	ClearMap(ZCCSTypeNames())			; [ZC-CSTypeName]
	ClearMap(ZCCSPublicNames())			; [ZC-CSModPub]
	ClearMap(ZCCSDataNames())			; [ZC-CSData]
	ClearMap(ZCCSRuntimeNames())		; [ZC-CSRuntime]
	ClearMap(ZCCSAsmNames())			; [ZC-CSAsm]
	ClearMap(ZCCSBareDim())				; [ZC-CSReDim]
	ClearMap(ZCCSTypeUses())			; [ZC-CSPBType]
	ClearMap(ZCCSIdeGlobal())			; [ZC-CSIdeScope]
	ClearMap(ZCCSIdeScope())			; [ZC-CSIdeScope2]
	ClearMap(ZCCSProcIdents())			; [ZC-CSLocal]
	ClearMap(ZCCSMacroParams())			; [ZC-CSLocal]
	iZCCSPtrFixes	= 0		; [ZC-CSPtrDef]
	sZCCSOriginal	= ""
	iZCCSFiles		= 1
EndProcedure

; [ZC-CSProject] a text's lines into ZCCSLines() as tokens, all marked with iFile - in one pass (it was FindString() +
; Mid() from the start for each line, which measures the whole text every time: slow on big files)
; [ZC-CSPtrDef] "Protected.i *cmpr, bpos": the keyword's type goes to every name on the line, pointers too, and PureBasic
; stops ("Native types can't be used with pointers"). The type comes off the keyword and goes on each name that isn't
; a pointer and has no type of its own: "Protected *cmpr, bpos.i". Done to the text before it is read, so everything
; after sees the fixed line (the pointers then get .Integer too, when that option is on). Returns the line as it was
; when there is nothing to fix.
Procedure.s sZC_CS_FixPtrDefType(sLine.s)
	Protected NewList lTok.ZC_CSTok()
	Protected Dim aT.ZC_CSTok(0)
	Protected n.i, i.i, iKey.i = -1, iDot.i = -1, iType.i = -1, iDepth.i, bItem.b, bPointer.b, sOut.s, sType.s
	Protected Dim abAddType.b(0)

	ZC_CS_Tokenize(sLine, lTok())
	n = ListSize(lTok())

	If n = 0
		FreeList(lTok()) : FreeArray(aT()) : FreeArray(abAddType())
		ProcedureReturn sLine
	EndIf

	ReDim aT(n)
	ReDim abAddType(n)

	ForEach lTok()
		aT(i) = lTok()
		i + 1
	Next

	FreeList(lTok())		; cleanup

	; Protected / Global / Define / Static / Threaded, then "." and one of PureBasic's own types
	iKey = iZC_CS_Next(aT(), 0, n)

	If iKey >= 0 And aT(iKey)\iKind = #ZC_CS_Ident

		Select LCase(aT(iKey)\sText)
			Case "protected", "global", "define", "static", "threaded"
				iDot = iZC_CS_Next(aT(), iKey + 1, n)
		EndSelect

	EndIf

	If iDot >= 0 And aT(iDot)\sText = "." And iDot + 1 < n And aT(iDot + 1)\iKind = #ZC_CS_Ident
		iType	= iDot + 1
		sType	= aT(iType)\sText

		If FindString("|b|a|c|w|u|l|i|q|f|d|s|", "|" + LCase(sType) + "|") = 0 Or (iType + 1 < n And aT(iType + 1)\sText = "{")
			iType = -1		; a structure type, or s{10}: left as it is
		EndIf

	EndIf

	If iType < 0
		FreeArray(aT()) : FreeArray(abAddType())
		ProcedureReturn sLine
	EndIf

	; each item up to the end of the statement: [NewList | NewMap | Dim] name[.type][(...)][= ...]
	bItem = #True
	i = iType + 1

	While i < n

		If aT(i)\iKind = #ZC_CS_Comment
			Break
		EndIf

		Select aT(i)\sText
			Case "(", "["	: iDepth + 1
			Case ")", "]"	: iDepth - 1
			Case ","

				If iDepth <= 0
					bItem = #True
				EndIf

			Case ":"

				If iDepth <= 0
					Break		; the next statement
				EndIf

		EndSelect

		If bItem And aT(i)\iKind = #ZC_CS_Ident And aT(i)\iCtx = #ZC_CS_Plain And iDepth <= 0

			Select LCase(aT(i)\sText)
				Case "newlist", "newmap", "dim"
					; the name comes next
				Default
					bItem = #False

					If Left(aT(i)\sText, 1) = "*"

						If i + 1 >= n Or aT(i + 1)\sText <> "."		; [ZC-CSPtrDef2] a pointer with its own type (*p.Integer) is fine
							bPointer = #True
						EndIf

					ElseIf Right(aT(i)\sText, 1) <> "$" And (i + 1 >= n Or aT(i + 1)\sText <> ".")
						abAddType(i) = #True
					EndIf

			EndSelect

		EndIf

		i + 1
	Wend

	If bPointer = #False		; no pointer on it: nothing wrong
		FreeArray(aT()) : FreeArray(abAddType())
		ProcedureReturn sLine
	EndIf

	For i = 0 To n - 1

		If i = iDot Or i = iType
			Continue		; the keyword's type comes off
		EndIf

		sOut + aT(i)\sText

		If abAddType(i)
			sOut + "." + sType
		EndIf

	Next

	FreeArray(aT()) : FreeArray(abAddType())
	ProcedureReturn sOut
EndProcedure

Procedure ZC_CS_AddLines(sText.s, iFile.i)
	Protected *pChar.Character = @sText, *pStart, sOne.s, sFixed.s		; [ZC-CSPtrDef] sOne, sFixed

	If *pChar = 0											; an empty text: one empty line
		AddElement(ZCCSLines())
		ZCCSLines()\iFile = iFile
		ProcedureReturn
	EndIf

	*pStart = *pChar

	Repeat

		If *pChar\c = #LF Or *pChar\c = 0
			AddElement(ZCCSLines())
			ZCCSLines()\iFile = iFile

			If *pChar > *pStart
				sOne = RTrim(PeekS(*pStart, (*pChar - *pStart) / SizeOf(Character)), #CR$)

				If gbZCCSFormatMode = #False And FindString(sOne, "*") And FindString(sOne, ".")		; [ZC-CSPtrDef] Protected.i *p, x - fixed first [ZC-Format] not in Format Code
					sFixed = sZC_CS_FixPtrDefType(sOne)

					If sFixed <> sOne
						sOne			= sFixed
						iZCCSPtrFixes	+ 1
					EndIf

				EndIf

				ZC_CS_Tokenize(sOne, ZCCSLines()\lTok())
			EndIf

			If *pChar\c = 0
				Break
			EndIf

			*pStart = *pChar + SizeOf(Character)
		EndIf

		*pChar + SizeOf(Character)
	ForEver

EndProcedure

; [ZC-CSIdeScope2] 2026-11-20 changed - the IDE's parser is the authority on scope (the same data the Variable
; Viewer reads). ZC_CS_IdeReadParser() walks one file's parser data and notes, for every variable / array / list /
; map: ZCCSIdeScope("procedure|name") = its #SCOPE_ (Global, Protected (#SCOPE_LOCAL), Static, Shared, Threaded;
; "" = main code) and, for the main code's Global / Threaded names, ZCCSIdeGlobal(name). Used by the single file
; (ZC_CS_IdeScopes) and by the whole project (ZC_CodeStyleProject.pbi, every file of it). The standalone tool has
; no parser (#ZC_Tool): there the styler's own reading of the declarations is all there is.
CompilerIf Defined(ZC_Tool, #PB_Constant) = #False

	Procedure ZC_CS_IdeReadParser(*Parser.ParserData)
		Protected *Item.SourceItem, iLine.i, sProc.s, sKey.s

		If *Parser = 0 Or *Parser\SourceItemArray = 0 Or *Parser\SourceItemCount = 0
			ProcedureReturn
		EndIf

		Parser_FirstItem(*Parser, *Item, iLine)

		While *Item

			Select *Item\Type
				Case #ITEM_Procedure
					sProc = LCase(*Item\Name$)					; the styler's scope is the procedure's name, lower case
				Case #ITEM_ProcedureEnd
					sProc = ""
				Case #ITEM_Variable, #ITEM_Array, #ITEM_LinkedList, #ITEM_Map

					If *Item\ModulePrefix$ = ""					; (Module::Name is a use of another module's name)
						sKey = sProc + "|" + LCase(*Item\Name$)

						; the first declaration decides, but a Shared in the procedure always wins (it's the Global)
						If FindMapElement(ZCCSIdeScope(), sKey) = 0 Or *Item\Scope = #SCOPE_SHARED
							ZCCSIdeScope(sKey) = *Item\Scope
						EndIf

						If sProc = "" And (*Item\Scope = #SCOPE_GLOBAL Or *Item\Scope = #SCOPE_THREADED)
							ZCCSIdeGlobal(LCase(*Item\Name$)) = 1
						EndIf

					EndIf

			EndSelect

			Parser_NextItem(*Parser, *Item, iLine)
		Wend

	EndProcedure

	; a file that isn't open: scanned from disk into its own parser data, read, freed
	Procedure ZC_CS_IdeReadFile(sPath.s)
		Protected stParser.ParserData

		ScanFile(sPath, @stParser)
		ZC_CS_IdeReadParser(@stParser)
		FreeSourceItemArray(@stParser)
	EndProcedure

CompilerEndIf

; [ZC-CSIdeScope] the single file: a fresh parse first (the text may have changed since the last one)
Procedure ZC_CS_IdeScopes(*Source.SourceFile)
	CompilerIf Defined(ZC_Tool, #PB_Constant) = #False
		ClearMap(ZCCSIdeGlobal())
		ClearMap(ZCCSIdeScope())

		If *Source = 0 Or *Source\IsCode = #False
			ProcedureReturn
		EndIf

		FullSourceScan(*Source)
		ZC_CS_IdeReadParser(@*Source\Parser)
	CompilerEndIf
EndProcedure

; reads the source and works out every new name. Returns how many names would change.
; bQuick = only this file (the note after opening a file): the other files aren't read.
Procedure.i iZC_CS_Analyse(*Source.SourceFile, bQuick.i = #False)
	Protected sText.s, iChanges.i, iT.i		; [ZC-CSProject] iPos, iEnd, sLine no longer needed

	gbZCCSQuick = bQuick	; [ZC-CSProgress]
	ZC_CS_Clear()
	iT				= ElapsedMilliseconds()		; [ZC-CSTiming]
	sText			= sZC_CS_EditorText(*Source)
	sZCCSOriginal	= sText
	ZC_CS_TimeAdd("analyse: the editor's text", iT)
	iT = ElapsedMilliseconds()
	ZC_CS_AddLines(sText, 0)		; [ZC-CSProject] in one pass (was a FindString() / Mid() loop)
	ZC_CS_TimeAdd("analyse: split into lines + tokens", iT)

	iT = ElapsedMilliseconds()
	ZC_CS_Pass1()
	ZC_CS_TimeAdd("analyse: pass 1 (declarations, scopes)", iT)

	If bQuick = #False
		iT = ElapsedMilliseconds()
		ZC_CS_Prog(45)	; [ZC-CSProgress]
		ZC_CS_CollectOthers(*Source)
		ZC_CS_TimeAdd("analyse: names in the other open files", iT)

		iT = ElapsedMilliseconds()
		ZC_CS_IdeScopes(*Source)		; [ZC-CSIdeScope2] the scope of every name, from the IDE's parser (was only for the g prefix)
		ZC_CS_TimeAdd("analyse: the IDE parser's scopes", iT)

	EndIf

	iT = ElapsedMilliseconds()
	ZC_CS_MakeNames()
	ZC_CS_TimeAdd("analyse: the new names (checks)", iT)

	ForEach ZCCSVars()

		If ZCCSVars()\sNew <> "" And ZCCSVars()\sWhy = ""
			iChanges + 1
		EndIf

	Next

	ForEach ZCCSProcs()

		If ZCCSProcs()\sNew <> "" And ZCCSProcs()\sWhy = ""
			iChanges + 1
		EndIf

	Next

	ProcedureReturn iChanges
EndProcedure


; --------------------------------------------------------------------------------------------
; The options window (Preferences > Editor > "Code styler...", and Options... in the preview)
; --------------------------------------------------------------------------------------------

Procedure ZC_CS_DefaultOpts(*O.ZC_CSOpts)
	Protected iPair.i		; [ZC-StylerPairs]
	*O\bNote		= #True
	*O\bVars		= #True
	*O\bUntyped		= #True
	*O\bDollar		= #True
	*O\bPointers	= #True
	*O\sPfxPtr		= "p"
	*O\bStructs		= #True
	*O\sPfxStruct	= "st"
	*O\bArrays		= #True
	*O\sPfxArray	= "arr_"	; [ZC-CSKinds] was "a"
	*O\bLists		= #True
	*O\sPfxList		= "ll_"		; [ZC-CSKinds] was "li"
	*O\bMaps		= #True
	*O\sPfxMap		= "mp_"		; [ZC-CSKinds] was "m"
	*O\bProcs		= #True
	*O\bTypeOnce	= #True
	*O\bPtrType	= #True		; [ZC-CSPtrType]
	*O\bFixWrong	= #True
	*O\bKeepShort	= #True
	*O\bUnderscore	= #True
	*O\bNewFile		= #False
	*O\bSpaceOps	= #True		; [ZC-CodeStyle2]
	*O\bAlignEq		= #True		; [ZC-AlignEq]
	*O\bAlignPlus		= #True		; [ZC-AlignEq3]
	*O\bAlignComments	= #True		; [ZC-CSComments] added 04/12/2026 - the Styler lines up the ; comments too (was Format Code only)
	*O\bBlankComments	= #True		; [ZC-BlankGroups]
	*O\bBlankGroups	= #True		; [ZC-BlankGroups]
	*O\bAlignArgs		= #True		; [ZC-CSArgs]
	*O\iArgsWidth		= 160		; [ZC-CSArgs]
	*O\bArgsNumRight	= #True		; [ZC-CSArgsNum]
	*O\bCaseOneTogether	= #False	; [ZC-CSCase2]
	*O\bSplitColons		= #True		; [ZC-CSSplit]
	*O\bSplitKeepCase	= #True		; [ZC-CSSplit]
	*O\bSplitKeepShort	= #False	; [ZC-CSSplit]
	*O\bGlobalPfx		= #True		; [ZC-CSGlobalPfx]
	*O\sPfxGlobal		= "g"		; [ZC-CSGlobalPfx]

	For iPair = 0 To #ZC_CS_Pairs - 1		; [ZC-StylerPairs] the table's defaults
		*O\bPairOn[iPair]		= Val(sZC_CS_Pair(iPair, 6))
		*O\iPairBefore[iPair]	= Val(sZC_CS_Pair(iPair, 4))
		*O\iPairAfter[iPair]	= Val(sZC_CS_Pair(iPair, 5))
	Next

EndProcedure

Procedure ZC_CodeStyleOptions(iParentWin.i)
	Protected iXml.i, iDlg.i, iWin.i, iEvent.i, iGadget.i, bDone.b, bOk.b, iX.i, iY.i, stO.ZC_CSOpts
	Protected iBtnOk.i, iBtnCancel.i, iBtnDefaults.i
	Protected iPair.i, iNum.i		; [ZC-StylerPairs]

	If gbZCCSFormatMode And gfZCCSOptions	; [ZC-Format] in Format Code: its own options (never the Code Styler's, which
		gfZCCSOptions(iParentWin)			; would save the layout-only profile as the Code Styler's)
		ProcedureReturn
	EndIf

	iXml = iZC_DlgLang_CatchXML(#PB_Any, ?ZCCSXmlStart, ?ZCCSXmlEnd - ?ZCCSXmlStart)	; [ZC-DlgLang] was CatchXML(): the texts in the IDE's language

	If iXml = 0
		ProcedureReturn
	ElseIf XMLStatus(iXml) <> #PB_XML_Success
		MessageRequester("Code Styler", "ZC_CodeStyle.xml error: " + XMLError(iXml), #PB_MessageRequester_Error)
		FreeXML(iXml)
		ProcedureReturn
	EndIf

	iDlg = CreateDialog(#PB_Any)

	If iDlg = 0 Or OpenXMLDialog(iDlg, iXml, "csopts", #PB_Ignore, #PB_Ignore, #PB_Ignore, #PB_Ignore, WindowID(iParentWin)) = 0

		If iDlg
			FreeDialog(iDlg)
		EndIf

		FreeXML(iXml)
		ProcedureReturn
	EndIf

	iWin			= DialogWindow(iDlg)
	SetWindowTitle(iWin, GetWindowTitle(iWin) + #ZC_CS_TitleTail$)	; [ZC-VerTitle]
	iBtnOk			= DialogGadget(iDlg, "BtnOk")
	iBtnCancel		= DialogGadget(iDlg, "BtnCancel")
	iBtnDefaults	= DialogGadget(iDlg, "BtnDefaults")
	iX		= WindowX(iParentWin) + (WindowWidth(iParentWin)  - WindowWidth(iWin))  / 2		; centred on the window it was opened from
	iY		= WindowY(iParentWin) + (WindowHeight(iParentWin) - WindowHeight(iWin)) / 2
	ResizeWindow(iWin, iX, iY, #PB_Ignore, #PB_Ignore)

	CopyStructure(@stZCCS, @stO, ZC_CSOpts)

	Repeat

		SetGadgetState(DialogGadget(iDlg, "ChkVars"),		stO\bVars)
		SetGadgetState(DialogGadget(iDlg, "ChkUntyped"),	stO\bUntyped)
		SetGadgetState(DialogGadget(iDlg, "ChkDollar"),		stO\bDollar)
		SetGadgetState(DialogGadget(iDlg, "ChkPtr"),		stO\bPointers)
		SetGadgetText(DialogGadget(iDlg, "StrPtr"),			stO\sPfxPtr)
		SetGadgetState(DialogGadget(iDlg, "ChkStruct"),		stO\bStructs)
		SetGadgetText(DialogGadget(iDlg, "StrStruct"),		stO\sPfxStruct)
		SetGadgetState(DialogGadget(iDlg, "ChkArray"),		stO\bArrays)
		SetGadgetText(DialogGadget(iDlg, "StrArray"),		stO\sPfxArray)
		SetGadgetState(DialogGadget(iDlg, "ChkList"),		stO\bLists)
		SetGadgetText(DialogGadget(iDlg, "StrList"),		stO\sPfxList)
		SetGadgetState(DialogGadget(iDlg, "ChkMap"),		stO\bMaps)
		SetGadgetText(DialogGadget(iDlg, "StrMap"),			stO\sPfxMap)
		SetGadgetState(DialogGadget(iDlg, "ChkProcs"),		stO\bProcs)
		SetGadgetState(DialogGadget(iDlg, "ChkTypeOnce"),	stO\bTypeOnce)
		SetGadgetState(DialogGadget(iDlg, "ChkPtrType"),	stO\bPtrType)		; [ZC-CSPtrType]
		SetGadgetState(DialogGadget(iDlg, "ChkFixWrong"),	stO\bFixWrong)
		SetGadgetState(DialogGadget(iDlg, "ChkKeepShort"),	stO\bKeepShort)
		SetGadgetState(DialogGadget(iDlg, "ChkUnderscore"),	stO\bUnderscore)
		SetGadgetState(DialogGadget(iDlg, "ChkNewFile"),	stO\bNewFile)
		SetGadgetState(DialogGadget(iDlg, "ChkNote"),		stO\bNote)
		SetGadgetState(DialogGadget(iDlg, "ChkSpaceOps"),	stO\bSpaceOps)		; [ZC-CodeStyle2]
		SetGadgetState(DialogGadget(iDlg, "ChkAlignEq"),	stO\bAlignEq)		; [ZC-AlignEq]
		SetGadgetState(DialogGadget(iDlg, "ChkAlignPlus"),	stO\bAlignPlus)		; [ZC-AlignEq3]
		SetGadgetState(DialogGadget(iDlg, "ChkBlankComments"),	stO\bBlankComments)	; [ZC-BlankGroups]
		SetGadgetState(DialogGadget(iDlg, "ChkBlankGroups"),	stO\bBlankGroups)		; [ZC-BlankGroups]
		SetGadgetState(DialogGadget(iDlg, "ChkAlignArgs"),	stO\bAlignArgs)		; [ZC-CSArgs]
		SetGadgetState(DialogGadget(iDlg, "SpnArgsWidth"),	stO\iArgsWidth)		; [ZC-CSArgs]
		SetGadgetText(DialogGadget(iDlg, "SpnArgsWidth"),	Str(stO\iArgsWidth))	; [ZC-CSArgs]
		SetGadgetState(DialogGadget(iDlg, "ChkArgsNum"),	stO\bArgsNumRight)		; [ZC-CSArgsNum]
		SetGadgetState(DialogGadget(iDlg, "ChkAlignComments"),	stO\bAlignComments)	; [ZC-CSComments]
		SetGadgetState(DialogGadget(iDlg, "ChkCaseOne"),	stO\bCaseOneTogether)	; [ZC-CSCase2]
		SetGadgetState(DialogGadget(iDlg, "ChkSplit"),		stO\bSplitColons)		; [ZC-CSSplit]
		SetGadgetState(DialogGadget(iDlg, "ChkSplitCase"),	stO\bSplitKeepCase)		; [ZC-CSSplit]
		SetGadgetState(DialogGadget(iDlg, "ChkSplitShort"),	stO\bSplitKeepShort)	; [ZC-CSSplit]
		SetGadgetState(DialogGadget(iDlg, "ChkGlobal"),		stO\bGlobalPfx)		; [ZC-CSGlobalPfx]
		SetGadgetText(DialogGadget(iDlg, "StrGlobal"),		stO\sPfxGlobal)		; [ZC-CSGlobalPfx]

		For iPair = 0 To #ZC_CS_Pairs - 1		; [ZC-StylerPairs]
			SetGadgetState(DialogGadget(iDlg, "ChkPair" + Str(iPair)),	stO\bPairOn[iPair])
			SetGadgetState(DialogGadget(iDlg, "SpnB" + Str(iPair)),		stO\iPairBefore[iPair])
			SetGadgetText(DialogGadget(iDlg, "SpnB" + Str(iPair)),		Str(stO\iPairBefore[iPair]))
			SetGadgetState(DialogGadget(iDlg, "SpnA" + Str(iPair)),		stO\iPairAfter[iPair])
			SetGadgetText(DialogGadget(iDlg, "SpnA" + Str(iPair)),		Str(stO\iPairAfter[iPair]))
		Next


		AddKeyboardShortcut(iWin, #PB_Shortcut_Escape, 1)

		CompilerIf Defined(ZC_Tool, #PB_Constant) = #False	; [ZC-ModernOpts] the modern look's page over the window (ZC_OptPage.pb)
			ZC_OptPage_Fill(iDlg, iXml, "csopts")
		CompilerEndIf

		DisableWindow(iParentWin, #True)
		bDone = #False

		Repeat
			iEvent = WaitWindowEvent()

			If EventWindow() <> iWin
				DispatchEvent(iEvent)		; the rest of the IDE carries on as normal
				Continue
			EndIf

			Select iEvent
				Case #PB_Event_CloseWindow
					bDone = #True
				Case #PB_Event_Menu

					If EventMenu() = 1		; Esc
						bDone = #True
					EndIf

				Case #PB_Event_Gadget
					iGadget = EventGadget()

					Select iGadget
						Case iBtnOk
							bOk		= #True
							bDone	= #True
						Case iBtnCancel
							bDone = #True
						Case iBtnDefaults
							ZC_CS_DefaultOpts(@stO)
							bDone = 2		; fill the window again
					EndSelect

			EndSelect

		Until bDone

	Until bDone <> 2

	If bOk
		stZCCS\bVars		= GetGadgetState(DialogGadget(iDlg, "ChkVars"))
		stZCCS\bUntyped		= GetGadgetState(DialogGadget(iDlg, "ChkUntyped"))
		stZCCS\bDollar		= GetGadgetState(DialogGadget(iDlg, "ChkDollar"))
		stZCCS\bPointers	= GetGadgetState(DialogGadget(iDlg, "ChkPtr"))
		stZCCS\sPfxPtr		= Trim(GetGadgetText(DialogGadget(iDlg, "StrPtr")))
		stZCCS\bStructs		= GetGadgetState(DialogGadget(iDlg, "ChkStruct"))
		stZCCS\sPfxStruct	= Trim(GetGadgetText(DialogGadget(iDlg, "StrStruct")))
		stZCCS\bArrays		= GetGadgetState(DialogGadget(iDlg, "ChkArray"))
		stZCCS\sPfxArray	= Trim(GetGadgetText(DialogGadget(iDlg, "StrArray")))
		stZCCS\bLists		= GetGadgetState(DialogGadget(iDlg, "ChkList"))
		stZCCS\sPfxList		= Trim(GetGadgetText(DialogGadget(iDlg, "StrList")))
		stZCCS\bMaps		= GetGadgetState(DialogGadget(iDlg, "ChkMap"))
		stZCCS\sPfxMap		= Trim(GetGadgetText(DialogGadget(iDlg, "StrMap")))
		stZCCS\bProcs		= GetGadgetState(DialogGadget(iDlg, "ChkProcs"))
		stZCCS\bTypeOnce	= GetGadgetState(DialogGadget(iDlg, "ChkTypeOnce"))
		stZCCS\bPtrType	= GetGadgetState(DialogGadget(iDlg, "ChkPtrType"))		; [ZC-CSPtrType]
		stZCCS\bFixWrong	= GetGadgetState(DialogGadget(iDlg, "ChkFixWrong"))
		stZCCS\bKeepShort	= GetGadgetState(DialogGadget(iDlg, "ChkKeepShort"))
		stZCCS\bUnderscore	= GetGadgetState(DialogGadget(iDlg, "ChkUnderscore"))
		stZCCS\bNewFile		= GetGadgetState(DialogGadget(iDlg, "ChkNewFile"))
		stZCCS\bNote		= GetGadgetState(DialogGadget(iDlg, "ChkNote"))
		stZCCS\bSpaceOps	= GetGadgetState(DialogGadget(iDlg, "ChkSpaceOps"))		; [ZC-CodeStyle2]
		stZCCS\bAlignEq	= GetGadgetState(DialogGadget(iDlg, "ChkAlignEq"))		; [ZC-AlignEq]
		stZCCS\bAlignPlus		= GetGadgetState(DialogGadget(iDlg, "ChkAlignPlus"))		; [ZC-AlignEq3]
		stZCCS\bBlankComments	= GetGadgetState(DialogGadget(iDlg, "ChkBlankComments"))	; [ZC-BlankGroups]
		stZCCS\bBlankGroups	= GetGadgetState(DialogGadget(iDlg, "ChkBlankGroups"))		; [ZC-BlankGroups]
		stZCCS\bAlignArgs		= GetGadgetState(DialogGadget(iDlg, "ChkAlignArgs"))		; [ZC-CSArgs]
		iNum					= Val(GetGadgetText(DialogGadget(iDlg, "SpnArgsWidth")))	; [ZC-CSArgs] 40 - 999
		If iNum < 40 : iNum = 40 : EndIf
		If iNum > 999 : iNum = 999 : EndIf
		stZCCS\iArgsWidth		= iNum
		stZCCS\bArgsNumRight	= GetGadgetState(DialogGadget(iDlg, "ChkArgsNum"))		; [ZC-CSArgsNum]
		stZCCS\bAlignComments	= GetGadgetState(DialogGadget(iDlg, "ChkAlignComments"))	; [ZC-CSComments]
		stZCCS\bCaseOneTogether	= GetGadgetState(DialogGadget(iDlg, "ChkCaseOne"))		; [ZC-CSCase2]
		stZCCS\bSplitColons		= GetGadgetState(DialogGadget(iDlg, "ChkSplit"))		; [ZC-CSSplit]
		stZCCS\bSplitKeepCase	= GetGadgetState(DialogGadget(iDlg, "ChkSplitCase"))	; [ZC-CSSplit]
		stZCCS\bSplitKeepShort	= GetGadgetState(DialogGadget(iDlg, "ChkSplitShort"))	; [ZC-CSSplit]
		stZCCS\bGlobalPfx		= GetGadgetState(DialogGadget(iDlg, "ChkGlobal"))			; [ZC-CSGlobalPfx]
		stZCCS\sPfxGlobal		= Trim(GetGadgetText(DialogGadget(iDlg, "StrGlobal")))		; [ZC-CSGlobalPfx]

		For iPair = 0 To #ZC_CS_Pairs - 1		; [ZC-StylerPairs]
			stZCCS\bPairOn[iPair]		= GetGadgetState(DialogGadget(iDlg, "ChkPair" + Str(iPair)))
			iNum						= Val(GetGadgetText(DialogGadget(iDlg, "SpnB" + Str(iPair))))
			If iNum < 0 : iNum = 0 : EndIf
			If iNum > 9 : iNum = 9 : EndIf
			stZCCS\iPairBefore[iPair]	= iNum
			iNum						= Val(GetGadgetText(DialogGadget(iDlg, "SpnA" + Str(iPair))))
			If iNum < 0 : iNum = 0 : EndIf
			If iNum > 9 : iNum = 9 : EndIf
			stZCCS\iPairAfter[iPair]	= iNum
		Next

		SavePreferences()		; kept straight away, like the header options
	EndIf


	CompilerIf Defined(ZC_Tool, #PB_Constant) = #False	; [ZC-ModernOpts]
		ZC_OptPage_Close(iDlg)
	CompilerEndIf

	DisableWindow(iParentWin, #False)
	FreeDialog(iDlg)
	FreeXML(iXml)
	SetActiveWindow(iParentWin)
EndProcedure


; --------------------------------------------------------------------------------------------
; The preview window and applying
; --------------------------------------------------------------------------------------------

Procedure.s sZC_CS_KindName(*V.ZC_CSVar)

	Select *V\iKind
		Case 1 : ProcedureReturn "Array"
		Case 2 : ProcedureReturn "List"
		Case 3 : ProcedureReturn "Map"
	EndSelect

	If Left(*V\sName, 1) = "*"
		ProcedureReturn "Pointer"
	ElseIf Right(*V\sName, 1) = "$"
		ProcedureReturn "String ($)"
	ElseIf *V\sType = ""
		ProcedureReturn "Variable"
	EndIf

	ProcedureReturn "Variable ." + *V\sType
EndProcedure

; the rows of the window, in line order
Procedure ZC_CS_FillList(iList.i)
	Protected sWhere.s, sNew.s, iRow.i

	ClearList(ZCCSRows())

	ForEach ZCCSVars()

		If ZCCSVars()\sNew <> ""
			AddElement(ZCCSRows())
			ZCCSRows()\sKey		= MapKey(ZCCSVars())
			ZCCSRows()\iLine	= ZCCSVars()\iLine
		EndIf

	Next

	ForEach ZCCSProcs()

		If ZCCSProcs()\sNew <> ""
			AddElement(ZCCSRows())
			ZCCSRows()\sKey		= MapKey(ZCCSProcs())
			ZCCSRows()\bProc	= #True
			ZCCSRows()\iLine	= ZCCSProcs()\iLine
		EndIf

	Next

	SortStructuredList(ZCCSRows(), #PB_Sort_Ascending, OffsetOf(ZC_CSRow\iLine), TypeOf(ZC_CSRow\iLine))
	ClearGadgetItems(iList)

	ForEach ZCCSRows()
		iRow = ListIndex(ZCCSRows())

		If ZCCSRows()\bProc
			FindMapElement(ZCCSProcs(), ZCCSRows()\sKey)
			sNew = ZCCSProcs()\sNew

			If ZCCSProcs()\sWhy <> ""
				sNew = "(" + sNew + ")"
			EndIf

			AddGadgetItem(iList, -1, ZCCSProcs()\sName + "()" + #LF$ + sNew + "()" + #LF$ + "Procedure ." + ZCCSProcs()\sRet + #LF$ + "line " + Str(ZCCSProcs()\iLine + 1) + #LF$ + Str(ZCCSProcs()\iCount) + #LF$ + ZCCSProcs()\sWhy)

			If ZCCSProcs()\sWhy = ""
				SetGadgetItemState(iList, iRow, #PB_ListIcon_Checked)
			EndIf

		Else
			FindMapElement(ZCCSVars(), ZCCSRows()\sKey)
			sNew = ZCCSVars()\sNew

			If ZCCSVars()\sWhy <> ""
				sNew = "(" + sNew + ")"
			EndIf

			If ZCCSVars()\sScope = ""

				If ZCCSVars()\bGlobal
					sWhere = "Global"
				Else
					sWhere = "main code"
				EndIf

			Else
				FindMapElement(ZCCSProcs(), ZCCSVars()\sScope)
				sWhere = ZCCSProcs()\sName + "()"
			EndIf

			AddGadgetItem(iList, -1, ZCCSVars()\sName + #LF$ + sNew + #LF$ + sZC_CS_KindName(@ZCCSVars()) + #LF$ + sWhere + #LF$ + Str(ZCCSVars()\iCount) + #LF$ + ZCCSVars()\sWhy)

			If ZCCSVars()\sWhy = ""
				SetGadgetItemState(iList, iRow, #PB_ListIcon_Checked)
			EndIf

		EndIf

	Next

EndProcedure

; the tick boxes -> bUse
Procedure ZC_CS_ReadTicks(iList.i)

	ForEach ZCCSRows()

		If ZCCSRows()\bProc
			FindMapElement(ZCCSProcs(), ZCCSRows()\sKey)
			ZCCSProcs()\bUse = Bool(GetGadgetItemState(iList, ListIndex(ZCCSRows())) & #PB_ListIcon_Checked)
		Else
			FindMapElement(ZCCSVars(), ZCCSRows()\sKey)
			ZCCSVars()\bUse = Bool(GetGadgetItemState(iList, ListIndex(ZCCSRows())) & #PB_ListIcon_Checked)
		EndIf

	Next

EndProcedure

Procedure.b bZC_CS_WriteFile(sFile.s, sText.s, bUTF8.i)	; [ZC-RetType] .b - a yes/no answer, to match the b prefix (was .i)
	Protected iFile.i = CreateFile(#PB_Any, sFile)

	If iFile = 0
		ProcedureReturn #False
	EndIf

	If bUTF8
		WriteStringFormat(iFile, #PB_UTF8)
		WriteString(iFile, sText, #PB_UTF8)
	Else
		WriteString(iFile, sText, #PB_Ascii)
	EndIf

	CloseFile(iFile)
	ProcedureReturn #True
EndProcedure

; the new text into the editor, as one Undo step, keeping the view where it was
; [ZC-StylerFix] changed - the text now goes in from its own buffer (was ToAscii() / ToUTF8()). Those two share one
; static buffer and free it on every call. SCI_REPLACETARGET first deletes the old text, the line count changes, and
; the IDE resizes the line number margin with ToAscii(Lines$) (ScintillaHighlighting.pb) - which freed our new text
; before Scintilla inserted it, so the start of the file came out as junk (the heap's own pointers).
; [ZC-AlignEq3] the editor's text with its = and + columns lined up again (after the Auto Indent)
Procedure ZC_CS_RealignEditor(*Source.SourceFile)
	Protected iGadget.i = *Source\EditorGadget, sText.s, sNew.s, iFormat.i = #PB_UTF8, *pText
	Protected iT	; [ZC-Explicit] 18/12/2026 were undeclared (EnableExplicit)

	sText	= sZC_CS_EditorText(*Source)
	sNew	= sZC_CS_AlignText(sText, sZC_EditorNL(*Source))

	If sNew = sText
		ProcedureReturn
	EndIf

	If *Source\Parser\Encoding = 0
		iFormat = #PB_Ascii
	EndIf

	*pText = AllocateMemory(StringByteLength(sNew, iFormat) + 1)	; our own copy (see [ZC-StylerFix])

	If *pText
		PokeS(*pText, sNew, -1, iFormat)
		ScintillaSendMessage(iGadget, #SCI_SETTARGETSTART, 0, 0)
		ScintillaSendMessage(iGadget, #SCI_SETTARGETEND, ScintillaSendMessage(iGadget, #SCI_GETLENGTH, 0, 0), 0)
		ScintillaSendMessage(iGadget, #SCI_REPLACETARGET, -1, *pText)
		FreeMemory(*pText)
	EndIf

	ZC_CS_TimeAdd("apply: the new text into the editor", iT)		; [ZC-CSTiming]

EndProcedure

; [ZC-Format] added 25/11/2026 - the editor's indents as tabs or spaces (Format Code's Indentation option)
Procedure ZC_CS_ReindentEditor(*Source.SourceFile)
	Protected iGadget.i = *Source\EditorGadget, sText.s, sNew.s, iFormat.i = #PB_UTF8, *pText

	sText	= sZC_CS_EditorText(*Source)
	sNew	= sZC_CS_Reindent(sText, sZC_EditorNL(*Source), stZCCS\iIndentMode, stZCCS\iIndentWidth, stZCCS\iTabWidth)

	If sNew = sText
		ProcedureReturn
	EndIf

	If *Source\Parser\Encoding = 0
		iFormat = #PB_Ascii
	EndIf

	*pText = AllocateMemory(StringByteLength(sNew, iFormat) + 1)

	If *pText
		PokeS(*pText, sNew, -1, iFormat)
		ScintillaSendMessage(iGadget, #SCI_SETTARGETSTART, 0, 0)
		ScintillaSendMessage(iGadget, #SCI_SETTARGETEND, ScintillaSendMessage(iGadget, #SCI_GETLENGTH, 0, 0), 0)
		ScintillaSendMessage(iGadget, #SCI_REPLACETARGET, -1, *pText)
		FreeMemory(*pText)	; cleanup
	EndIf

EndProcedure

Procedure ZC_CS_ReplaceText(*Source.SourceFile, sText.s)
	Protected iGadget.i = *Source\EditorGadget, iFirst.i, iPos.i, iLine.i, iT.i		; [ZC-CSTiming] iT
	Protected iFormat.i, *pText		; [ZC-StylerFix]

	iFirst	= ScintillaSendMessage(iGadget, #SCI_GETFIRSTVISIBLELINE, 0, 0)
	iPos	= ScintillaSendMessage(iGadget, #SCI_GETCURRENTPOS, 0, 0)
	iLine	= ScintillaSendMessage(iGadget, #SCI_LINEFROMPOSITION, iPos, 0)

	ScintillaSendMessage(iGadget, #SCI_BEGINUNDOACTION, 0, 0)
	ScintillaSendMessage(iGadget, #SCI_SETTARGETSTART, 0, 0)
	ScintillaSendMessage(iGadget, #SCI_SETTARGETEND, ScintillaSendMessage(iGadget, #SCI_GETLENGTH, 0, 0), 0)

	iT = ElapsedMilliseconds()		; [ZC-CSTiming]

	; [ZC-StylerFix] our own copy of the text, freed once Scintilla has it
	iFormat = #PB_UTF8

	If *Source\Parser\Encoding = 0
		iFormat = #PB_Ascii
	EndIf

	*pText = AllocateMemory(StringByteLength(sText, iFormat) + 1)

	If *pText
		PokeS(*pText, sText, -1, iFormat)
		ScintillaSendMessage(iGadget, #SCI_REPLACETARGET, -1, *pText)
		FreeMemory(*pText)
	EndIf

	; [ZC-StylerIndent] added - what Ctrl+A then Ctrl+I do (Edit > Select All, Edit > Auto Indent), inside this Undo step,
	; so Ctrl+Z still takes the whole style back in one go. Both work on the active source (*Source here).
	iT = ElapsedMilliseconds()		; [ZC-CSTiming]
	SelectAll()
	AutoIndent()
	ZC_CS_TimeAdd("apply: the IDE's Auto Indent", iT)

	; [ZC-AlignEq3] the indents may have changed: the = and + columns lined up again, in the same Undo step
	iT = ElapsedMilliseconds()		; [ZC-CSTiming]
	If stZCCS\bAlignEq Or stZCCS\bAlignPlus Or stZCCS\bAlignArgs Or stZCCS\bAlignComments Or stZCCS\bAlignCaseColon	; [ZC-CSArgs] + the argument columns [ZC-Format] + comments, Case colons
		ZC_CS_RealignEditor(*Source)
	EndIf
	ZC_CS_TimeAdd("apply: columns lined up again in the editor", iT)

	; [ZC-Format] added 25/11/2026 - the indents in tabs or spaces (after the Auto Indent), in the same Undo step
	If stZCCS\iIndentMode
		ZC_CS_ReindentEditor(*Source)
	EndIf

	ScintillaSendMessage(iGadget, #SCI_ENDUNDOACTION, 0, 0)
	ScintillaSendMessage(iGadget, #SCI_GOTOLINE, iLine, 0)
	ScintillaSendMessage(iGadget, #SCI_SETFIRSTVISIBLELINE, iFirst, 0)

	iT = ElapsedMilliseconds()		; [ZC-CSTiming]
	FullSourceScan(*Source)			; the panels and the Variable Viewer see the new names
	UpdateProcedureList()
	UpdateVariableViewer()
	ZC_CS_TimeAdd("apply: the panels read the file again", iT)
EndProcedure

; Edit > Code Styler (and the editor's right-click menu)   [ZC-Styler] was "Apply My Code Style"
Procedure ZC_CodeStyleApply()
	Protected *Source.SourceFile = *ActiveSource, iXml.i, iDlg.i, iWin.i, iList.i, iEvent.i, iGadget.i, bDone.b, bApply.b
	Protected iChanges.i, sNL.s, sNew.s, sFile.s, sTemp.s, iRow.i, iX.i, iY.i, bShow.i, iT.i		; [ZC-CSTiming] iT
	Protected iBtnAll.i, iBtnNone.i, iBtnDiff.i, iBtnOptions.i, iBtnApply.i, iBtnCancel.i
	Protected iBtnProject.i, bProject.b		; [ZC-CSProject] "Whole project..."
	Protected sWinName.s					; [ZC-FormatNoNames] which window: csapply / csapplyfmt

	If *Source = 0 Or *Source = *ProjectInfo Or *Source\IsCode = #False
		ProcedureReturn
	EndIf

	ZC_CS_TimeReset()		; [ZC-CSTiming]

	iChanges	= iZC_CS_Analyse(*Source)
	sNL			= sZC_EditorNL(*Source)
	sNew		= sZC_CS_Rebuild(sNL)		; also counts the uses for the list

	; something to show? (changes, type suffixes, or names that had to be left as they are)
	bShow = Bool(iChanges > 0 Or iZCCSTypeDrops > 0 Or iZCCSPtrTypes > 0 Or iZCCSPtrFixes > 0 Or sNew <> sZCCSOriginal)	; [ZC-CodeStyle2] + layout changes

	ForEach ZCCSVars()

		If ZCCSVars()\sWhy <> "" And gbZCCSFormatMode = #False	; [ZC-Format] no names in Format Code
			bShow = #True
		EndIf

	Next

	ForEach ZCCSProcs()

		If ZCCSProcs()\sWhy <> "" And gbZCCSFormatMode = #False
			bShow = #True
		EndIf

	Next

	; [ZC-CSProject] a project, or a source with includes: the window comes up anyway, for "Whole project..."
	If IsProject Or FindMapElement(ZCCSIdents(), "xincludefile") Or FindMapElement(ZCCSIdents(), "includefile")
		bShow = #True
	EndIf

	If bShow = #False

		If gbZCCSFormatMode	; [ZC-Format]
			ChangeStatus("Format Code: this file is formatted that way already", 4000)
		Else
			ChangeStatus("Code Styler: this file is in your style already", 4000)
		EndIf

		ZC_CS_Clear()
		ProcedureReturn
	EndIf

	iXml = iZC_DlgLang_CatchXML(#PB_Any, ?ZCCSXmlStart, ?ZCCSXmlEnd - ?ZCCSXmlStart)	; [ZC-DlgLang] was CatchXML(): the texts in the IDE's language

	If iXml = 0 Or XMLStatus(iXml) <> #PB_XML_Success

		If iXml
			FreeXML(iXml)
		EndIf

		ZC_CS_Clear()
		ProcedureReturn
	EndIf

	iDlg = CreateDialog(#PB_Any)
	sWinName = "csapply"

	If gbZCCSFormatMode		; [ZC-FormatNoNames] Format Code: its window has no names list (nothing is renamed)
		sWinName = "csapplyfmt"
	EndIf

	If iDlg = 0 Or OpenXMLDialog(iDlg, iXml, sWinName, #PB_Ignore, #PB_Ignore, #PB_Ignore, #PB_Ignore, WindowID(#WINDOW_Main)) = 0	; [ZC-FormatNoNames] was "csapply"

		If iDlg
			FreeDialog(iDlg)
		EndIf

		FreeXML(iXml)
		ZC_CS_Clear()
		ProcedureReturn
	EndIf

	iWin		= DialogWindow(iDlg)
	If gbZCCSFormatMode		; [ZC-Format] the same window, for Format Code
		SetWindowTitle(iWin, "Format Code  (layout only - no names change)" + #ZC_CS_TitleTail$)
	Else
		SetWindowTitle(iWin, GetWindowTitle(iWin) + #ZC_CS_TitleTail$)	; [ZC-VerTitle]
	EndIf

	iList		= DialogGadget(iDlg, "LstChanges")
	iBtnAll		= DialogGadget(iDlg, "BtnAll")
	iBtnNone	= DialogGadget(iDlg, "BtnNone")
	iBtnDiff	= DialogGadget(iDlg, "BtnDiff")
	iBtnOptions	= DialogGadget(iDlg, "BtnOptions")
	iBtnApply	= DialogGadget(iDlg, "BtnApply")
	iBtnCancel	= DialogGadget(iDlg, "BtnCancel")
	iBtnProject	= DialogGadget(iDlg, "BtnProject")	; [ZC-CSProject]
	If gbZCCSFormatMode		; [ZC-FormatNoNames] just the info line and the buttons: only as tall as it needs
		ResizeWindow(iWin, #PB_Ignore, #PB_Ignore, WindowWidth(#WINDOW_Main) * 0.7, #PB_Ignore)
	Else
		ResizeWindow(iWin, #PB_Ignore, #PB_Ignore, WindowWidth(#WINDOW_Main) * 0.7, WindowHeight(#WINDOW_Main) * 0.7)
	EndIf

	iX		= WindowX(#WINDOW_Main) + (WindowWidth(#WINDOW_Main)  - WindowWidth(iWin))  / 2
	iY		= WindowY(#WINDOW_Main) + (WindowHeight(#WINDOW_Main) - WindowHeight(iWin)) / 2
	ResizeWindow(iWin, iX, iY, #PB_Ignore, #PB_Ignore)

	SetGadgetItemText(iList, -1, "Name now", 0)
	SetGadgetItemAttribute(iList, 0, #PB_ListIcon_ColumnWidth, 180, 0)
	AddGadgetColumn(iList, 1, "New name",	180)
	AddGadgetColumn(iList, 2, "Kind",		120)
	AddGadgetColumn(iList, 3, "Where",		140)
	AddGadgetColumn(iList, 4, "Uses",		50)
	AddGadgetColumn(iList, 5, "Left as it is because ...", 320)
	AddKeyboardShortcut(iWin, #PB_Shortcut_Escape, 1)

	CompilerIf Defined(ZC_Tool, #PB_Constant) = #False	; [ZC-ModernStyler] the modern look's page over the window (ZC_StylePage.pb)

		If gbZCCSFormatMode = #False
			ZC_StylePage_Open(iDlg, GetFilePart(*Source\FileName$))
		EndIf

	CompilerEndIf

	ZC_CS_TimeReport("analysed, the window opens")		; [ZC-CSTiming]

	Repeat
		iT = ElapsedMilliseconds()		; [ZC-CSTiming]
		ZC_CS_FillList(iList)
		ZC_CS_TimeAdd("window: the list filled", iT)
		If gbZCCSFormatMode	; [ZC-Format]
			SetGadgetText(DialogGadget(iDlg, "TxtInfo"), GetFilePart(*Source\FileName$) + ":  layout only - " + Str(iZCCSSplits) + " line(s) split at their colons, " + Str(iZCCSLayoutLines) + " blank line change(s) + spacing and columns.  Nothing is renamed.  Show differences shows everything; Apply does it (Ctrl+Z undoes it in one step).")
		Else
		SetGadgetText(DialogGadget(iDlg, "TxtInfo"), GetFilePart(*Source\FileName$) + ":  " + Str(iChanges) + " name(s) to change, " + Str(iZCCSTypeDrops) + " type suffix(es) to take off, " + Str(iZCCSPtrTypes) + " pointer(s) given .Integer, " + Str(iZCCSPtrFixes) + " Protected.i *p line(s) fixed, " + Str(iZCCSLayoutLines) + " blank line change(s) + spacing.  Untick any name you want to keep; names in brackets can't be changed safely (see why on the right).  Show differences shows everything.")	; [ZC-CodeStyle2] + layout
		EndIf	; [ZC-Format]

		CompilerIf Defined(ZC_Tool, #PB_Constant) = #False	; [ZC-ModernStyler]
			ZC_StylePage_Fill()
		CompilerEndIf

		DisableWindow(#WINDOW_Main, #True)
		bDone = #False

		Repeat
			iEvent = WaitWindowEvent()

			If EventWindow() <> iWin
				DispatchEvent(iEvent)		; the Compare window and the rest of the IDE carry on as normal
				Continue
			EndIf

			Select iEvent
				Case #PB_Event_CloseWindow
					bDone = #True
				Case #PB_Event_Menu

					If EventMenu() = 1		; Esc
						bDone = #True
					EndIf

				Case #PB_Event_Gadget
					iGadget = EventGadget()

					Select iGadget
						Case iBtnAll, iBtnNone

							For iRow = 0 To CountGadgetItems(iList) - 1

								If iGadget = iBtnAll And GetGadgetItemText(iList, iRow, 5) = ""
									SetGadgetItemState(iList, iRow, #PB_ListIcon_Checked)
								Else
									SetGadgetItemState(iList, iRow, 0)
								EndIf

							Next

						Case iBtnDiff		; the result in the IDE's Compare window
							ZC_CS_ReadTicks(iList)
							sNew	= sZC_CS_Rebuild(sNL)
							sTemp	= GetTemporaryDirectory() + GetFilePart(*Source\FileName$, #PB_FileSystem_NoExtension) + "_styled_preview.pb"

							If *Source\FileName$ = ""
								sTemp = GetTemporaryDirectory() + "untitled_styled_preview.pb"
							EndIf

							If bZC_CS_WriteFile(sTemp, sNew, Bool(*Source\Parser\Encoding <> 0))
								DiffSourceToFile(*Source, sTemp)
							EndIf

						Case iBtnOptions
							ZC_CS_ReadTicks(iList)

							If gbZCCSFormatMode And gfZCCSOptions	; [ZC-Format] Format Code's own options
								gfZCCSOptions(iWin)
							Else
								ZC_CodeStyleOptions(iWin)
							EndIf

							iChanges	= iZC_CS_Analyse(*Source)		; again, with the new options
							sNew		= sZC_CS_Rebuild(sNL)
							bDone		= 2

						Case iBtnApply
							bApply	= #True
							bDone	= #True

						Case iBtnCancel
							bDone = #True

						Case iBtnProject		; [ZC-CSProject] this window closes, the whole project's opens
							bProject	= #True
							bDone		= #True

						Default	; [ZC-ModernStyler] the page
							CompilerIf Defined(ZC_Tool, #PB_Constant) = #False
								ZC_StylePage_Event(iGadget)
							CompilerEndIf

					EndSelect

			EndSelect

		Until bDone

	Until bDone <> 2

	If bApply
		ZC_CS_ReadTicks(iList)
		sNew = sZC_CS_Rebuild(sNL)
	EndIf

	CompilerIf Defined(ZC_Tool, #PB_Constant) = #False	; [ZC-ModernStyler]
		ZC_StylePage_Close()
	CompilerEndIf

	DisableWindow(#WINDOW_Main, #False)
	FreeDialog(iDlg)
	FreeXML(iXml)
	SetActiveWindow(#WINDOW_Main)

	If bApply And sNew <> sZCCSOriginal

		If stZCCS\bNewFile And *Source\FileName$ <> ""
			sFile = GetPathPart(*Source\FileName$) + GetFilePart(*Source\FileName$, #PB_FileSystem_NoExtension) + "_styled." + GetExtensionPart(*Source\FileName$)

			If gbZCCSFormatMode	; [ZC-Format]
				sFile = GetPathPart(*Source\FileName$) + GetFilePart(*Source\FileName$, #PB_FileSystem_NoExtension) + "_formatted." + GetExtensionPart(*Source\FileName$)
			EndIf


			If bZC_CS_WriteFile(sFile, sNew, Bool(*Source\Parser\Encoding <> 0))
				LoadSourceFile(sFile)
				ChangeStatus("Code Styler: written to " + GetFilePart(sFile), 5000)
			Else
				MessageRequester("Code Styler", "Could not write " + sFile, #PB_MessageRequester_Error)
			EndIf

		Else
			ZC_CS_ReplaceText(*Source, sNew)

			If gbZCCSFormatMode	; [ZC-Format]
				ChangeStatus("Format Code: done (no names changed) - Ctrl+Z undoes it in one step", 5000)
			Else
				ChangeStatus("Code Styler: done - Ctrl+Z undoes it in one step", 5000)
			EndIf

		EndIf

		SetActiveGadget(*ActiveSource\EditorGadget)
	EndIf

	If bApply		; [ZC-CSTiming] where the time went (the status bar says so)
		ZC_CS_TimeReport("after Apply", #False)
	EndIf

	ZC_CS_Clear()

	If bProject					; [ZC-CSProject]
		ZC_CodeStyleProject()
	EndIf

EndProcedure

; after a file is opened: a note in the status bar when it isn't in the style
Procedure ZC_CodeStyleNote(*Source.SourceFile)
	Protected iChanges.i

	If stZCCS\bNote = #False Or *Source = 0 Or *Source = *ProjectInfo Or *Source\IsCode = #False
		ProcedureReturn
	EndIf

	If giZCBulkLoad Or giZCStartup		; not while a project / the last session opens its files
		ProcedureReturn
	EndIf

	iChanges = iZC_CS_Analyse(*Source, #True)
	ZC_CS_Clear()

	If iChanges > 0
		ChangeStatus("This file isn't in your code style (" + Str(iChanges) + " name(s)) - Edit > Code Styler  (Ctrl+Alt+Y)", 8000)	; [ZC-Styler]
	EndIf

EndProcedure

XIncludeFile #PB_Compiler_FilePath + "ZC_CodeStyleProject.pbi"	; [ZC-CSProject] "Whole project..."

DataSection
	ZCCSXmlStart:
	IncludeBinary #PB_Compiler_FilePath + "ZC_CodeStyle.xml"	; [ZC-CodeStyle]
	ZCCSXmlEnd:
EndDataSection
