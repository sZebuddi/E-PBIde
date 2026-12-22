; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-ModernFind] New file - added by Zeb & Claude, 10/12/2026
;  Last updated : 10/12/2026 UK   ([ZC-PageCode] the code in the editor's colours);  10/12/2026 UK   ([ZC-PageKeys] the IDE's shortcuts work after a click in the page);  10/12/2026 UK   (version 2 [ZC-FindPageFix] making the tab left PureBasic's gadget list on it: the next UseGadgetList(), e.g. the minimap's preview, crashed the IDE);  10/12/2026 UK   (version 1 - E-PBIde Modern, Phase 4 step 12: the Find results page)
;
;  Find All in the modern look: a "Find results" tab beside Log | Linter | Console | References, with a
;  WebView page in it. The matches by file (click a file's line to fold it), the found text highlighted,
;  a filter box. Click a line (or Up / Down + Enter) = go there. Esc = back to the editor.
;    - the Log tab still gets its rows, as before
;    - modern look off, or no WebView2 on the PC: the Log tab is shown, as before
;    - the tab is made at the first Find All
;  Colours from the theme table (gstZCTheme), as the Welcome page. Uses ZC_Welcome.pb and ZC_Navigate.pb.
;  Windows only; on other systems bZC_FindPage_Show() just says no.
; --------------------------------------------------------------------------------------------

CompilerIf #CompileWindows And #ZC_LogTabs And #ZC_Navigate

	#ZC_Event_FindPage	= #PB_Event_FirstCustomValue + 323	; a line was clicked (EventData() = the search's number * #ZC_FindPage_Step + its row)
	#ZC_FindPage_Step	= 100000
	#ZC_FindPage_Rows	= 3000								; the page takes this many lines at most ...
	#ZC_FindPage_Chars	= 900000							; ... and this much HTML (a WebView takes 2 MB at most)
	#ZC_FindPage_Wide	= 400								; characters of a line shown

	Structure ZC_FindPageRow
		sFile.s					; "" = a source never saved yet
		*Source.SourceFile		; that source (only used when sFile is "")
		iLine.i					; 0 based
		iCol.i					; the first match: column and length in characters
		iLen.i
		sCode.s					; the line as shown
		sMarks.s				; its matches: "start,length;" in characters of sCode
	EndStructure

	Global NewList gll_ZCFindPage.ZC_FindPageRow()	; the lines of the last Find All
	Global giZCFindPageWeb.i						; the WebView, 0 = not made yet
	Global giZCFindPageTab.i	= -1				; its tab in the log's tabs
	Global gbZCFindPageNone.b						; #True: it couldn't be made (no WebView2), not tried again
	Global giZCFindPageId.i							; the search's number, so a click on an old page does nothing
	Global gsZCFindPageHead.s						; the summary: Find All "x":  57 match(es) ...

	; a line's code with its matches highlighted, as HTML
	Procedure.s sZC_FindPage_Code(sCode.s, sMarks.s, bColour.b)	; [ZC-PageCode] + bColour
		Protected sOut.s, sPart.s, iPart.i, iStart.i, iLen.i, iPos.i, iCut.i, iEnd.i

		; [ZC-PageCode] added 10/12/2026 - the code in the editor's colours
		If bColour
			ZC_PageCode_Read(sCode)
		Else
			ZC_PageCode_Read("")
		EndIf

		iStart = Val(StringField(sMarks, 1, ","))

		If iStart > #ZC_FindPage_Wide - 100				; the match is far to the right: shown from a little before it
			iCut = iStart - 100
		Else
			iCut = Len(sCode) - Len(LTrim(sCode))		; the indent left out

			If iCut > iStart And sMarks <> ""			; (the match is in the indent itself)
				iCut = iStart
			EndIf

		EndIf

		iPos = iCut										; what is written so far
		iEnd = iCut + #ZC_FindPage_Wide

		If iEnd > Len(sCode)
			iEnd = Len(sCode)
		EndIf

		For iPart = 1 To CountString(sMarks, ";")
			sPart	= StringField(sMarks, iPart, ";")
			iStart	= Val(StringField(sPart, 1, ","))
			iLen	= Val(StringField(sPart, 2, ","))

			If iStart + iLen > iEnd
				iLen = iEnd - iStart
			EndIf

			If iStart >= iPos And iLen > 0				; (the same match can be noted twice: the second is left out)
				sOut + sZC_PageCode_Part(sCode, iPos, iStart - iPos) + "<mark>" + sZC_Welcome_Html(Mid(sCode, iStart + 1, iLen)) + "</mark>"	; [ZC-PageCode] (was sZC_Welcome_Html(Mid()))
				iPos = iStart + iLen
			EndIf

		Next

		sOut + sZC_PageCode_Part(sCode, iPos, iEnd - iPos)	; [ZC-PageCode] (was sZC_Welcome_Html(Mid()))

		If iEnd < Len(sCode)
			sOut + " ..."
		EndIf

		ProcedureReturn sOut
	EndProcedure

	; one file's heading: its name, folder and how many lines
	Procedure.s sZC_FindPage_File(sFile.s, iLines.i)
		Protected sName.s = GetFilePart(sFile)

		If sName = ""
			sName = sZC_Tr("New file")
		EndIf

		ProcedureReturn "<summary><b>" + sZC_Welcome_Html(sName) + "</b><span class='path'>" + sZC_Welcome_Html(GetPathPart(sFile)) + "</span><span class='num'>" + Str(iLines) + "</span></summary>"
	EndProcedure

	; the whole page
	Procedure.s sZC_FindPage_Html()
		Protected sCss.s, sJs.s, sBody.s, sGroup.s, sFile.s, sMark.s, sMode.s, sQ.s = #DQUOTE$
		Protected *Source, iRow.i, iLines.i, bOpen.b, bSuits.b = bZC_PageCode_Suits()	; [ZC-PageCode] bSuits: the code coloured (the first half of a very big page)

		If Red(gstZCTheme\lEditorBack) + Green(gstZCTheme\lEditorBack) + Blue(gstZCTheme\lEditorBack) < 384	; dark: amber on dark amber, as the Log's matches
			sMark = "background:#5C4A00;color:#FFD60A"
			sMode = "dark"
		Else
			sMark = "background:#FFE08A;color:#000"
			sMode = "light"
		EndIf

		sCss = ":root{color-scheme:" + sMode + ";--back:" + sZC_Welcome_Css(gstZCTheme\lEditorBack) + ";--panel:" + sZC_Welcome_Css(gstZCTheme\lPanel) +
		       ";--raised:" + sZC_Welcome_Css(gstZCTheme\lRaised) + ";--border:" + sZC_Welcome_Css(gstZCTheme\lBorder) +
		       ";--text:" + sZC_Welcome_Css(gstZCTheme\lText) + ";--dim:" + sZC_Welcome_Css(gstZCTheme\lTextDim) +
		       ";--accent:" + sZC_Welcome_Css(gstZCTheme\lAccent) + "}" +
		       "*{box-sizing:border-box}html,body{margin:0;height:100%;background:var(--back);color:var(--text);font:13px 'Segoe UI',system-ui,sans-serif;user-select:none;cursor:default}" +
		       "body{display:flex;flex-direction:column}" +
		       "header{display:flex;gap:10px;align-items:center;padding:6px 10px;background:var(--panel);border-bottom:1px solid var(--border)}" +
		       "#head{flex:1;min-width:0;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}#shown{color:var(--dim);white-space:nowrap}" +
		       "input{width:220px;padding:4px 8px;border:1px solid var(--border);border-radius:5px;background:var(--back);color:var(--text);font:inherit;outline:none}input:focus{border-color:var(--accent)}" +
		       "button{font:inherit;padding:4px 10px;border-radius:5px;border:1px solid var(--border);background:var(--raised);color:var(--text);cursor:pointer;white-space:nowrap}button:hover{border-color:var(--accent)}" +
		       "main{flex:1;overflow:auto;padding:4px 6px 8px}" +
		       "summary{display:flex;gap:8px;align-items:baseline;padding:4px 6px;border-radius:5px;cursor:pointer;list-style:none}summary::before{content:'\25B8';color:var(--dim);width:10px}details[open]>summary::before{content:'\25BE'}summary:hover{background:var(--raised)}" +
		       "summary:focus{outline:none}.path{color:var(--dim);font-size:12px;flex:1;min-width:0;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}.num{color:var(--dim);font-size:12px;padding:0 7px;border:1px solid var(--border);border-radius:9px}" +
		       ".r{display:flex;padding:1px 6px;border-radius:4px;cursor:pointer;font:13px/20px 'JetBrains Mono','Cascadia Code',Consolas,monospace;white-space:pre}.r:hover{background:var(--raised)}.r.sel{background:var(--raised);box-shadow:inset 2px 0 var(--accent)}" +
		       ".n{color:var(--dim);min-width:64px;padding-right:14px;text-align:right}mark{" + sMark + ";border-radius:2px}" +
		       ".none{color:var(--dim);padding:10px}.hidden{display:none!important}"

		If bSuits	; [ZC-PageCode]
			sCss + sZC_PageCode_Css() + ".r{color:" + sZC_Welcome_Css(Colors(#COLOR_NormalText)\DisplayValue) + "}"
		EndIf

		sJs = "var sel=null;function rows(){return Array.from(document.querySelectorAll('details[open] .r:not(.hidden)'))}" +
		      "function pick(r){if(sel){sel.classList.remove('sel')}sel=r;r.classList.add('sel');r.scrollIntoView({block:'nearest'})}" +
		      "function go(r){pick(r);zcFind(" + sQ + Str(giZCFindPageId) + "|" + sQ + "+r.dataset.i)}" +
		      "function fold(o){document.querySelectorAll('details').forEach(function(d){d.open=o})}" +
		      "function filt(q){q=q.toLowerCase();var n=0,a=0;document.querySelectorAll('details').forEach(function(d){" +
		      "var f=d.querySelector('b').textContent.toLowerCase().indexOf(q)>=0,k=0;" +
		      "d.querySelectorAll('.r').forEach(function(r){a++;var h=q===''||f||r.lastChild.textContent.toLowerCase().indexOf(q)>=0;r.classList.toggle('hidden',!h);if(h){k++}});" +
		      "d.classList.toggle('hidden',k===0);if(q!==''&&k){d.open=true}n+=k});document.getElementById('shown').textContent=q===''?'':n+' / '+a}" +
		      "document.addEventListener('click',function(e){var r=e.target.closest('.r');if(r){go(r)}});" +
		      "document.addEventListener('contextmenu',function(e){if(e.target.tagName!=='INPUT'){e.preventDefault()}});" +
		      "document.addEventListener('keydown',function(e){if(e.key==='Escape'){zcFind('esc')}" +
		      "else if(e.key==='ArrowDown'||e.key==='ArrowUp'){var l=rows(),i=l.indexOf(sel);if(l.length){e.preventDefault();i=e.key==='ArrowDown'?Math.min(i+1,l.length-1):Math.max(i-1,0);pick(l[i])}}" +
		      "else if(e.key==='Enter'&&sel&&e.target.tagName!=='BUTTON'&&e.target.tagName!=='SUMMARY'){go(sel)}});"

		; the files and their lines

		ForEach gll_ZCFindPage()

			If iRow >= #ZC_FindPage_Rows Or Len(sBody) + Len(sGroup) > #ZC_FindPage_Chars
				Break
			EndIf

			If bOpen = #False Or gll_ZCFindPage()\sFile <> sFile Or gll_ZCFindPage()\Source <> *Source	; the next file

				If bOpen
					sBody + "<details open>" + sZC_FindPage_File(sFile, iLines) + sGroup + "</details>"
				EndIf

				bOpen	= #True
				sFile	= gll_ZCFindPage()\sFile
				*Source	= gll_ZCFindPage()\Source
				sGroup	= ""
				iLines	= 0
			EndIf

			sGroup + "<div class='r' data-i='" + Str(iRow) + "'><span class='n'>" + Str(gll_ZCFindPage()\iLine + 1) + "</span><span>" + sZC_FindPage_Code(gll_ZCFindPage()\sCode, gll_ZCFindPage()\sMarks, Bool(bSuits And Len(sBody) + Len(sGroup) < #ZC_FindPage_Chars / 2)) + "</span></div>"
			iLines + 1
			iRow + 1
		Next

		If bOpen
			sBody + "<details open>" + sZC_FindPage_File(sFile, iLines) + sGroup + "</details>"
		EndIf

		If iRow = 0
			sBody = "<div class='none'>" + sZC_Welcome_Html(sZC_Tr("Nothing found")) + "</div>"
		ElseIf iRow < ListSize(gll_ZCFindPage())
			sBody + "<div class='none'>" + sZC_Welcome_Html(sZC_TrF("The first %1 of %2 lines - all of them are in the Log tab", Str(iRow), Str(ListSize(gll_ZCFindPage())))) + "</div>"
		EndIf

		sBody = "<header><div id='head' title=" + sQ + "Find results page v" + #ZC_Ver_FindPage$ + sQ + ">" + sZC_Welcome_Html(gsZCFindPageHead) + "</div><span id='shown'></span>" +
		        "<input id='q' spellcheck='false' placeholder=" + sQ + sZC_Welcome_Html(sZC_Tr("Filter these results")) + sQ + " oninput='filt(this.value)'>" +
		        "<button onclick='fold(false)'>" + sZC_Welcome_Html(sZC_Tr("Fold all")) + "</button><button onclick='fold(true)'>" + sZC_Welcome_Html(sZC_Tr("Unfold all")) + "</button></header>" +
		        "<main>" + sBody + "</main>"

		ProcedureReturn "<!DOCTYPE html><html><head><meta charset='utf-8'><style>" + sCss + "</style><script>" + sJs + "</script></head><body>" + sBody + sZC_PageKeys_Script() + "</body></html>"	; [ZC-PageKeys] + the shortcuts
	EndProcedure

	; the page called zcFind("search|row") or zcFind("esc"): done from the event queue (the page waits during this call)
	Procedure ZC_FindPage_Js(sJson.s)
		Protected iJson.i, sAction.s

		iJson = ParseJSON(#PB_Any, sJson)

		If iJson

			If JSONType(JSONValue(iJson)) = #PB_JSON_Array And JSONArraySize(JSONValue(iJson)) > 0

				If JSONType(GetJSONElement(JSONValue(iJson), 0)) = #PB_JSON_String
					sAction = GetJSONString(GetJSONElement(JSONValue(iJson), 0))
				EndIf

			EndIf

			FreeJSON(iJson)
		EndIf

		If sAction = "esc"
			PostEvent(#ZC_Event_FindPage, #WINDOW_Main, 0, 0, -1)
		ElseIf sAction <> ""
			PostEvent(#ZC_Event_FindPage, #WINDOW_Main, 0, 0, Val(StringField(sAction, 1, "|")) * #ZC_FindPage_Step + Val(StringField(sAction, 2, "|")))
		EndIf

	EndProcedure

	; BindEvent(#ZC_Event_FindPage): go to the line that was clicked
	Procedure ZC_FindPage_Event()
		Protected iData.i = EventData(), stRow.ZC_FindPageRow, iLineStart.i, iLineEnd.i, iStart.i, iEnd.i

		If iData < 0											; Esc: back to the editor

			If *ActiveSource And *ActiveSource <> *ProjectInfo And *ActiveSource\IsForm = 0
				SetActiveGadget(*ActiveSource\EditorGadget)
			EndIf

			ProcedureReturn
		EndIf

		If iData / #ZC_FindPage_Step <> giZCFindPageId Or SelectElement(gll_ZCFindPage(), iData % #ZC_FindPage_Step) = 0
			ProcedureReturn										; a page of an older search
		EndIf

		CopyStructure(@gll_ZCFindPage(), @stRow, ZC_FindPageRow)
		ZC_Nav_PushBack()										; Go Back (Alt+Left) comes back here

		If stRow\sFile <> ""
			stRow\Source = 0									; by its name: opened again if it was closed
		EndIf

		If bZC_Nav_ShowSource(stRow\Source, stRow\sFile) = #False Or *ActiveSource = 0 Or *ActiveSource = *ProjectInfo
			ChangeStatus(sZC_TrF("Can't open %1", stRow\sFile), 4000)
			ProcedureReturn
		EndIf

		; that file can have its log switched off: kept open, with these results in front

		If *ActiveSource\ProjectFile = 0 And *ActiveSource\ErrorLog = 0
			*ActiveSource\ErrorLog = 1
			ErrorLog_Refresh()
			ErrorLog_SyncState()
		EndIf

		ZC_LogTabs_Show(giZCFindPageTab)

		If *ActiveSource\IsForm
			ProcedureReturn
		EndIf

		ChangeActiveLine(stRow\iLine + 1, -5)
		SendEditorMessage(#SCI_ENSUREVISIBLE, stRow\iLine)		; unfolded if it was folded

		; select the match too, if it is still on that line

		iLineStart	= SendEditorMessage(#SCI_POSITIONFROMLINE, stRow\iLine, 0)
		iLineEnd	= SendEditorMessage(#SCI_GETLINEENDPOSITION, stRow\iLine, 0)
		iStart		= SendEditorMessage(#SCI_POSITIONRELATIVECODEUNITS, iLineStart, stRow\iCol)
		iEnd		= SendEditorMessage(#SCI_POSITIONRELATIVECODEUNITS, iStart, stRow\iLen)

		If iLineStart >= 0 And iStart >= iLineStart And iStart <= iLineEnd And iEnd > iStart
			SendEditorMessage(#SCI_SETSEL, iStart, iEnd)
		EndIf

		SetActiveGadget(*ActiveSource\EditorGadget)
	EndProcedure

	; the tab and its WebView made (once); #False = it can't be
	Procedure.b bZC_FindPage_Create()
		Protected iOldList.i

		If giZCFindPageWeb
			ProcedureReturn #True
		EndIf

		If gbZCFindPageNone Or IsGadget(#GADGET_ZCLogTabs) = 0
			ProcedureReturn #False
		EndIf

		; [ZC-FindPageFix] the tabs opened first, then the tab added: the other way round the gadget list stayed on the tab
		; after CloseGadgetList(), and the next UseGadgetList() crashed. The list that was open before is put back.

		iOldList		= UseGadgetList(WindowID(#WINDOW_Main))
		giZCFindPageTab	= CountGadgetItems(#GADGET_ZCLogTabs)
		OpenGadgetList(#GADGET_ZCLogTabs)
		AddGadgetItem(#GADGET_ZCLogTabs, -1, sZC_Tr("Find results"))
		giZCFindPageWeb = WebViewGadget(#PB_Any, 0, 0, 100, 100)
		CloseGadgetList()

		If iOldList
			UseGadgetList(iOldList)
		EndIf

		If giZCFindPageWeb = 0									; no WebView2 on this PC
			RemoveGadgetItem(#GADGET_ZCLogTabs, giZCFindPageTab)
			giZCFindPageTab		= -1
			gbZCFindPageNone	= #True
			ProcedureReturn #False
		EndIf

		BindWebViewCallback(giZCFindPageWeb, "zcFind", @ZC_FindPage_Js())
		ZC_PageKeys_Bind(giZCFindPageWeb)	; [ZC-PageKeys]
		BindEvent(#ZC_Event_FindPage, @ZC_FindPage_Event(), #WINDOW_Main)
		ProcedureReturn #True
	EndProcedure

CompilerEndIf

; ZC_LogTabs_Layout(): the page fills its tab
Procedure ZC_FindPage_Layout(iWidth.i, iHeight.i)

	CompilerIf #CompileWindows And #ZC_LogTabs And #ZC_Navigate

		If giZCFindPageWeb
			ResizeGadget(giZCFindPageWeb, 0, 0, iWidth, iHeight)
		EndIf

	CompilerEndIf

EndProcedure

; Preferences changed: the page in the new colours
Procedure ZC_FindPage_Colours()

	CompilerIf #CompileWindows And #ZC_LogTabs And #ZC_Navigate

		If giZCFindPageWeb
			SetGadgetItemText(giZCFindPageWeb, #PB_WebView_HtmlCode, sZC_FindPage_Html())
		EndIf

	CompilerEndIf

EndProcedure

; Find All is done (FindAllRows() filled, FindWindow.pb): its results on the page, the tab in front.
; sHead = the summary line. #False = not shown (modern look off, no WebView2): the Log tab is used instead.
Procedure.b bZC_FindPage_Show(sHead.s)

	CompilerIf #CompileWindows And #ZC_LogTabs And #ZC_Navigate
		Protected sText.s, sMarks.s, sPart.s, iPrefix.i, iPart.i, iStart.i, iLineStart.i

		If giZCModern = 0 Or bZC_FindPage_Create() = #False
			ProcedureReturn #False
		EndIf

		ClearList(gll_ZCFindPage())

		ForEach FindAllRows()
			sText	= FindAllRows()\sText
			iPrefix	= FindString(sText, Str(FindAllRows()\iLine + 1) + ":  ")			; "Line  74:  " before the code

			If iPrefix
				iPrefix + Len(Str(FindAllRows()\iLine + 1)) + 2
			EndIf

			sMarks = ""

			If FindMapElement(gmp_ZCFindMark(), sText)

				For iPart = 1 To CountString(gmp_ZCFindMark(), ";")
					sPart	= StringField(gmp_ZCFindMark(), iPart, ";")
					iStart	= Val(StringField(sPart, 1, ",")) - iPrefix

					If iStart >= 0
						sMarks + Str(iStart) + "," + StringField(sPart, 2, ",") + ";"
					EndIf

				Next

			EndIf

			AddElement(gll_ZCFindPage())
			gll_ZCFindPage()\sFile	= FindAllRows()\sFile
			gll_ZCFindPage()\iLine	= FindAllRows()\iLine
			gll_ZCFindPage()\iCol	= FindAllRows()\iCol
			gll_ZCFindPage()\iLen	= FindAllRows()\iLen
			gll_ZCFindPage()\sCode	= Mid(sText, iPrefix + 1)
			gll_ZCFindPage()\sMarks	= sMarks

			If FindAllRows()\sFile = "" And *ActiveSource			; the current file: its name, the place in characters
				gll_ZCFindPage()\sFile	= *ActiveSource\FileName$
				gll_ZCFindPage()\Source	= *ActiveSource
				iLineStart				= SendEditorMessage(#SCI_POSITIONFROMLINE, FindAllRows()\iLine, 0)
				gll_ZCFindPage()\iCol	= SendEditorMessage(#SCI_COUNTCODEUNITS, iLineStart, FindAllRows()\iStart)
				gll_ZCFindPage()\iLen	= SendEditorMessage(#SCI_COUNTCODEUNITS, FindAllRows()\iStart, FindAllRows()\iEnd)
			EndIf

		Next

		giZCFindPageId + 1
		gsZCFindPageHead = sHead
		SetGadgetItemText(#GADGET_ZCLogTabs, giZCFindPageTab, sZC_Tr("Find results") + " (" + Str(ListSize(gll_ZCFindPage())) + ")")
		SetGadgetItemText(giZCFindPageWeb, #PB_WebView_HtmlCode, sZC_FindPage_Html())
		ZC_LogFold_Open()											; folded down to its tabs: back to its height
		ZC_LogTabs_Show(giZCFindPageTab)
		ZC_LogTabs_Layout()
		ProcedureReturn #True
	CompilerElse
		ProcedureReturn #False
	CompilerEndIf

EndProcedure

; at shutdown
Procedure ZC_FindPage_Free()

	CompilerIf #CompileWindows And #ZC_LogTabs And #ZC_Navigate
		FreeList(gll_ZCFindPage())
	CompilerEndIf

EndProcedure
