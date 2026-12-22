; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-ModernCleaner] New file - added by Zeb & Claude, 10/12/2026
;  Last updated : 10/12/2026 UK   ([ZC-PageCode] the code in the editor's colours);  10/12/2026 UK   (version 2: [ZC-PageKeys2] the IDE's shortcuts work in it)
;  In the modern look the Garbage Cleaner's window is a web page (ZC_CleanPage.html, built in) in place of its list,
;  preview and buttons.
;    - only how it is shown: the window's own gadgets are still there, hidden; a click on the page does what their own
;      click does, so ZC_Cleanup.pb works exactly as before
;    - modern look off, or no WebView2 on the PC: the list, preview and buttons, as before
;  Windows only; on other systems the procedures do nothing.
; --------------------------------------------------------------------------------------------

CompilerIf #CompileWindows

	#ZC_Event_CleanPage	= #PB_Event_FirstCustomValue + 325	; something to do for the page

	Global giZCCleanPageWeb.i			; the WebView, 0 = none
	Global gbZCCleanPageReady.b			; the page is loaded and waits
	Global gbZCCleanPagePosted.b		; an event is on its way already
	Global gbZCCleanPageBound.b			; that event is bound
	Global gbZCCleanPageNew.b			; something changed that the page doesn't have yet
	Global giZCCleanPageId.i			; + 1 each time the list is made again, so a click on an old one does nothing
	Global gsZCCleanPageDo.s			; what was clicked: "go", "all", "apply" ...
	Global giZCCleanPageRow.i			; ... its row (0 based)

	; [ZC-PageCode] added 10/12/2026 - the preview's code lines as HTML in the editor's colours ("" = not a code line: the
	; page shows it as it is). A code line is "   123    code" or "     +    code"
	Procedure ZC_CleanPage_Code(iArray.i, sPreview.s)
		Protected iFrom.i = 1, iTo.i, sLine.s, sLeft.s, sCode.s, sHtml.s

		Repeat
			iTo = FindString(sPreview, #LF$, iFrom)

			If iTo = 0
				iTo = Len(sPreview) + 1
			EndIf

			sLine	= Mid(sPreview, iFrom, iTo - iFrom)
			iFrom	= iTo + 1
			sHtml	= ""
			sLeft	= Trim(Left(sLine, 10))

			If EnableColoring And Mid(sLine, 7, 4) = "    " And (sLeft = "+" Or (sLeft <> "" And Str(Val(sLeft)) = sLeft))
				sCode = Mid(sLine, 11)
				ZC_PageCode_Read(sCode)
				sHtml = "<span class='g'>" + sZC_Welcome_Html(Left(sLine, 10)) + "</span>" + sZC_PageCode_Part(sCode, 0, Len(sCode))
			EndIf

			SetJSONString(AddJSONElement(iArray), sHtml)
		Until iFrom > Len(sPreview) + 1

	EndProcedure

	Procedure.s sZC_CleanPage_Html()
		Protected sVars.s, sCode.s, sBack.s

		; [ZC-PageCode] the preview in the editor's colours, on its background
		If EnableColoring
			sBack	= sZC_Welcome_Css(Colors(#COLOR_NormalText)\DisplayValue) + ";background:" + sZC_Welcome_Css(Colors(#COLOR_GlobalBackground)\DisplayValue)
			sCode	= sZC_PageCode_Css() + "pre{color:" + sBack + "}pre .add,pre .ctx{color:inherit}pre .g{color:var(--dim)}"
		EndIf

		If Red(gstZCTheme\lEditorBack) + Green(gstZCTheme\lEditorBack) + Blue(gstZCTheme\lEditorBack) < 384
			sVars = "color-scheme:dark"
		Else
			sVars = "color-scheme:light"
		EndIf

		sVars + ";--back:" + sZC_Welcome_Css(gstZCTheme\lEditorBack) + ";--panel:" + sZC_Welcome_Css(gstZCTheme\lPanel)     +
		        ";--raised:" + sZC_Welcome_Css(gstZCTheme\lRaised) + ";--border:" + sZC_Welcome_Css(gstZCTheme\lBorder)     +
		        ";--text:" + sZC_Welcome_Css(gstZCTheme\lText) + ";--dim:" + sZC_Welcome_Css(gstZCTheme\lTextDim)           +
		        ";--accent:" + sZC_Welcome_Css(gstZCTheme\lAccent) + ";--warning:" + sZC_Welcome_Css(gstZCTheme\lWarning)   +
		        ";--onaccent:" + sZC_Welcome_Css(gstZCTheme\lOnAccent) + ";--error:" + sZC_Welcome_Css(gstZCTheme\lError)

		ProcedureReturn ReplaceString(ReplaceString(ReplaceString(PeekS(?ZC_CleanPage_File, ?ZC_CleanPage_FileEnd - ?ZC_CleanPage_File, #PB_UTF8 | #PB_ByteLength), "%VARS%", sVars), "</body>", sZC_PageKeys_Script() + "</body>"), "</style>", sCode + "</style>")	; [ZC-PageKeys2] + the IDE's shortcuts
	EndProcedure

	; the page, or (bPage = #False) the window's own gadgets
	Procedure ZC_CleanPage_Swap(bPage.b)
		HideGadget(giZCGcInfo,		bPage)
		HideGadget(giZCGcSplit,		bPage)
		HideGadget(giZCGcAll,		bPage)
		HideGadget(giZCGcNone,		bPage)
		HideGadget(giZCGcRefresh,	bPage)
		HideGadget(giZCGcCheck,		bPage)
		HideGadget(giZCGcApply,		bPage)
		HideGadget(giZCGcCancel,	bPage)
	EndProcedure

	Procedure ZC_CleanPage_Later()

		If gbZCCleanPagePosted = #False
			gbZCCleanPagePosted = #True
			PostEvent(#ZC_Event_CleanPage, #WINDOW_Main, 0)
		EndIf

	EndProcedure

	; how it all stands now, sent to the page
	Procedure ZC_CleanPage_Send()
		Protected iJson.i, iTop.i, iText.i, iRows.i, iRow.i, iCan.i, sState.s, sPreview.s

		iJson = CreateJSON(#PB_Any)

		If iJson = 0
			ProcedureReturn
		EndIf

		gbZCCleanPageNew	= #False
		iTop				= SetJSONObject(JSONValue(iJson))
		iRows				= SetJSONArray(AddJSONMember(iTop, "rows"))

		ForEach gstZCGcFix()
			iRow = SetJSONObject(AddJSONElement(iRows))
			SetJSONInteger(AddJSONMember(iRow, "line"),	gstZCGcFix()\iMade + 1)
			SetJSONString(AddJSONMember(iRow, "made"),	gstZCGcFix()\sMade)
			SetJSONString(AddJSONMember(iRow, "what"),	gstZCGcFix()\sWhat)
			SetJSONString(AddJSONMember(iRow, "free"),	gstZCGcFix()\sFree)
			SetJSONString(AddJSONMember(iRow, "where"),	gstZCGcFix()\sWhere)
			SetJSONString(AddJSONMember(iRow, "note"),	gstZCGcFix()\sNote)
			SetJSONBoolean(AddJSONMember(iRow, "at"),	Bool(gstZCGcFix()\iAt >= 0))
			SetJSONBoolean(AddJSONMember(iRow, "on"),	gstZCGcFix()\bTick)

			If gstZCGcFix()\iAt >= 0
				iCan + 1
			EndIf

		Next

		Select giZCGcChk
			Case #ZC_Gc_ChkOk		: sState = "ok"
			Case #ZC_Gc_ChkOldBad	: sState = "old"
			Case #ZC_Gc_ChkBroken	: sState = "bad"
			Default					: sState = "dim"
		EndSelect

		SetJSONInteger(AddJSONMember(iTop, "id"),		giZCCleanPageId)
		SetJSONString(AddJSONMember(iTop, "file"),		gsZCGcFile)
		SetJSONString(AddJSONMember(iTop, "count"),		sZC_TrF("%1 to free, %2 can be written here", Str(ListSize(gstZCGcFix())), Str(iCan)))
		SetJSONString(AddJSONMember(iTop, "warn"),		gsZCGcWarn)
		SetJSONString(AddJSONMember(iTop, "check"),		GetGadgetText(giZCGcCheck))
		SetJSONString(AddJSONMember(iTop, "state"),		sState)
		SetJSONBoolean(AddJSONMember(iTop, "can"),		bZC_Gc_CanWrite())
		sPreview = ReplaceString(ReplaceString(GetGadgetText(giZCGcPreview), #CRLF$, #LF$), #CR$, #LF$)	; [ZC-PageCode] (was in the next line)
		SetJSONString(AddJSONMember(iTop, "preview"),	sPreview)
		ZC_CleanPage_Code(SetJSONArray(AddJSONMember(iTop, "code")), sPreview)	; [ZC-PageCode]

		; the page's words (the buttons': the window's own, in the IDE's language already)

		iText = SetJSONObject(AddJSONMember(iTop, "text"))
		SetJSONString(AddJSONMember(iText, "all"),		GetGadgetText(giZCGcAll))
		SetJSONString(AddJSONMember(iText, "none"),		GetGadgetText(giZCGcNone))
		SetJSONString(AddJSONMember(iText, "refresh"),	GetGadgetText(giZCGcRefresh))
		SetJSONString(AddJSONMember(iText, "cancel"),	GetGadgetText(giZCGcCancel))
		SetJSONString(AddJSONMember(iText, "apply"),	GetGadgetText(giZCGcApply))
		SetJSONString(AddJSONMember(iText, "preview"),	sZC_Tr("Preview"))
		SetJSONString(AddJSONMember(iText, "go"),		sZC_Tr("Go to this line"))
		SetJSONString(AddJSONMember(iText, "nothing"),	sZC_Tr("Nothing ticked - nothing will be written."))
		WebViewExecuteScript(giZCCleanPageWeb, "zcShow(" + ComposeJSON(iJson) + ")")
		FreeJSON(iJson)
	EndProcedure

	; the page called zcClean(action, id, row, tick): done from the event queue (the page waits during this call)
	Procedure ZC_CleanPage_Js(sJson.s)
		Protected iJson.i, iArray.i, sAction.s, iId.i, iRow.i, iTick.i, bGood.b

		If giZCCleanPageWeb = 0
			ProcedureReturn
		EndIf

		iJson = ParseJSON(#PB_Any, sJson)

		If iJson = 0
			ProcedureReturn
		EndIf

		iArray = JSONValue(iJson)

		If JSONType(iArray) = #PB_JSON_Array And JSONArraySize(iArray) = 4

			If JSONType(GetJSONElement(iArray, 0)) = #PB_JSON_String And JSONType(GetJSONElement(iArray, 1)) = #PB_JSON_Number And JSONType(GetJSONElement(iArray, 2)) = #PB_JSON_Number And JSONType(GetJSONElement(iArray, 3)) = #PB_JSON_Number
				sAction	= GetJSONString(GetJSONElement(iArray, 0))
				iId		= GetJSONInteger(GetJSONElement(iArray, 1))
				iRow	= GetJSONInteger(GetJSONElement(iArray, 2))
				iTick	= GetJSONInteger(GetJSONElement(iArray, 3))
				bGood	= #True
			EndIf

		EndIf

		FreeJSON(iJson)

		If bGood = #False
			ProcedureReturn
		EndIf

		Select sAction
			Case "ready"
				gbZCCleanPageReady	= #True
				gbZCCleanPageNew	= #True
				ZC_CleanPage_Later()

			Case "tick"			; into the hidden list; read from there in the event

				If iId = giZCCleanPageId And iRow >= 0 And iRow < CountGadgetItems(giZCGcList)

					If iTick
						SetGadgetItemState(giZCGcList, iRow, #PB_ListIcon_Checked)
					Else
						SetGadgetItemState(giZCGcList, iRow, 0)
					EndIf

					ZC_CleanPage_Later()
				EndIf

			Case "go", "all", "none", "refresh", "apply", "cancel"

				If sAction = "cancel" Or iId = giZCCleanPageId
					gsZCCleanPageDo		= sAction
					giZCCleanPageRow	= iRow
					ZC_CleanPage_Later()
				EndIf

		EndSelect

	EndProcedure

	; BindEvent(#ZC_Event_CleanPage)
	Procedure ZC_CleanPage_Event()
		Protected sDo.s = gsZCCleanPageDo

		gbZCCleanPagePosted	= #False
		gsZCCleanPageDo		= ""

		If giZCCleanPageWeb = 0 Or giZCGcDlg = 0
			ProcedureReturn
		EndIf

		ZC_Gc_ReadTicks()

		Select sDo
			Case "go"		: ZC_Gc_Go(giZCCleanPageRow)
			Case "all"		: ZC_Gc_OnAll()
			Case "none"		: ZC_Gc_OnNone()
			Case "refresh"	: ZC_Gc_OnRefresh()
			Case "apply"	: ZC_Gc_OnApply()		; (may close the window)
			Case "cancel"	: ZC_Gc_OnCancel()
		EndSelect

		If giZCCleanPageWeb And gbZCCleanPageReady And gbZCCleanPageNew
			ZC_CleanPage_Send()
		EndIf

	EndProcedure

	Procedure ZC_CleanPage_Size()

		If giZCCleanPageWeb
			ResizeGadget(giZCCleanPageWeb, 0, 0, WindowWidth(EventWindow()), WindowHeight(EventWindow()))
		EndIf

	EndProcedure

	DataSection
		ZC_CleanPage_File:
		IncludeBinary "ZC_CleanPage.html"
		ZC_CleanPage_FileEnd:
	EndDataSection

CompilerEndIf

; the Garbage Cleaner's window has been made: the page over it (modern look)
Procedure ZC_CleanPage_Open()

	CompilerIf #CompileWindows
		Protected iOldList.i

		If giZCModern = 0 Or giZCCleanPageWeb
			ProcedureReturn
		EndIf

		gbZCCleanPageReady	= #False
		gsZCCleanPageDo		= ""
		ZC_CleanPage_Swap(#True)
		SetWindowColor(giZCGcWin, gstZCTheme\lEditorBack)
		iOldList			= UseGadgetList(WindowID(giZCGcWin))
		giZCCleanPageWeb	= WebViewGadget(#PB_Any, 0, 0, WindowWidth(giZCGcWin), WindowHeight(giZCGcWin))

		If iOldList
			UseGadgetList(iOldList)
		EndIf

		If giZCCleanPageWeb = 0		; no WebView2 on this PC
			SetWindowColor(giZCGcWin, #PB_Default)
			ZC_CleanPage_Swap(#False)
			ProcedureReturn
		EndIf

		If gbZCCleanPageBound = #False
			BindEvent(#ZC_Event_CleanPage, @ZC_CleanPage_Event(), #WINDOW_Main)
			gbZCCleanPageBound = #True
		EndIf

		BindEvent(#PB_Event_SizeWindow, @ZC_CleanPage_Size(), giZCGcWin)
		BindWebViewCallback(giZCCleanPageWeb, "zcClean", @ZC_CleanPage_Js())
		ZC_PageKeys_Bind(giZCCleanPageWeb)	; [ZC-PageKeys2]
		SetGadgetItemText(giZCCleanPageWeb, #PB_WebView_HtmlCode, sZC_CleanPage_Html())
		SetActiveGadget(giZCCleanPageWeb)
	CompilerEndIf

EndProcedure

; something changed (bList = the list was made again): the page shows it in a moment (several calls = once)
Procedure ZC_CleanPage_Changed(bList.b)

	CompilerIf #CompileWindows

		If bList
			giZCCleanPageId + 1
		EndIf

		If giZCCleanPageWeb
			gbZCCleanPageNew = #True
			ZC_CleanPage_Later()
		EndIf

	CompilerEndIf

EndProcedure

; the window is about to go
Procedure ZC_CleanPage_Close()

	CompilerIf #CompileWindows

		If giZCCleanPageWeb
			UnbindEvent(#PB_Event_SizeWindow, @ZC_CleanPage_Size(), giZCGcWin)
			FreeGadget(giZCCleanPageWeb)
			giZCCleanPageWeb	= 0
			gbZCCleanPageReady	= #False
		EndIf

	CompilerEndIf

EndProcedure