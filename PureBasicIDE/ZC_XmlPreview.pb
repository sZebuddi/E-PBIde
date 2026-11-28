; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-XmlPreview] New file - added by Zeb & Claude, 2026-11-16
;  Last updated : 26/11/2026 14:20 UK   (version 3 [ZC-Lang5] its texts in the IDE's language);  25/11/2026 09:14 UK   ([ZC-DlgLang] version 2 the window's texts in the IDE's language);  16/11/2026 23:05 UK   (version 1)
;
;  Tools > Dialog XML Preview: shows the PB Dialog XML being edited as the real window, and keeps it
;  up to date as you type - no need for DialogDesign0R to see a change.
;    - a small control window (ZC_XmlPreview.xml) has a list of the file's windows and a status line
;      (OK, or the XML / Dialog error with its line)
;    - every 0.7 s, if the editor shows a .xml file whose text has changed, the window is made again
;      from it, in the same place (it can be moved and stays there)
;    - another file in the editor (a .pb, say): the last preview stays as it is
;    - closing either window closes both; everything made is freed
;  Its windows are #PB_Any and get their events by BindEvent(), so the IDE's event loop needs nothing.
;  Included by PureBasic.pb near the end; UserInterface.pb calls ZC_XmlPreviewOpen() (declared in PureBasic.pb).
; --------------------------------------------------------------------------------------------

#ZC_XmlPrev_Timer	= 1		; the timer number (on the control window)
#ZC_XmlPrev_Every	= 700	; ms between looks at the editor

Global iZCXpDlgCtl.i, iZCXpXmlCtl.i, iZCXpWin.i, iZCXpCombo.i, iZCXpStatus.i	; the control window
Global iZCXpDlg.i, iZCXpXml.i													; the window shown from the edited XML
Global sZCXpLast.s, iZCXpX.i = -1, iZCXpY.i = -1								; what was shown last, and where

Declare ZC_XmlPrev_Close()

; the text of the editor when it shows a .xml file ("" = not one)
Procedure.s sZC_XmlPrev_EditorText()
	Protected iLength.i, *pText, sText.s

	If *ActiveSource = 0 Or *ActiveSource = *ProjectInfo Or LCase(GetExtensionPart(*ActiveSource\FileName$)) <> "xml"
		ProcedureReturn ""
	EndIf

	iLength = ScintillaSendMessage(*ActiveSource\EditorGadget, #SCI_GETLENGTH, 0, 0)

	If iLength <= 0 Or iLength > 4000000
		ProcedureReturn ""
	EndIf

	*pText = AllocateMemory(iLength + 1)

	If *pText
		ScintillaSendMessage(*ActiveSource\EditorGadget, #SCI_GETTEXT, iLength + 1, *pText)
		sText = PeekS(*pText, iLength, #PB_UTF8 | #PB_ByteLength)
		FreeMemory(*pText)
	EndIf

	ProcedureReturn sText
EndProcedure

; the preview window closed (its own close button): both close
Procedure ZC_XmlPrev_OnClose()
	ZC_XmlPrev_Close()
EndProcedure

; the window shown made again from sText
Procedure ZC_XmlPrev_Show(sText.s)
	Protected *pXml, iNode.i, sName.s, sPick.s, iPick.i, iWin.i

	; the old one goes (its place remembered)
	If iZCXpDlg

		If IsWindow(DialogWindow(iZCXpDlg))
			iZCXpX = WindowX(DialogWindow(iZCXpDlg))
			iZCXpY = WindowY(DialogWindow(iZCXpDlg))
			UnbindEvent(#PB_Event_CloseWindow, @ZC_XmlPrev_OnClose(), DialogWindow(iZCXpDlg))
		EndIf

		FreeDialog(iZCXpDlg)
		iZCXpDlg = 0
	EndIf

	If iZCXpXml
		FreeXML(iZCXpXml)
		iZCXpXml = 0
	EndIf

	*pXml = UTF8(sText)

	If *pXml = 0
		ProcedureReturn
	EndIf

	iZCXpXml = CatchXML(#PB_Any, *pXml, MemorySize(*pXml) - 1)
	FreeMemory(*pXml)

	If iZCXpXml = 0
		SetGadgetText(iZCXpStatus, sZC_Tr("The XML could not be read"))	; [ZC-Lang5] in the IDE's language
		ProcedureReturn
	EndIf

	If XMLStatus(iZCXpXml) <> #PB_XML_Success
		SetGadgetText(iZCXpStatus, sZC_TrF("XML error, line %1:", Str(XMLErrorLine(iZCXpXml))) + " " + XMLError(iZCXpXml))	; [ZC-Lang5] in the IDE's language
		FreeXML(iZCXpXml)
		iZCXpXml = 0
		ProcedureReturn
	EndIf

	; the window names, into the list (the one picked before stays picked)
	sPick = GetGadgetText(iZCXpCombo)
	ClearGadgetItems(iZCXpCombo)
	iPick = 0
	iNode = MainXMLNode(iZCXpXml)

	If iNode And LCase(GetXMLNodeName(iNode)) <> "window"
		iNode = ChildXMLNode(iNode)
	EndIf

	While iNode

		If XMLNodeType(iNode) = #PB_XML_Normal And LCase(GetXMLNodeName(iNode)) = "window"
			sName = GetXMLAttribute(iNode, "name")

			If sName <> ""
				AddGadgetItem(iZCXpCombo, -1, sName)

				If sName = sPick
					iPick = CountGadgetItems(iZCXpCombo) - 1
				EndIf

			EndIf

		EndIf

		iNode = NextXMLNode(iNode)
	Wend

	If CountGadgetItems(iZCXpCombo) = 0
		SetGadgetText(iZCXpStatus, sZC_TrF("No %1 in this file", "<window name=" + #DQUOTE$ + "..." + #DQUOTE$ + ">"))	; [ZC-Lang5] in the IDE's language
		ProcedureReturn
	EndIf

	SetGadgetState(iZCXpCombo, iPick)

	If iZCXpX = -1
		iZCXpX = WindowX(iZCXpWin)
		iZCXpY = WindowY(iZCXpWin) + WindowHeight(iZCXpWin, #PB_Window_FrameCoordinate) + 10
	EndIf

	iZCXpDlg = CreateDialog(#PB_Any)

	If iZCXpDlg = 0
		ProcedureReturn
	EndIf

	If OpenXMLDialog(iZCXpDlg, iZCXpXml, GetGadgetText(iZCXpCombo), iZCXpX, iZCXpY, #PB_Ignore, #PB_Ignore, WindowID(iZCXpWin)) = 0
		SetGadgetText(iZCXpStatus, "Dialog error: " + DialogError(iZCXpDlg))
		FreeDialog(iZCXpDlg)
		iZCXpDlg = 0
		ProcedureReturn
	EndIf

	iWin = DialogWindow(iZCXpDlg)
	BindEvent(#PB_Event_CloseWindow, @ZC_XmlPrev_OnClose(), iWin)
	SetGadgetText(iZCXpStatus, "OK - " + GetGadgetText(iZCXpCombo) + "  (" + FormatDate("%hh:%ii:%ss", Date()) + ")")
	SetActiveWindow(#WINDOW_Main)								; typing goes on in the editor
EndProcedure

; the timer: the editor's XML changed? shown again
Procedure ZC_XmlPrev_OnTimer()
	Protected sText.s

	If EventTimer() <> #ZC_XmlPrev_Timer
		ProcedureReturn
	EndIf

	sText = sZC_XmlPrev_EditorText()

	If sText <> "" And sText <> sZCXpLast
		sZCXpLast = sText
		ZC_XmlPrev_Show(sText)
	EndIf

EndProcedure

; another window picked in the list
Procedure ZC_XmlPrev_OnCombo()

	If sZCXpLast <> ""
		ZC_XmlPrev_Show(sZCXpLast)
	EndIf

EndProcedure

; closes both windows and frees everything
Procedure ZC_XmlPrev_Close()

	If iZCXpDlg

		If IsWindow(DialogWindow(iZCXpDlg))
			UnbindEvent(#PB_Event_CloseWindow, @ZC_XmlPrev_OnClose(), DialogWindow(iZCXpDlg))
		EndIf

		FreeDialog(iZCXpDlg)
		iZCXpDlg = 0
	EndIf

	If iZCXpXml
		FreeXML(iZCXpXml)
		iZCXpXml = 0
	EndIf

	If iZCXpDlgCtl

		If IsWindow(iZCXpWin)
			RemoveWindowTimer(iZCXpWin, #ZC_XmlPrev_Timer)
			UnbindEvent(#PB_Event_Timer, @ZC_XmlPrev_OnTimer(), iZCXpWin)
			UnbindEvent(#PB_Event_CloseWindow, @ZC_XmlPrev_OnClose(), iZCXpWin)
			UnbindGadgetEvent(iZCXpCombo, @ZC_XmlPrev_OnCombo(), #PB_EventType_Change)
		EndIf

		FreeDialog(iZCXpDlgCtl)
		iZCXpDlgCtl = 0
	EndIf

	If iZCXpXmlCtl
		FreeXML(iZCXpXmlCtl)
		iZCXpXmlCtl = 0
	EndIf

	iZCXpWin	= 0
	sZCXpLast	= ""
EndProcedure

; Tools > Dialog XML Preview
Procedure ZC_XmlPreviewOpen()

	If iZCXpDlgCtl And IsWindow(iZCXpWin)
		SetActiveWindow(iZCXpWin)								; already open
		ProcedureReturn
	EndIf

	iZCXpXmlCtl = iZC_DlgLang_CatchXML(#PB_Any, ?ZCXpXmlStart, ?ZCXpXmlEnd - ?ZCXpXmlStart)	; [ZC-DlgLang] was CatchXML(): the texts in the IDE's language

	If iZCXpXmlCtl = 0 Or XMLStatus(iZCXpXmlCtl) <> #PB_XML_Success

		If iZCXpXmlCtl
			MessageRequester("Dialog XML Preview", "ZC_XmlPreview.xml error: " + XMLError(iZCXpXmlCtl), #PB_MessageRequester_Error)
			FreeXML(iZCXpXmlCtl)
			iZCXpXmlCtl = 0
		EndIf

		ProcedureReturn
	EndIf

	iZCXpDlgCtl = CreateDialog(#PB_Any)

	If iZCXpDlgCtl = 0 Or OpenXMLDialog(iZCXpDlgCtl, iZCXpXmlCtl, "xmlpreview", WindowX(#WINDOW_Main) + 80, WindowY(#WINDOW_Main) + 80, #PB_Ignore, #PB_Ignore, WindowID(#WINDOW_Main)) = 0

		If iZCXpDlgCtl
			MessageRequester("Dialog XML Preview", "Dialog error: " + DialogError(iZCXpDlgCtl), #PB_MessageRequester_Error)
			FreeDialog(iZCXpDlgCtl)
			iZCXpDlgCtl = 0
		EndIf

		FreeXML(iZCXpXmlCtl)
		iZCXpXmlCtl = 0
		ProcedureReturn
	EndIf

	iZCXpWin	= DialogWindow(iZCXpDlgCtl)
	iZCXpCombo	= DialogGadget(iZCXpDlgCtl, "CmbWin")
	iZCXpStatus	= DialogGadget(iZCXpDlgCtl, "TxtStatus")
	SetWindowTitle(iZCXpWin, GetWindowTitle(iZCXpWin) + "  v" + #ZC_Ver_XmlPrev$ + #ZC_BuildKind$)	; the version in the title bar

	BindEvent(#PB_Event_Timer,			@ZC_XmlPrev_OnTimer(),	iZCXpWin)
	BindEvent(#PB_Event_CloseWindow,	@ZC_XmlPrev_OnClose(),	iZCXpWin)
	BindGadgetEvent(iZCXpCombo,			@ZC_XmlPrev_OnCombo(),	#PB_EventType_Change)
	AddWindowTimer(iZCXpWin, #ZC_XmlPrev_Timer, #ZC_XmlPrev_Every)

	sZCXpLast = sZC_XmlPrev_EditorText()

	If sZCXpLast <> ""
		ZC_XmlPrev_Show(sZCXpLast)
	EndIf

EndProcedure

DataSection
	ZCXpXmlStart:
	IncludeBinary #PB_Compiler_FilePath + "ZC_XmlPreview.xml"	; [ZC-XmlPreview]
	ZCXpXmlEnd:
EndDataSection
