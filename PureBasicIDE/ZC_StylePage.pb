; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-ModernStyler] New file - added by Zeb & Claude, 10/12/2026
;  Last updated : 10/12/2026 UK   (version 1)
;  In the modern look the Code Styler's window is a web page (ZC_StylePage.html, built in) in place of its list and
;  buttons: old name -> new name, in groups that fold, a filter box, flat buttons.
;    - only how it is shown: the window's own list and buttons are still there, hidden; a click on the page puts its ticks
;      in that list and then "presses" the hidden button, so ZC_CodeStyle.pb works exactly as before
;    - modern look off, or no WebView2 on the PC: the list and buttons, as before
;  Windows only; on other systems the procedures do nothing.
; --------------------------------------------------------------------------------------------

CompilerIf #CompileWindows

	#ZC_StylePage_Rows	= 5000			; more names than this: the list (a WebView takes 2 MB)

	Global giZCStylePageWeb.i			; the WebView, 0 = none
	Global giZCStylePageDlg.i			; the Code Styler's dialog
	Global gbZCStylePageReady.b			; the page is loaded and waits for the names
	Global gbZCStylePageNew.b			; there are names it doesn't have yet
	Global gsZCStylePageFile.s			; the file's name

	Procedure.s sZC_StylePage_Html()
		Protected sVars.s

		If Red(gstZCTheme\lEditorBack) + Green(gstZCTheme\lEditorBack) + Blue(gstZCTheme\lEditorBack) < 384
			sVars = "color-scheme:dark"
		Else
			sVars = "color-scheme:light"
		EndIf

		sVars + ";--back:" + sZC_Welcome_Css(gstZCTheme\lEditorBack) + ";--panel:" + sZC_Welcome_Css(gstZCTheme\lPanel)     +
		        ";--raised:" + sZC_Welcome_Css(gstZCTheme\lRaised) + ";--border:" + sZC_Welcome_Css(gstZCTheme\lBorder)     +
		        ";--text:" + sZC_Welcome_Css(gstZCTheme\lText) + ";--dim:" + sZC_Welcome_Css(gstZCTheme\lTextDim)           +
		        ";--accent:" + sZC_Welcome_Css(gstZCTheme\lAccent) + ";--warning:" + sZC_Welcome_Css(gstZCTheme\lWarning)   +
		        ";--onaccent:" + sZC_Welcome_Css(gstZCTheme\lOnAccent)

		ProcedureReturn ReplaceString(PeekS(?ZC_StylePage_File, ?ZC_StylePage_FileEnd - ?ZC_StylePage_File, #PB_UTF8 | #PB_ByteLength), "%VARS%", sVars)
	EndProcedure

	; the page, or (bPage = #False) the window's own gadgets
	Procedure ZC_StylePage_Swap(bPage.b)
		Protected iIndex.i, sNames.s = "TxtInfo,LstChanges,BtnAll,BtnNone,BtnDiff,BtnProject,BtnOptions,BtnApply,BtnCancel"

		For iIndex = 1 To CountString(sNames, ",") + 1
			HideGadget(DialogGadget(giZCStylePageDlg, StringField(sNames, iIndex, ",")), bPage)
		Next

	EndProcedure

	; "Also: ..." - what Apply does besides the names
	Procedure.s sZC_StylePage_More()
		Protected sMore.s

		If iZCCSSplits : sMore + ",  " + sZC_TrF("%1 lines split at their colons", Str(iZCCSSplits)) : EndIf
		If iZCCSTypeDrops : sMore + ",  " + sZC_TrF("%1 type suffixes taken off", Str(iZCCSTypeDrops)) : EndIf
		If iZCCSPtrTypes : sMore + ",  " + sZC_TrF("%1 pointers given .Integer", Str(iZCCSPtrTypes)) : EndIf
		If iZCCSPtrFixes : sMore + ",  " + sZC_TrF("%1 Protected.i *p lines fixed", Str(iZCCSPtrFixes)) : EndIf
		If iZCCSLayoutLines : sMore + ",  " + sZC_TrF("%1 blank line changes", Str(iZCCSLayoutLines)) : EndIf

		If sMore <> ""
			sMore = sZC_Tr("Also:") + "  " + Mid(sMore, 4)
		EndIf

		ProcedureReturn sMore
	EndProcedure

	; the names (from the window's own list) sent to the page
	Procedure ZC_StylePage_Run()
		Protected iJson.i, iTop.i, iText.i, iRows.i, iRow.i, iGroups.i, iList.i, iCount.i, sName.s

		iJson = CreateJSON(#PB_Any)

		If iJson = 0
			ProcedureReturn
		EndIf

		gbZCStylePageNew	= #False
		iList				= DialogGadget(giZCStylePageDlg, "LstChanges")
		iTop				= SetJSONObject(JSONValue(iJson))
		SetJSONString(AddJSONMember(iTop, "file"), gsZCStylePageFile)
		SetJSONString(AddJSONMember(iTop, "more"), sZC_StylePage_More())
		iRows				= SetJSONArray(AddJSONMember(iTop, "rows"))

		For iCount = 0 To CountGadgetItems(iList) - 1
			iRow	= SetJSONObject(AddJSONElement(iRows))
			sName	= GetGadgetItemText(iList, iCount, 0)
			SetJSONString(AddJSONMember(iRow, "name"),	sName)
			SetJSONString(AddJSONMember(iRow, "to"),	GetGadgetItemText(iList, iCount, 1))
			SetJSONString(AddJSONMember(iRow, "kind"),	GetGadgetItemText(iList, iCount, 2))
			SetJSONString(AddJSONMember(iRow, "where"),	GetGadgetItemText(iList, iCount, 3))
			SetJSONString(AddJSONMember(iRow, "uses"),	GetGadgetItemText(iList, iCount, 4))
			SetJSONString(AddJSONMember(iRow, "why"),	GetGadgetItemText(iList, iCount, 5))
			SetJSONBoolean(AddJSONMember(iRow, "proc"),	Bool(Right(sName, 2) = "()"))
			SetJSONBoolean(AddJSONMember(iRow, "on"),	Bool(GetGadgetItemState(iList, iCount) & #PB_ListIcon_Checked))
		Next

		; the page's words (the buttons': the window's own, in the IDE's language already)

		iText = SetJSONObject(AddJSONMember(iTop, "text"))
		SetJSONString(AddJSONMember(iText, "all"),		GetGadgetText(DialogGadget(giZCStylePageDlg, "BtnAll")))
		SetJSONString(AddJSONMember(iText, "none"),		GetGadgetText(DialogGadget(giZCStylePageDlg, "BtnNone")))
		SetJSONString(AddJSONMember(iText, "diff"),		GetGadgetText(DialogGadget(giZCStylePageDlg, "BtnDiff")))
		SetJSONString(AddJSONMember(iText, "project"),	GetGadgetText(DialogGadget(giZCStylePageDlg, "BtnProject")))
		SetJSONString(AddJSONMember(iText, "options"),	GetGadgetText(DialogGadget(giZCStylePageDlg, "BtnOptions")))
		SetJSONString(AddJSONMember(iText, "cancel"),	GetGadgetText(DialogGadget(giZCStylePageDlg, "BtnCancel")))
		SetJSONString(AddJSONMember(iText, "apply"),	GetGadgetText(DialogGadget(giZCStylePageDlg, "BtnApply")))
		SetJSONString(AddJSONMember(iText, "count"),	sZC_Tr("%1 of %2 names to rename"))
		SetJSONString(AddJSONMember(iText, "noNames"),	sZC_Tr("No names to rename"))
		SetJSONString(AddJSONMember(iText, "noMatch"),	sZC_Tr("Nothing found"))
		SetJSONString(AddJSONMember(iText, "filter"),	sZC_Tr("Filter these names"))
		SetJSONString(AddJSONMember(iText, "version"),	"Code Styler v" + #ZC_Ver_CodeStyle$ + " (page v" + #ZC_Ver_StylePage$ + ")")
		iGroups = SetJSONArray(AddJSONMember(iText, "groups"))
		SetJSONString(AddJSONElement(iGroups), sZC_Tr("Variables"))
		SetJSONString(AddJSONElement(iGroups), sZC_Tr("Procedures"))
		SetJSONString(AddJSONElement(iGroups), sZC_Tr("Left as they are"))
		WebViewExecuteScript(giZCStylePageWeb, "zcShow(" + ComposeJSON(iJson) + ")")
		FreeJSON(iJson)
	EndProcedure

	; the page called zcStyle(action, ticks): the ticks into the hidden list, then the hidden button "pressed" - from the
	; event queue (the page waits during this call)
	Procedure ZC_StylePage_Js(sJson.s)
		Protected iJson.i, iArray.i, iList.i, iRow.i, sAction.s, sTicks.s, sButton.s, iWin.i

		If giZCStylePageWeb = 0
			ProcedureReturn
		EndIf

		iJson = ParseJSON(#PB_Any, sJson)

		If iJson = 0
			ProcedureReturn
		EndIf

		iArray = JSONValue(iJson)

		If JSONType(iArray) = #PB_JSON_Array And JSONArraySize(iArray) = 2

			If JSONType(GetJSONElement(iArray, 0)) = #PB_JSON_String And JSONType(GetJSONElement(iArray, 1)) = #PB_JSON_String
				sAction	= GetJSONString(GetJSONElement(iArray, 0))
				sTicks	= GetJSONString(GetJSONElement(iArray, 1))
			EndIf

		EndIf

		FreeJSON(iJson)
		iWin	= DialogWindow(giZCStylePageDlg)
		iList	= DialogGadget(giZCStylePageDlg, "LstChanges")

		Select sAction
			Case "ready"
				gbZCStylePageReady	= #True
				gbZCStylePageNew	= #True
				PostEvent(#PB_Event_Gadget, iWin, giZCStylePageWeb)
			Case "diff"		: sButton = "BtnDiff"
			Case "project"	: sButton = "BtnProject"
			Case "options"	: sButton = "BtnOptions"
			Case "cancel"	: sButton = "BtnCancel"
			Case "apply"	: sButton = "BtnApply"
		EndSelect

		If sButton <> ""

			If Len(sTicks) = CountGadgetItems(iList)

				For iRow = 1 To Len(sTicks)

					If Mid(sTicks, iRow, 1) = "1"
						SetGadgetItemState(iList, iRow - 1, #PB_ListIcon_Checked)
					Else
						SetGadgetItemState(iList, iRow - 1, 0)
					EndIf

				Next

			ElseIf sAction <> "cancel"		; not the names shown now: nothing done
				ProcedureReturn
			EndIf

			PostEvent(#PB_Event_Gadget, iWin, DialogGadget(giZCStylePageDlg, sButton))
		EndIf

	EndProcedure

	Procedure ZC_StylePage_Size()

		If giZCStylePageWeb
			ResizeGadget(giZCStylePageWeb, 0, 0, WindowWidth(EventWindow()), WindowHeight(EventWindow()))
		EndIf

	EndProcedure

	DataSection
		ZC_StylePage_File:
		IncludeBinary "ZC_StylePage.html"
		ZC_StylePage_FileEnd:
	EndDataSection

CompilerEndIf

; the Code Styler's window has been made: the page over it (modern look)
Procedure ZC_StylePage_Open(iDlg.i, sFile.s)

	CompilerIf #CompileWindows
		Protected iWin.i, iOldList.i

		If giZCModern = 0 Or giZCStylePageWeb
			ProcedureReturn
		EndIf

		giZCStylePageDlg	= iDlg
		gsZCStylePageFile	= sFile
		gbZCStylePageReady	= #False
		gbZCStylePageNew	= #False
		iWin				= DialogWindow(iDlg)
		ZC_StylePage_Swap(#True)
		SetWindowColor(iWin, gstZCTheme\lEditorBack)
		iOldList			= UseGadgetList(WindowID(iWin))
		giZCStylePageWeb	= WebViewGadget(#PB_Any, 0, 0, WindowWidth(iWin), WindowHeight(iWin))

		If iOldList
			UseGadgetList(iOldList)
		EndIf

		If giZCStylePageWeb
			BindEvent(#PB_Event_SizeWindow, @ZC_StylePage_Size(), iWin)
			BindWebViewCallback(giZCStylePageWeb, "zcStyle", @ZC_StylePage_Js())
			SetGadgetItemText(giZCStylePageWeb, #PB_WebView_HtmlCode, sZC_StylePage_Html())
			SetActiveGadget(giZCStylePageWeb)
		Else
			SetWindowColor(iWin, #PB_Default)	; no WebView2 on this PC
			ZC_StylePage_Swap(#False)
		EndIf

	CompilerEndIf

EndProcedure

; the list has been filled: the same on the page
Procedure ZC_StylePage_Fill()

	CompilerIf #CompileWindows

		If giZCStylePageWeb

			If CountGadgetItems(DialogGadget(giZCStylePageDlg, "LstChanges")) > #ZC_StylePage_Rows
				HideGadget(giZCStylePageWeb, #True)
				ZC_StylePage_Swap(#False)
			Else
				HideGadget(giZCStylePageWeb, #False)
				ZC_StylePage_Swap(#True)
				gbZCStylePageNew = #True

				If gbZCStylePageReady
					ZC_StylePage_Run()
				EndIf

			EndIf

		EndIf

	CompilerEndIf

EndProcedure

; a gadget event of the window: the page's own says that it is ready for the names
Procedure ZC_StylePage_Event(iGadget.i)

	CompilerIf #CompileWindows

		If giZCStylePageWeb And iGadget = giZCStylePageWeb And gbZCStylePageReady And gbZCStylePageNew
			ZC_StylePage_Run()
		EndIf

	CompilerEndIf

EndProcedure

; the window is about to go (its gadgets with it)
Procedure ZC_StylePage_Close()

	CompilerIf #CompileWindows

		If giZCStylePageWeb
			UnbindEvent(#PB_Event_SizeWindow, @ZC_StylePage_Size(), DialogWindow(giZCStylePageDlg))
			FreeGadget(giZCStylePageWeb)
			giZCStylePageWeb	= 0
			giZCStylePageDlg	= 0
			gbZCStylePageReady	= #False
		EndIf

	CompilerEndIf

EndProcedure