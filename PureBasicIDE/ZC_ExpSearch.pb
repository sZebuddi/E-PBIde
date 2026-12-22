; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-ExpSearch] New file - added by Zeb & Claude, 2026-11-23
;  Last updated : 24/11/2026 00:06 UK   (version 5 [ZC-ExpTree] tree view: a selected folder is searched, right-click selects the item under the mouse);  23/11/2026 23:50 UK   (version 4 [ZC-ExpWild] * and ? wildcards in the plain text search);  23/11/2026 23:40 UK   (version 3 [ZC-ExpPlain] Regex tick box: plain text search by default);  23/11/2026 10:20 UK   (version 2 [ZC-ExpMenu] right-click menu: Copy Path / Insert Path at Cursor);  23/11/2026 09:55 UK   (version 1)
;
;  [ZC-ExpSearch] A search row in the Explorer panel:
;    - a search box, a "Subfolders" and a "Regex" tick box above the Explorer
;    - file and folder NAMES are matched (case ignored); Find in Files searches inside files
;    - [ZC-ExpPlain] Regex not ticked (the default): plain text, found anywhere in the name; ticked: PCRE
;    - [ZC-ExpWild] plain text with * (any text) / ? (one character): the whole name must match, e.g. s*.ico
;    - the current Explorer folder, and its subfolders when ticked (off by default, remembered)
;    - the search runs in a thread, #ZC_ExpSearchDelay ms after typing pauses, at most #ZC_ExpMaxHits finds
;    - while there is a search, a results list (Name, Folder) takes the Explorer's place; empty the box to go back
;    - double-click a file: open it; a folder: the box is emptied and the Explorer opens there; drag: as the Explorer
;    - a bad regex: the text goes red and its tooltip says why
;
;  [ZC-ExpOpen] "Open in Explorer panel" in the editor's right-click menu:
;    - the side panel is shown, and the Explorer tool added to it if it was not there
;    - the Explorer opens at the path under the mouse (quoted, or a bare path with no spaces), relative paths
;      from the source's own folder; a file: its folder, with the file selected; no path: the source's folder
;
;  [ZC-ExpMenu] Right-click the Explorer or the results list:
;    - [ZC-ShellMenu] when built in (Windows): the Windows shell's own menu with these two on top (ZC_ExpShellMenu.pb)
;    - Copy Path: the selected paths to the clipboard (one per line)
;    - Insert Path at Cursor: the paths, quoted, at the editor's caret (several: "a", "b")
;
;  Included by PureBasic.pb after Explorer.pb (uses its globals). Declares in Declarations.pb.
; --------------------------------------------------------------------------------------------

#ZC_ExpSearchDelay	= 300		; ms after the last key before the search starts
#ZC_ExpMaxHits		= 2000		; at most this many finds (the search stops there)
#ZC_ExpMaxDepth		= 24		; subfolders deeper than this are not searched

