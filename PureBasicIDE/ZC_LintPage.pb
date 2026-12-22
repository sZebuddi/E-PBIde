; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-ModernLint] New file - added by Zeb & Claude, 10/12/2026
;  Last updated : 10/12/2026 UK   (version 3 [ZC-ModernLint2] coloured edge and pill, the advice under the problem, Fix only where there is one);  10/12/2026 UK   ([ZC-PageKeys] the IDE's shortcuts work after a click in the page);  10/12/2026 UK   (version 1 - E-PBIde Modern, Phase 4 step 12: the Linter page)
;
;  In the modern look the Linter tab shows its notes on a WebView page (ZC_LintPage.html, built in) in place of the list:
;  the whole note (wrapped, not cut off), a button for each kind with how many, a filter box, by kind (headings that
;  fold) or by line. Click a note = go to its line; its Fix button or a right-click = the same Fix / Ignore / Go menu.
;    - only how the notes are shown: ZC_LintView.pb still reads them, keeps the filter and the sorting, and does the fixes
;    - modern look off, or no WebView2 on the PC: the list, as before
;    - the page is made the first time the Linter tab is in front, and only gets new notes while it is
;  Windows only; on other systems the procedures do nothing.
; --------------------------------------------------------------------------------------------

CompilerIf #CompileWindows And #ZC_LogTabs And #ZC_Rules

	#ZC_Event_LintPage	= #PB_Event_FirstCustomValue + 324	; something to do for the page (gsZCLintPageDo, or new notes)
	#ZC_LintPage_Rows	= 2000								; the page takes this many notes at most (a WebView takes 2 MB)

	Global giZCLintPageWeb.i		; the WebView, 0 = not made yet
	Global gbZCLintPageNone.b		; #True: it couldn't be made (no WebView2), not tried again
	Global gbZCLintPageBusy.b		; #True: being made
	Global gbZCLintPageReady.b		; the page is loaded and waits for notes
	Global gbZCLintPageNew.b		; there are notes it doesn't have yet
	Global gbZCLintPagePosted.b		; an event is on its way already
	Global gbZCLintPageBound.b		; that event is bound
	Global gbZCLintPageShown.b		; #True: the page has the list's place
	Global giZCLintPageId.i			; the number of the notes sent, so a click on old ones does nothing
	Global gsZCLintPageHtml.s		; the page as loaded (its colours)
	Global gsZCLintPageDo.s			; what was clicked: "go", "menu", "filter", "sort", "esc" ...
	Global giZCLintPageLine.i		; ... its line (1 based), or the number chosen
	Global gsZCLintPageTag.s		; ... the note's tag and text
	Global gsZCLintPageText.s

	; the page with the theme's colours
	Procedure.s sZC_LintPage_Html()
		Protected sVars.s

		If Red(gstZCTheme\lEditorBack) + Green(gstZCTheme\lEditorBack) + Blue(gstZCTheme\lEditorBack) < 384
			sVars = "color-scheme:dark"
		Else
			sVars = "color-scheme:light"
		EndIf

		sVars + ";--back:" + sZC_Welcome_Css(gstZCTheme\lEditorBack) + ";--panel:" + sZC_Welcome_Css(gstZCTheme\lPanel) +
		        ";--raised:" + sZC_Welcome_Css(gstZCTheme\lRaised) + ";--border:" + sZC_Welcome_Css(gstZCTheme\lBorder) +
		        ";--text:" + sZC_Welcome_Css(gstZCTheme\lText) + ";--dim:" + sZC_Welcome_Css(gstZCTheme\lTextDim) +
		        ";--accent:" + sZC_Welcome_Css(gstZCTheme\lAccent) + ";--warning:" + sZC_Welcome_Css(gstZCTheme\lWarning)

		ProcedureReturn ReplaceString(ReplaceString(PeekS(?ZC_LintPage_File, ?ZC_LintPage_FileEnd - ?ZC_LintPage_File, #PB_UTF8 | #PB_ByteLength), "%VARS%", sVars), "</body>", sZC_PageKeys_Script() + "</body>")	; [ZC-PageKeys] + the shortcuts
	EndProcedure

	; the notes sent to the page
	Procedure ZC_LintPage_Send()
		Protected iJson.i, iTop.i, iText.i, iList.i, iRow.i, iRank.i, iCount.i, sTag.s
		Protected bOpen.b, iFixLine.i, iFixKind.i, sFixOld.s, sFixNew.s, sFix2.s, qStart.q	; [ZC-ModernLint2]

		iJson = CreateJSON(#PB_Any)

		If iJson = 0
			ProcedureReturn
		EndIf

		gbZCLintPageNew	= #False
		giZCLintPageId	+ 1
		iTop			= SetJSONObject(JSONValue(iJson))
		SetJSONInteger(AddJSONMember(iTop, "id"),		giZCLintPageId)
		SetJSONString(AddJSONMember(iTop, "src"),		Str(giZCLintViewSource))
		SetJSONInteger(AddJSONMember(iTop, "filter"),	giZCLintViewFilter)
		SetJSONInteger(AddJSONMember(iTop, "sort"),		Bool(giZCLintViewSortCol = #ZC_LintView_ColLine))
		SetJSONBoolean(AddJSONMember(iTop, "stale"),	Bool(*ActiveSource And giZCLintViewCount(0) And FindMapElement(gmp_ZCLintStale(), Str(*ActiveSource))))

		; the kinds: how many, their names and colours

		iList = SetJSONArray(AddJSONMember(iTop, "counts"))

		For iRank = 0 To 6
			SetJSONInteger(AddJSONElement(iList), giZCLintViewCount(iRank))
		Next

		iList = SetJSONArray(AddJSONMember(iTop, "names"))

		For iRank = 0 To 6
			SetJSONString(AddJSONElement(iList), sZC_Tr(gsZCLintViewTag(iRank)))
		Next

		SetJSONString(AddJSONElement(iList), sZC_Tr("Hide Style"))
		iList = SetJSONArray(AddJSONMember(iTop, "colours"))

		For iRank = 0 To 6
			SetJSONString(AddJSONElement(iList), sZC_Welcome_Css(iZC_Rules_TagColour("[" + gsZCLintViewTag(iRank) + "]")))
		Next

		; the notes: line, rank, tag shown, text, own colour ("" = its kind's), tag in English, has a fix

		; [ZC-ModernLint2] added 10/12/2026 - does a note have a fix? The menu's own check is asked; what it keeps for
		; an open menu is put back after. More than 150 ms: the rest get the button unasked (the menu says if there is none)
		bOpen		= Bool(*ActiveSource And *ActiveSource = giZCLintViewSource And *ActiveSource\EditorGadget = giZCLintViewGadget)
		iFixLine	= giZCLintFixLine
		iFixKind	= giZCLintFixKind
		sFixOld		= gsZCLintFixOld
		sFixNew		= gsZCLintFixNew
		sFix2		= gsZCLintFix2
		qStart		= ElapsedMilliseconds()

		iList = SetJSONArray(AddJSONMember(iTop, "rows"))

		ForEach gstZCLintViewRow()

			If iCount >= #ZC_LintPage_Rows
				SetJSONString(AddJSONMember(iTop, "more"), sZC_TrF("The first %1 of %2 notes", Str(iCount), Str(ListSize(gstZCLintViewRow()))))
				Break
			EndIf

			sTag	= gstZCLintViewRow()\sTag
			iRow	= SetJSONArray(AddJSONElement(iList))
			SetJSONInteger(AddJSONElement(iRow),	gstZCLintViewRow()\iLine + 1)
			SetJSONInteger(AddJSONElement(iRow),	gstZCLintViewRow()\iRank)
			SetJSONString(AddJSONElement(iRow),		sZC_Tr(sTag))
			SetJSONString(AddJSONElement(iRow),		gstZCLintViewRow()\sText)
			SetJSONString(AddJSONElement(iRow),		sZC_Welcome_Css(iZC_Rules_TagColour("[" + sTag + "]")))
			SetJSONString(AddJSONElement(iRow),		sTag)

			If bOpen And ElapsedMilliseconds() - qStart < 150		; [ZC-ModernLint2]
				giZCLintFixLine = gstZCLintViewRow()\iLine
				SetJSONBoolean(AddJSONElement(iRow), Bool(sZC_LintFix_Work(sTag, gstZCLintViewRow()\sText) <> ""))
			Else
				SetJSONBoolean(AddJSONElement(iRow), #True)
			EndIf

			iCount + 1
		Next

		giZCLintFixLine	= iFixLine	; [ZC-ModernLint2]
		giZCLintFixKind	= iFixKind
		gsZCLintFixOld	= sFixOld
		gsZCLintFixNew	= sFixNew
		gsZCLintFix2	= sFix2

		If bOpen
			SetJSONString(AddJSONMember(iTop, "file"), GetFilePart(*ActiveSource\FileName$))
		Else
			SetJSONString(AddJSONMember(iTop, "file"), "")
		EndIf

		; the page's words

		iText = SetJSONObject(AddJSONMember(iTop, "text"))
		SetJSONString(AddJSONMember(iText, "fix"),		sZC_Tr("Fix"))
		SetJSONString(AddJSONMember(iText, "line"),		LCase(sZC_Tr("Line")))	; [ZC-ModernLint2]
		SetJSONString(AddJSONMember(iText, "filter"),	sZC_Tr("Filter these notes"))
		SetJSONString(AddJSONMember(iText, "byLine"),	sZC_Tr("Sort by line"))
		SetJSONString(AddJSONMember(iText, "byLevel"),	sZC_Tr("Sort by level"))
		SetJSONString(AddJSONMember(iText, "stale"),	sZC_Tr("notes from last save - save to refresh"))
		SetJSONString(AddJSONMember(iText, "noMatch"),	sZC_Tr("Nothing found"))
		SetJSONString(AddJSONMember(iText, "version"),	"Linter v" + #ZC_Ver_Rules$ + " (LintView v" + #ZC_Ver_LintView$ + ", Linter page v" + #ZC_Ver_LintPage$ + ")")

		If giZCLintViewGadget = -1
			SetJSONString(AddJSONMember(iText, "none"), sZC_Tr("no source file shown"))
		Else
			SetJSONString(AddJSONMember(iText, "none"), sZC_Tr("no notes for this file (they show when it is saved)"))
		EndIf

		WebViewExecuteScript(giZCLintPageWeb, "zcShow(" + ComposeJSON(iJson) + ")")
		FreeJSON(iJson)
	EndProcedure

	; the page called zcLint(action, id, number, tag, text): done from the event queue (the page waits during this call)
	Procedure ZC_LintPage_Js(sJson.s)
		Protected iJson.i, iList.i, sAction.s, iId.i, iIndex.i, bGood.b

		iJson = ParseJSON(#PB_Any, sJson)

		If iJson = 0
			ProcedureReturn
		EndIf

		iList = JSONValue(iJson)

		If JSONType(iList) = #PB_JSON_Array And JSONArraySize(iList) = 5
			bGood = #True

			For iIndex = 0 To 4

				Select iIndex
					Case 1, 2

						If JSONType(GetJSONElement(iList, iIndex)) <> #PB_JSON_Number
							bGood = #False
						EndIf

					Default

						If JSONType(GetJSONElement(iList, iIndex)) <> #PB_JSON_String
							bGood = #False
						EndIf

				EndSelect

			Next

		EndIf

		If bGood
			sAction	= GetJSONString(GetJSONElement(iList, 0))
			iId		= GetJSONInteger(GetJSONElement(iList, 1))

			If sAction = "ready"
				gbZCLintPageReady	= #True
				gbZCLintPageNew		= #True
				ZC_LintPage_Later()

			ElseIf sAction = "esc" Or iId = giZCLintPageId
				gsZCLintPageDo		= sAction
				giZCLintPageLine	= GetJSONInteger(GetJSONElement(iList, 2))
				gsZCLintPageTag		= GetJSONString(GetJSONElement(iList, 3))
				gsZCLintPageText	= GetJSONString(GetJSONElement(iList, 4))
				ZC_LintPage_Later()
			EndIf

		EndIf

		FreeJSON(iJson)
	EndProcedure

	; the list, or the page in its place
	Procedure ZC_LintPage_Swap(bPage.b)

		If bPage <> gbZCLintPageShown
			gbZCLintPageShown = bPage
			HideGadget(#GADGET_ZCLintFilter,	bPage)
			HideGadget(#GADGET_ZCLintHead,		bPage)
			HideGadget(#GADGET_ZCLintList,		bPage)

			If bPage = #False		; the list has been empty
				ZC_LintView_Refresh(#True)
			EndIf

		EndIf

		If giZCLintPageWeb
			HideGadget(giZCLintPageWeb, Bool(bPage = #False))
		EndIf

	EndProcedure

	; the page made (the first time the Linter tab is in front), new notes sent
	Procedure ZC_LintPage_Update()
		Protected iOldList.i

		If giZCModern = 0 Or gbZCLintPageNone Or gbZCLintPageBusy Or IsGadget(#GADGET_ZCLintView) = 0 Or IsGadget(#GADGET_ZCLogTabs) = 0
			ProcedureReturn
		EndIf

		If GetGadgetState(#GADGET_ZCLogTabs) <> #ZC_LogTab_Linter
			ProcedureReturn			; not in front: when it is
		EndIf

		If giZCLintPageWeb = 0
			gbZCLintPageBusy	= #True
			iOldList			= UseGadgetList(WindowID(#WINDOW_Main))
			OpenGadgetList(#GADGET_ZCLintView)
			giZCLintPageWeb = WebViewGadget(#PB_Any, 0, 0, GadgetWidth(#GADGET_ZCLintView), GadgetHeight(#GADGET_ZCLintView))
			CloseGadgetList()

			If iOldList
				UseGadgetList(iOldList)
			EndIf

			gbZCLintPageBusy = #False

			If giZCLintPageWeb = 0		; no WebView2 on this PC: the list again
				gbZCLintPageNone = #True
				ZC_LintPage_Swap(#False)
				ProcedureReturn
			EndIf

			BindWebViewCallback(giZCLintPageWeb, "zcLint", @ZC_LintPage_Js())
			ZC_PageKeys_Bind(giZCLintPageWeb)	; [ZC-PageKeys]
			gsZCLintPageHtml = sZC_LintPage_Html()
			SetGadgetItemText(giZCLintPageWeb, #PB_WebView_HtmlCode, gsZCLintPageHtml)
		EndIf

		If gbZCLintPageReady And gbZCLintPageNew
			ZC_LintPage_Send()
		EndIf

	EndProcedure

	; BindEvent(#ZC_Event_LintPage)
	Procedure ZC_LintPage_Event()
		Protected sDo.s = gsZCLintPageDo

		gbZCLintPagePosted	= #False
		gsZCLintPageDo		= ""

		Select sDo
			Case "go"
				PostEvent(#ZC_Event_LintJump, #WINDOW_Main, 0, 0, giZCLintPageLine - 1)	; from the main loop, as the list's double-click

			Case "menu"
				ZC_LintFix_MenuFor(giZCLintPageLine - 1, gsZCLintPageTag, gsZCLintPageText)

			Case "filter"

				If giZCLintPageLine >= 0 And giZCLintPageLine <= #ZC_LintView_HideStyle
					giZCLintViewFilter = giZCLintPageLine
					SetGadgetState(#GADGET_ZCLintFilter, giZCLintViewFilter)
				EndIf

			Case "sort"
				gbZCLintViewSortDown = #False

				If giZCLintPageLine = 1
					giZCLintViewSortCol = #ZC_LintView_ColLine
				Else
					giZCLintViewSortCol = #ZC_LintView_ColLevel
				EndIf

			Case "esc"

				If *ActiveSource And *ActiveSource <> *ProjectInfo And *ActiveSource\IsForm = 0
					SetActiveGadget(*ActiveSource\EditorGadget)
				EndIf

		EndSelect

		ZC_LintPage_Update()
	EndProcedure

	DataSection
		ZC_LintPage_File:
		IncludeBinary "ZC_LintPage.html"
		ZC_LintPage_FileEnd:
	EndDataSection

CompilerEndIf

; #True = the page is used in place of the list (modern look)
Procedure.b bZC_LintPage_On()

	CompilerIf #CompileWindows And #ZC_LogTabs And #ZC_Rules
		ProcedureReturn Bool(giZCModern And gbZCLintPageNone = #False)
	CompilerElse
		ProcedureReturn #False
	CompilerEndIf

EndProcedure

; see to the page in a moment, from the event queue (several calls = once)
Procedure ZC_LintPage_Later()

	CompilerIf #CompileWindows And #ZC_LogTabs And #ZC_Rules

		If bZC_LintPage_On() And gbZCLintPagePosted = #False

			If gbZCLintPageBound = #False
				BindEvent(#ZC_Event_LintPage, @ZC_LintPage_Event(), #WINDOW_Main)
				gbZCLintPageBound = #True
			EndIf

			gbZCLintPagePosted = #True
			PostEvent(#ZC_Event_LintPage, #WINDOW_Main, 0)
		EndIf

	CompilerEndIf

EndProcedure

; ZC_LintView_Fill(): the notes are new
Procedure ZC_LintPage_New()

	CompilerIf #CompileWindows And #ZC_LogTabs And #ZC_Rules
		gbZCLintPageNew = #True
		ZC_LintPage_Later()
	CompilerEndIf

EndProcedure

; ZC_LintView_Colours(): the modern look on / off, the colours
Procedure ZC_LintPage_Colours()

	CompilerIf #CompileWindows And #ZC_LogTabs And #ZC_Rules
		Protected sHtml.s

		If bZC_LintPage_On()
			ZC_LintPage_Swap(#True)

			If giZCLintPageWeb
				sHtml = sZC_LintPage_Html()

				If sHtml <> gsZCLintPageHtml		; loaded again in the new colours; it says when it is ready
					gsZCLintPageHtml	= sHtml
					gbZCLintPageReady	= #False
					SetGadgetItemText(giZCLintPageWeb, #PB_WebView_HtmlCode, sHtml)
				EndIf

			EndIf

			ZC_LintPage_New()
		Else
			ZC_LintPage_Swap(#False)
		EndIf

	CompilerEndIf

EndProcedure

; ZC_LintView_Layout(): the page fills the tab
Procedure ZC_LintPage_Layout(iWidth.i, iHeight.i)

	CompilerIf #CompileWindows And #ZC_LogTabs And #ZC_Rules

		If giZCLintPageWeb
			ResizeGadget(giZCLintPageWeb, 0, 0, iWidth, iHeight)
		EndIf

		ZC_LintPage_Later()		; the tab may just have come to the front

	CompilerEndIf

EndProcedure
