; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
; --------------------------------------------------------------------------------------------
;  [ZC-FileHeader] New file - added by Zeb & Claude, 2026-10-13
;  Last updated : 26/11/2026 16:26 UK   (version 16 [ZC-OwnBuf] header text goes into the editor from its own buffer - no more junk in the Created/Amended fold);  26/11/2026 14:20 UK   (version 15 [ZC-Lang5] its texts in the IDE's language);  25/11/2026 09:14 UK   ([ZC-DlgLang] version 14 the window's texts in the IDE's language);  14/11/2026 11:00 UK   (version 13 - [ZC-VerTitle] the version in the options window's title); 13/11/2026 UK   ([ZC-RetType] 12 procedures renamed so the prefix matches the return type, e.g. sZC_EditorNL()) (11/11: ([ZC-Versions] its number now in ZC_Version.pbi) (03/11/2026 08:40: version 12 - [ZC-AmendOpts] amendment tracking options: on/off, how often, lines kept, who)
;  Earlier      : 03/11/2026 08:05 UK   (version 11 - [ZC-FileHeaderOpts] the lines and name aliases are chosen in their own window)
;  Earlier      : 13/10/2026 08:44   (version 10 - status bar shows what the header/history code did)   [ZC] added - to tell copies apart
;
;  Inserts an information header (date/time, user, OS, PB version, compiler...) at the top
;  of every NEW source made with File > New (or the startup empty source).
;  Switched on/off in Preferences > Editor > "Insert info header in new files".
;  [ZC-FileHeaderOpts] 2026-11-03 added: the "Header options..." button next to it opens a window
;  (ZC_FileHeader.xml) to pick which lines go in the header, and to set a user name alias and a
;  computer name alias that are always used instead of the real names. Saved in [FileHeader].
;  [ZC-AmendOpts] 2026-11-03 added: in the same window, the Amended lines in the header are switched
;  on/off on their own (separate from the hidden history stream), with how often (every save / once
;  per editing session / once per day), how many are kept, and whether "(by <user>)" is added.
;
;  [ZC-FileHeader] 2026-10-13 added: when a file with one of these headers is opened, its
;  "File :" line is filled in if still "(not saved yet)" or empty, and the "PureBasic :" and
;  "Compiler :" lines are refreshed to the compiler that file is set to use (backend etc.).
;
;  Hooks elsewhere (all marked [ZC-FileHeader]):
;    Common.pb               - gadget constant + Global iNewFileHeader
;    Language.pb             - checkbox text
;    dialogs/Preferences.xml - the checkbox
;    Preferences.pb          - load / save / changed-check / apply / show
;    PureBasic.pb            - XIncludeFile of this file
;    SourceManagement.pb     - call from NewSource() and from LoadSourceFile()
;
;  [ZC-FileHistory] the open/save history in an NTFS stream is at the bottom of this file;
;  its hooks are in the same files, marked [ZC-FileHistory] (plus SaveSourceFile() and the
;  file monitor's reload in SourceManagement.pb).
; --------------------------------------------------------------------------------------------


; [ZC-FileHeader] 2026-10-13 added - version shown in the status bar, so you can see which build is running
#ZC_Version$ = #ZC_Ver_FileHeader$	; [ZC-Versions] changed - the number ("12") now lives in ZC_Version.pbi (was "10", then "11", then "12" here)

Global sZCStatus.s	; [ZC-FileHeader] added - what the header/history code last did, shown by ZC_ShowStatus()

; [ZC-FileHeaderOpts] 2026-11-03 added - which lines go in a new header, and the name aliases.
; Loaded / saved by Preferences.pb in the [FileHeader] group (it is included after this file).
Structure ZC_HeaderOpts
	bFile.b
	bCreated.b		; Created + the Amended fold (the save history writes into it)
	bUser.b
	bComputer.b
	bOS.b
	bPureBasic.b
	bCompiler.b
	bNotes.b
	sAliasUser.s		; "" = the real UserName()
	sAliasComputer.s	; "" = the real ComputerName()
	bTrackAmend.b		; [ZC-AmendOpts] write Amended lines into the header's Created fold on save
	iAmendEvery.i		; [ZC-AmendOpts] 0 = every save, 1 = once per editing session, 2 = once per day
	iAmendMax.i			; [ZC-AmendOpts] Amended lines kept (1 - 99), the oldest drop off
	bAmendWho.b			; [ZC-AmendOpts] add "(by <user / alias>)" to the line
EndStructure

Global stZCHeadOpt.ZC_HeaderOpts

; [ZC-FileHeader] 2026-10-13 added - remember a status message (shown after the IDE's own Loaded/Saved message)
Procedure ZC_SetStatus(sText.s)
	sZCStatus = "[ZC v" + #ZC_Version$ + "]  " + sText
EndProcedure

; [ZC-FileHeader] 2026-10-13 added - show the remembered status message in the IDE's status bar for 6 seconds
Procedure ZC_ShowStatus()

	If sZCStatus <> ""
		ChangeStatus(sZCStatus, 6000)
		sZCStatus = ""
	EndIf

EndProcedure


CompilerIf #CompileWindows

	CompilerIf Not Defined(KEY_WOW64_64KEY, #PB_Constant)
		#KEY_WOW64_64KEY = $0100	; read the real 64-bit registry view, even from a 32-bit IDE
	CompilerEndIf

	; [ZC-FileHeader] Read one string value from HKEY_LOCAL_MACHINE ("" if missing)
	Procedure.s sZC_ReadRegString(sKey.s, sValue.s)	; [ZC-RetType] renamed, the prefix now matches the return type (was ZC_ReadRegString)
		Protected hKey.i, lType.l, lSize.l, sBuffer.s, sResult.s

		If RegOpenKeyEx_(#HKEY_LOCAL_MACHINE, sKey, 0, #KEY_READ | #KEY_WOW64_64KEY, @hKey) = #ERROR_SUCCESS

			sBuffer	= Space(512)
			lSize	= StringByteLength(sBuffer)

			If RegQueryValueEx_(hKey, sValue, 0, @lType, @sBuffer, @lSize) = #ERROR_SUCCESS And lType = #REG_SZ
				sResult = Trim(PeekS(@sBuffer))
			EndIf

			RegCloseKey_(hKey)

		EndIf

		ProcedureReturn sResult
	EndProcedure

CompilerEndIf


; [ZC-FileHeader] Readable OS name, e.g. "Windows 11 Pro 23H2 (build 22631.4317)"
Procedure.s sZC_OSName()	; [ZC-RetType] renamed, the prefix now matches the return type (was ZC_OSName)
	Protected sKey.s, sName.s, sRelease.s, sBuild.s, sUBR.s

	CompilerIf #CompileWindows

		sKey		= "SOFTWARE\Microsoft\Windows NT\CurrentVersion"
		sName		= sZC_ReadRegString(sKey, "ProductName")
		sRelease	= sZC_ReadRegString(sKey, "DisplayVersion")
		sBuild		= sZC_ReadRegString(sKey, "CurrentBuild")

		If sRelease = ""
			sRelease = sZC_ReadRegString(sKey, "ReleaseId")	; older Win10 builds
		EndIf

		; Windows 11 still says "Windows 10" in ProductName - build 22000+ is really 11

		If Val(sBuild) >= 22000
			sName = ReplaceString(sName, "Windows 10", "Windows 11")
		EndIf

		If sName = ""
			sName = "Windows"
		EndIf

		If sRelease <> ""
			sName + " " + sRelease
		EndIf

		If sBuild <> ""
			sName + " (build " + sBuild + ")"
		EndIf

	CompilerElseIf #CompileLinux
		sName = "Linux"
	CompilerElse
		sName = "macOS"
	CompilerEndIf

	ProcedureReturn sName
EndProcedure


; [ZC-FileHeader] 2026-10-13 added - short compiler version from the long version string, e.g.
;   "PureBasic 6.41 beta 3 - C Backend (Windows - x64)"  ->  "6.41b3  (C backend, x64)"
Procedure.s sZC_ShortCompilerVersion(sVersion.s, sExe.s)	; [ZC-RetType] renamed, the prefix now matches the return type (was ZC_ShortCompilerVersion)
	Protected sText.s, sWord.s, sShort.s, sArch.s, sBackend.s, sLower.s
	Protected iWords.i, iWord.i, iOpen.i, iClose.i

	sLower = LCase(sVersion)

	; CPU: the last part inside the brackets, e.g. "(Windows - x64)" -> "x64"
	iOpen	= FindString(sVersion, "(")
	iClose	= FindString(sVersion, ")", iOpen + 1)

	If iOpen And iClose > iOpen

		sArch = Mid(sVersion, iOpen + 1, iClose - iOpen - 1)
		sArch = Trim(StringField(sArch, CountString(sArch, "-") + 1, "-"))
		sText = Left(sVersion, iOpen - 1)

	Else
		sText = sVersion
	EndIf

	; version number + beta/alpha/LTS, e.g. "6.41 beta 3" -> "6.41b3"
	sText	= Trim(ReplaceString(sText, #ProductName$, ""))
	iWords	= CountString(sText, " ") + 1

	For iWord = 1 To iWords

		sWord = LCase(StringField(sText, iWord, " "))

		Select sWord
			Case "beta"		: sShort + "b" + StringField(sText, iWord + 1, " ") : iWord + 1
			Case "alpha"	: sShort + "a" + StringField(sText, iWord + 1, " ") : iWord + 1
			Case "lts"		: sShort + " LTS"
			Default

				If sShort = "" And sWord <> "" And FindString("0123456789", Left(sWord, 1))
					sShort = sWord	; the first word starting with a digit is the version number
				EndIf

		EndSelect

	Next

	If sShort = ""
		sShort = sText
	EndIf

	; backend: the version string says "C Backend", or the exe is pbcompilerc.exe
	If FindString(sLower, "c backend") Or LCase(GetFilePart(sExe, #PB_FileSystem_NoExtension)) = "pbcompilerc"
		sBackend = "C backend"
	ElseIf sExe <> ""
		sBackend = "ASM backend"
	EndIf

	If sBackend <> "" And sArch <> ""
		sShort + "  (" + sBackend + ", " + sArch + ")"
	ElseIf sBackend <> ""
		sShort + "  (" + sBackend + ")"
	ElseIf sArch <> ""
		sShort + "  (" + sArch + ")"
	EndIf

	ProcedureReturn sShort
EndProcedure


; [ZC-FileHeader] 2026-10-13 added - the compiler this source is set to use:
; its own "Use Compiler" choice (Compiler Options) if set, otherwise the IDE's default one.
; Returns the long version string ("" if not known yet) and puts the compiler exe path into *sExe.
Procedure.s sZC_SourceCompiler(*Source.SourceFile, *sExe.String)	; [ZC-RetType] renamed, the prefix now matches the return type (was ZC_SourceCompiler)
	Protected *Compiler.Compiler, sVersion.s

	*sExe\s = ""

	If *Source\CustomCompiler And *Source\CompilerVersion$ <> ""

		sVersion	= *Source\CompilerVersion$
		*Compiler	= FindCompiler(sVersion)	; one of the compilers listed in Preferences > Compiler

		If *Compiler
			*sExe\s = *Compiler\Executable$
		EndIf

	Else
		sVersion = DefaultCompiler\VersionString$
		*sExe\s = DefaultCompiler\Executable$
	EndIf

	ProcedureReturn sVersion
EndProcedure


; [ZC-OwnBuf] added 26/11/2026 - send text to the editor from its own buffer (ASCII or UTF-8 to suit the file).
; ToAscii() / ToUTF8() share one static buffer. When an insert or replace adds lines, the IDE resizes the line
; number margin with ToAscii() (ScintillaHighlighting.pb), which moves that buffer before Scintilla has copied
; our text - so junk from the heap went into the file (the ImageToBB.pb header, 26/11/2026). Same fault as [ZC-StylerFix].
Procedure ZC_SendEditorText(iGadget.i, iMessage.i, iParam.i, sText.s, iEncoding.i)
	Protected iFormat.i = #PB_UTF8, *pText

	If iEncoding = 0
		iFormat = #PB_Ascii
	EndIf

	*pText = AllocateMemory(StringByteLength(sText, iFormat) + 1)	; zero-filled, so the text ends with a 0

	If *pText
		PokeS(*pText, sText, -1, iFormat)
		ScintillaSendMessage(iGadget, iMessage, iParam, *pText)
		FreeMemory(*pText)
	EndIf

EndProcedure


; [ZC-FileHeader] 2026-10-13 added - replace one whole line of the editor (line ending kept)
Procedure ZC_ReplaceEditorLine(*Source.SourceFile, iLine.i, sNew.s)
	Protected iStart.i, iEnd.i

	iStart	= ScintillaSendMessage(*Source\EditorGadget, #SCI_POSITIONFROMLINE,		iLine, 0)
	iEnd	= ScintillaSendMessage(*Source\EditorGadget, #SCI_GETLINEENDPOSITION,	iLine, 0)

	ScintillaSendMessage(*Source\EditorGadget, #SCI_SETTARGETSTART,	iStart,	0)
	ScintillaSendMessage(*Source\EditorGadget, #SCI_SETTARGETEND,	iEnd,	0)

	ZC_SendEditorText(*Source\EditorGadget, #SCI_REPLACETARGET, -1, sNew, *Source\Parser\Encoding)	; [ZC-OwnBuf] changed - was ToAscii() / ToUTF8() (see ZC_SendEditorText)

EndProcedure


; [ZC-FileHeader] 2026-10-13 added - header lines are lined up with TABS (IDE tab width 4), not spaces.
; ";" and ";{" both tab to column 4, so the Created fold line lines up with the others,
; and every value starts at column 16 (the longest label, "PureBasic", ends at 13).
#ZC_HeaderValueCol = 16

; [ZC-FileHeader] 2026-10-13 added - the start of a header line up to its value, e.g. ";<tab>File<tab><tab>: "
; sFold is ";" for a normal line or ";{" for the line that opens a fold
Procedure.s sZC_HeaderField(sFold.s, sLabel.s)	; [ZC-RetType] renamed, the prefix now matches the return type (was ZC_HeaderField)
	Protected iCol.i, iTabs.i

	iCol = 4 + Len(sLabel)	; the label starts at column 4

	Repeat
		iCol	= (iCol / 4 + 1) * 4	; to the next tab stop
		iTabs	+ 1
	Until iCol >= #ZC_HeaderValueCol

	ProcedureReturn sFold + #TAB$ + sLabel + LSet("", iTabs, #TAB$) + ": "
EndProcedure


; [ZC-FileHeader] 2026-10-13 added - the label of a header line ("File", "Created", "PureBasic"...),
; or "" if it isn't one. Works with the old space-aligned lines and the new tab-aligned ones.
Procedure.s sZC_HeaderLabel(sText.s)	; [ZC-RetType] renamed, the prefix now matches the return type (was ZC_HeaderLabel)
	Protected iColon.i, sLabel.s

	If Left(sText, 1) <> ";"
		ProcedureReturn ""
	EndIf

	iColon = FindString(sText, ":")

	If iColon = 0
		ProcedureReturn ""
	EndIf

	sLabel = Mid(sText, 2, iColon - 2)
	sLabel = ReplaceString(sLabel, "{",	"")
	sLabel = ReplaceString(sLabel, #TAB$, " ")

	ProcedureReturn Trim(sLabel)
EndProcedure


; [ZC-FileHistory] 2026-10-13 added - fold the fold that starts on iLine shut (if folding is on)
Procedure ZC_FoldShut(*Source.SourceFile, iLine.i)

	If EnableFolding And *Source\IsCode

		; [ZC-FileHistory] changed - rescan first: UpdateFolding() only uses what the parser already knows,
		; and right after we've inserted/replaced header lines it hasn't seen the ;{ fold yet
		FullSourceScan(*Source)
		UpdateFolding(*Source, 0, -1)	; make sure the IDE has worked out the fold levels first

		If ScintillaSendMessage(*Source\EditorGadget, #SCI_GETFOLDEXPANDED, iLine, 0)
			ScintillaSendMessage(*Source\EditorGadget, #SCI_TOGGLEFOLD, iLine, 0)
		EndIf

	EndIf

EndProcedure


; [ZC-FileHeader] Build the header text and put it at the top of the given (new, empty) source
; [ZC-FileHeaderOpts] 2026-11-03 added - the header text, with only the lines *Opt asks for.
; Used for a new file and for the preview in the options window.
; [ZC-FileHeader] British date (dd/mm/yyyy), the short compiler version, every line lined up with tabs via sZC_HeaderField()
Procedure.s sZC_BuildHeaderText(*Opt.ZC_HeaderOpts, sNL.s, sCompiler.s, sShortCompiler.s, sAmendSample.s = "")	; [ZC-AmendOpts] + sAmendSample (the preview's example Amended line)	; [ZC-RetType] renamed, the prefix now matches the return type (was ZC_BuildHeaderText)
	Protected sLine.s, sHeader.s, sUser.s, sComputer.s

	sUser = Trim(*Opt\sAliasUser)

	If sUser = ""
		sUser = UserName()
	EndIf

	sComputer = Trim(*Opt\sAliasComputer)

	If sComputer = ""
		sComputer = ComputerName()
	EndIf

	sLine	= ";" + LSet("", 95, "=") + sNL
	sHeader	= sLine

	If *Opt\bFile
		sHeader + sZC_HeaderField(";",	"File")			+ "(not saved yet)"									+ sNL
	EndIf

	If *Opt\bCreated
		sHeader + sZC_HeaderField(";{",	"Created")		+ FormatDate("%dd/%mm/%yyyy  %hh:%ii:%ss", Date())	+ sNL	; [ZC-FileHistory] Created opens the Amended fold

		If sAmendSample = ""
			sHeader + RTrim(sZC_HeaderField(";", "Amended"))													+ sNL
		Else
			sHeader + sZC_HeaderField(";",	"Amended")		+ sAmendSample										+ sNL	; [ZC-AmendOpts]
		EndIf

		sHeader + ";}"																						+ sNL
	EndIf

	If *Opt\bUser And *Opt\bComputer
		sHeader + sZC_HeaderField(";",	"User")			+ sUser + "  on  " + sComputer						+ sNL
	ElseIf *Opt\bUser
		sHeader + sZC_HeaderField(";",	"User")			+ sUser												+ sNL
	ElseIf *Opt\bComputer
		sHeader + sZC_HeaderField(";",	"Computer")		+ sComputer											+ sNL
	EndIf

	If *Opt\bOS
		sHeader + sZC_HeaderField(";",	"OS")			+ sZC_OSName()										+ sNL
	EndIf

	If *Opt\bPureBasic
		sHeader + sZC_HeaderField(";",	"PureBasic")	+ sCompiler											+ sNL
	EndIf

	If *Opt\bCompiler
		sHeader + sZC_HeaderField(";",	"Compiler")		+ sShortCompiler									+ sNL
	EndIf

	If *Opt\bNotes
		sHeader + ";" + LSet("", 95, "-")																	+ sNL
		sHeader + RTrim(sZC_HeaderField(";", "Notes"))														+ sNL
		sHeader + ";"																						+ sNL
	EndIf

	sHeader + sLine
	sHeader + sNL

	ProcedureReturn sHeader
EndProcedure


Procedure ZC_InsertNewFileHeader(*Source.SourceFile)
	Protected sNL.s, sCompiler.s, stExe.String, sHeader.s, iEolMode.i	; [ZC-FileHeader] changed - stExe is a real String structure  [ZC-FileHeaderOpts] sLine moved to sZC_BuildHeaderText()

	If iNewFileHeader = 0 Or *Source = 0
		ProcedureReturn
	EndIf

	; use the same line ending the editor uses for this file (0 = CRLF, 1 = CR, 2 = LF)
	iEolMode = ScintillaSendMessage(*Source\EditorGadget, #SCI_GETEOLMODE, 0, 0)

	Select iEolMode
		Case 1 : sNL = #CR$
		Case 2 : sNL = #LF$
		Default: sNL = #CRLF$
	EndSelect

	; [ZC-FileHeader] changed - compiler lookup moved into sZC_SourceCompiler() so the load hook can use it too
	sCompiler = sZC_SourceCompiler(*Source, @stExe)

	If sCompiler = ""
		; compiler not answered yet - fall back to the PB version the IDE itself was built with, e.g. "PureBasic 6.21"
		sCompiler = #ProductName$ + " " + Str(#PB_Compiler_Version / 100) + "." + RSet(Str(#PB_Compiler_Version % 100), 2, "0")
	EndIf

	; [ZC-FileHeaderOpts] changed - the lines are built by sZC_BuildHeaderText(), using the options window's choices
	sHeader = sZC_BuildHeaderText(@stZCHeadOpt, sNL, sCompiler, sZC_ShortCompilerVersion(sCompiler, stExe\s))

	; the editor is ASCII or UTF-8 depending on the file's encoding setting

	ZC_SendEditorText(*Source\EditorGadget, #SCI_INSERTTEXT, 0, sHeader, *Source\Parser\Encoding)	; [ZC-OwnBuf] changed - was ToAscii() / ToUTF8() (see ZC_SendEditorText)

	; don't let Ctrl+Z remove the header, and don't count it as an unsaved change
	ScintillaSendMessage(*Source\EditorGadget, #SCI_EMPTYUNDOBUFFER,	0, 0)
	ScintillaSendMessage(*Source\EditorGadget, #SCI_SETSAVEPOINT,		0, 0)

	; [ZC-FileHeaderOpts] changed - the fold is on line 2 with the File line, line 1 without it, and not there at all without Created
	If stZCHeadOpt\bCreated
		ZC_FoldShut(*Source, 1 + Bool(stZCHeadOpt\bFile))	; [ZC-FileHistory] added - the Created/Amended fold starts shut
	EndIf

	ZC_SetStatus("New file - info header added")	; [ZC-FileHeader] added

EndProcedure


; [ZC-FileHeader] 2026-10-13 added - read one line of the editor as a string (no line ending)
Procedure.s sZC_GetEditorLine(*Source.SourceFile, iLine.i)	; [ZC-RetType] renamed, the prefix now matches the return type (was ZC_GetEditorLine)
	Protected iLength.i, *Buffer, sText.s

	iLength = ScintillaSendMessage(*Source\EditorGadget, #SCI_LINELENGTH, iLine, 0)

	If iLength > 0

		*Buffer = AllocateMemory(iLength + 1)

		If *Buffer

			ScintillaSendMessage(*Source\EditorGadget, #SCI_GETLINE, iLine, *Buffer)

			If *Source\Parser\Encoding = 0
				sText = PeekS(*Buffer, iLength, #PB_Ascii)
			Else
				sText = PeekS(*Buffer, iLength, #PB_UTF8 | #PB_ByteLength)
			EndIf

			FreeMemory(*Buffer)

		EndIf

	EndIf

	ProcedureReturn RTrim(RTrim(sText, #LF$), #CR$)
EndProcedure


; [ZC-FileHeader] 2026-10-13 added, then changed (was ZC_FillHeaderFileName) - called after a file is loaded.
; If the file has our info header:
;   - "File :"      still "(not saved yet)" or empty  ->  the file's name is filled in
;   - "PureBasic :" and "Compiler :" are brought up to date with the compiler this file is set
;     to use (Compiler Options > Use Compiler), so switching to the C backend shows on the next load
; Returns #True if anything was changed.
Procedure ZC_UpdateHeaderOnLoad(*Source.SourceFile)
	Protected iLine.i, iLastLine.i, sText.s, sValue.s, bHasCreated.b, bChanged.b, iColon.i
	Protected iFileLine.i, iPBLine.i, iCompLine.i, sVersion.s, stExe.String, sNew.s

	If iNewFileHeader = 0 Or *Source = 0 Or *Source\FileName$ = ""
		ProcedureReturn #False
	EndIf

	iFileLine	= -1
	iPBLine		= -1
	iCompLine	= -1

	; the header is always at the top - only look at the first 20 lines
	iLastLine = ScintillaSendMessage(*Source\EditorGadget, #SCI_GETLINECOUNT, 0, 0) - 1

	If iLastLine > 130	; [ZC-AmendOpts] changed - was 19: the PureBasic / Compiler lines come after the Amended fold (up to 99 lines)
		iLastLine = 130
	EndIf

	For iLine = 0 To iLastLine

		sText = sZC_GetEditorLine(*Source, iLine)

		If Left(sText, 1) <> ";"
			Break	; first non-comment line - the header has ended
		EndIf

		; [ZC-FileHeader] changed - match by label, so tab- and space-aligned headers both work
		Select sZC_HeaderLabel(sText)
			Case "Created"		: bHasCreated = #True
			Case "File"			: If iFileLine	= -1 : iFileLine	= iLine : EndIf
			Case "PureBasic"	: If iPBLine	= -1 : iPBLine		= iLine : EndIf
			Case "Compiler"		: If iCompLine	= -1 : iCompLine	= iLine : EndIf
		EndSelect

	Next

	; "Created :" must be there too, so we only ever touch OUR header, never someone else's comments

	; [ZC-FileHeaderOpts] changed - a header made without the Created line is known by its first line, ";" + 95 x "="

	If bHasCreated = #False And sZC_GetEditorLine(*Source, 0) <> ";" + LSet("", 95, "=")
		ProcedureReturn #False
	EndIf

	; --- file name (only if the user hasn't written anything there) ---

	If iFileLine <> -1

		sText	= sZC_GetEditorLine(*Source, iFileLine)
		iColon	= FindString(sText, ":")
		sValue	= Trim(Mid(sText, iColon + 1))

		If sValue = "" Or sValue = "(not saved yet)"
			ZC_ReplaceEditorLine(*Source, iFileLine, RTrim(Left(sText, iColon)) + " " + GetFilePart(*Source\FileName$))
			bChanged = #True
		EndIf

	EndIf

	; --- compiler (skipped if the compiler hasn't answered yet, so we never write a blank in) ---

	sVersion = sZC_SourceCompiler(*Source, @stExe)

	If sVersion <> ""

		If iPBLine <> -1

			sText	= sZC_GetEditorLine(*Source, iPBLine)
			iColon	= FindString(sText, ":")
			sNew	= RTrim(Left(sText, iColon)) + " " + sVersion

			If sNew <> sText
				ZC_ReplaceEditorLine(*Source, iPBLine, sNew)
				bChanged = #True
			EndIf

		EndIf

		If iCompLine <> -1

			sText	= sZC_GetEditorLine(*Source, iCompLine)
			iColon	= FindString(sText, ":")
			sNew	= RTrim(Left(sText, iColon)) + " " + sZC_ShortCompilerVersion(sVersion, stExe\s)

			If sNew <> sText
				ZC_ReplaceEditorLine(*Source, iCompLine, sNew)
				bChanged = #True
			EndIf

		EndIf

	EndIf

	ProcedureReturn bChanged
EndProcedure


; ============================================================================================
;  [ZC-FileHistory] added by Zeb & Claude, 2026-10-13
;
;  Keeps a small history of each source file in a hidden NTFS stream on the file itself:
;      MyTool.pb:ZC_Meta
;  The source text is never touched by this, so opening a file doesn't make it "changed".
;
;  The stream holds the SHA256 of the file as the IDE last saw it, and the last 20 events:
;      Opened / Reloaded / Created / Saved / Saved as copy / Changed outside the IDE
;  "Changed outside the IDE" = the SHA256 no longer matches the one we recorded,
;  so something else (n++, a tool, another PC...) altered the file since.
;  The SHA256 is of the source text only - not the IDE settings block at the end of the file
;  (cursor position etc.) and not the history fold below - so neither of those count as changes.
;
;  [ZC-FileHistory] 2026-10-13 changed: in files that have our info header, the header's
;  "Created" line opens a fold holding the dates the file was amended (kept folded shut):
;      ;{ Created   : 13/10/2026  08:07:25
;      ;  Amended   : 13/10/2026  09:15:40
;      ;  Amended   : 13/10/2026  11:02:03  (outside the IDE)
;      ;}
;  Opens are only kept in the stream, never in the fold.
;
;  To look at it:  notepad "MyTool.pb:ZC_Meta"      or      dir /r  (lists the streams)
;  Note: the stream is lost if the file is zipped, emailed, put on FAT/USB or in git.
;
;  Switched on/off in Preferences > Editor > "Keep open/save history (hidden NTFS stream)".
;  Windows only - does nothing on Linux/Mac.
; ============================================================================================

#ZC_MetaStream		= ":ZC_Meta"	; stream name added to the file name
#ZC_MetaMaxEntries	= 20			; history entries kept, oldest drop off

Structure ZC_FileMeta
	sFileName.s		; the file this history belongs to (changes on Save As)
	sHash.s			; SHA256 of the file as the IDE last saw it
	List lsEntry.s()	; "13/10/2026  14:32:07  Opened" etc, oldest first
	bPending.b			; [ZC-FileHistory] a save added an entry - write the stream once the file is on disk
	bSessionSaved.b		; [ZC-AmendOpts] a "Saved" entry was added since the file was opened (once-per-session mode)
EndStructure

Structure ZC_LineRange	; [ZC-FileHistory] first/last editor line of the history fold
	iFirst.i
	iLast.i
EndStructure

Global NewMap ZC_Meta.ZC_FileMeta()	; one per open source, key = Str(*Source\ID)


; [ZC-FileHistory] 2026-10-13 added - is this history entry an amendment (shown in the fold), not an open?
; Entries look like "13/10/2026  14:40:11  Saved" - the event starts at character 23.
Procedure.b bZC_IsAmendment(sEntry.s)	; [ZC-RetType] renamed, the prefix now matches the return type (was ZC_IsAmendment)
	Protected sWhat.s = Mid(sEntry, 23)

	If Left(sWhat, 5) = "Saved" Or Left(sWhat, 7) = "Changed"	; [ZC-AmendOpts] changed - "Saved", "Saved as copy of ...", "Saved by ..."
		ProcedureReturn #True
	EndIf

	ProcedureReturn #False
EndProcedure

UseSHA2Fingerprint()


CompilerIf #CompileWindows

	CompilerIf Not Defined(FILE_WRITE_ATTRIBUTES, #PB_Constant)
		#FILE_WRITE_ATTRIBUTES = $0100
	CompilerEndIf

	CompilerIf Not Defined(FILE_READ_ATTRIBUTES, #PB_Constant)
		#FILE_READ_ATTRIBUTES = $0080
	CompilerEndIf




	; [ZC-FileHistory] read the stream into *Meta (hash + entries). #True if the stream existed.
	Procedure ZC_ReadMeta(sFile.s, *Meta.ZC_FileMeta)
		Protected iFile.i, sText.s

		ClearList(*Meta\lsEntry())
		*Meta\sHash = ""

		iFile = ReadFile(#PB_Any, sFile + #ZC_MetaStream, #PB_File_SharedRead)

		If iFile = 0
			ProcedureReturn #False
		EndIf

		ReadStringFormat(iFile)	; skip a BOM if one is there

		While Not Eof(iFile)

			sText = Trim(ReadString(iFile, #PB_UTF8))

			If Left(sText, 6) = "SHA256"
				*Meta\sHash = Trim(StringField(sText, 2, ":"))
			ElseIf sText <> "" And FindString("0123456789", Left(sText, 1))
				AddElement(*Meta\lsEntry())
				*Meta\lsEntry() = sText
			EndIf

		Wend

		CloseFile(iFile)
		ProcedureReturn #True
	EndProcedure


	; [ZC-FileHistory] write the stream, keeping the main file's dates exactly as they were,
	; so neither Explorer nor the IDE's "file changed on disk" check sees a change
	Procedure ZC_WriteMeta(sFile.s, *Meta.ZC_FileMeta)
		Protected hMain.i, iFile.i, ftCreated.FILETIME, ftAccessed.FILETIME, ftWritten.FILETIME, bTimes.b

		hMain = CreateFile_(sFile, #FILE_READ_ATTRIBUTES | #FILE_WRITE_ATTRIBUTES, #FILE_SHARE_READ | #FILE_SHARE_WRITE | #FILE_SHARE_DELETE, 0, #OPEN_EXISTING, 0, 0)

		If hMain <> #INVALID_HANDLE_VALUE
			bTimes = GetFileTime_(hMain, @ftCreated, @ftAccessed, @ftWritten)
		EndIf

		iFile = CreateFile(#PB_Any, sFile + #ZC_MetaStream)

		If iFile

			WriteStringN(iFile, "; ZC file history - kept by the PureBasic IDE (Zeb & Claude)",	#PB_UTF8)
			WriteStringN(iFile, "SHA256    : " + *Meta\sHash,									#PB_UTF8)
			WriteStringN(iFile, "",																#PB_UTF8)

			ForEach *Meta\lsEntry()
				WriteStringN(iFile, *Meta\lsEntry(), #PB_UTF8)
			Next

			CloseFile(iFile)

		EndIf

		If hMain <> #INVALID_HANDLE_VALUE

			If bTimes
				SetFileTime_(hMain, @ftCreated, @ftAccessed, @ftWritten)
			EndIf

			CloseHandle_(hMain)

		EndIf

	EndProcedure


	; [ZC-FileHistory] add one dated event.
	; [ZC-FileHistory] changed - amendments and opens are now capped separately (#ZC_MetaMaxEntries each),
	; so lots of opens can never push the amendments out of the history.
	Procedure ZC_AddMetaEntry(*Meta.ZC_FileMeta, sWhat.s)
		Protected bAmend.b, iCount.i, iMax.i	; [ZC-AmendOpts] + iMax

		LastElement(*Meta\lsEntry())
		AddElement(*Meta\lsEntry())
		*Meta\lsEntry() = FormatDate("%dd/%mm/%yyyy  %hh:%ii:%ss", Date()) + "  " + sWhat

		bAmend = bZC_IsAmendment(*Meta\lsEntry())

		; [ZC-AmendOpts] added - amendments keep as many as the Header options window says, opens keep 20
		iMax = #ZC_MetaMaxEntries

		If bAmend And stZCHeadOpt\iAmendMax > 0
			iMax = stZCHeadOpt\iAmendMax
		EndIf

		; count the entries of the same kind as the new one

		ForEach *Meta\lsEntry()

			If bZC_IsAmendment(*Meta\lsEntry()) = bAmend
				iCount + 1
			EndIf

		Next

		; too many - drop the oldest of that kind

		ForEach *Meta\lsEntry()

			If iCount <= iMax	; [ZC-AmendOpts] changed - was #ZC_MetaMaxEntries
				Break
			EndIf

			If bZC_IsAmendment(*Meta\lsEntry()) = bAmend
				DeleteElement(*Meta\lsEntry())
				iCount - 1
			EndIf

		Next

	EndProcedure


	; [ZC-AmendOpts] 2026-11-03 added - add the "Saved" entry of a real change, following the
	; Header options window: "Saved by <user>" if asked for, and once per session / per day the
	; newest "Saved" entry is moved to now instead of adding another one.
	; "Saved as copy" and "Changed outside the IDE" entries are never merged.
	Procedure ZC_AddSaveEntry(*Meta.ZC_FileMeta)
		Protected sWhat.s, sWho.s, sLast.s, bMerge.b

		sWhat = "Saved"

		If stZCHeadOpt\bAmendWho
			sWho = Trim(stZCHeadOpt\sAliasUser)

			If sWho = ""
				sWho = UserName()
			EndIf

			sWhat = "Saved by " + sWho
		EndIf

		; the newest amendment in the history

		If LastElement(*Meta\lsEntry())

			Repeat

				If bZC_IsAmendment(*Meta\lsEntry())
					sLast = *Meta\lsEntry()
					Break
				EndIf

			Until PreviousElement(*Meta\lsEntry()) = 0

		EndIf

		If Mid(sLast, 23) = "Saved" Or Left(Mid(sLast, 23), 8) = "Saved by"

			Select stZCHeadOpt\iAmendEvery
				Case 1 : bMerge = *Meta\bSessionSaved											; already saved since the file was opened
				Case 2 : bMerge = Bool(Left(sLast, 10) = FormatDate("%dd/%mm/%yyyy", Date()))	; already saved today
			EndSelect

		EndIf

		If bMerge
			DeleteElement(*Meta\lsEntry())		; the current element is that newest amendment - it is added again, now
		EndIf

		ZC_AddMetaEntry(*Meta, sWhat)
		*Meta\bSessionSaved = #True

	EndProcedure

CompilerEndIf


; [ZC-FileHistory] the editor's line ending as a string (0 = CRLF, 1 = CR, 2 = LF)
Procedure.s sZC_EditorNL(*Source.SourceFile)	; [ZC-RetType] renamed, the prefix now matches the return type (was ZC_EditorNL)

	Select ScintillaSendMessage(*Source\EditorGadget, #SCI_GETEOLMODE, 0, 0)
		Case 1 : ProcedureReturn #CR$
		Case 2 : ProcedureReturn #LF$
	EndSelect

	ProcedureReturn #CRLF$
EndProcedure


; [ZC-FileHistory] 2026-10-13 changed (was ZC_FindHistoryFold / ZC_FindHeaderEnd) - find the header's Created line.
;   returns 1 = the new ";{ Created ... ;}" fold     (*Range = the Created line .. the ";}" line)
;           2 = an old flat ";  Created" line         (*Range = just that line)
;           0 = no header of ours
Procedure ZC_FindCreatedFold(*Source.SourceFile, *Range.ZC_LineRange)
	Protected iLine.i, iLastLine.i, iEnd.i, sText.s

	*Range\iFirst	= -1
	*Range\iLast	= -1

	If Left(sZC_GetEditorLine(*Source, 0), 6) <> ";====="
		ProcedureReturn 0	; our header always starts on line 1 with ;=====
	EndIf

	iLastLine = ScintillaSendMessage(*Source\EditorGadget, #SCI_GETLINECOUNT, 0, 0) - 1

	For iLine = 1 To iLastLine

		sText = sZC_GetEditorLine(*Source, iLine)

		If Left(sText, 1) <> ";" Or iLine > 20
			ProcedureReturn 0	; out of the header without finding it
		EndIf

		If sZC_HeaderLabel(sText) = "Created"	; [ZC-FileHeader] changed - match by label (tabs or spaces)

			*Range\iFirst	= iLine
			*Range\iLast	= iLine

			If Left(sText, 2) <> ";{"
				ProcedureReturn 2
			EndIf

			; the fold - find its ;} (20 amendments + room to spare)

			For iEnd = iLine + 1 To iLastLine

				sText = sZC_GetEditorLine(*Source, iEnd)

				If Left(sText, 2) = ";}"
					*Range\iLast = iEnd
					ProcedureReturn 1
				ElseIf Left(sText, 1) <> ";" Or iEnd > iLine + 105	; [ZC-AmendOpts] changed - was + 30 (up to 99 Amended lines now)
					Break
				EndIf

			Next

			ProcedureReturn 2	; ;{ without its ;} - treat it like the old flat line

		EndIf

	Next

	ProcedureReturn 0
EndProcedure


; [ZC-FileHistory] SHA256 of the source text in the editor, leaving out the Created/Amended fold.
; (The IDE settings block at the end of the file isn't in the editor, so it's left out too.)
; [ZC-FileHistory] changed - the Created line is always left out as well, so turning the old flat
; Created line into the fold doesn't count as a change.
Procedure.s sZC_TextSHA256(*Source.SourceFile)	; [ZC-RetType] renamed, the prefix now matches the return type (was ZC_TextSHA256)
	Protected iLength.i, *Text, *Hashed, iSize.i, iCut1.i, iCut2.i, sHash.s, stRange.ZC_LineRange

	iLength	= ScintillaSendMessage(*Source\EditorGadget, #SCI_GETLENGTH, 0, 0)
	*Text	= AllocateMemory(iLength + 1)

	If *Text = 0
		ProcedureReturn ""
	EndIf

	ScintillaSendMessage(*Source\EditorGadget, #SCI_GETTEXT, iLength + 1, *Text)

	; byte range to leave out: from the start of the Created line to the start of the line after the fold
	iCut1 = iLength
	iCut2 = iLength

	If ZC_FindCreatedFold(*Source, @stRange)
		iCut1	= ScintillaSendMessage(*Source\EditorGadget, #SCI_POSITIONFROMLINE,	stRange\iFirst,		0)
		iCut2	= ScintillaSendMessage(*Source\EditorGadget, #SCI_POSITIONFROMLINE,	stRange\iLast + 1,	0)

		If iCut2 < 0 Or iCut2 > iLength
			iCut2 = iLength	; the fold is on the last line
		EndIf

	EndIf

	iSize	= iCut1 + (iLength - iCut2)
	*Hashed	= AllocateMemory(iSize + 1)

	If *Hashed

		CopyMemory(*Text,			*Hashed,			iCut1)
		CopyMemory(*Text + iCut2,	*Hashed + iCut1,	iLength - iCut2)

		If iSize > 0
			sHash = Fingerprint(*Hashed, iSize, #PB_Cipher_SHA2, 256)
		Else
			sHash = StringFingerprint("", #PB_Cipher_SHA2, 256)
		EndIf

		FreeMemory(*Hashed)

	EndIf

	FreeMemory(*Text)
	ProcedureReturn sHash
EndProcedure


; [ZC-FileHistory] 2026-10-13 changed - refresh the Amended lines inside the header's ";{ Created" fold
; (turning an old flat Created line into the fold first) and fold it shut.
; Returns #True if the text was changed.
Procedure ZC_UpdateHistoryFold(*Source.SourceFile)
	Protected sNL.s, sAmended.s, sOld.s, sNew.s, sWhat.s, sEntry.s, iLine.i, iMode.i, sPrefix.s
	Protected iStart.i, iEnd.i, bChanged.b, stRange.ZC_LineRange

	If FindMapElement(ZC_Meta(), Str(*Source\ID)) = 0
		ProcedureReturn #False
	EndIf

	iMode = ZC_FindCreatedFold(*Source, @stRange)

	If iMode = 0
		ProcedureReturn #False	; no header of ours - leave the file alone
	EndIf

	sNL = sZC_EditorNL(*Source)

	; [ZC-FileHeader] added - Amended lines follow the style of the file's own Created line:
	; tab-aligned (new headers) or space-aligned (headers made before the tab change)

	If FindString(sZC_GetEditorLine(*Source, stRange\iFirst), #TAB$)
		sPrefix = sZC_HeaderField(";", "Amended")
	Else
		sPrefix = ";  Amended   : "
	EndIf

	; the Amended lines, oldest first, e.g. ";  Amended   : 13/10/2026  09:15:40  (outside the IDE)"

	ForEach ZC_Meta()\lsEntry()

		sEntry = ZC_Meta()\lsEntry()

		If bZC_IsAmendment(sEntry)

			sWhat	= Mid(sEntry, 23)
			sNew	= sPrefix + Left(sEntry, 10) + "  " + Mid(sEntry, 13, 8)	; [ZC-FileHeader] changed - tabs

			If Left(sWhat, 7) = "Changed"
				sNew + "  (outside the IDE)"
			ElseIf Left(sWhat, 8) = "Saved as"
				sNew + "  (" + LCase(Left(sWhat, 1)) + Mid(sWhat, 2) + ")"	; "(saved as copy of MyTool_v2.pb)"
			ElseIf Left(sWhat, 8) = "Saved by"
				sNew + "  (by " + Mid(sWhat, 10) + ")"						; [ZC-AmendOpts] "(by Zeb)"
			EndIf

			sAmended + sNew + sNL

		EndIf

	Next

	If sAmended = ""
		sAmended = RTrim(sPrefix) + sNL	; not amended yet - keep the empty line, ready
	EndIf

	sNew = sAmended + ";}"

	If iMode = 2

		; old flat ";  Created   : ..." line -> ";{ Created   : ..." + Amended lines + ";}"
		sOld = sZC_GetEditorLine(*Source, stRange\iFirst)
		; [ZC-FileHeader] changed - keep a tab after ";" if there is one, otherwise ";  " -> ";{ "

		If Mid(sOld, 2, 1) = #TAB$
			sOld = ";{" + Mid(sOld, 2)
		Else
			sOld = ";{" + Mid(sOld, 3)
		EndIf

		ZC_ReplaceEditorLine(*Source, stRange\iFirst, sOld + sNL + sNew)
		bChanged = #True

	Else

		; fold already there - swap the lines between the Created line and ";}" (included), if different

		For iLine = stRange\iFirst + 1 To stRange\iLast

			sOld + sZC_GetEditorLine(*Source, iLine)

			If iLine < stRange\iLast
				sOld + sNL
			EndIf

		Next

		If sOld <> sNew

			iStart	= ScintillaSendMessage(*Source\EditorGadget, #SCI_POSITIONFROMLINE,		stRange\iFirst + 1,	0)
			iEnd	= ScintillaSendMessage(*Source\EditorGadget, #SCI_GETLINEENDPOSITION,	stRange\iLast,		0)

			ScintillaSendMessage(*Source\EditorGadget, #SCI_SETTARGETSTART,	iStart,	0)
			ScintillaSendMessage(*Source\EditorGadget, #SCI_SETTARGETEND,	iEnd,	0)

			ZC_SendEditorText(*Source\EditorGadget, #SCI_REPLACETARGET, -1, sNew, *Source\Parser\Encoding)	; [ZC-OwnBuf] changed - was ToAscii() / ToUTF8(): the fold grew a line and the margin resize turned our text into junk

			bChanged = #True

		EndIf

	EndIf

	; fold it shut, as it can get long

	If ZC_FindCreatedFold(*Source, @stRange) = 1
		ZC_FoldShut(*Source, stRange\iFirst)
	EndIf

	ProcedureReturn bChanged
EndProcedure


; [ZC-FileHistory] 2026-10-13 added - rebuild the amendment history FROM the header fold.
; Used when the file has no stream (lost by zipping, email, git, USB...), so the fold - the copy
; that travels with the file - is never wiped by an empty stream. Turns each line back into an entry:
;   "Amended : 13/10/2026  09:15:40"                          ->  "13/10/2026  09:15:40  Saved"
;   "Amended : 13/10/2026  11:02:03  (outside the IDE)"       ->  "...  Changed outside the IDE"
;   "Amended : 13/10/2026  12:30:00  (saved as copy of X.pb)" ->  "...  Saved as copy of X.pb"
Procedure ZC_ReadFoldEntries(*Source.SourceFile, *Meta.ZC_FileMeta)
	Protected iLine.i, iColon.i, sText.s, sValue.s, sRest.s, sWhat.s, stRange.ZC_LineRange

	If ZC_FindCreatedFold(*Source, @stRange) <> 1
		ProcedureReturn
	EndIf

	For iLine = stRange\iFirst + 1 To stRange\iLast - 1

		sText = sZC_GetEditorLine(*Source, iLine)

		If sZC_HeaderLabel(sText) <> "Amended"
			Continue
		EndIf

		iColon = FindString(sText, ":")	; the label's colon - the time's colons come after it
		sValue = Trim(Trim(Mid(sText, iColon + 1)), #TAB$)

		If Len(sValue) < 20
			Continue	; the empty "Amended :" line, or something we can't read
		EndIf

		sRest = Trim(Mid(sValue, 21))

		If sRest = "(outside the IDE)"
			sWhat = "Changed outside the IDE"
		ElseIf LCase(Left(sRest, 9)) = "(saved as"
			sWhat = "S" + Mid(sRest, 3, Len(sRest) - 3)	; "(saved as copy of X.pb)" -> "Saved as copy of X.pb"
		ElseIf LCase(Left(sRest, 4)) = "(by "
			sWhat = "Saved by " + Mid(sRest, 5, Len(sRest) - 5)	; [ZC-AmendOpts] "(by Zeb)" -> "Saved by Zeb"
		Else
			sWhat = "Saved"
		EndIf

		LastElement(*Meta\lsEntry())
		AddElement(*Meta\lsEntry())
		*Meta\lsEntry() = Left(sValue, 10) + "  " + Mid(sValue, 13, 8) + "  " + sWhat

	Next

EndProcedure


; [ZC-FileHistory] called after a file is loaded (sWhat = "Opened") or reloaded after a change on disk ("Reloaded").
; Returns #True if the history fold in the text was changed (so the caller marks the tab as changed).
Procedure ZC_HistoryOnLoad(*Source.SourceFile, sWhat.s)
	Protected bChanged.b

	CompilerIf #CompileWindows

		Protected sHash.s, stRange.ZC_LineRange, bHadStream.b	; [ZC-AmendOpts] + bHadStream

		; [ZC-AmendOpts] changed - the stream (iFileHistory) and the header's Amended lines (bTrackAmend) are separate switches
		If iFileHistory = 0 And stZCHeadOpt\bTrackAmend = 0
			ZC_SetStatus("File history is switched off (Preferences > Editor)")	; [ZC-FileHistory] added
			ProcedureReturn #False
		EndIf

		If *Source = 0 Or *Source\FileName$ = ""
			ProcedureReturn #False
		EndIf

		AddMapElement(ZC_Meta(), Str(*Source\ID))	; replaces any old entry for this source
		ZC_Meta()\sFileName = *Source\FileName$

		; [ZC-FileHistory] changed - no stream (lost by zip/email/git/USB)? rebuild the history from the fold

		; [ZC-AmendOpts] changed - the stream is only read when it is switched on

		If iFileHistory
			bHadStream = ZC_ReadMeta(*Source\FileName$, @ZC_Meta())
		EndIf

		If bHadStream = #False
			ZC_ReadFoldEntries(*Source, @ZC_Meta())
		EndIf

		sHash = sZC_TextSHA256(*Source)

		If sHash = ""
			ProcedureReturn #False
		EndIf

		If iFileHistory = 0
			sWhat + " - amendments kept in the header only (history stream switched off)"	; [ZC-AmendOpts] added
		ElseIf ZC_Meta()\sHash <> "" And ZC_Meta()\sHash <> sHash
			ZC_AddMetaEntry(@ZC_Meta(), "Changed outside the IDE")
			sWhat + " - changed outside the IDE, amended date added"	; [ZC-FileHistory] added - for the status bar
		ElseIf ZC_Meta()\sHash = ""
			sWhat + " - no history stream yet, starting one"			; [ZC-FileHistory] added - for the status bar
		Else
			sWhat + " - unchanged since last time"						; [ZC-FileHistory] added - for the status bar
		EndIf

		ZC_AddMetaEntry(@ZC_Meta(), StringField(sWhat, 1, " "))	; [ZC-FileHistory] changed - just "Opened"/"Reloaded" goes in the history
		ZC_Meta()\sHash = sHash

		If iFileHistory		; [ZC-AmendOpts] added - stream only when switched on
			ZC_WriteMeta(*Source\FileName$, @ZC_Meta())
		EndIf

		If stZCHeadOpt\bTrackAmend		; [ZC-AmendOpts] added - Amended lines only when switched on
			bChanged = ZC_UpdateHistoryFold(*Source)
		EndIf

		; [ZC-FileHistory] added - say what happened in the status bar

		If ZC_FindCreatedFold(*Source, @stRange) = 0
			ZC_SetStatus(sWhat + " (no ZC header in this file, so nothing shown in it)")
		Else
			ZC_SetStatus(sWhat)
		EndIf

	CompilerEndIf

	ProcedureReturn bChanged
EndProcedure


; [ZC-FileHistory] called just BEFORE a file is written (sFileName = the name it's being saved as).
; Decides whether this save is a real change, adds the entry and refreshes the fold,
; so the fold that gets saved is already up to date. Auto-save with no edits adds nothing.
Procedure ZC_HistoryBeforeSave(*Source.SourceFile, sFileName.s)

	CompilerIf #CompileWindows

		Protected sHash.s, sKey.s, bHadStream.b	; [ZC-AmendOpts] + bHadStream

		If iFileHistory = 0 And stZCHeadOpt\bTrackAmend = 0	; [ZC-AmendOpts] changed - two separate switches now
			ZC_SetStatus("File history is switched off (Preferences > Editor)")	; [ZC-FileHistory] added
			ProcedureReturn
		EndIf

		If *Source = 0 Or sFileName = ""
			ProcedureReturn
		EndIf

		sHash	= sZC_TextSHA256(*Source)
		sKey	= Str(*Source\ID)

		If FindMapElement(ZC_Meta(), sKey) = 0

			; a new file saved for the first time (or history was off when it was opened)
			AddMapElement(ZC_Meta(), sKey)

			If iFileHistory		; [ZC-AmendOpts] added - the stream is only read when it is switched on
				bHadStream = ZC_ReadMeta(sFileName, @ZC_Meta())
			EndIf

			If bHadStream
				ZC_AddSaveEntry(@ZC_Meta())		; [ZC-AmendOpts] changed - was ZC_AddMetaEntry(@ZC_Meta(), "Saved")
			Else

				; [ZC-FileHistory] changed - keep any Amended lines already in the fold (history was off, or the stream was lost)
				ZC_ReadFoldEntries(*Source, @ZC_Meta())

				If ListSize(ZC_Meta()\lsEntry())
					ZC_AddSaveEntry(@ZC_Meta())		; [ZC-AmendOpts] changed - was ZC_AddMetaEntry(@ZC_Meta(), "Saved")
				Else
					ZC_AddMetaEntry(@ZC_Meta(), "Created")
				EndIf

			EndIf

		ElseIf LCase(ZC_Meta()\sFileName) <> LCase(sFileName)

			; Save As - the copy carries the old file's history on, so you can see where it came from
			ZC_AddMetaEntry(@ZC_Meta(), "Saved as copy of " + GetFilePart(ZC_Meta()\sFileName))

		ElseIf ZC_Meta()\sHash = sHash
			ZC_SetStatus("Saved - the code hasn't changed, no amended date added")	; [ZC-FileHistory] added
			ProcedureReturn	; nothing really changed

		Else
			ZC_AddSaveEntry(@ZC_Meta())		; [ZC-AmendOpts] changed - was ZC_AddMetaEntry(@ZC_Meta(), "Saved")
		EndIf

		ZC_Meta()\sFileName	= sFileName
		ZC_Meta()\sHash		= sHash
		ZC_Meta()\bPending	= #True

		If stZCHeadOpt\bTrackAmend		; [ZC-AmendOpts] added - Amended lines only when switched on
			ZC_UpdateHistoryFold(*Source)	; the fold isn't part of the SHA256, so this doesn't upset it
		EndIf

		; [ZC-FileHistory] added - say what happened in the status bar
		LastElement(ZC_Meta()\lsEntry())

		If Mid(ZC_Meta()\lsEntry(), 23) = "Created"
			ZC_SetStatus("First save - file history started")
		Else
			ZC_SetStatus(Mid(ZC_Meta()\lsEntry(), 23) + " - amended date added: " + Left(ZC_Meta()\lsEntry(), 20))
		EndIf

	CompilerEndIf

EndProcedure


; [ZC-FileHistory] called just AFTER a file is written: puts the history into its NTFS stream
Procedure ZC_HistoryAfterSave(*Source.SourceFile)

	CompilerIf #CompileWindows

		If iFileHistory = 0 Or *Source = 0
			ProcedureReturn
		EndIf

		If FindMapElement(ZC_Meta(), Str(*Source\ID)) And ZC_Meta()\bPending
			ZC_WriteMeta(ZC_Meta()\sFileName, @ZC_Meta())
			ZC_Meta()\bPending = #False
		EndIf

	CompilerEndIf

EndProcedure


; --------------------------------------------------------------------------------------------
; [ZC-FileHeaderOpts] 2026-11-03 added - the "Header options..." window (ZC_FileHeader.xml),
; opened by the button next to Preferences > Editor > "Insert info header in new files".
; It is modal: the Preferences window waits until it is closed.
; OK puts the choices into stZCHeadOpt and saves the preferences straight away, so they stay
; even if the Preferences window is then cancelled.
; --------------------------------------------------------------------------------------------

Structure ZC_HeaderOptsWin
	iWin.i
	iChkFile.i
	iChkCreated.i
	iChkUser.i
	iChkComputer.i
	iChkOS.i
	iChkPureBasic.i
	iChkCompiler.i
	iChkNotes.i
	iStrAliasUser.i
	iStrAliasComp.i
	iChkTrackAmend.i	; [ZC-AmendOpts]
	iCmbAmendEvery.i	; [ZC-AmendOpts]
	iSpnAmendMax.i		; [ZC-AmendOpts]
	iChkAmendWho.i		; [ZC-AmendOpts]
	iEdPreview.i
	sCompiler.s
	sShortCompiler.s
EndStructure


; tabs -> spaces (tab width 4, as in the IDE), so the preview lines up the way the editor will
Procedure.s sZC_ExpandTabs(sText.s)	; [ZC-RetType] renamed, the prefix now matches the return type (was ZC_ExpandTabs)
	Protected sOut.s, iPos.i, iCol.i, iAdd.i, sChar.s

	For iPos = 1 To Len(sText)

		sChar = Mid(sText, iPos, 1)

		Select sChar
			Case #TAB$
				iAdd = 4 - (iCol % 4)
				sOut + Space(iAdd)
				iCol + iAdd
			Case #CR$, #LF$
				sOut + sChar
				iCol = 0
			Default
				sOut + sChar
				iCol + 1
		EndSelect

	Next

	ProcedureReturn sOut
EndProcedure


Procedure ZC_HeaderOptsToWindow(*W.ZC_HeaderOptsWin, *Opt.ZC_HeaderOpts)
	SetGadgetState(*W\iChkFile,			*Opt\bFile)
	SetGadgetState(*W\iChkCreated,		*Opt\bCreated)
	SetGadgetState(*W\iChkUser,			*Opt\bUser)
	SetGadgetState(*W\iChkComputer,		*Opt\bComputer)
	SetGadgetState(*W\iChkOS,			*Opt\bOS)
	SetGadgetState(*W\iChkPureBasic,	*Opt\bPureBasic)
	SetGadgetState(*W\iChkCompiler,		*Opt\bCompiler)
	SetGadgetState(*W\iChkNotes,		*Opt\bNotes)
	SetGadgetText(*W\iStrAliasUser,		*Opt\sAliasUser)
	SetGadgetText(*W\iStrAliasComp,		*Opt\sAliasComputer)
	SetGadgetState(*W\iChkTrackAmend,	*Opt\bTrackAmend)	; [ZC-AmendOpts]
	SetGadgetState(*W\iCmbAmendEvery,	*Opt\iAmendEvery)
	SetGadgetState(*W\iSpnAmendMax,		*Opt\iAmendMax)
	SetGadgetText(*W\iSpnAmendMax,		Str(*Opt\iAmendMax))
	SetGadgetState(*W\iChkAmendWho,		*Opt\bAmendWho)
EndProcedure


Procedure ZC_HeaderOptsFromWindow(*W.ZC_HeaderOptsWin, *Opt.ZC_HeaderOpts)
	*Opt\bFile			= GetGadgetState(*W\iChkFile)
	*Opt\bCreated		= GetGadgetState(*W\iChkCreated)
	*Opt\bUser			= GetGadgetState(*W\iChkUser)
	*Opt\bComputer		= GetGadgetState(*W\iChkComputer)
	*Opt\bOS			= GetGadgetState(*W\iChkOS)
	*Opt\bPureBasic		= GetGadgetState(*W\iChkPureBasic)
	*Opt\bCompiler		= GetGadgetState(*W\iChkCompiler)
	*Opt\bNotes			= GetGadgetState(*W\iChkNotes)
	*Opt\sAliasUser		= Trim(GetGadgetText(*W\iStrAliasUser))
	*Opt\sAliasComputer	= Trim(GetGadgetText(*W\iStrAliasComp))
	*Opt\bTrackAmend	= GetGadgetState(*W\iChkTrackAmend)	; [ZC-AmendOpts]
	*Opt\iAmendEvery	= GetGadgetState(*W\iCmbAmendEvery)
	*Opt\iAmendMax		= Val(GetGadgetText(*W\iSpnAmendMax))
	*Opt\bAmendWho		= GetGadgetState(*W\iChkAmendWho)

	If *Opt\iAmendMax < 1 : *Opt\iAmendMax = 1 : EndIf
	If *Opt\iAmendMax > 99 : *Opt\iAmendMax = 99 : EndIf
	If *Opt\iAmendEvery < 0 : *Opt\iAmendEvery = 2 : EndIf
EndProcedure


; the preview, and an alias box is only usable while its line is ticked
Procedure ZC_HeaderOptsPreview(*W.ZC_HeaderOptsWin)
	Protected stOpt.ZC_HeaderOpts, sNL.s, sSample.s, sWho.s	; [ZC-AmendOpts] + sSample, sWho

	ZC_HeaderOptsFromWindow(*W, @stOpt)

	DisableGadget(*W\iStrAliasUser, Bool(stOpt\bUser = #False))
	DisableGadget(*W\iStrAliasComp, Bool(stOpt\bComputer = #False))

	; [ZC-AmendOpts] added - the amendment settings only matter while tracking is on

	DisableGadget(*W\iCmbAmendEvery,	Bool(stOpt\bTrackAmend = #False))
	DisableGadget(*W\iSpnAmendMax,		Bool(stOpt\bTrackAmend = #False))
	DisableGadget(*W\iChkAmendWho,		Bool(stOpt\bTrackAmend = #False))

	; [ZC-AmendOpts] added - an example Amended line, as a save today would write it

	If stOpt\bTrackAmend
		sSample = FormatDate("%dd/%mm/%yyyy  %hh:%ii:%ss", Date())

		If stOpt\bAmendWho
			sWho = stOpt\sAliasUser

			If sWho = ""
				sWho = UserName()
			EndIf

			sSample + "  (by " + sWho + ")"
		EndIf

	EndIf

	CompilerIf #CompileWindows
		sNL = #CRLF$
	CompilerElse
		sNL = #LF$
	CompilerEndIf

	SetGadgetText(*W\iEdPreview, sZC_ExpandTabs(sZC_BuildHeaderText(@stOpt, sNL, *W\sCompiler, *W\sShortCompiler, sSample)))	; [ZC-AmendOpts] + sSample
EndProcedure


Procedure ZC_FileHeaderOptions(iParentWin.i)
	Protected iXml.i, iDlg.i, iFont.i, iEvent.i, iGadget.i, bDone.b, bOk.b, stExe.String, iX.i, iY.i
	Protected iBtnDefaults.i, iBtnOk.i, iBtnCancel.i, stW.ZC_HeaderOptsWin, stDefault.ZC_HeaderOpts

	iXml = iZC_DlgLang_CatchXML(#PB_Any, ?ZCHeadXmlStart, ?ZCHeadXmlEnd - ?ZCHeadXmlStart)	; [ZC-DlgLang] was CatchXML(): the texts in the IDE's language

	If iXml = 0
		ProcedureReturn
	ElseIf XMLStatus(iXml) <> #PB_XML_Success
		MessageRequester("Header options", "ZC_FileHeader.xml error: " + XMLError(iXml), #PB_MessageRequester_Error)
		FreeXML(iXml)
		ProcedureReturn
	EndIf

	iDlg = CreateDialog(#PB_Any)

	If iDlg = 0
		FreeXML(iXml)
		ProcedureReturn
	EndIf

	If OpenXMLDialog(iDlg, iXml, "headeropts", #PB_Ignore, #PB_Ignore, #PB_Ignore, #PB_Ignore, WindowID(iParentWin)) = 0
		MessageRequester("Header options", "Dialog error: " + DialogError(iDlg), #PB_MessageRequester_Error)
		FreeDialog(iDlg)
		FreeXML(iXml)
		ProcedureReturn
	EndIf

	stW\iWin			= DialogWindow(iDlg)
	SetWindowTitle(stW\iWin, GetWindowTitle(stW\iWin) + "  v" + #ZC_Version$ + #ZC_BuildKind$)	; [ZC-VerTitle]
	stW\iChkFile		= DialogGadget(iDlg, "ChkFile")
	stW\iChkCreated		= DialogGadget(iDlg, "ChkCreated")
	stW\iChkUser		= DialogGadget(iDlg, "ChkUser")
	stW\iChkComputer	= DialogGadget(iDlg, "ChkComputer")
	stW\iChkOS			= DialogGadget(iDlg, "ChkOS")
	stW\iChkPureBasic	= DialogGadget(iDlg, "ChkPureBasic")
	stW\iChkCompiler	= DialogGadget(iDlg, "ChkCompiler")
	stW\iChkNotes		= DialogGadget(iDlg, "ChkNotes")
	stW\iStrAliasUser	= DialogGadget(iDlg, "StrAliasUser")
	stW\iStrAliasComp	= DialogGadget(iDlg, "StrAliasComp")
	stW\iEdPreview		= DialogGadget(iDlg, "EdPreview")
	stW\iChkTrackAmend	= DialogGadget(iDlg, "ChkTrackAmend")	; [ZC-AmendOpts]
	stW\iCmbAmendEvery	= DialogGadget(iDlg, "CmbAmendEvery")
	stW\iSpnAmendMax	= DialogGadget(iDlg, "SpnAmendMax")
	stW\iChkAmendWho	= DialogGadget(iDlg, "ChkAmendWho")

	AddGadgetItem(stW\iCmbAmendEvery, -1, sZC_Tr("on every save"))				; 0	[ZC-AmendOpts]	; [ZC-Lang5] in the IDE's language
	AddGadgetItem(stW\iCmbAmendEvery, -1, sZC_Tr("once per editing session"))	; 1	; [ZC-Lang5] in the IDE's language
	AddGadgetItem(stW\iCmbAmendEvery, -1, sZC_Tr("once per day"))				; 2	; [ZC-Lang5] in the IDE's language
	iBtnDefaults		= DialogGadget(iDlg, "BtnDefaults")
	iBtnOk				= DialogGadget(iDlg, "BtnOk")
	iBtnCancel			= DialogGadget(iDlg, "BtnCancel")

	; centred on the Preferences window
	iX = WindowX(iParentWin) + (WindowWidth(iParentWin)  - WindowWidth(stW\iWin))  / 2
	iY = WindowY(iParentWin) + (WindowHeight(iParentWin) - WindowHeight(stW\iWin)) / 2
	ResizeWindow(stW\iWin, iX, iY, #PB_Ignore, #PB_Ignore)

	CompilerIf #CompileWindows
		iFont = LoadFont(#PB_Any, "Consolas", 9)
	CompilerElse
		iFont = LoadFont(#PB_Any, "Monospace", 9)
	CompilerEndIf

	If iFont
		SetGadgetFont(stW\iEdPreview, FontID(iFont))
	EndIf

	SetGadgetText(DialogGadget(iDlg, "TxtRealUser"), sZC_TrF("(real: %1)", UserName()))	; [ZC-Lang5] in the IDE's language
	SetGadgetText(DialogGadget(iDlg, "TxtRealComp"), sZC_TrF("(real: %1)", ComputerName()))	; [ZC-Lang5] in the IDE's language

	; the compiler of the active source, as a new file would get it
	If *ActiveSource
		stW\sCompiler = sZC_SourceCompiler(*ActiveSource, @stExe)
	EndIf

	If stW\sCompiler = ""
		stW\sCompiler = #ProductName$ + " " + Str(#PB_Compiler_Version / 100) + "." + RSet(Str(#PB_Compiler_Version % 100), 2, "0")
	EndIf

	stW\sShortCompiler = sZC_ShortCompilerVersion(stW\sCompiler, stExe\s)

	ZC_HeaderOptsToWindow(@stW, @stZCHeadOpt)
	ZC_HeaderOptsPreview(@stW)

	AddKeyboardShortcut(stW\iWin, #PB_Shortcut_Escape, 1)
	SetActiveGadget(iBtnOk)

	DisableWindow(iParentWin, #True)

	Repeat

		iEvent = WaitWindowEvent()	; [ZC-FileHeaderOpts] fixed - was WaitWindow(), which isn't a PB command

		If EventWindow() <> stW\iWin
			DispatchEvent(iEvent)	; the rest of the IDE (debugger, timers, main window) carries on as normal
			Continue
		EndIf

		Select iEvent

			Case #PB_Event_CloseWindow
				bDone = #True

			Case #PB_Event_Menu
				If EventMenu() = 1	; Esc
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
						stDefault\bFile			= #True
						stDefault\bCreated		= #True
						stDefault\bUser			= #True
						stDefault\bComputer		= #True
						stDefault\bOS			= #True
						stDefault\bPureBasic	= #True
						stDefault\bCompiler		= #True
						stDefault\bNotes		= #True
						stDefault\bTrackAmend	= #True		; [ZC-AmendOpts]
						stDefault\iAmendEvery	= 2
						stDefault\iAmendMax		= 20
						ZC_HeaderOptsToWindow(@stW, @stDefault)
						ZC_HeaderOptsPreview(@stW)

					Case stW\iStrAliasUser, stW\iStrAliasComp
						If EventType() = #PB_EventType_Change
							ZC_HeaderOptsPreview(@stW)
						EndIf

					Case stW\iEdPreview
						; read only - nothing to do

					Default		; one of the checkboxes
						ZC_HeaderOptsPreview(@stW)

				EndSelect

		EndSelect

	Until bDone

	If bOk
		ZC_HeaderOptsFromWindow(@stW, @stZCHeadOpt)
		SavePreferences()		; a permanent rule - kept even if the Preferences window is cancelled
	EndIf

	DisableWindow(iParentWin, #False)
	FreeDialog(iDlg)
	FreeXML(iXml)

	If iFont
		FreeFont(iFont)
	EndIf

	SetActiveWindow(iParentWin)

EndProcedure

DataSection
	ZCHeadXmlStart:
	IncludeBinary #PB_Compiler_FilePath + "ZC_FileHeader.xml"	; [ZC-FileHeaderOpts]
	ZCHeadXmlEnd:
EndDataSection
