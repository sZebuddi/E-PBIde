; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude. GNU GPL v3.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-LiveSwitch] New file - DarkModeSwitchTest.pb: tries DarkMode::SetDark() on an open window
;  Last updated : 04/11/2026 19:30 UK
;
;  "Light / Dark" (or F5) flips the open window between the two looks, with a ListIcon (check boxes,
;  grid lines), a Tree with check boxes, ComboBox, String, CheckBox, Option, ProgressBar, HyperLink,
;  Editor, Frame, a menu bar and a status bar on it. Tick a few boxes first: the ticks must survive.
;  Uses the module straight from the IDE source, so the user library doesn't have to be built first.
; --------------------------------------------------------------------------------------------
EnableExplicit

XIncludeFile "..\PureBasicIDE\Module_DarkMode.pbi"

Enumeration
	#MenuSwitch
	#MenuQuit
EndEnumeration

Global iXml.i, iDlg.i, iWin.i, iItem.i, iEvent.i, bQuit.b

; the line at the top: how the window looks now
Procedure ShowState(iWindow.i)
	If DarkMode::IsDark(iWindow)
		SetGadgetText(DialogGadget(iDlg, "TxtState"), "Dark now - press Light / Dark (or F5)")
	Else
		SetGadgetText(DialogGadget(iDlg, "TxtState"), "Light now - press Light / Dark (or F5)")
	EndIf
EndProcedure

DarkMode::Enable()

iXml = CatchXML(#PB_Any, ?XmlStart, ?XmlEnd - ?XmlStart)

If iXml = 0 Or XMLStatus(iXml) <> #PB_XML_Success
	MessageRequester("Test", "The window XML can't be read")
	End
EndIf

iDlg = CreateDialog(#PB_Any)

If OpenXMLDialog(iDlg, iXml, "test") = 0
	MessageRequester("Test", "The window can't be opened: " + DialogError(iDlg))
	End
EndIf

iWin = DialogWindow(iDlg)

; something in every gadget
AddGadgetColumn(DialogGadget(iDlg, "LstFiles"), 1, "Size", 80)
SetGadgetItemText(DialogGadget(iDlg, "LstFiles"), -1, "Name", 0)

For iItem = 1 To 30
	AddGadgetItem(DialogGadget(iDlg, "LstFiles"), -1, "File " + Str(iItem) + #LF$ + Str(iItem * 1024))
	AddGadgetItem(DialogGadget(iDlg, "TrNodes"), -1, "Node " + Str(iItem), 0, Bool(iItem % 5 <> 1))
	AddGadgetItem(DialogGadget(iDlg, "CmbPick"), -1, "Choice " + Str(iItem))
Next

SetGadgetState(DialogGadget(iDlg, "CmbPick"),	0)
SetGadgetState(DialogGadget(iDlg, "PrgBar"),	60)
SetGadgetText(DialogGadget(iDlg, "EdNotes"), "Tick some boxes in the list and the tree, then switch: the ticks stay.")

If CreateMenu(0, WindowID(iWin))
	MenuTitle("File")
	MenuItem(#MenuSwitch,	"Light / Dark" + #TAB$ + "F5")
	MenuBar()
	MenuItem(#MenuQuit,		"Quit")
EndIf

CreateStatusBar(0, WindowID(iWin))
AddStatusBarField(#PB_Ignore)
StatusBarText(0, 0, "Status bar")
AddKeyboardShortcut(iWin, #PB_Shortcut_F5, #MenuSwitch)
RefreshDialog(iDlg)
ShowState(iWin)

Repeat
	iEvent = WaitWindowEvent()

	Select iEvent
		Case #PB_Event_CloseWindow
			bQuit = #True

		Case #PB_Event_Menu

			Select EventMenu()
				Case #MenuSwitch : DarkMode::SetDark(iWin, Bool(DarkMode::IsDark(iWin) = #False)) : ShowState(iWin)
				Case #MenuQuit   : bQuit = #True
			EndSelect

		Case #PB_Event_Gadget

			If EventGadget() = DialogGadget(iDlg, "BtnSwitch")
				DarkMode::SetDark(iWin, Bool(DarkMode::IsDark(iWin) = #False))
				ShowState(iWin)
			EndIf

	EndSelect

Until bQuit

FreeDialog(iDlg)
FreeXML(iXml)
End

DataSection
	XmlStart:
	IncludeBinary "DarkModeSwitchTest.xml"
	XmlEnd:
EndDataSection
