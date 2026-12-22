; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-PrefSearch] New file - added by Zeb & Claude, 09/12/2026
;  Last updated : 09/12/2026 UK   (version 1 - E-PBIde Modern, Phase 3 step 10: Preferences restyled)
;
;  The Preferences window gets a search box above its list of pages (dialogs\Preferences.xml):
;    - typing lists every setting whose text matches (page > setting) in the list's place
;      (#GADGET_Preferences_ZCResults, over the tree in a multibox)
;    - Enter / a click on a result: its page opens and the setting gets the focus
;    - Esc clears the search (Esc again closes the window, as before); Ctrl+F jumps to the box
;  What is searched: every page's checkboxes, option buttons, frames, labels, buttons (their
;  window texts, read with EnumChildWindows - Windows) and the page names (all systems).
;  With the modern look on (giZCModern) the page list is flat: no tree lines / buttons, the whole
;  row highlighted, the modern row height.
;  Preferences.pb calls ZC_PrefSearch_Setup() (window opened) and iZC_PrefSearch_Key() (shortcuts).
; --------------------------------------------------------------------------------------------

Structure ZC_PrefEntry
	iPage.i		; the page (#GADGET_Preferences_FirstContainer + iPage)
	hCtrl.i		; the control (0 = the page itself)
	sText.s		; its text, as shown
	sLower.s	; and in lower case, to search
EndStructure

Global NewList gll_ZCPrefIdx.ZC_PrefEntry()	; what can be found, made again for each Preferences window
Global NewList gll_ZCPrefHit.i()			; the results shown: their places in gll_ZCPrefIdx()
Global giZCPrefIdxWin.i						; the window the index was made for (its handle)

; the tree's item of a page and back (SpiderBasic has 4 pages fewer in the tree - see Case #GADGET_Preferences_Tree)
Procedure.i iZC_PrefSearch_PageToItem(iPage.i)

	CompilerIf #SpiderBasic

		If iPage > 21
			ProcedureReturn iPage - 4
		EndIf

	CompilerEndIf

	ProcedureReturn iPage
EndProcedure

Procedure.i iZC_PrefSearch_ItemToPage(iItem.i)

	CompilerIf #SpiderBasic

		If iItem > 17
			ProcedureReturn iItem + 4
		EndIf

	CompilerEndIf

	ProcedureReturn iItem
EndProcedure

Procedure ZC_PrefSearch_Add(iPage.i, hCtrl.i, sText.s)

	sText = Trim(RemoveString(sText, "&"))

	If Right(sText, 1) = ":"
		sText = Trim(Left(sText, Len(sText) - 1))
	EndIf

	If Len(sText) < 2
		ProcedureReturn
	EndIf

	AddElement(gll_ZCPrefIdx())
	gll_ZCPrefIdx()\iPage	= iPage
	gll_ZCPrefIdx()\hCtrl	= hCtrl
	gll_ZCPrefIdx()\sText	= sText
	gll_ZCPrefIdx()\sLower	= LCase(sText)
EndProcedure

CompilerIf #CompileWindows

	; EnumChildWindows_(): one control of a page (lParam = the page)
	Procedure.i iZC_PrefSearch_EnumProc(hWnd.i, lParam.i)
		Protected sClass.s = Space(64), sText.s, iLength.i

		GetClassName_(hWnd, @sClass, 63)
		sClass = LCase(PeekS(@sClass))

		If sClass = "button" Or sClass = "static"
			iLength = GetWindowTextLength_(hWnd)

			If iLength > 0
				sText = Space(iLength + 1)
				GetWindowText_(hWnd, @sText, iLength + 1)
				ZC_PrefSearch_Add(lParam, hWnd, PeekS(@sText))
			EndIf

		EndIf

		ProcedureReturn #True
	EndProcedure

CompilerEndIf

; made when the first search is typed in a newly opened Preferences window
Procedure ZC_PrefSearch_Index()
	Protected iItem.i, iPage.i

	If giZCPrefIdxWin = WindowID(#WINDOW_Preferences) And ListSize(gll_ZCPrefIdx())
		ProcedureReturn
	EndIf

	ClearList(gll_ZCPrefIdx())
	giZCPrefIdxWin = WindowID(#WINDOW_Preferences)

	For iItem = 0 To CountGadgetItems(#GADGET_Preferences_Tree) - 1
		iPage = iZC_PrefSearch_ItemToPage(iItem)
		ZC_PrefSearch_Add(iPage, 0, GetGadgetItemText(#GADGET_Preferences_Tree, iItem))

		CompilerIf #CompileWindows

			If IsGadget(#GADGET_Preferences_FirstContainer + iPage)
				EnumChildWindows_(GadgetID(#GADGET_Preferences_FirstContainer + iPage), @iZC_PrefSearch_EnumProc(), iPage)
			EndIf

		CompilerEndIf

	Next

EndProcedure

; the page's name, for a result line
Procedure.s sZC_PrefSearch_PageName(iPage.i)
	Protected iItem.i = iZC_PrefSearch_PageToItem(iPage)

	If iItem >= 0 And iItem < CountGadgetItems(#GADGET_Preferences_Tree)
		ProcedureReturn GetGadgetItemText(#GADGET_Preferences_Tree, iItem)
	EndIf

	ProcedureReturn ""
EndProcedure

; the search text changed: the results in the list's place (the list again when it is empty)
Procedure ZC_PrefSearch_Changed()
	Protected sFind.s = LCase(Trim(GetGadgetText(#GADGET_Preferences_ZCSearch)))

	ClearList(gll_ZCPrefHit())
	ClearGadgetItems(#GADGET_Preferences_ZCResults)

	If sFind = ""
		HideGadget(#GADGET_Preferences_ZCResults,	#True)
		HideGadget(#GADGET_Preferences_Tree,		#False)
		ProcedureReturn
	EndIf

	ZC_PrefSearch_Index()

	ForEach gll_ZCPrefIdx()

		If FindString(gll_ZCPrefIdx()\sLower, sFind)
			AddElement(gll_ZCPrefHit())
			gll_ZCPrefHit() = ListIndex(gll_ZCPrefIdx())

			If gll_ZCPrefIdx()\hCtrl
				AddGadgetItem(#GADGET_Preferences_ZCResults, -1, sZC_PrefSearch_PageName(gll_ZCPrefIdx()\iPage) + "  >  " + gll_ZCPrefIdx()\sText)
			Else
				AddGadgetItem(#GADGET_Preferences_ZCResults, -1, gll_ZCPrefIdx()\sText)
			EndIf

			If ListSize(gll_ZCPrefHit()) >= 300
				Break
			EndIf

		EndIf

	Next

	If ListSize(gll_ZCPrefHit()) = 0
		AddGadgetItem(#GADGET_Preferences_ZCResults, -1, "(" + sZC_Tr("Nothing found") + ")")
	Else
		SetGadgetState(#GADGET_Preferences_ZCResults, 0)
	EndIf

	HideGadget(#GADGET_Preferences_Tree,		#True)
	HideGadget(#GADGET_Preferences_ZCResults,	#False)
EndProcedure

; a result chosen: its page shown (as a click on the page list does) and the setting focused
Procedure ZC_PrefSearch_Open(iRow.i)
	Protected iPage.i, hCtrl.i

	If iRow < 0 Or SelectElement(gll_ZCPrefHit(), iRow) = 0 Or SelectElement(gll_ZCPrefIdx(), gll_ZCPrefHit()) = 0
		ProcedureReturn
	EndIf

	iPage = gll_ZCPrefIdx()\iPage
	hCtrl = gll_ZCPrefIdx()\hCtrl

	SetGadgetState(#GADGET_Preferences_Tree, iZC_PrefSearch_PageToItem(iPage))

	If iPage <> PreferenceCurrentPage And IsGadget(#GADGET_Preferences_FirstContainer + iPage)
		HideGadget(#GADGET_Preferences_FirstContainer + iPage, #False)
		HideGadget(#GADGET_Preferences_FirstContainer + PreferenceCurrentPage, #True)
		PreferenceCurrentPage = iPage
	EndIf

	CompilerIf #CompileWindows

		If hCtrl And IsWindowEnabled_(hCtrl) And GetWindowLongPtr_(hCtrl, #GWL_STYLE) & #WS_TABSTOP
			SetFocus_(hCtrl)
		EndIf

	CompilerEndIf

EndProcedure

Procedure ZC_PrefSearch_Event()

	Select EventGadget()

		Case #GADGET_Preferences_ZCSearch

			If EventType() = #PB_EventType_Change
				ZC_PrefSearch_Changed()
			EndIf

		Case #GADGET_Preferences_ZCResults

			If EventType() = #PB_EventType_LeftClick Or EventType() = #PB_EventType_LeftDoubleClick
				ZC_PrefSearch_Open(GetGadgetState(#GADGET_Preferences_ZCResults))
			EndIf

	EndSelect

EndProcedure

; PreferencesWindowEvents(): a window shortcut (Ctrl+F, or Enter / Esc while in the search) - #True = done here
Procedure.i iZC_PrefSearch_Key(iMenu.i)
	Protected iActive.i = GetActiveGadget()

	If iMenu = #GADGET_Preferences_ZCSearch													; Ctrl+F
		SetActiveGadget(#GADGET_Preferences_ZCSearch)

		CompilerIf #CompileWindows
			SendMessage_(GadgetID(#GADGET_Preferences_ZCSearch), #EM_SETSEL, 0, -1)
		CompilerEndIf

		ProcedureReturn #True
	EndIf

	If iActive <> #GADGET_Preferences_ZCSearch And iActive <> #GADGET_Preferences_ZCResults
		ProcedureReturn #False
	EndIf

	Select iMenu

		Case #GADGET_Preferences_Ok															; Enter: the result picked (the first one from the box)

			If GetGadgetText(#GADGET_Preferences_ZCSearch) <> ""
				ZC_PrefSearch_Open(GetGadgetState(#GADGET_Preferences_ZCResults))
				ProcedureReturn #True
			EndIf

		Case #GADGET_Preferences_Cancel														; Esc: clear the search first

			If GetGadgetText(#GADGET_Preferences_ZCSearch) <> ""
				SetGadgetText(#GADGET_Preferences_ZCSearch, "")
				ZC_PrefSearch_Changed()
				SetActiveGadget(#GADGET_Preferences_ZCSearch)
				ProcedureReturn #True
			EndIf

	EndSelect

	ProcedureReturn #False
EndProcedure

; OpenPreferencesWindow(): the search box made ready, the page list flat with the modern look
Procedure ZC_PrefSearch_Setup()
	Protected hTree.i, lStyle.l, sCue.s

	ClearList(gll_ZCPrefIdx())
	ClearList(gll_ZCPrefHit())
	giZCPrefIdxWin = 0

	If IsGadget(#GADGET_Preferences_ZCSearch) = 0 Or IsGadget(#GADGET_Preferences_ZCResults) = 0
		ProcedureReturn
	EndIf

	HideGadget(#GADGET_Preferences_ZCResults, #True)
	GadgetToolTip(#GADGET_Preferences_ZCSearch, sZC_Tr("Search settings") + "  (Ctrl+F)  (preferences search v" + #ZC_Ver_PrefSearch$ + ")")
	BindGadgetEvent(#GADGET_Preferences_ZCSearch,	@ZC_PrefSearch_Event())
	BindGadgetEvent(#GADGET_Preferences_ZCResults,	@ZC_PrefSearch_Event())

	CompilerIf #CompileWindows
		sCue = sZC_Tr("Search settings")
		SendMessage_(GadgetID(#GADGET_Preferences_ZCSearch), #EM_SETCUEBANNER, #True, @sCue)

		If giZCModern																			; the flat page list
			hTree	= GadgetID(#GADGET_Preferences_Tree)
			lStyle	= GetWindowLongPtr_(hTree, #GWL_STYLE)
			lStyle	= (lStyle & ~(#TVS_HASLINES | #TVS_LINESATROOT | #TVS_HASBUTTONS)) | #TVS_FULLROWSELECT
			SetWindowLongPtr_(hTree, #GWL_STYLE, lStyle)
			ZC_ThemeRows(#GADGET_Preferences_Tree)
			ZC_ThemeRows(#GADGET_Preferences_ZCResults)
		EndIf

	CompilerEndIf

EndProcedure
