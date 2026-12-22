; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
;  The word list (ZC_SpellWords.txt) is made from the en_GB Hunspell dictionary of wordlist.sourceforge.net
;  (SCOWL, MIT / BSD licence - see that project), its word forms written out in full.
; --------------------------------------------------------------------------------------------
;  [ZC-Spell] New file - added by Zeb & Claude, 2026-11-25
;  Last updated : 25/11/2026 11:35 UK   (version 2 [ZC-Lang3] its messages in the IDE's language);  25/11/2026 08:07 UK   (version 1)
;
;  Spell check in comments and strings: a word that isn't in the (British English) word list gets a wavy red line.
;  Right-click it: up to 6 suggestions (pick one to put it in), Add to my words (kept in ZC_SpellUser.txt in the
;  settings folder), Ignore (until the IDE closes), or the normal menu. Edit > Spell Check Comments turns it on / off
;  (kept in ZC_Spell.prefs).
;  Words left alone: shorter than 3 letters, with a digit or _ in or next to them, MixedCase or CAPITALS (names and
;  constants written in comments), parts of paths / addresses / #constants / *pointers, and any name used in the file.
;  Only the lines on screen are looked at, when the view or the text changes. The word list is in the IDE itself
;  (IncludeBinary), read the first time it is needed.
; --------------------------------------------------------------------------------------------

#ZC_Spell_File$			= "ZC_SpellUser.txt"	; your own words, one per line
#ZC_Spell_Prefs$		= "ZC_Spell.prefs"		; On = 1 / 0
#ZC_Spell_Red			= $4848E0				; RGB(224, 72, 72) as Scintilla wants it ($BBGGRR)
#ZC_Spell_StyleComment	= 3						; the IDE's comment style (ScintillaHighlighting.pb *CommentColor)
#ZC_Spell_StyleString	= 5						; and its string style
#ZC_Spell_MaxSuggest	= 6

Global NewMap gbZCSpell.b(262144)		; the word list (small letters)
Global NewMap gbZCSpellOwn.b()			; your words + the ones ignored this session
Global NewMap gbZCSpellNames.b()		; the names used in the active file (not marked)
Global gbZCSpellLoaded.b, gbZCSpellOn.b = #True, gbZCSpellPrefsRead.b
Global gsZCSpellSeen.s, gsZCSpellNamesFor.s
Global gsZCSpellWord.s, giZCSpellStart.i, giZCSpellEnd.i, giZCSpellMenu.i
Global NewList gsZCSpellSuggest.s()

; the on / off setting, once
Procedure ZC_Spell_Prefs()

	If gbZCSpellPrefsRead
		ProcedureReturn
	EndIf

	gbZCSpellPrefsRead = #True

	If OpenPreferences(sZC_SettingsPath() + #ZC_Spell_Prefs$)	; [ZC-Portable] beside the preferences (was PureBasicConfigPath())
		gbZCSpellOn = Bool(ReadPreferenceInteger("On", 1) <> 0)
		ClosePreferences()
	EndIf

EndProcedure

; the word list (from inside the IDE) and your own words, the first time they're needed
Procedure ZC_Spell_Load()
	Protected *pAt.Ascii, *pEnd, *pStart, iFile.i, sWord.s
	Protected sOwn.s = "purebasic,gadget,gadgets,debug,debugger,debugging,boolean,booleans,unicode,ascii,utf,regex,regexes,json,xml,html,url,urls,http,https,api,apis,dll,dlls,exe,ide,gui,guis,cpu,gpu,ram,linux,macos,scintilla,ok,struct,structs,enum,enums,init,config,prefs,todo,fixme,param,params,args,callback,callbacks,checkbox,checkboxes,combobox,listicon,listview,treeview,mutex,mutexes,thread,threaded,bool,int,ints,str,var,vars,tooltip,tooltips,submenu,submenus,dpi,png,jpg,jpeg,bmp,ico,zip,lzma,sqlite,pbi,pbf,pb,lib,libs,builtin,runtime,subfolder,subfolders,filename,filenames,pathname,fullscreen,dialog,dialogs,inline,undo,redo,whitespace,dropdown,popup,popups,checkbutton,hotkey,hotkeys,minimap,linter,lint,ok'd,email,emails,online,offline,wifi,admin,uninstall,metadata,dataset,datasets,zeb,claude"

	If gbZCSpellLoaded
		ProcedureReturn
	EndIf

	gbZCSpellLoaded = #True
	*pAt	= ?ZCSpellWordsStart
	*pEnd	= ?ZCSpellWordsEnd
	*pStart	= *pAt

	While *pAt < *pEnd

		If *pAt\a = 10
			If *pAt > *pStart
				gbZCSpell(PeekS(*pStart, *pAt - *pStart, #PB_Ascii)) = #True
			EndIf
			*pStart = *pAt + 1
		EndIf

		*pAt + 1
	Wend

	; programming words the list hasn't got
	For iFile = 1 To CountString(sOwn, ",") + 1
		gbZCSpell(StringField(sOwn, iFile, ",")) = #True
	Next

	iFile = ReadFile(#PB_Any, sZC_SettingsPath() + #ZC_Spell_File$)	; [ZC-Portable] beside the preferences (was PureBasicConfigPath())

	If iFile
		ReadStringFormat(iFile)

		While Eof(iFile) = 0
			sWord = LCase(Trim(ReadString(iFile, #PB_UTF8)))

			If sWord <> ""
				gbZCSpellOwn(sWord) = #True
			EndIf

		Wend

		CloseFile(iFile)
	EndIf

EndProcedure

; the names used in the active file (gathered again when the file or its text changes)
Procedure ZC_Spell_Names(sFor.s)
	Protected *Parser.ParserData, *Item.SourceItem, iLine.i

	If sFor = gsZCSpellNamesFor
		ProcedureReturn
	EndIf

	gsZCSpellNamesFor = sFor
	ClearMap(gbZCSpellNames())
	*Parser = @*ActiveSource\Parser

	If *Parser\SourceItemArray = 0
		ProcedureReturn
	EndIf

	For iLine = 0 To *Parser\SourceItemCount - 1
		*Item = *Parser\SourceItemArray\Line[iLine]\First

		While *Item

			If *Item\Name$ <> ""
				gbZCSpellNames(LCase(RemoveString(RemoveString(*Item\Name$, "$"), "*"))) = #True
			EndIf

			*Item = *Item\Next
		Wend

	Next

EndProcedure

; is this word (as written) one to look up? and if so, is it known? #True = mark it
Procedure.b bZC_Spell_Wrong(sWord.s)
	Protected sLow.s, iPos.i, iCaps.i

	If Len(sWord) < 3
		ProcedureReturn #False
	EndIf

	; MixedCase or CAPITALS: a name or a constant written in a comment
	For iPos = 1 To Len(sWord)

		If Asc(Mid(sWord, iPos, 1)) >= 'A' And Asc(Mid(sWord, iPos, 1)) <= 'Z'
			iCaps + 1

			If iPos > 1
				ProcedureReturn #False
			EndIf

		EndIf

	Next

	sLow = LCase(Trim(sWord, "'"))

	If Right(sLow, 2) = "'s"
		sLow = Left(sLow, Len(sLow) - 2)
	EndIf

	If Len(sLow) < 3 Or FindMapElement(gbZCSpell(), sLow) Or FindMapElement(gbZCSpellOwn(), sLow) Or FindMapElement(gbZCSpellNames(), sLow)
		ProcedureReturn #False
	EndIf

	ProcedureReturn #True
EndProcedure

; the lines on screen: the words in comments and strings looked up (SCN_UPDATEUI of the active editor)
Procedure ZC_Spell_Mark(iEditor.i)
	Protected iFirst.i, iLast.i, iFrom.i, iTo.i, *pText, stRange.TextRange, iCount.i, sSeen.s
	Protected *pAt.Ascii, *pEnd, *pWord, iStyle.i, bSkip.b, sWord.s, iBefore.i, iAfter.i

	If *ActiveSource = 0 Or *ActiveSource = *ProjectInfo Or *ActiveSource\IsCode = 0 Or *ActiveSource\EditorGadget <> iEditor
		ProcedureReturn
	EndIf

	ZC_Spell_Prefs()

	If FindMapElement(iZCEditCount(), Str(iEditor))
		iCount = iZCEditCount()
	EndIf

	iFirst	= ScintillaSendMessage(iEditor, #SCI_DOCLINEFROMVISIBLE, ScintillaSendMessage(iEditor, #SCI_GETFIRSTVISIBLELINE))
	iLast	= ScintillaSendMessage(iEditor, #SCI_DOCLINEFROMVISIBLE, ScintillaSendMessage(iEditor, #SCI_GETFIRSTVISIBLELINE) + ScintillaSendMessage(iEditor, #SCI_LINESONSCREEN) + 1)
	iFrom	= ScintillaSendMessage(iEditor, #SCI_POSITIONFROMLINE, iFirst)
	iTo		= ScintillaSendMessage(iEditor, #SCI_GETLINEENDPOSITION, iLast)

	; the same lines and no change since: nothing to do (marking sends SCN_UPDATEUI again)
	sSeen = Str(iEditor) + ":" + Str(iFrom) + ":" + Str(iTo) + ":" + Str(iCount) + ":" + Str(gbZCSpellOn) + ":" + Str(MapSize(gbZCSpellOwn()))

	If sSeen = gsZCSpellSeen
		ProcedureReturn
	EndIf

	gsZCSpellSeen = sSeen
	ScintillaSendMessage(iEditor, #SCI_INDICSETSTYLE,	#INDICATOR_ZCSpell, 1)		; INDIC_SQUIGGLE
	ScintillaSendMessage(iEditor, #SCI_INDICSETFORE,	#INDICATOR_ZCSpell, #ZC_Spell_Red)
	ScintillaSendMessage(iEditor, #SCI_SETINDICATORCURRENT, #INDICATOR_ZCSpell)

	If gbZCSpellOn = #False		; off: every line's marks go (the whole file, once)
		ScintillaSendMessage(iEditor, #SCI_INDICATORCLEARRANGE, 0, ScintillaSendMessage(iEditor, #SCI_GETLENGTH))
		ProcedureReturn
	EndIf

	ScintillaSendMessage(iEditor, #SCI_INDICATORCLEARRANGE, iFrom, iTo - iFrom)

	If iTo <= iFrom
		ProcedureReturn
	EndIf

	ZC_Spell_Load()
	ZC_Spell_Names(Str(iEditor) + ":" + Str(iCount))
	*pText = AllocateMemory(iTo - iFrom + 2)

	If *pText = 0
		ProcedureReturn
	EndIf

	stRange\chrg\cpMin	= iFrom
	stRange\chrg\cpMax	= iTo
	stRange\lpstrText	= *pText
	ScintillaSendMessage(iEditor, #SCI_GETTEXTRANGE, 0, @stRange)

	; the words: runs of letters (and ' inside them); a byte over 127 (é ...) puts the word aside
	*pAt	= *pText
	*pEnd	= *pText + (iTo - iFrom)

	While *pAt < *pEnd

		If (*pAt\a >= 'a' And *pAt\a <= 'z') Or (*pAt\a >= 'A' And *pAt\a <= 'Z') Or *pAt\a > 127
			*pWord	= *pAt
			bSkip	= #False

			While *pAt < *pEnd And ((*pAt\a >= 'a' And *pAt\a <= 'z') Or (*pAt\a >= 'A' And *pAt\a <= 'Z') Or *pAt\a > 127 Or (*pAt\a = 39 And *pAt + 1 < *pEnd And PeekA(*pAt + 1) >= 'a' And PeekA(*pAt + 1) <= 'z'))

				If *pAt\a > 127
					bSkip = #True
				EndIf

				*pAt + 1
			Wend

			; what is next to it: digits, _ . # $ * @ \ / : - a name, a path, an address, a constant ...
			iBefore = 32
			iAfter	= 32

			If *pWord > *pText
				iBefore = PeekA(*pWord - 1)
			EndIf

			If *pAt < *pEnd
				iAfter = PeekA(*pAt)
			EndIf

			If FindString("0123456789_#$*@\/.", Chr(iBefore)) Or FindString("0123456789_\/(", Chr(iAfter)) Or (iAfter = '.' And *pAt + 1 < *pEnd And PeekA(*pAt + 1) > 32)
				bSkip = #True
			EndIf

			If bSkip = #False
				iStyle = ScintillaSendMessage(iEditor, #SCI_GETSTYLEAT, iFrom + (*pWord - *pText))

				If iStyle = #ZC_Spell_StyleComment Or iStyle = #ZC_Spell_StyleString
					sWord = PeekS(*pWord, *pAt - *pWord, #PB_Ascii)

					If bZC_Spell_Wrong(sWord)
						ScintillaSendMessage(iEditor, #SCI_INDICATORFILLRANGE, iFrom + (*pWord - *pText), *pAt - *pWord)
					EndIf

				EndIf

			EndIf

		Else
			*pAt + 1
		EndIf

	Wend

	FreeMemory(*pText)	; cleanup
EndProcedure

; how far apart two words are (letters put in, taken out, changed, or two swapped) - more than iMax: iMax + 1
Procedure.i iZC_Spell_Distance(sA.s, sB.s, iMax.i)
	Protected iLenA.i = Len(sA), iLenB.i = Len(sB), iA.i, iB.i, iCost.i, iBest.i, iRowBest.i
	Protected Dim aPrev2.i(iLenB), Dim aPrev.i(iLenB), Dim aNow.i(iLenB)

	If Abs(iLenA - iLenB) > iMax
		ProcedureReturn iMax + 1
	EndIf

	For iB = 0 To iLenB
		aPrev(iB) = iB
	Next

	For iA = 1 To iLenA
		aNow(0)		= iA
		iRowBest	= iA

		For iB = 1 To iLenB
			iCost = Bool(Mid(sA, iA, 1) <> Mid(sB, iB, 1))
			iBest = aPrev(iB) + 1

			If aNow(iB - 1) + 1 < iBest
				iBest = aNow(iB - 1) + 1
			EndIf

			If aPrev(iB - 1) + iCost < iBest
				iBest = aPrev(iB - 1) + iCost
			EndIf

			If iA > 1 And iB > 1 And Mid(sA, iA, 1) = Mid(sB, iB - 1, 1) And Mid(sA, iA - 1, 1) = Mid(sB, iB, 1) And aPrev2(iB - 2) + 1 < iBest
				iBest = aPrev2(iB - 2) + 1		; two letters swapped
			EndIf

			aNow(iB) = iBest

			If iBest < iRowBest
				iRowBest = iBest
			EndIf

		Next

		If iRowBest > iMax		; it can only get worse
			FreeArray(aPrev2()) : FreeArray(aPrev()) : FreeArray(aNow())
			ProcedureReturn iMax + 1
		EndIf

		CopyArray(aPrev(), aPrev2())
		CopyArray(aNow(), aPrev())
	Next

	iBest = aPrev(iLenB)
	FreeArray(aPrev2()) : FreeArray(aPrev()) : FreeArray(aNow())	; cleanup
	ProcedureReturn iBest
EndProcedure

; the suggestions for a word: the closest in the list (1 apart first, then 2), written as the word was (Capital)
Procedure ZC_Spell_Suggest(sWord.s)
	Protected sLow.s = LCase(sWord), iDist.i, sKey.s, bCap.b = Bool(Left(sWord, 1) <> LCase(Left(sWord, 1)))
	Protected NewList sOne.s(), NewList sTwo.s()

	ClearList(gsZCSpellSuggest())

	ForEach gbZCSpell()
		sKey = MapKey(gbZCSpell())

		If Abs(Len(sKey) - Len(sLow)) <= 2
			iDist = iZC_Spell_Distance(sLow, sKey, 2)

			If iDist = 1
				AddElement(sOne())
				sOne() = sKey
			ElseIf iDist = 2 And Left(sKey, 1) = Left(sLow, 1)
				AddElement(sTwo())
				sTwo() = sKey
			EndIf

		EndIf

	Next

	SortList(sOne(), #PB_Sort_Ascending)
	SortList(sTwo(), #PB_Sort_Ascending)

	ForEach sOne()

		If ListSize(gsZCSpellSuggest()) < #ZC_Spell_MaxSuggest
			AddElement(gsZCSpellSuggest())
			gsZCSpellSuggest() = sOne()
		EndIf

	Next

	ForEach sTwo()

		If ListSize(gsZCSpellSuggest()) < #ZC_Spell_MaxSuggest
			AddElement(gsZCSpellSuggest())
			gsZCSpellSuggest() = sTwo()
		EndIf

	Next

	If bCap

		ForEach gsZCSpellSuggest()
			gsZCSpellSuggest() = UCase(Left(gsZCSpellSuggest(), 1)) + Mid(gsZCSpellSuggest(), 2)
		Next

	EndIf

	FreeList(sOne())	; cleanup
	FreeList(sTwo())
EndProcedure

; an editor's text from iStart to iEnd (bytes; the marked words are plain letters)
Procedure.s sZC_Spell_Range(iEditor.i, iStart.i, iEnd.i)
	Protected stRange.TextRange, *pBuf, sText.s

	*pBuf = AllocateMemory(iEnd - iStart + 2)

	If *pBuf
		stRange\chrg\cpMin	= iStart
		stRange\chrg\cpMax	= iEnd
		stRange\lpstrText	= *pBuf
		ScintillaSendMessage(iEditor, #SCI_GETTEXTRANGE, 0, @stRange)
		sText = PeekS(*pBuf, iEnd - iStart, #PB_Ascii)
		FreeMemory(*pBuf)	; cleanup
	EndIf

	ProcedureReturn sText
EndProcedure

; is spell check on? (for the Edit menu's tick, when the menu is made)
Procedure.b bZC_Spell_IsOn()
	ZC_Spell_Prefs()
	ProcedureReturn gbZCSpellOn
EndProcedure

; right-click in the editor (before the normal menu): on a marked word, the spelling menu instead. #True = shown
Procedure.b bZC_Spell_Popup(iPos.i)
	Protected iEditor.i, iStart.i, iEnd.i, iItem.i

	If gbZCSpellOn = #False Or *ActiveSource = 0 Or *ActiveSource = *ProjectInfo Or iPos < 0
		ProcedureReturn #False
	EndIf

	iEditor = *ActiveSource\EditorGadget

	If ScintillaSendMessage(iEditor, #SCI_INDICATORVALUEAT, #INDICATOR_ZCSpell, iPos) = 0
		ProcedureReturn #False		; not a marked word
	EndIf

	iStart	= ScintillaSendMessage(iEditor, #SCI_INDICATORSTART, #INDICATOR_ZCSpell, iPos)
	iEnd	= ScintillaSendMessage(iEditor, #SCI_INDICATOREND, #INDICATOR_ZCSpell, iPos)

	If iEnd <= iStart Or iEnd - iStart > 64
		ProcedureReturn #False
	EndIf

	giZCSpellStart	= iStart
	giZCSpellEnd	= iEnd
	gsZCSpellWord	= sZC_Spell_Range(iEditor, iStart, iEnd)

	If gsZCSpellWord = ""
		ProcedureReturn #False
	EndIf

	CompilerIf #CompileWindows
		SetCursor_(LoadCursor_(0, #IDC_WAIT))
	CompilerEndIf

	ZC_Spell_Suggest(gsZCSpellWord)

	CompilerIf #CompileWindows
		SetCursor_(LoadCursor_(0, #IDC_ARROW))
	CompilerEndIf

	If giZCSpellMenu And IsMenu(giZCSpellMenu)
		FreeMenu(giZCSpellMenu)
	EndIf

	giZCSpellMenu = CreatePopupMenu(#PB_Any)

	If giZCSpellMenu = 0
		ProcedureReturn #False
	EndIf

	ForEach gsZCSpellSuggest()
		MenuItem(#MENU_ZCSpellFirst + iItem, gsZCSpellSuggest())
		iItem + 1
	Next

	If iItem = 0
		MenuItem(#MENU_ZCSpellFirst, sZC_Tr("(no suggestions)"))	; [ZC-Lang3] in the IDE's language
		DisableMenuItem(giZCSpellMenu, #MENU_ZCSpellFirst, #True)
	EndIf

	MenuBar()
	MenuItem(#MENU_ZCSpellAdd,		sZC_TrF("Add '%1' to my words", gsZCSpellWord))	; [ZC-Lang3] in the IDE's language
	MenuItem(#MENU_ZCSpellIgnore,	sZC_TrF("Ignore '%1' (until the IDE closes)", gsZCSpellWord))	; [ZC-Lang3] in the IDE's language
	MenuBar()
	MenuItem(#MENU_ZCSpellNormal,	sZC_Tr("The normal menu..."))	; [ZC-Lang3] in the IDE's language
	DisplayPopupMenu(giZCSpellMenu, WindowID(#WINDOW_Main))	; its events come to the main window (MainMenuEvent)
	ProcedureReturn #True
EndProcedure

; a spelling menu item chosen (MainMenuEvent)
Procedure ZC_Spell_Menu(iMenu.i)
	Protected sWord.s, iFile.i, *pText

	If *ActiveSource = 0 Or *ActiveSource = *ProjectInfo
		ProcedureReturn
	EndIf

	Select iMenu
		Case #MENU_ZCSpellFirst To #MENU_ZCSpellFirst + #ZC_Spell_MaxSuggest - 1		; the word put in

			If SelectElement(gsZCSpellSuggest(), iMenu - #MENU_ZCSpellFirst)
				*pText = UTF8(gsZCSpellSuggest())

				If *pText
					SendEditorMessage(#SCI_SETTARGETRANGE, giZCSpellStart, giZCSpellEnd)
					SendEditorMessage(#SCI_REPLACETARGET, -1, *pText)
					FreeMemory(*pText)	; cleanup
				EndIf

			EndIf

		Case #MENU_ZCSpellAdd		; kept in ZC_SpellUser.txt
			sWord = LCase(gsZCSpellWord)
			gbZCSpellOwn(sWord) = #True

			If FileSize(sZC_SettingsPath() + #ZC_Spell_File$) >= 0	; [ZC-Portable] beside the preferences (was PureBasicConfigPath())
				iFile = OpenFile(#PB_Any, sZC_SettingsPath() + #ZC_Spell_File$, #PB_File_Append | #PB_UTF8)	; [ZC-Portable] beside the preferences (was PureBasicConfigPath())
			Else
				iFile = CreateFile(#PB_Any, sZC_SettingsPath() + #ZC_Spell_File$, #PB_UTF8)	; [ZC-Portable] beside the preferences (was PureBasicConfigPath())
			EndIf

			If iFile
				WriteStringN(iFile, sWord, #PB_UTF8)
				CloseFile(iFile)
			EndIf

			gsZCSpellSeen = ""
			ChangeStatus(sZC_TrF("Spell check: %1 added to your words", sWord), 3000)	; [ZC-Lang3] in the IDE's language

		Case #MENU_ZCSpellIgnore
			gbZCSpellOwn(LCase(gsZCSpellWord)) = #True
			gsZCSpellSeen = ""

		Case #MENU_ZCSpellNormal

			CompilerIf #ZC_Navigate
				ZC_Nav_PopupPrepare()
			CompilerEndIf

			DisplayPopupMenu(#POPUPMENU, WindowID(#WINDOW_Main))
	EndSelect

	If iMenu <> #MENU_ZCSpellNormal
		ZC_Spell_Mark(*ActiveSource\EditorGadget)		; the marks again now
	EndIf

EndProcedure

; Edit > Spell Check Comments: on / off (kept)
Procedure ZC_Spell_Toggle()
	ZC_Spell_Prefs()
	gbZCSpellOn		= Bool(gbZCSpellOn = #False)
	gsZCSpellSeen	= ""

	If CreatePreferences(sZC_SettingsPath() + #ZC_Spell_Prefs$)	; [ZC-Portable] beside the preferences (was PureBasicConfigPath())
		WritePreferenceInteger("On", gbZCSpellOn)
		ClosePreferences()
	EndIf

	SetMenuItemState(#MENU, #MENU_ZCSpellToggle, gbZCSpellOn)

	If *ActiveSource And *ActiveSource <> *ProjectInfo
		ZC_Spell_Mark(*ActiveSource\EditorGadget)
	EndIf

	ChangeStatus("Spell check in comments and strings: " + StringField("off,on", gbZCSpellOn + 1, ",") + "  (Spell v" + #ZC_Ver_Spell$ + ")", 3000)
EndProcedure

; at shutdown
Procedure ZC_Spell_Free()
	FreeMap(gbZCSpell())
	FreeMap(gbZCSpellOwn())
	FreeMap(gbZCSpellNames())
	FreeList(gsZCSpellSuggest())

	If giZCSpellMenu And IsMenu(giZCSpellMenu)
		FreeMenu(giZCSpellMenu)
	EndIf

EndProcedure

DataSection		; [ZC-Spell] the word list
	ZCSpellWordsStart:
	IncludeBinary #PB_Compiler_FilePath + "ZC_SpellWords.txt"
	ZCSpellWordsEnd:
EndDataSection