Structure ZCExpDir		; a folder still to be searched
	sPath.s				; its path (ends with #Separator)
	iDepth.i			; 0 = the Explorer's folder
EndStructure

Structure ZCExpJob		; one search, and what it found
	iGen.i				; giZCExpGen when it started (changed = a newer search: stop / throw away)
	bSub.b				; search the subfolders too
	bLimit.b			; stopped at #ZC_ExpMaxHits
	sRoot.s				; the folder searched (ends with #Separator)
	sPattern.s			; the regex
	List sHit.s()		; what matched: full paths (folders end with #Separator)
EndStructure

Global gsZCExpSearch.s			; the search text in use
Global giZCExpGen.i				; + 1 for each new search / cancel
Global giZCExpThread.i			; the latest search thread
Global gbZCExpBound.b			; ZC_ExpSearch_Done() bound to #ZC_Event_ExpSearchDone (once)
Global gbZCExpShown.b			; the results list is shown (in the Explorer's place)
Global NewList gsZCExpHits.s()	; the full path of each row of the results list
Global giZCExpMenu.i				; [ZC-ExpMenu] the right-click menu of the Explorer and the results list (made once)
Global NewList gsZCExpMenuPaths.s()	; [ZC-ExpMenu] the paths that menu works on (what was selected when it opened)

Declare.i iZC_TplSearch_Colour(bOk.b)	; Templates.pb (included later): green / red readable in light and dark mode

CompilerIf #ZC_ShellMenu And #CompileWindows				; [ZC-ShellMenu] added 23/11/2026
	Declare.b bZC_ShellMenu_Show(List sPaths.s())	; ZC_ExpShellMenu.pb (included after this file): the Windows shell's right-click menu
CompilerEndIf

Procedure.s sZC_ExpSearch_Tip()	; the search box tooltip, with the version

	If gbZCExpRegex																										; [ZC-ExpPlain] added - the tip says which kind of search
		CompilerIf #ZC_ShellMenu And #CompileWindows																						; [ZC-ShellMenu] added
			ProcedureReturn Language("ToolsPanel", "ZCExpSearchTipRx") + "  (Explorer search v" + #ZC_Ver_ExpSearch$ + ", Windows menu v" + #ZC_Ver_ShellMenu$ + ")"
		CompilerEndIf																														; [ZC-ShellMenu]

		ProcedureReturn Language("ToolsPanel", "ZCExpSearchTipRx") + "  (Explorer search v" + #ZC_Ver_ExpSearch$ + ")"	; [ZC-ExpPlain]
	EndIf																												; [ZC-ExpPlain]

	CompilerIf #ZC_ShellMenu And #CompileWindows																			; [ZC-ShellMenu] added - its version shown here too
		ProcedureReturn Language("ToolsPanel", "ZCExpSearchTip") + "  (Explorer search v" + #ZC_Ver_ExpSearch$ + ", Windows menu v" + #ZC_Ver_ShellMenu$ + ")"
	CompilerEndIf																											; [ZC-ShellMenu]

	ProcedureReturn Language("ToolsPanel", "ZCExpSearchTip") + "  (Explorer search v" + #ZC_Ver_ExpSearch$ + ")"
EndProcedure

; [ZC-ExpPlain] added 23/11/2026 - a piece of plain text as a regex: everything between \Q and \E is taken literally
; by PCRE (a "\E" in the text itself is closed, written as \\E, and opened again), so dots, brackets, $ etc. are just text
Procedure.s sZC_ExpSearch_Literal(sText.s)

	If sText = ""
		ProcedureReturn ""
	EndIf

	ProcedureReturn "\Q" + ReplaceString(sText, "\E", "\E\\E\Q") + "\E"
EndProcedure

; [ZC-ExpPlain] added 23/11/2026 - the regex the thread uses, so the search thread stays the same for both kinds.
; Regex not ticked: plain text, found anywhere in the name.
; [ZC-ExpWild] changed 23/11/2026 - plain text can have wildcards, as in Windows: * = any text, ? = any one character.
; With a wildcard the WHOLE name must match (s*.ico = starts with s, ends with .ico); without one: anywhere in it.
Procedure.s sZC_ExpSearch_Pattern()
	Protected sOut.s, sPart.s, sChar.s, iPos.i, bWild.b	; [ZC-ExpWild]

	If gbZCExpRegex
		ProcedureReturn gsZCExpSearch
	EndIf

	For iPos = 1 To Len(gsZCExpSearch)	; [ZC-ExpWild] the text between wildcards taken literally, the wildcards as regex
		sChar = Mid(gsZCExpSearch, iPos, 1)

		Select sChar
			Case "*"
				sOut	+ sZC_ExpSearch_Literal(sPart) + ".*"
				sPart	= ""
				bWild	= #True

			Case "?"
				sOut	+ sZC_ExpSearch_Literal(sPart) + "."
				sPart	= ""
				bWild	= #True

			Default
				sPart + sChar
		EndSelect

	Next iPos

	sOut + sZC_ExpSearch_Literal(sPart)

	If bWild				; [ZC-ExpWild] a wildcard pattern is for the whole name
		sOut = "^" + sOut + "$"
	EndIf

	ProcedureReturn sOut
EndProcedure

Procedure.s sZC_ExpSearch_Root()	; the Explorer's current folder (ends with #Separator)
	Protected sRoot.s

	If IsGadget(#GADGET_Explorer)

		; [ZC-ExpTree] changed 24/11/2026 - the tree view: a selected FOLDER is the folder to search (GetPathPart() gave
		; the one above it, so the search looked in the wrong place); a selected file: its folder, as before
		If ExplorerMode = 1 And GetGadgetState(#GADGET_Explorer) & #PB_Explorer_Directory
			sRoot = GetGadgetText(#GADGET_Explorer)
		Else
			sRoot = GetPathPart(GetGadgetText(#GADGET_Explorer))
		EndIf

	EndIf

	If sRoot = ""
		sRoot = ExplorerPath$
	EndIf

	If sRoot <> "" And Right(sRoot, 1) <> #Separator
		sRoot + #Separator
	EndIf

	ProcedureReturn sRoot
EndProcedure

Procedure ZC_ExpSearch_Columns()	; Name gets 55% of the width, Folder the rest
	Protected iWidth.i, iName.i

	If IsGadget(#GADGET_ZCExpResults) = 0
		ProcedureReturn
	EndIf

	iWidth = GadgetWidth(#GADGET_ZCExpResults) - 8

	If iWidth < 40
		iWidth = 40
	EndIf

	iName = iWidth * 55 / 100
	SetGadgetItemAttribute(#GADGET_ZCExpResults,	0, #PB_ListIcon_ColumnWidth, iName,			0)
	SetGadgetItemAttribute(#GADGET_ZCExpResults,	0, #PB_ListIcon_ColumnWidth, iWidth - iName,	1)
EndProcedure

Procedure ZC_ExpSearch_Show(bShow.b)	; the results list in the Explorer's place (#True), or the Explorer back (#False)

	If IsGadget(#GADGET_ZCExpResults) = 0 Or bShow = gbZCExpShown
		ProcedureReturn
	EndIf

	gbZCExpShown = bShow
	HideGadget(#GADGET_Explorer_Splitter,			bShow)
	HideGadget(#GADGET_Explorer,					bShow)
	HideGadget(#GADGET_Explorer_Favorites,			bShow)
	HideGadget(#GADGET_Explorer_AddFavorite,		bShow)	; they work on the Explorer's selection
	HideGadget(#GADGET_Explorer_RemoveFavorite,	bShow)
	HideGadget(#GADGET_ZCExpResults,				Bool(bShow = #False))
EndProcedure

Procedure ZC_ExpSearch_Header(sText.s)	; the Name column's title says how the search went

	If IsGadget(#GADGET_ZCExpResults)
		SetGadgetItemText(#GADGET_ZCExpResults, -1, sText, 0)
	EndIf

EndProcedure

Procedure ZC_ExpSearch_Clear()	; no search (empty box / bad regex): stop any thread, empty the results, the Explorer back

	giZCExpGen + 1	; a thread still running stops at its next entry
	ClearList(gsZCExpHits())

	If IsGadget(#GADGET_ZCExpResults)
		ClearGadgetItems(#GADGET_ZCExpResults)
		ZC_ExpSearch_Header(Language("ToolsPanel", "ZCExpName"))
		ZC_ExpSearch_Show(#False)
	EndIf

EndProcedure

Procedure ZC_ExpSearch_Thread(*Job.ZCExpJob)	; the slow part, in its own thread: walk the folders, match the names
	Protected iRegex.i, iDir.i, iDepth.i, iHits.i, sDir.s, sName.s, bIsDir.b, bLink.b, bStop.b
	Protected NewList tDirs.ZCExpDir()

	iRegex = CreateRegularExpression(#PB_Any, *Job\sPattern, #PB_RegularExpression_NoCase)	; its own copy: never shared

	If iRegex
		AddElement(tDirs())
		tDirs()\sPath	= *Job\sRoot
		tDirs()\iDepth	= 0

		While bStop = #False And FirstElement(tDirs())	; breadth first: the nearest finds come first
			sDir	= tDirs()\sPath
			iDepth	= tDirs()\iDepth
			DeleteElement(tDirs())
			iDir	= ExamineDirectory(#PB_Any, sDir, "")

			If iDir

				While NextDirectoryEntry(iDir)

					If *Job\iGen <> giZCExpGen	; a newer search, or the panel closed: stop
						bStop = #True
						Break
					EndIf

					sName = DirectoryEntryName(iDir)

					If sName = "." Or sName = ".."
						Continue
					EndIf

					bIsDir = Bool(DirectoryEntryType(iDir) = #PB_DirectoryEntry_Directory)

					If MatchRegularExpression(iRegex, sName)
						AddElement(*Job\sHit())

						If bIsDir
							*Job\sHit() = sDir + sName + #Separator
						Else
							*Job\sHit() = sDir + sName
						EndIf

						iHits + 1

						If iHits >= #ZC_ExpMaxHits
							*Job\bLimit	= #True
							bStop		= #True
							Break
						EndIf

					EndIf

					If bIsDir And *Job\bSub And iDepth < #ZC_ExpMaxDepth

						CompilerIf #CompileWindows
							bLink = Bool(DirectoryEntryAttributes(iDir) & $400)	; FILE_ATTRIBUTE_REPARSE_POINT: a junction / link - not followed (loops)
						CompilerElse
							bLink = Bool(DirectoryEntryAttributes(iDir) & #PB_FileSystem_Link)	; a link - not followed (loops)
						CompilerEndIf

						If bLink = #False
							LastElement(tDirs())
							AddElement(tDirs())
							tDirs()\sPath	= sDir + sName + #Separator
							tDirs()\iDepth	= iDepth + 1
						EndIf

					EndIf

				Wend

				FinishDirectory(iDir)	; cleanup
			EndIf

		Wend

		FreeRegularExpression(iRegex)	; cleanup
	EndIf

	FreeList(tDirs())	; cleanup
	PostEvent(#ZC_Event_ExpSearchDone, #WINDOW_Main, 0, 0, *Job)	; the main thread takes over (ZC_ExpSearch_Done), and frees the job

EndProcedure

Procedure ZC_ExpSearch_Done()	; #ZC_Event_ExpSearchDone: a search thread finished - show what it found
	Protected *Job.ZCExpJob = EventData()
	Protected sPath.s, sName.s, sFolder.s, iTotal.i

	If *Job = 0
		ProcedureReturn
	EndIf

	If *Job\iGen = giZCExpGen And IsGadget(#GADGET_ZCExpResults)	; still the search in the box (else: thrown away)
		ClearList(gsZCExpHits())
		StartGadgetFlickerFix(#GADGET_ZCExpResults)	; one redraw for all the rows
		ClearGadgetItems(#GADGET_ZCExpResults)

		ForEach *Job\sHit()
			sPath = *Job\sHit()

			If Right(sPath, 1) = #Separator	; a folder: its name with the separator, so it shows as one
				sName	= GetFilePart(Left(sPath, Len(sPath) - 1)) + #Separator
				sFolder	= GetPathPart(Left(sPath, Len(sPath) - 1))
			Else
				sName	= GetFilePart(sPath)
				sFolder	= GetPathPart(sPath)
			EndIf

			sFolder = Mid(sFolder, Len(*Job\sRoot) + 1)	; relative to the folder searched

			If sFolder = ""
				sFolder = "."
			EndIf

			AddElement(gsZCExpHits())
			gsZCExpHits() = sPath
			AddGadgetItem(#GADGET_ZCExpResults, -1, sName + #LF$ + sFolder)
			iTotal + 1
		Next *Job\sHit()

		StopGadgetFlickerFix(#GADGET_ZCExpResults)
		GadgetToolTip(#GADGET_ZCExpResults, *Job\sRoot)	; where it searched

		If iTotal = 0
			ZC_ExpSearch_Header(Language("ToolsPanel", "ZCExpNone"))
			SetGadgetColor(#GADGET_ZCExpSearch, #PB_Gadget_FrontColor, iZC_TplSearch_Colour(#False))
		ElseIf *Job\bLimit
			ZC_ExpSearch_Header(LanguagePattern("ToolsPanel", "ZCExpLimit", "%count%", Str(iTotal)))
			SetGadgetColor(#GADGET_ZCExpSearch, #PB_Gadget_FrontColor, iZC_TplSearch_Colour(#True))
		Else
			ZC_ExpSearch_Header(LanguagePattern("ToolsPanel", "ZCExpFound", "%count%", Str(iTotal)))
			SetGadgetColor(#GADGET_ZCExpSearch, #PB_Gadget_FrontColor, iZC_TplSearch_Colour(#True))
		EndIf

		ZC_ExpSearch_Columns()
		ZC_ExpSearch_Show(#True)
	EndIf

	FreeStructure(*Job)	; cleanup (its list too)

EndProcedure

Procedure ZC_ExpSearch_Start()	; hand the search to a thread (UserInterface.pb calls it when #TIMER_ZCExpSearch fires)
	Protected *Job.ZCExpJob

	giZCExpGen + 1	; the last search stops (its results stay shown until the new ones are in)

	If gsZCExpSearch = "" Or IsGadget(#GADGET_ZCExpResults) = 0
		ZC_ExpSearch_Clear()
		ProcedureReturn
	EndIf

	If gbZCExpBound = #False	; once: the main window lives as long as the IDE
		BindEvent(#ZC_Event_ExpSearchDone, @ZC_ExpSearch_Done(), #WINDOW_Main)
		gbZCExpBound = #True
	EndIf

	*Job = AllocateStructure(ZCExpJob)

	If *Job = 0
		ProcedureReturn
	EndIf

	*Job\iGen		= giZCExpGen
	*Job\bSub		= gbZCExpSubDirs
	*Job\sRoot		= sZC_ExpSearch_Root()
	*Job\sPattern	= sZC_ExpSearch_Pattern()	; [ZC-ExpPlain] was gsZCExpSearch

	If *Job\sRoot = ""
		FreeStructure(*Job)
		ProcedureReturn
	EndIf

	ZC_ExpSearch_Header(Language("ToolsPanel", "ZCExpSearching"))
	ZC_ExpSearch_Show(#True)
	giZCExpThread = CreateThread(@ZC_ExpSearch_Thread(), *Job)

	If giZCExpThread = 0	; no thread: nothing will free it
		FreeStructure(*Job)
	EndIf

EndProcedure

Procedure ZC_ExpSearch_Changed(bNow.b)	; the search text or the Subfolders tick box changed [ZC-ExpPlain] or the Regex one
	; as the Find window does it: the regex is checked (and the text coloured) on every key,
	; but the search itself starts #ZC_ExpSearchDelay ms after the last key (bNow: straight away)
	Protected iRegex.i, sError.s

	If IsGadget(#GADGET_ZCExpSearch) = 0
		ProcedureReturn
	EndIf

	gsZCExpSearch	= GetGadgetText(#GADGET_ZCExpSearch)
	gbZCExpSubDirs	= Bool(GetGadgetState(#GADGET_ZCExpSubDirs) = #PB_Checkbox_Checked)
	gbZCExpRegex	= Bool(GetGadgetState(#GADGET_ZCExpRegex) = #PB_Checkbox_Checked)	; [ZC-ExpPlain] added
	RemoveWindowTimer(#WINDOW_Main, #TIMER_ZCExpSearch)
	GadgetToolTip(#GADGET_ZCExpSearch, sZC_ExpSearch_Tip())
	giZCExpGen + 1	; a search still running for the old text stops

	If gsZCExpSearch = ""
		ZC_ExpSearch_Clear()
		SetGadgetColor(#GADGET_ZCExpSearch, #PB_Gadget_FrontColor, #PB_Default)
		ProcedureReturn
	EndIf

	; [ZC-ExpPlain] added - plain text: nothing to check, and no red / green (that is about the regex being valid)
	If gbZCExpRegex = #False
		SetGadgetColor(#GADGET_ZCExpSearch, #PB_Gadget_FrontColor, #PB_Default)

		If bNow
			ZC_ExpSearch_Start()
		Else
			AddWindowTimer(#WINDOW_Main, #TIMER_ZCExpSearch, #ZC_ExpSearchDelay)	; UserInterface.pb starts it when it fires
		EndIf

		ProcedureReturn
	EndIf

	iRegex = CreateRegularExpression(#PB_Any, gsZCExpSearch, #PB_RegularExpression_NoCase)	; only checked here; the thread makes its own

	If iRegex = 0
		sError = RegularExpressionError()
		ZC_ExpSearch_Clear()
		SetGadgetColor(#GADGET_ZCExpSearch, #PB_Gadget_FrontColor, iZC_TplSearch_Colour(#False))	; red: not a valid regex (yet)
		GadgetToolTip(#GADGET_ZCExpSearch, Language("ToolsPanel", "ZCExpBadRegex") + " " + sError)
		ProcedureReturn
	EndIf

	FreeRegularExpression(iRegex)	; cleanup
	SetGadgetColor(#GADGET_ZCExpSearch, #PB_Gadget_FrontColor, iZC_TplSearch_Colour(#True))	; valid: green now, the count comes with the results

	If bNow
		ZC_ExpSearch_Start()
	Else
		AddWindowTimer(#WINDOW_Main, #TIMER_ZCExpSearch, #ZC_ExpSearchDelay)	; UserInterface.pb starts it when it fires
	EndIf

EndProcedure

Procedure ZC_ExpSearch_Reset()	; empty the search box (the Explorer comes back)

	If IsGadget(#GADGET_ZCExpSearch) And GetGadgetText(#GADGET_ZCExpSearch) <> ""
		SetGadgetText(#GADGET_ZCExpSearch, "")
		ZC_ExpSearch_Changed(#True)
	EndIf

EndProcedure

Procedure ZC_ExpSearch_Create()	; Explorer_CreateFunction(): the search row and the results list

	StringGadget(#GADGET_ZCExpSearch,		0, 0, 0, 0, gsZCExpSearch)
	CheckBoxGadget(#GADGET_ZCExpSubDirs,	0, 0, 0, 0, Language("ToolsPanel", "ZCExpSubDirs"))
	CheckBoxGadget(#GADGET_ZCExpRegex,		0, 0, 0, 0, Language("ToolsPanel", "ZCExpRegex"))	; [ZC-ExpPlain] added
	ListIconGadget(#GADGET_ZCExpResults,	0, 0, 0, 0, Language("ToolsPanel", "ZCExpName"), 120, #PB_ListIcon_FullRowSelect)
	AddGadgetColumn(#GADGET_ZCExpResults,	1, Language("ToolsPanel", "ZCExpFolder"), 120)

	SetGadgetState(#GADGET_ZCExpSubDirs,	gbZCExpSubDirs)
	SetGadgetState(#GADGET_ZCExpRegex,		gbZCExpRegex)	; [ZC-ExpPlain] added
	GadgetToolTip(#GADGET_ZCExpSearch,		sZC_ExpSearch_Tip())
	GadgetToolTip(#GADGET_ZCExpSubDirs,	Language("ToolsPanel", "ZCExpSubDirsTip"))
	GadgetToolTip(#GADGET_ZCExpRegex,		Language("ToolsPanel", "ZCExpRegexTip"))	; [ZC-ExpPlain] added
	HideGadget(#GADGET_ZCExpResults,		#True)
	gbZCExpShown = #False	; new gadgets: the Explorer is showing

	If gsZCExpSearch <> ""	; the panel was made again (Preferences): the same search again
		ZC_ExpSearch_Changed(#True)
	EndIf

EndProcedure

Procedure ZC_ExpSearch_Resize()	; Explorer_ResizeHandler(): the search row at the top of the splitter's place, the results in the rest
	Protected iX.i, iY.i, iWidth.i, iHeight.i, iRowH.i, lBoxW.l, lBoxH.l
	Protected lRxW.l, lRxH.l	; [ZC-ExpPlain] the Regex tick box's size

	If IsGadget(#GADGET_ZCExpSearch) = 0
		ProcedureReturn
	EndIf

	iX		= GadgetX(#GADGET_Explorer_Splitter)
	iY		= GadgetY(#GADGET_Explorer_Splitter)
	iWidth	= GadgetWidth(#GADGET_Explorer_Splitter)
	iHeight	= GadgetHeight(#GADGET_Explorer_Splitter)
	iRowH	= GetRequiredHeight(#GADGET_ZCExpSearch)
	GetRequiredSize(#GADGET_ZCExpSubDirs, @lBoxW, @lBoxH)
	GetRequiredSize(#GADGET_ZCExpRegex, @lRxW, @lRxH)	; [ZC-ExpPlain] added

	If lBoxH > iRowH
		iRowH = lBoxH
	EndIf

	If lRxH > iRowH			; [ZC-ExpPlain] added
		iRowH = lRxH		; [ZC-ExpPlain]
	EndIf					; [ZC-ExpPlain]

	; [ZC-ExpPlain] changed: search box | Subfolders | Regex (was: search box | Subfolders)
	ResizeGadget(#GADGET_ZCExpSearch,	iX,								iY,	iWidth - lBoxW - lRxW - 8,	iRowH)
	ResizeGadget(#GADGET_ZCExpSubDirs,	iX + iWidth - lRxW - lBoxW - 4,	iY,	lBoxW,						iRowH)
	ResizeGadget(#GADGET_ZCExpRegex,	iX + iWidth - lRxW,				iY,	lRxW,						iRowH)

	iY		+ iRowH + 2
	iHeight	- iRowH - 2

	If iHeight < 0
		iHeight = 0
	EndIf

	ResizeGadget(#GADGET_Explorer_Splitter,	iX, iY, iWidth, iHeight)
	ResizeGadget(#GADGET_ZCExpResults,			iX, iY, iWidth, iHeight)
	ZC_ExpSearch_Columns()

EndProcedure

Procedure ZC_Explorer_GoTo(sDir.s, sFile.s)	; open the Explorer at folder sDir (ends with #Separator), with file sFile selected ("" = none)
	Protected iItem.i, iCount.i, sItem.s, sWant.s

	If IsGadget(#GADGET_Explorer) = 0 Or sDir = ""
		ProcedureReturn
	EndIf

	ExplorerPath$ = sDir

	If ExplorerMode = 0	; the list: the folder, then the file selected
		SetGadgetText(#GADGET_Explorer, sDir + StringField(ExplorerPatternStrings$, ExplorerPattern + 1, "|"))

		If sFile <> ""
			sWant	= sFile
			iCount	= CountGadgetItems(#GADGET_Explorer)

			CompilerIf #CompileWindows
				sWant = LCase(sWant)	; names are not case sensitive here
			CompilerEndIf

			For iItem = 0 To iCount - 1
				sItem = GetGadgetItemText(#GADGET_Explorer, iItem, 0)

				CompilerIf #CompileWindows
					sItem = LCase(sItem)
				CompilerEndIf

				If sItem = sWant
					SetGadgetItemState(#GADGET_Explorer, iItem, #PB_Explorer_Selected)

					CompilerIf #CompileWindows
						SendMessage_(GadgetID(#GADGET_Explorer), #LVM_ENSUREVISIBLE, iItem, #False)	; scrolled into view
					CompilerEndIf

				Else
					SetGadgetItemState(#GADGET_Explorer, iItem, 0)	; only that one selected
				EndIf

			Next iItem

		EndIf

	Else	; the tree: the file (or folder) selected
		SetGadgetText(#GADGET_Explorer, sDir + sFile)
	EndIf

EndProcedure

Procedure ZC_ExpSearch_Event(iGadget.i)	; Explorer_EventHandler(): the search row and the results
	Protected iRow.i, sPath.s

	Select iGadget

		Case #GADGET_ZCExpSearch

			If EventType() = #PB_EventType_Change
				ZC_ExpSearch_Changed(#False)
			EndIf

		Case #GADGET_ZCExpSubDirs, #GADGET_ZCExpRegex	; [ZC-ExpPlain] + #GADGET_ZCExpRegex
			ZC_ExpSearch_Changed(#True)

		Case #GADGET_ZCExpResults
			iRow = GetGadgetState(#GADGET_ZCExpResults)

			If iRow >= 0 And SelectElement(gsZCExpHits(), iRow)
				sPath = gsZCExpHits()

				If EventType() = #PB_EventType_LeftDoubleClick

					If Right(sPath, 1) = #Separator	; a folder: back to the Explorer, opened there
						ZC_ExpSearch_Reset()
						ZC_Explorer_GoTo(sPath, "")
					Else
						LoadSourceFile(sPath)
					EndIf

				ElseIf EventType() = #PB_EventType_DragStart

					If Right(sPath, 1) = #Separator
						sPath = Left(sPath, Len(sPath) - 1)
					EndIf

					DragFiles(sPath, #PB_Drag_Copy)

				ElseIf EventType() = #PB_EventType_RightClick	; [ZC-ExpMenu]
					ZC_ExpMenu_Show(#True)						; [ZC-ExpMenu]
				EndIf

			EndIf

	EndSelect

EndProcedure

;- [ZC-ExpMenu] the right-click menu: Copy Path / Insert Path at Cursor

Procedure ZC_ExpMenu_Show(bResults.b)	; the Explorer (#False) or the results list (#True) right-clicked: the menu for what is selected
	Protected iRow.i, sPath.s

	CompilerIf #CompileWindows
		Protected tvHit.TV_HITTESTINFO	; [ZC-ExpTree]

		; [ZC-ExpTree] added 24/11/2026 - the tree view: right-click doesn't select in a Windows tree, so the menu was for
		; whatever was selected before. The item under the mouse is selected first, as Windows Explorer does.
		If bResults = #False And ExplorerMode = 1 And IsGadget(#GADGET_Explorer)
			GetCursorPos_(@tvHit\pt)
			ScreenToClient_(GadgetID(#GADGET_Explorer), @tvHit\pt)

			If SendMessage_(GadgetID(#GADGET_Explorer), #TVM_HITTEST, 0, @tvHit) And tvHit\hItem
				SendMessage_(GadgetID(#GADGET_Explorer), #TVM_SELECTITEM, #TVGN_CARET, tvHit\hItem)
			EndIf

		EndIf

	CompilerEndIf

	ClearList(gsZCExpMenuPaths())

	If bResults	; the results list: the row clicked
		iRow = GetGadgetState(#GADGET_ZCExpResults)

		If iRow >= 0 And SelectElement(gsZCExpHits(), iRow)
			AddElement(gsZCExpMenuPaths())
			gsZCExpMenuPaths() = gsZCExpHits()
		EndIf

	Else	; the Explorer: every selected entry (folders end with #Separator)
		ExamineExplorerEntries(#False)

		Repeat
			sPath = NextExplorerEntry()

			If sPath <> "" And Right(sPath, 3) <> ".." + #Separator	; not the "up" entry
				AddElement(gsZCExpMenuPaths())
				gsZCExpMenuPaths() = sPath
			EndIf

		Until sPath = ""

	EndIf

	If ListSize(gsZCExpMenuPaths()) = 0
		ProcedureReturn
	EndIf

	; [ZC-ShellMenu] added 23/11/2026 - the Windows shell's own menu, with our two items on top (ZC_ExpShellMenu.pb);
	; our small menu below only when that can't be made (or the shell menu isn't built in)
	CompilerIf #ZC_ShellMenu And #CompileWindows

		If bZC_ShellMenu_Show(gsZCExpMenuPaths())
			ProcedureReturn
		EndIf

	CompilerEndIf

	If giZCExpMenu = 0	; made once, the first time it is needed
		giZCExpMenu = CreatePopupMenu(#PB_Any)

		If giZCExpMenu
			MenuItem(#MENU_ZCExpCopyPath,	Language("MenuItem", "ZCExpCopyPath"))
			MenuItem(#MENU_ZCExpInsertPath,	Language("MenuItem", "ZCExpInsertPath"))
		EndIf

	EndIf

	If giZCExpMenu
		DisableMenuItem(giZCExpMenu, #MENU_ZCExpInsertPath, Bool(*ActiveSource = 0 Or *ActiveSource = *ProjectInfo))	; no editor to insert into
		DisplayPopupMenu(giZCExpMenu, WindowID(#WINDOW_Main))	; its events come to the main window (MainMenuEvent)
	EndIf

EndProcedure

Procedure ZC_ExpMenu_Copy()	; #MENU_ZCExpCopyPath: the paths to the clipboard, one per line
	Protected sText.s

	ForEach gsZCExpMenuPaths()

		If sText <> ""
			sText + #NewLine
		EndIf

		sText + gsZCExpMenuPaths()
	Next gsZCExpMenuPaths()

	If sText <> ""
		SetClipboardText(sText)
	EndIf

EndProcedure

Procedure ZC_ExpMenu_Insert()	; #MENU_ZCExpInsertPath: the paths, quoted, at the editor's caret (several: comma separated)
	Protected sText.s

	If *ActiveSource = 0 Or *ActiveSource = *ProjectInfo
		ProcedureReturn
	EndIf

	ForEach gsZCExpMenuPaths()

		If sText <> ""
			sText + ", "
		EndIf

		sText + #DQUOTE$ + gsZCExpMenuPaths() + #DQUOTE$
	Next gsZCExpMenuPaths()

	If sText <> ""
		InsertCodeString(sText, #True)					; the caret moves to its end
		SetActiveGadget(*ActiveSource\EditorGadget)	; back to typing
	EndIf

EndProcedure

Procedure ZC_ExpSearch_Free()	; at shutdown: stop the thread, free the lists and the menu

	giZCExpGen + 1
	RemoveWindowTimer(#WINDOW_Main, #TIMER_ZCExpSearch)

	If IsThread(giZCExpThread)	; it stops at its next entry
		WaitThread(giZCExpThread, 3000)
	EndIf

	If giZCExpMenu And IsMenu(giZCExpMenu)	; [ZC-ExpMenu]
		FreeMenu(giZCExpMenu)
	EndIf

	FreeList(gsZCExpHits())			; cleanup
	FreeList(gsZCExpMenuPaths())	; [ZC-ExpMenu] cleanup

EndProcedure

;- [ZC-ExpOpen] "Open in Explorer panel" (the editor's right-click menu)

Procedure.i iZC_ExpCharsBetween(iGadget.i, iFrom.i, iTo.i)	; how many characters (not bytes) between two editor positions
	Protected tRange.TextRange, iLength.i, iChars.i

	If iTo <= iFrom
		ProcedureReturn 0
	EndIf

	tRange\chrg\cpMin	= iFrom
	tRange\chrg\cpMax	= iTo
	tRange\lpstrText	= AllocateMemory(iTo - iFrom + 1)

	If tRange\lpstrText
		iLength = ScintillaSendMessage(iGadget, #SCI_GETTEXTRANGE, 0, @tRange)

		If *ActiveSource\Parser\Encoding = 1	; as GetLine() reads it
			iChars = Len(PeekS(tRange\lpstrText, iLength, #PB_UTF8 | #PB_ByteLength))
		Else
			iChars = iLength
		EndIf

		FreeMemory(tRange\lpstrText)	; cleanup
	EndIf

	ProcedureReturn iChars
EndProcedure

Procedure.i iZC_ExpMousePos()	; the editor position under the mouse (-1 = not over the text); kept when the menu opens
	Protected iGadget.i, iX.i, iY.i

	If *ActiveSource = 0 Or *ActiveSource = *ProjectInfo
		ProcedureReturn -1
	EndIf

	iGadget = *ActiveSource\EditorGadget

	CompilerIf #CompileWindows
		Protected ptMouse.POINT
		GetCursorPos_(@ptMouse)
		ScreenToClient_(GadgetID(iGadget), @ptMouse)	; Scintilla's own pixels (DPI scaled, as it wants them)
		iX = ptMouse\x
		iY = ptMouse\y
	CompilerElse

		If WindowMouseX(#WINDOW_Main) < 0
			ProcedureReturn -1
		EndIf

		iX = WindowMouseX(#WINDOW_Main) - GadgetX(iGadget, #PB_Gadget_WindowCoordinate)
		iY = WindowMouseY(#WINDOW_Main) - GadgetY(iGadget, #PB_Gadget_WindowCoordinate)
	CompilerEndIf

	ProcedureReturn ScintillaSendMessage(iGadget, #SCI_POSITIONFROMPOINTCLOSE, iX, iY)
EndProcedure

Procedure.s sZC_ExpPathAtPos(iPos.i)	; the path at an editor position (-1 = the caret): inside quotes, or a bare one with no spaces
	Protected iGadget.i, iLine.i, iCol.i, iChar.i, iQuote.i, iLeft.i, iRight.i, sLine.s, sStop.s

	If *ActiveSource = 0 Or *ActiveSource = *ProjectInfo
		ProcedureReturn ""
	EndIf

	iGadget = *ActiveSource\EditorGadget

	If iPos < 0
		iPos = ScintillaSendMessage(iGadget, #SCI_GETCURRENTPOS, 0, 0)
	EndIf

	iLine	= ScintillaSendMessage(iGadget, #SCI_LINEFROMPOSITION, iPos, 0)
	sLine	= GetLine(iLine)
	iCol	= iZC_ExpCharsBetween(iGadget, ScintillaSendMessage(iGadget, #SCI_POSITIONFROMLINE, iLine, 0), iPos) + 1	; 1 based

	If sLine = ""
		ProcedureReturn ""
	EndIf

	For iChar = 1 To Len(sLine)	; quoted: the pair of quotes around the mouse

		If Mid(sLine, iChar, 1) = #DQUOTE$

			If iQuote = 0
				iQuote = iChar
			Else

				If iCol >= iQuote And iCol <= iChar
					ProcedureReturn Mid(sLine, iQuote + 1, iChar - iQuote - 1)
				EndIf

				iQuote = 0
			EndIf

		EndIf

	Next iChar

	If iCol > Len(sLine)	; past the end of the line: the last character
		iCol = Len(sLine)
	EndIf

	sStop = " " + #TAB$ + #DQUOTE$ + "'()<>,;|*?"	; characters a bare path stops at

	If FindString(sStop, Mid(sLine, iCol, 1))
		ProcedureReturn ""
	EndIf

	iLeft	= iCol
	iRight	= iCol

	While iLeft > 1 And FindString(sStop, Mid(sLine, iLeft - 1, 1)) = 0
		iLeft - 1
	Wend

	While iRight < Len(sLine) And FindString(sStop, Mid(sLine, iRight + 1, 1)) = 0
		iRight + 1
	Wend

	ProcedureReturn Mid(sLine, iLeft, iRight - iLeft + 1)
EndProcedure

Procedure.b bZC_ExpIsAbsolute(sPath.s)	; a full path (not relative to the source)

	CompilerIf #CompileWindows
		ProcedureReturn Bool(Mid(sPath, 2, 1) = ":" Or Left(sPath, 2) = "\\")
	CompilerElse
		ProcedureReturn Bool(Left(sPath, 1) = "/")
	CompilerEndIf

EndProcedure

Procedure ZC_ExpEnsureTool()	; the Explorer in the side panel (added if it was not there), and the panel shown
	Protected bHave.b

	ForEach UsedPanelTools()

		If UsedPanelTools() = *Explorer
			bHave = #True
			Break
		EndIf

	Next UsedPanelTools()

	If bHave = #False And *Explorer\IsSeparateWindow = #False	; not in the panel (nor its own window): add it at the end
		ClearList(NewUsedPanelTools())

		ForEach UsedPanelTools()
			AddElement(NewUsedPanelTools())
			NewUsedPanelTools() = UsedPanelTools()
		Next UsedPanelTools()

		AddElement(NewUsedPanelTools())
		NewUsedPanelTools() = *Explorer
		ToolsPanel_Update()	; made again, with it (saved with the preferences, as if added there)
	EndIf

	ActivateTool("Explorer")

	If *Explorer\IsSeparateWindow = #False And ToolsPanelMode And ToolsPanelVisible = 0	; hidden by hand: shown
		ToolsPanel_Show()
	EndIf

EndProcedure

Procedure ZC_ExpOpenAtCursor()	; #MENU_ZCOpenExplorer: the Explorer at the path under the mouse (or the source's folder)
	Protected sPath.s, sBase.s, sDir.s, sFile.s, qSize.q

	sPath			= Trim(sZC_ExpPathAtPos(giZCExpPopupPos))
	giZCExpPopupPos	= -1	; used once

	If *ActiveSource And *ActiveSource <> *ProjectInfo And *ActiveSource\FileName$ <> ""
		sBase = GetPathPart(*ActiveSource\FileName$)
	Else
		sBase = sZC_ExpSearch_Root()
	EndIf

	If sPath <> ""

		CompilerIf #CompileWindows
			sPath = ReplaceString(sPath, "/", "\")
		CompilerEndIf

		If bZC_ExpIsAbsolute(sPath) = #False And sBase <> ""
			sPath = ResolveRelativePath(sBase, sPath)
		EndIf

		qSize = FileSize(sPath)

		If qSize = -2	; a folder
			sDir = sPath
		ElseIf qSize >= 0	; a file: its folder, the file selected
			sDir	= GetPathPart(sPath)
			sFile	= GetFilePart(sPath)
		Else	; not there: its folder, if that is
			sDir = GetPathPart(sPath)

			If sDir = "" Or FileSize(sDir) <> -2
				sDir = ""
			EndIf

		EndIf

	EndIf

	If sDir = ""	; no path under the mouse: the source's folder
		sDir = sBase
	EndIf

	If sDir <> "" And Right(sDir, 1) <> #Separator
		sDir + #Separator
	EndIf

	ZC_ExpEnsureTool()
	ZC_ExpSearch_Reset()	; the Explorer itself, not search results
	ZC_Explorer_GoTo(sDir, sFile)

EndProcedure
