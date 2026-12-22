; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-ModernOpts] New file - added by Zeb & Claude, 10/12/2026
;  Last updated : 10/12/2026 UK   (version 1)
;  In the modern look an options window (Format Code's, the Code Styler's) is a web page (ZC_OptPage.html, built in).
;    - the page is made from the window's own dialog XML: each <frame> a card, each <checkbox>, <option>, <spin> and
;      <string> its modern twin, the <button>s along the bottom - so a new option in the XML is on the page by itself
;    - the window's own gadgets are still there, hidden: OK puts the page's answers in them and then "presses" their
;      OK button, so the window's own code works exactly as before
;    - modern look off, or no WebView2 on the PC: the gadgets, as before
;  Windows only; on other systems the procedures do nothing. One such window at a time (they wait for an answer).
; --------------------------------------------------------------------------------------------

CompilerIf #CompileWindows

	#ZC_Event_OptPage = #PB_Event_FirstCustomValue + 327	; the page is loaded and waits for the values

	Global giZCOptPageWeb.i						; the WebView, 0 = none
	Global giZCOptPageDlg.i						; the window's dialog
	Global giZCOptPageTall.i					; how tall the page would like the window to be, 0 = fine as it is
	Global gbZCOptPageReady.b					; the page is loaded
	Global gsZCOptPageFoot.s					; the HTML of its buttons (while the page is made)
	Global NewMap gmp_ZCOptGadget.i()			; the gadgets on the page: XML name -> gadget
	Global NewMap gmp_ZCOptKind.s()				; ... -> "check", "option", "spin", "string"
	Global NewMap gmp_ZCOptButton.i()			; "ok", "cancel", "defaults" -> gadget
	Global NewList gll_ZCOptHidden.i()			; the window's own gadgets hidden behind the page (handles)

	; a text as HTML: what comes after two spaces and a bracket is dimmed ("Tidy up  (f(a, b))")
	Procedure.s sZC_OptPage_Text(sText.s)
		Protected iAt.i = FindString(sText, "  (")

		If iAt
			ProcedureReturn sZC_Welcome_Html(Left(sText, iAt - 1)) + " <i>" + sZC_Welcome_Html(Mid(sText, iAt + 2)) + "</i>"
		EndIf

		ProcedureReturn sZC_Welcome_Html(sText)
	EndProcedure

	; the HTML of a node of the window's XML and what is in it
	Procedure.s sZC_OptPage_Node(*Node, sHead.s = "")
		Protected *Child, sKids.s, sTag.s = GetXMLNodeName(*Node), sName.s = GetXMLAttribute(*Node, "name"), sText.s = GetXMLAttribute(*Node, "text")
		Protected sHtml.s, sId.s, iGadget.i, bButtons.b, sDo.s

		Select sTag
			Case "checkbox", "option", "spin", "string", "button"

				If sName = ""
					ProcedureReturn ""
				EndIf

				iGadget = DialogGadget(giZCOptPageDlg, sName)

				If IsGadget(iGadget) = 0
					ProcedureReturn ""
				EndIf

				sId = " data-g='" + sZC_Welcome_Html(sName) + "'"

		EndSelect

		Select sTag
			Case "checkbox", "option"
				gmp_ZCOptGadget(sName)	= iGadget
				gmp_ZCOptKind(sName)	= Left(sTag, 5)
				sHtml					= "<label class='c"

				If Left(sText, 2) = "  "		; "     ... but a Case ...": belongs to the one above
					sHtml + " sub"
					sText = Trim(sText)

					If Left(sText, 4) = "... "
						sText = UCase(Mid(sText, 5, 1)) + Mid(sText, 6)
					EndIf

				EndIf

				If sTag = "option"
					sHtml + "'><input type='radio' name='o'"
				Else
					sHtml + "'><input type='checkbox'"
				EndIf

				ProcedureReturn sHtml + sId + "><span>" + sZC_OptPage_Text(sText) + "</span></label>"

			Case "spin"
				gmp_ZCOptGadget(sName)	= iGadget
				gmp_ZCOptKind(sName)	= "spin"
				ProcedureReturn "<span class='num'><button tabindex='-1'>&minus;</button><input inputmode='numeric'" + sId + " data-min='" + Str(Val(GetXMLAttribute(*Node, "min"))) + "' data-max='" + Str(Val(GetXMLAttribute(*Node, "max"))) + "'><button tabindex='-1'>+</button></span>"

			Case "string"
				gmp_ZCOptGadget(sName)	= iGadget
				gmp_ZCOptKind(sName)	= "string"
				ProcedureReturn "<input class='str' spellcheck='false'" + sId + ">"

			Case "button"
				If Right(LCase(sName), 2) = "ok"
					sDo = "ok"
				ElseIf Right(LCase(sName), 6) = "cancel"
					sDo = "cancel"
				Else
					sDo = "defaults"
				EndIf

				gmp_ZCOptButton(sDo)	= iGadget
				gsZCOptPageFoot			+ "<button id='" + sDo + "'>" + sZC_Welcome_Html(GetGadgetText(iGadget)) + "</button>"
				ProcedureReturn ""

			Case "text"

				If GetXMLNodeName(ParentXMLNode(*Node)) = "gridbox"

					If sHead <> "" And Left(sText, Len(sHead)) = sHead		; the card's heading again
						sText = ""
					EndIf

					ProcedureReturn "<span class='th'>" + sZC_Welcome_Html(sText) + "</span>"
				EndIf

				ProcedureReturn "<p>" + sZC_Welcome_Html(sText) + "</p>"

			Case "empty"
				ProcedureReturn "<span></span>"

		EndSelect

		If sTag = "frame"
			sHead = sText
		EndIf

		*Child = ChildXMLNode(*Node)

		While *Child

			If XMLNodeType(*Child) = #PB_XML_Normal
				sKids + sZC_OptPage_Node(*Child, sHead)

				If GetXMLNodeName(*Child) = "button"
					bButtons = #True
				EndIf

			EndIf

			*Child = NextXMLNode(*Child)
		Wend

		Select sTag
			Case "frame"
				ProcedureReturn "<section><h2>" + sZC_OptPage_Text(sText) + "</h2>" + sKids + "</section>"

			Case "gridbox"
				ProcedureReturn "<div class='grid g" + Str(Val(GetXMLAttribute(*Node, "columns"))) + "'>" + sKids + "</div>"

			Case "hbox"

				If bButtons
					ProcedureReturn ""
				ElseIf GetXMLAttribute(*Node, "expand") = "equal"
					ProcedureReturn "<div class='cols'>" + sKids + "</div>"
				EndIf

				ProcedureReturn "<div class='row'>" + sKids + "</div>"

			Case "vbox"
				ProcedureReturn "<div class='col'>" + sKids + "</div>"

		EndSelect

		ProcedureReturn sKids
	EndProcedure

	; the whole page for the window sWindow of the XML ("" = it isn't in it)
	Procedure.s sZC_OptPage_Html(iXml.i, sWindow.s)
		Protected *Node, sVars.s, sBody.s

		*Node = ChildXMLNode(MainXMLNode(iXml))

		While *Node

			If XMLNodeType(*Node) = #PB_XML_Normal And GetXMLNodeName(*Node) = "window" And GetXMLAttribute(*Node, "name") = sWindow
				Break
			EndIf

			*Node = NextXMLNode(*Node)
		Wend

		If *Node = 0
			ProcedureReturn ""
		EndIf

		gsZCOptPageFoot	= ""
		sBody			= sZC_OptPage_Node(*Node)

		If gmp_ZCOptButton("ok") = 0 Or gmp_ZCOptButton("cancel") = 0
			ProcedureReturn ""
		EndIf

		If Red(gstZCTheme\lEditorBack) + Green(gstZCTheme\lEditorBack) + Blue(gstZCTheme\lEditorBack) < 384
			sVars = "color-scheme:dark"
		Else
			sVars = "color-scheme:light"
		EndIf

		sVars + ";--back:" + sZC_Welcome_Css(gstZCTheme\lEditorBack) + ";--panel:" + sZC_Welcome_Css(gstZCTheme\lPanel)	+
		        ";--raised:" + sZC_Welcome_Css(gstZCTheme\lRaised) + ";--border:" + sZC_Welcome_Css(gstZCTheme\lBorder)	+
		        ";--text:" + sZC_Welcome_Css(gstZCTheme\lText) + ";--dim:" + sZC_Welcome_Css(gstZCTheme\lTextDim)		+
		        ";--accent:" + sZC_Welcome_Css(gstZCTheme\lAccent) + ";--onaccent:" + sZC_Welcome_Css(gstZCTheme\lOnAccent)

		ProcedureReturn ReplaceString(ReplaceString(ReplaceString(PeekS(?ZC_OptPage_File, ?ZC_OptPage_FileEnd - ?ZC_OptPage_File, #PB_UTF8 | #PB_ByteLength), "%VARS%", sVars), "%FOOT%", gsZCOptPageFoot), "%BODY%", sBody)
	EndProcedure

	; the values in the window's gadgets sent to the page
	Procedure ZC_OptPage_Send()
		Protected iJson.i, iTop.i, iGadget.i

		If giZCOptPageWeb = 0 Or gbZCOptPageReady = #False
			ProcedureReturn
		EndIf

		iJson = CreateJSON(#PB_Any)

		If iJson = 0
			ProcedureReturn
		EndIf

		iTop = SetJSONObject(JSONValue(iJson))

		ForEach gmp_ZCOptGadget()
			iGadget = gmp_ZCOptGadget()

			Select gmp_ZCOptKind(MapKey(gmp_ZCOptGadget()))
				Case "check", "optio"
					SetJSONBoolean(AddJSONMember(iTop, MapKey(gmp_ZCOptGadget())), Bool(GetGadgetState(iGadget)))

				Default
					SetJSONString(AddJSONMember(iTop, MapKey(gmp_ZCOptGadget())), GetGadgetText(iGadget))
			EndSelect

		Next

		WebViewExecuteScript(giZCOptPageWeb, "zcSet(" + ComposeJSON(iJson) + ")")
		FreeJSON(iJson)
	EndProcedure

	; the page's answers put in the window's gadgets
	Procedure ZC_OptPage_Take(sValues.s)
		Protected iJson.i, iTop.i, iValue.i, iGadget.i

		iJson = ParseJSON(#PB_Any, sValues)

		If iJson = 0
			ProcedureReturn
		EndIf

		iTop = JSONValue(iJson)

		If JSONType(iTop) = #PB_JSON_Object

			ForEach gmp_ZCOptGadget()
				iGadget	= gmp_ZCOptGadget()
				iValue	= GetJSONMember(iTop, MapKey(gmp_ZCOptGadget()))

				If iValue = 0
					Continue
				EndIf

				Select gmp_ZCOptKind(MapKey(gmp_ZCOptGadget()))
					Case "check"

						If JSONType(iValue) = #PB_JSON_Boolean
							SetGadgetState(iGadget, GetJSONBoolean(iValue))
						EndIf

					Case "optio"		; the chosen one only: the others of its group go off by themselves

						If JSONType(iValue) = #PB_JSON_Boolean And GetJSONBoolean(iValue)
							SetGadgetState(iGadget, #True)
						EndIf

					Case "spin"

						If JSONType(iValue) = #PB_JSON_String
							SetGadgetState(iGadget, Val(GetJSONString(iValue)))
							SetGadgetText(iGadget, Str(Val(GetJSONString(iValue))))
						EndIf

					Default

						If JSONType(iValue) = #PB_JSON_String
							SetGadgetText(iGadget, GetJSONString(iValue))
						EndIf

				EndSelect

			Next

		EndIf

		FreeJSON(iJson)
	EndProcedure

	; the page called zcOpt(action, values): the rest is done from the event queue (the page waits during this call)
	Procedure ZC_OptPage_Js(sJson.s)
		Protected iJson.i, iArray.i, sDo.s, sValues.s

		If giZCOptPageWeb = 0
			ProcedureReturn
		EndIf

		iJson = ParseJSON(#PB_Any, sJson)

		If iJson = 0
			ProcedureReturn
		EndIf

		iArray = JSONValue(iJson)

		If JSONType(iArray) = #PB_JSON_Array And JSONArraySize(iArray) = 2

			If JSONType(GetJSONElement(iArray, 0)) = #PB_JSON_String And JSONType(GetJSONElement(iArray, 1)) = #PB_JSON_String
				sDo		= GetJSONString(GetJSONElement(iArray, 0))
				sValues	= GetJSONString(GetJSONElement(iArray, 1))
			EndIf

		EndIf

		FreeJSON(iJson)

		If sDo = "ready"
			gbZCOptPageReady	= #True
			giZCOptPageTall		= Val(sValues)
			PostEvent(#ZC_Event_OptPage, DialogWindow(giZCOptPageDlg), 0)
		ElseIf sDo <> "" And FindMapElement(gmp_ZCOptButton(), sDo)

			If sDo = "ok"
				ZC_OptPage_Take(sValues)
			EndIf

			PostEvent(#PB_Event_Gadget, DialogWindow(giZCOptPageDlg), gmp_ZCOptButton())
		EndIf

	EndProcedure

	; the window made tall enough for the whole page (never taller than the screen), its middle where it was
	Procedure ZC_OptPage_Tall()
		Protected iWin.i = DialogWindow(giZCOptPageDlg), iTall.i = giZCOptPageTall, iTop.i, iHigh.i, iMost.i
		Protected stOld.RECT, stNew.RECT, stScreen.MONITORINFO

		giZCOptPageTall		= 0
		stScreen\cbSize		= SizeOf(MONITORINFO)

		If iTall <= WindowHeight(iWin) Or GetMonitorInfo_(MonitorFromWindow_(WindowID(iWin), #MONITOR_DEFAULTTONEAREST), @stScreen) = 0
			ProcedureReturn
		EndIf

		iMost = DesktopUnscaledY(stScreen\rcWork\bottom - stScreen\rcWork\top) - 50		; (50: the title bar)

		If iTall > iMost
			iTall = iMost
		EndIf

		If iTall <= WindowHeight(iWin)
			ProcedureReturn
		EndIf

		GetWindowRect_(WindowID(iWin), @stOld)
		ResizeWindow(iWin, #PB_Ignore, #PB_Ignore, #PB_Ignore, iTall)
		GetWindowRect_(WindowID(iWin), @stNew)
		iHigh	= stNew\bottom - stNew\top
		iTop	= stOld\top - (iHigh - (stOld\bottom - stOld\top)) / 2

		If iTop + iHigh > stScreen\rcWork\bottom
			iTop = stScreen\rcWork\bottom - iHigh
		EndIf

		If iTop < stScreen\rcWork\top
			iTop = stScreen\rcWork\top
		EndIf

		SetWindowPos_(WindowID(iWin), 0, stNew\left, iTop, 0, 0, #SWP_NOSIZE | #SWP_NOZORDER | #SWP_NOACTIVATE)
	EndProcedure

	Procedure ZC_OptPage_Event()

		Select Event()
			Case #ZC_Event_OptPage
				ZC_OptPage_Tall()
				ZC_OptPage_Send()

				If giZCOptPageWeb
					SetActiveGadget(giZCOptPageWeb)		; the keyboard in it (Esc, Tab): it only takes it once it is loaded
				EndIf


			Case #PB_Event_SizeWindow

				If giZCOptPageWeb
					ResizeGadget(giZCOptPageWeb, 0, 0, WindowWidth(EventWindow()), WindowHeight(EventWindow()))
				EndIf

		EndSelect

	EndProcedure

	; the window's own gadgets back (no page after all)
	Procedure ZC_OptPage_Unhide()

		ForEach gll_ZCOptHidden()
			ShowWindow_(gll_ZCOptHidden(), #SW_SHOWNA)
		Next

		ClearList(gll_ZCOptHidden())
	EndProcedure

	DataSection
		ZC_OptPage_File:
		IncludeBinary "ZC_OptPage.html"
		ZC_OptPage_FileEnd:
	EndDataSection

CompilerEndIf

; an options window's gadgets have been filled: the page over them (made the first time), with the same values.
; iXml / sWindow = the dialog XML and the window's name in it
Procedure ZC_OptPage_Fill(iDlg.i, iXml.i, sWindow.s)

	CompilerIf #CompileWindows
		Protected iWin.i, iOldList.i, sHtml.s, iChild.i

		If giZCModern = 0
			ProcedureReturn
		EndIf

		If giZCOptPageWeb

			If giZCOptPageDlg = iDlg		; filled again (Defaults)
				ZC_OptPage_Send()
			EndIf

			ProcedureReturn
		EndIf

		ClearMap(gmp_ZCOptGadget())
		ClearMap(gmp_ZCOptKind())
		ClearMap(gmp_ZCOptButton())
		ClearList(gll_ZCOptHidden())
		giZCOptPageDlg		= iDlg
		gbZCOptPageReady	= #False
		sHtml				= sZC_OptPage_Html(iXml, sWindow)

		If sHtml = ""
			ProcedureReturn
		EndIf

		iWin	= DialogWindow(iDlg)
		iChild	= GetWindow_(WindowID(iWin), #GW_CHILD)

		While iChild

			If IsWindowVisible_(iChild)
				AddElement(gll_ZCOptHidden())
				gll_ZCOptHidden() = iChild
			EndIf

			iChild = GetWindow_(iChild, #GW_HWNDNEXT)
		Wend

		ForEach gll_ZCOptHidden()
			ShowWindow_(gll_ZCOptHidden(), #SW_HIDE)
		Next

		iOldList		= UseGadgetList(WindowID(iWin))
		giZCOptPageWeb	= WebViewGadget(#PB_Any, 0, 0, WindowWidth(iWin), WindowHeight(iWin))

		If iOldList
			UseGadgetList(iOldList)
		EndIf

		If giZCOptPageWeb = 0		; no WebView2 on this PC
			ZC_OptPage_Unhide()
			ProcedureReturn
		EndIf

		SetWindowColor(iWin, gstZCTheme\lEditorBack)
		BindEvent(#ZC_Event_OptPage, @ZC_OptPage_Event(), iWin)
		BindEvent(#PB_Event_SizeWindow, @ZC_OptPage_Event(), iWin)
		BindWebViewCallback(giZCOptPageWeb, "zcOpt", @ZC_OptPage_Js())
		SetGadgetItemText(giZCOptPageWeb, #PB_WebView_HtmlCode, sHtml)
		SetActiveGadget(giZCOptPageWeb)
	CompilerEndIf

EndProcedure

; the window is about to go (its gadgets with it)
Procedure ZC_OptPage_Close(iDlg.i)

	CompilerIf #CompileWindows

		If giZCOptPageWeb And giZCOptPageDlg = iDlg
			UnbindEvent(#ZC_Event_OptPage, @ZC_OptPage_Event(), DialogWindow(iDlg))
			UnbindEvent(#PB_Event_SizeWindow, @ZC_OptPage_Event(), DialogWindow(iDlg))
			FreeGadget(giZCOptPageWeb)
			giZCOptPageWeb		= 0
			giZCOptPageDlg		= 0
			gbZCOptPageReady	= #False
			gsZCOptPageFoot		= ""
			ClearMap(gmp_ZCOptGadget())
			ClearMap(gmp_ZCOptKind())
			ClearMap(gmp_ZCOptButton())
			ClearList(gll_ZCOptHidden())
		EndIf

	CompilerEndIf

EndProcedure