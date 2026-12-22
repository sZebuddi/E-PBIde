; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-Welcome] New file - added by Zeb & Claude, 09/12/2026
;  Last updated : 10/12/2026 UK   (version 6: [ZC-PageKeys2] the IDE's shortcuts work in it);  09/12/2026 UK   (version 5 [ZC-ModernWelcome2] headings without a box; the minimap preview hidden when the page opens);  09/12/2026 UK   (version 4 [ZC-ModernWelcome] heading "E-PBIde features" without capitals, "Search the features");  09/12/2026 UK   (version 3 [ZC-ModernWelcome] "What's in E-PBIde" from E-PBIde-Features.md: one plain line per feature, no version notes);  09/12/2026 UK   (version 1 - E-PBIde Modern, Phase 4 step 12: the Welcome page)
;
;  Help > Welcome page, and at start-up when the modern look is on and "Show at start-up" is ticked
;  (giZCWelcomeStart, kept in the Preferences as "ZCWelcome"). A window over the IDE with a WebView:
;    - recent files and projects (click = open), a filter box
;    - New file / Open file... / Open project... / Continue without a file
;    - "E-PBIde features": E-PBIde-Features.md, built in at compile time, with a search box [ZC-ModernWelcome]
;  Colours from the theme table (gstZCTheme, ZC_Theme.pbi), so it is dark or light with the IDE.
;  The page talks back through BindWebViewCallback("zcAction"); the action is done from the event
;  queue (#ZC_Event_Welcome), as the WebView is blocked during its callback. Esc / any choice closes it.
; --------------------------------------------------------------------------------------------

#ZC_Event_Welcome = #PB_Event_FirstCustomValue + 321	; a page action is waiting (gsZCWelcomeAction)

Global giZCWelcomeWin.i			; the window, 0 = not open
Global giZCWelcomeWeb.i			; its WebView
Global NewList gll_ZCWelcomeAction.s()	; actions from the page, done from the event queue

; text made safe for HTML (and for an attribute in double quotes)
Procedure.s sZC_Welcome_Html(sText.s)
	sText = ReplaceString(sText, "&", "&amp;")
	sText = ReplaceString(sText, "<", "&lt;")
	sText = ReplaceString(sText, ">", "&gt;")
	sText = ReplaceString(sText, #DQUOTE$, "&quot;")
	ProcedureReturn sText
EndProcedure

; a theme colour ($BBGGRR) as CSS #RRGGBB
Procedure.s sZC_Welcome_Css(lColour.l)
	ProcedureReturn "#" + RSet(Hex(Red(lColour)), 2, "0") + RSet(Hex(Green(lColour)), 2, "0") + RSet(Hex(Blue(lColour)), 2, "0")
EndProcedure

; one line of the additions file: **bold** and `code` shown as such (already HTML-safe)
Procedure.s sZC_Welcome_Inline(sText.s)
	Protected sOut.s, iPos.i, bBold.i, bCode.i, sChar.s

	For iPos = 1 To Len(sText)
		sChar = Mid(sText, iPos, 1)

		If sChar = "*" And Mid(sText, iPos + 1, 1) = "*"
			bBold = 1 - bBold

			If bBold
				sOut + "<b>"
			Else
				sOut + "</b>"
			EndIf

			iPos + 1
		ElseIf sChar = "`"
			bCode = 1 - bCode

			If bCode
				sOut + "<code>"
			Else
				sOut + "</code>"
			EndIf

		Else
			sOut + sChar
		EndIf

	Next

	If bBold
		sOut + "</b>"
	EndIf

	If bCode
		sOut + "</code>"
	EndIf

	ProcedureReturn sOut
EndProcedure

; the additions list as HTML: a heading for each "## " section, an entry for each "- " line
Procedure.s sZC_Welcome_Additions()
	Protected sAll.s, sLine.s, sOut.s, iLine.i, iCount.i, iTags.i

	sAll	= PeekS(?ZCWelcomeMdStart, ?ZCWelcomeMdEnd - ?ZCWelcomeMdStart, #PB_UTF8 | #PB_ByteLength)
	sAll	= ReplaceString(sAll, #CR$, "")
	iCount	= CountString(sAll, #LF$) + 1
	iTags	= CreateRegularExpression(#PB_Any, " ?\[ZC-[A-Za-z0-9]+\]")	; the [ZC-...] tags left out (they are for us)

	For iLine = 1 To iCount
		sLine = StringField(sAll, iLine, #LF$)

		If iTags
			sLine = ReplaceRegularExpression(iTags, sLine, "")
		EndIf

		If Left(sLine, 3) = "## "
			sOut + "<h3>" + sZC_Welcome_Html(Mid(sLine, 4)) + "</h3>" + #LF$
		ElseIf Left(sLine, 2) = "- "
			sOut + "<div class=" + #DQUOTE$ + "add" + #DQUOTE$ + ">" + sZC_Welcome_Inline(sZC_Welcome_Html(Mid(sLine, 3))) + "</div>" + #LF$
		EndIf

	Next

	If iTags
		FreeRegularExpression(iTags)
	EndIf

	ProcedureReturn sOut
EndProcedure

; the recent files (iFirst = 1) or projects (iFirst = #MAX_RecentFiles + 1) as clickable rows
Procedure.s sZC_Welcome_Recent(iFirst.i, sAction.s)
	Protected iIdx.i, sFile.s, sOut.s

	For iIdx = iFirst To iFirst + #MAX_RecentFiles - 1
		sFile = Trim(RecentFiles(iIdx))

		If sFile <> ""
			sOut + "<div class=" + #DQUOTE$ + "item" + #DQUOTE$ + " data-a=" + #DQUOTE$ + sAction + #DQUOTE$ + " data-p=" + #DQUOTE$ + sZC_Welcome_Html(sFile) + #DQUOTE$ + ">" +
			       "<span class=" + #DQUOTE$ + "name" + #DQUOTE$ + ">" + sZC_Welcome_Html(GetFilePart(sFile)) + "</span>" +
			       "<span class=" + #DQUOTE$ + "path" + #DQUOTE$ + ">" + sZC_Welcome_Html(GetPathPart(sFile)) + "</span></div>" + #LF$
		EndIf

	Next

	If sOut = ""
		sOut = "<div class=" + #DQUOTE$ + "none" + #DQUOTE$ + ">" + sZC_Welcome_Html(sZC_Tr("None yet")) + "</div>"
	EndIf

	ProcedureReturn sOut
EndProcedure

; the whole page
Procedure.s sZC_Welcome_Page()
	Protected sCss.s, sJs.s, sBody.s, sQ.s = #DQUOTE$, sChecked.s

	If giZCWelcomeStart
		sChecked = " checked"
	EndIf

	sCss = ":root{--back:" + sZC_Welcome_Css(gstZCTheme\lEditorBack) + ";--panel:" + sZC_Welcome_Css(gstZCTheme\lPanel) +
	       ";--raised:" + sZC_Welcome_Css(gstZCTheme\lRaised) + ";--border:" + sZC_Welcome_Css(gstZCTheme\lBorder) +
	       ";--text:" + sZC_Welcome_Css(gstZCTheme\lText) + ";--dim:" + sZC_Welcome_Css(gstZCTheme\lTextDim) +
	       ";--accent:" + sZC_Welcome_Css(gstZCTheme\lAccent) + ";--onaccent:" + sZC_Welcome_Css(gstZCTheme\lOnAccent) + "}" +
	       "*{box-sizing:border-box}html,body{margin:0;height:100%;background:var(--back);color:var(--text);" +
	       "font:14px 'Segoe UI Variable','Segoe UI',system-ui,sans-serif;overflow:hidden}" +
	       ".top{height:4px;background:var(--accent)}" +
	       "header{padding:18px 26px 8px}header h1{margin:0;font-size:26px;font-weight:600}header .ver{color:var(--dim);margin-top:2px}" +
	       ".cols{display:flex;gap:22px;padding:8px 26px 0;height:calc(100% - 140px)}" +
	       ".col{display:flex;flex-direction:column;min-height:0}.left{flex:1.1}.right{flex:1.4}" +
	       "h2{font-size:13px;text-transform:uppercase;letter-spacing:.06em;color:var(--dim);margin:12px 0 8px;font-weight:600}" +
	       "h2.keep{text-transform:none;letter-spacing:0;font-size:14px}" +	; [ZC-ModernWelcome] the name as it is written
	       "h2,h3{background:transparent;user-select:none;cursor:default}" +	; [ZC-ModernWelcome2] headings: no box behind them, not picked up by a selection
	       "h3{font-size:14px;margin:14px 0 4px;color:var(--accent)}" +
	       "input[type=text]{width:100%;padding:7px 10px;border:1px solid var(--border);border-radius:6px;background:var(--panel);color:var(--text);font:inherit;outline:none}" +
	       "input[type=text]:focus{border-color:var(--accent)}" +
	       ".list{overflow:auto;flex:1;margin-top:8px;border:1px solid var(--border);border-radius:8px;background:var(--panel);padding:4px}" +
	       ".item{padding:6px 10px;border-radius:6px;cursor:pointer;display:flex;flex-direction:column}" +
	       ".item:hover{background:var(--raised)}.name{font-weight:600}.path{color:var(--dim);font-size:12px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}" +
	       ".none{color:var(--dim);padding:6px 10px}" +
	       ".btns{display:flex;flex-wrap:wrap;gap:8px}" +
	       "button{font:inherit;padding:7px 14px;border-radius:6px;border:1px solid var(--border);background:var(--raised);color:var(--text);cursor:pointer}" +
	       "button:hover{border-color:var(--accent)}button.main{background:var(--accent);border-color:var(--accent);color:var(--onaccent)}" +
	       ".add{padding:4px 8px;border-radius:6px;color:var(--dim);font-size:13px}.add b{color:var(--text)}.add:hover{background:var(--raised)}" +
	       "code{font-family:'JetBrains Mono','Cascadia Code',Consolas,monospace;font-size:12px}" +
	       "footer{position:fixed;bottom:0;left:0;right:0;padding:10px 26px;color:var(--dim);display:flex;justify-content:space-between;border-top:1px solid var(--border);background:var(--panel)}" +
	       "label{cursor:pointer}.hidden{display:none}"

	sJs = "function act(s){zcAction(s)}" +
	      "document.addEventListener('click',function(e){var t=e.target.closest('.item');if(t){act(t.dataset.a+'|'+t.dataset.p)}});" +
	      "document.addEventListener('keydown',function(e){if(e.key==='Escape'){act('close|')}});" +
	      "function filt(box,sel){var q=box.value.toLowerCase();document.querySelectorAll(sel).forEach(function(d){d.classList.toggle('hidden',q!==''&&d.textContent.toLowerCase().indexOf(q)<0)})}" +
	      "window.onload=function(){document.getElementById('rf').focus()}"

	sBody = "<div class=" + sQ + "top" + sQ + "></div>" +
	        "<header><h1>E-PBIde</h1><div class=" + sQ + "ver" + sQ + ">" + sZC_Welcome_Html(sZC_Tr("Welcome") + "  -  E-PBIde " + #ZC_EPBIdeVersion$ + "  -  build " + FormatDate("%dd/%mm/%yyyy", #PB_Compiler_Date)) + "</div></header>" +
	        "<div class=" + sQ + "cols" + sQ + ">" +
	        "<div class=" + sQ + "col left" + sQ + ">" +
	        "<div class=" + sQ + "btns" + sQ + ">" +
	        "<button class=" + sQ + "main" + sQ + " onclick=" + sQ + "act('new|')" + sQ + ">" + sZC_Welcome_Html(sZC_Tr("New file")) + "</button>" +
	        "<button onclick=" + sQ + "act('openfile|')" + sQ + ">" + sZC_Welcome_Html(sZC_Tr("Open file...")) + "</button>" +
	        "<button onclick=" + sQ + "act('openproject|')" + sQ + ">" + sZC_Welcome_Html(sZC_Tr("Open project...")) + "</button>" +
	        "<button onclick=" + sQ + "act('close|')" + sQ + ">" + sZC_Welcome_Html(sZC_Tr("Continue without a file")) + "</button>" +
	        "</div>" +
	        "<h2>" + sZC_Welcome_Html(sZC_Tr("Recent")) + "</h2>" +
	        "<input type=" + sQ + "text" + sQ + " id=" + sQ + "rf" + sQ + " placeholder=" + sQ + sZC_Welcome_Html(sZC_Tr("Filter recent files")) + sQ + " oninput=" + sQ + "filt(this,'.recent .item')" + sQ + ">" +
	        "<div class=" + sQ + "list recent" + sQ + ">" +
	        "<h3>" + sZC_Welcome_Html(sZC_Tr("Files")) + "</h3>" + sZC_Welcome_Recent(1, "open") +
	        "<h3>" + sZC_Welcome_Html(sZC_Tr("Projects")) + "</h3>" + sZC_Welcome_Recent(#MAX_RecentFiles + 1, "project") +
	        "</div></div>" +
	        "<div class=" + sQ + "col right" + sQ + ">" +
	        "<h2 class=" + sQ + "keep" + sQ + ">" + sZC_Welcome_Html(sZC_Tr("E-PBIde features")) + "</h2>" +	; [ZC-ModernWelcome] was "What's in E-PBIde"; no capitals (they made it E-PBIDE)
	        "<input type=" + sQ + "text" + sQ + " placeholder=" + sQ + sZC_Welcome_Html(sZC_Tr("Search the features")) + sQ + " oninput=" + sQ + "filt(this,'.adds .add')" + sQ + ">" +
	        "<div class=" + sQ + "list adds" + sQ + ">" + sZC_Welcome_Additions() + "</div>" +
	        "</div></div>" +
	        "<footer><label><input type=" + sQ + "checkbox" + sQ + sChecked + " onchange=" + sQ + "act('startup|'+(this.checked?1:0))" + sQ + "> " + sZC_Welcome_Html(sZC_Tr("Show at start-up")) + "</label>" +
	        "<span>Esc " + sZC_Welcome_Html(sZC_Tr("closes this page")) + "  -  Zeb &amp; Claude</span></footer>"

	CompilerIf #CompileWindows
		sBody + sZC_PageKeys_Script()	; [ZC-PageKeys2] + the IDE's shortcuts
	CompilerEndIf

	ProcedureReturn "<!DOCTYPE html><html><head><meta charset=" + sQ + "utf-8" + sQ + "><style>" + sCss + "</style><script>" + sJs + "</script></head><body>" + sBody + "</body></html>"
EndProcedure

Procedure ZC_Welcome_Close()

	If giZCWelcomeWin And IsWindow(giZCWelcomeWin)
		CloseWindow(giZCWelcomeWin)
	EndIf

	giZCWelcomeWin = 0
	giZCWelcomeWeb = 0
	ClearList(gll_ZCWelcomeAction())
EndProcedure

; the page called zcAction("what|value"): kept, done from the event queue (the page waits during this call)
Procedure ZC_Welcome_Js(sJson.s)
	Protected iJson.i, sAction.s

	iJson = ParseJSON(#PB_Any, sJson)

	If iJson

		If JSONType(JSONValue(iJson)) = #PB_JSON_Array And JSONArraySize(JSONValue(iJson)) > 0
			sAction = GetJSONString(GetJSONElement(JSONValue(iJson), 0))
		EndIf

		FreeJSON(iJson)
	EndIf

	If sAction <> "" And giZCWelcomeWin
		LastElement(gll_ZCWelcomeAction())
		AddElement(gll_ZCWelcomeAction())
		gll_ZCWelcomeAction() = sAction
		PostEvent(#ZC_Event_Welcome, giZCWelcomeWin, 0)
	EndIf

EndProcedure

; the page's actions done
Procedure ZC_Welcome_Do()
	Protected sAction.s, sWhat.s, sValue.s

	While giZCWelcomeWin And FirstElement(gll_ZCWelcomeAction())
		sAction = gll_ZCWelcomeAction()
		DeleteElement(gll_ZCWelcomeAction())
		sWhat	= StringField(sAction, 1, "|")
		sValue	= Mid(sAction, Len(sWhat) + 2)

		Select sWhat

			Case "startup"							; the tick box: kept, the page stays open
				giZCWelcomeStart = Val(sValue)

			Case "close"
				ZC_Welcome_Close()

			Case "open"
				ZC_Welcome_Close()
				LoadSourceFile(sValue)

			Case "project"
				ZC_Welcome_Close()
				LoadProject(sValue)

			Case "new"
				ZC_Welcome_Close()
				PostEvent(#PB_Event_Menu, #WINDOW_Main, #MENU_New)

			Case "openfile"
				ZC_Welcome_Close()
				PostEvent(#PB_Event_Menu, #WINDOW_Main, #MENU_Open)

			Case "openproject"
				ZC_Welcome_Close()
				PostEvent(#PB_Event_Menu, #WINDOW_Main, #MENU_OpenProject)

		EndSelect

	Wend

EndProcedure

Procedure ZC_Welcome_Event()

	Select Event()

		Case #ZC_Event_Welcome
			ZC_Welcome_Do()

		Case #PB_Event_CloseWindow
			ZC_Welcome_Close()

		Case #PB_Event_SizeWindow

			If giZCWelcomeWeb And IsGadget(giZCWelcomeWeb)
				ResizeGadget(giZCWelcomeWeb, 0, 0, WindowWidth(giZCWelcomeWin), WindowHeight(giZCWelcomeWin))
			EndIf

	EndSelect

EndProcedure

; Help > Welcome page (and the start-up)
Procedure ZC_WelcomeOpen()
	Protected iW.i = 960, iH.i = 640, iX.i, iY.i

	If giZCWelcomeWin And IsWindow(giZCWelcomeWin)
		SetActiveWindow(giZCWelcomeWin)
		ProcedureReturn
	EndIf

	CompilerIf #ZC_Minimap
		ZC_MapPeekHide()	; [ZC-ModernWelcome2] the minimap's hover preview ("minimap v..") would stay up behind the page
	CompilerEndIf

	iX = WindowX(#WINDOW_Main) + (WindowWidth(#WINDOW_Main) - iW) / 2
	iY = WindowY(#WINDOW_Main) + (WindowHeight(#WINDOW_Main) - iH) / 3
	giZCWelcomeWin = OpenWindow(#PB_Any, iX, iY, iW, iH, sZC_Tr("Welcome") + "  -  E-PBIde  (welcome page v" + #ZC_Ver_Welcome$ + ")", #PB_Window_SystemMenu | #PB_Window_SizeGadget | #PB_Window_Invisible, WindowID(#WINDOW_Main))

	If giZCWelcomeWin = 0
		ProcedureReturn
	EndIf

	giZCWelcomeWeb = WebViewGadget(#PB_Any, 0, 0, iW, iH)

	If giZCWelcomeWeb = 0									; no WebView2 on this PC: nothing to show
		CloseWindow(giZCWelcomeWin)
		giZCWelcomeWin = 0
		ChangeStatus(sZC_Tr("The Welcome page needs the WebView2 runtime"), 4000)
		ProcedureReturn
	EndIf

	BindWebViewCallback(giZCWelcomeWeb, "zcAction", @ZC_Welcome_Js())

	CompilerIf #CompileWindows
		ZC_PageKeys_Bind(giZCWelcomeWeb)	; [ZC-PageKeys2]
	CompilerEndIf

	SetGadgetItemText(giZCWelcomeWeb, #PB_WebView_HtmlCode, sZC_Welcome_Page())
	BindEvent(#ZC_Event_Welcome,		@ZC_Welcome_Event(), giZCWelcomeWin)
	BindEvent(#PB_Event_CloseWindow,	@ZC_Welcome_Event(), giZCWelcomeWin)
	BindEvent(#PB_Event_SizeWindow,		@ZC_Welcome_Event(), giZCWelcomeWin)
	HideWindow(giZCWelcomeWin, #False)
	SetActiveGadget(giZCWelcomeWeb)
EndProcedure

; PureBasic.pb, before the main loop: shown at start-up when the modern look is on and it is wanted
Procedure ZC_WelcomeStartup()

	If giZCModern And giZCWelcomeStart
		ZC_WelcomeOpen()
	EndIf

EndProcedure

DataSection
	ZCWelcomeMdStart:
	IncludeBinary "../E-PBIde-Features.md"	; [ZC-ModernWelcome] changed: one plain line per feature (was E-PBIde-Additions.md, the version history)
	ZCWelcomeMdEnd:
EndDataSection
