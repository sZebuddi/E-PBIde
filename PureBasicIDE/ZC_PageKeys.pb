; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-PageKeys] New file - added by Zeb & Claude, 10/12/2026
;  Last updated : 10/12/2026 UK   (version 2: [ZC-PageKeys2] also for the Welcome page and the Garbage Cleaner's page)
;  A page (WebView) in the main window keeps the keyboard once it is clicked, so the IDE's shortcuts (Ctrl+Shift+Y ...)
;  did nothing. The page now hands them to the IDE: ZC_PageKeys_Bind() for its WebView, sZC_PageKeys_Script() in its HTML.
;  Keys a page needs itself stay there: plain keys, and copy / cut / paste / select all.
;  Windows only.
; --------------------------------------------------------------------------------------------

CompilerIf #CompileWindows

	#ZC_Event_PageKey = #PB_Event_FirstCustomValue + 326	; a shortcut was pressed in a page (EventData() = its menu item)

	Global gbZCPageKeysBound.b		; that event is bound

	; for the HTML, before </body>
	Procedure.s sZC_PageKeys_Script()
		ProcedureReturn "<script>document.addEventListener('keydown',function(e){" +
		                "if(!(e.ctrlKey||e.altKey||/^F\d+$/.test(e.key))||/^(Control|Alt|Shift|Meta|AltGraph)$/.test(e.key)){return}" +
		                "if(e.ctrlKey&&!e.altKey&&!e.shiftKey&&'acvx'.indexOf(e.key.toLowerCase())>=0){return}" +
		                "if(e.target.tagName==='INPUT'&&e.ctrlKey&&(e.altKey||'zy'.indexOf(e.key)>=0||e.key.length>1)){return}" +
		                "if(e.altKey&&(e.key==='F4'||e.key===' ')){return}" +
		                "e.preventDefault();e.stopPropagation();" +
		                "zcKey(e.keyCode,e.ctrlKey?1:0,e.shiftKey?1:0,e.altKey?1:0)},true);</script>"
	EndProcedure

	; the page called zcKey(key, ctrl, shift, alt): the menu item with that shortcut, done from the event queue
	Procedure ZC_PageKeys_Js(sJson.s)
		Protected iJson.i, iArray.i, iIndex.i, iKey.i, iItem.i, bGood.b

		iJson = ParseJSON(#PB_Any, sJson)

		If iJson = 0
			ProcedureReturn
		EndIf

		iArray = JSONValue(iJson)

		If JSONType(iArray) = #PB_JSON_Array And JSONArraySize(iArray) = 4
			bGood = #True

			For iIndex = 0 To 3

				If JSONType(GetJSONElement(iArray, iIndex)) <> #PB_JSON_Number
					bGood = #False
				EndIf

			Next

		EndIf

		If bGood
			iKey = GetJSONInteger(GetJSONElement(iArray, 0)) & $FF

			If GetJSONInteger(GetJSONElement(iArray, 1)) : iKey | #PB_Shortcut_Control	: EndIf
			If GetJSONInteger(GetJSONElement(iArray, 2)) : iKey | #PB_Shortcut_Shift	: EndIf
			If GetJSONInteger(GetJSONElement(iArray, 3)) : iKey | #PB_Shortcut_Alt		: EndIf

			For iItem = 0 To #MENU_LastShortcutItem

				If KeyboardShortcuts(iItem) = iKey And iItem <> #MENU_AutoComplete_OK And iItem <> #MENU_AutoComplete_Abort
					PostEvent(#ZC_Event_PageKey, #WINDOW_Main, 0, 0, iItem)
					Break
				EndIf

			Next

		EndIf

		FreeJSON(iJson)
	EndProcedure

	; BindEvent(#ZC_Event_PageKey): the editor has the keyboard again, then the menu item as if pressed there
	Declare ZC_Welcome_Close()			; [ZC-PageKeys2] ZC_Welcome.pb

	Procedure ZC_PageKeys_Event()

		If IsWindowEnabled_(WindowID(#WINDOW_Main)) = 0		; a window of the IDE's is waiting for an answer
			ProcedureReturn
		EndIf

		; [ZC-PageKeys2] the Welcome page closes and the main window comes to the front, as the shortcut is for the editor
		ZC_Welcome_Close()
		SetActiveWindow(#WINDOW_Main)

		If *ActiveSource And *ActiveSource <> *ProjectInfo And *ActiveSource\IsForm = 0
			SetActiveGadget(*ActiveSource\EditorGadget)
		EndIf

		PostEvent(#PB_Event_Menu, #WINDOW_Main, EventData())
	EndProcedure

	; a page's WebView has been made
	Procedure ZC_PageKeys_Bind(iWeb.i)

		If gbZCPageKeysBound = #False
			BindEvent(#ZC_Event_PageKey, @ZC_PageKeys_Event(), #WINDOW_Main)
			gbZCPageKeysBound = #True
		EndIf

		BindWebViewCallback(iWeb, "zcKey", @ZC_PageKeys_Js())
	EndProcedure

CompilerEndIf