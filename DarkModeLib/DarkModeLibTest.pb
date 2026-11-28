; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;[ZC-UserLib] New file - test for the DarkMode user library.
;[ZC-Setup] part of the source package: purebasic-devel\DarkModeLib\ (built by SetupDarkIDE.cmd)
;
;  No XIncludeFile: the commands come from the library in PureLibraries\UserLibraries.
;  Build the library first with BuildDarkModeLib.cmd, then restart the IDE (or
;  Compiler > Restart Compiler) so it sees the new library.

EnableExplicit

Enumeration Gadgets
	#Gadget_String
	#Gadget_Combo
	#Gadget_Check
	#Gadget_List
	#Gadget_Button
EndEnumeration

Define bDark.i  = DarkModeEnable()
Define bCentre.i = DarkModeCentreRequesters()
Define iEvent.i

Debug "Dark mode on: "          + Str(bDark)
Debug "Requesters centred: "    + Str(bCentre)
Debug "Back colour: $"          + Hex(DarkModeColour(0))

If OpenWindow(0, 0, 0, 420, 300, "DarkMode user library test", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
	
	StringGadget   (#Gadget_String,  10,  10, 400,  24, "A string gadget")
	ComboBoxGadget (#Gadget_Combo,   10,  44, 200,  24)
	CheckBoxGadget (#Gadget_Check,  220,  44, 190,  24, "A check box")
	ListIconGadget (#Gadget_List,    10,  78, 400, 170, "Name", 150, #PB_ListIcon_FullRowSelect)
	ButtonGadget   (#Gadget_Button, 310, 260, 100,  30, "Requester")
	
	AddGadgetItem  (#Gadget_Combo,   -1, "First")
	AddGadgetItem  (#Gadget_Combo,   -1, "Second")
	SetGadgetState (#Gadget_Combo,    0)
	AddGadgetItem  (#Gadget_List,    -1, "One")
	AddGadgetItem  (#Gadget_List,    -1, "Two")
	
	Repeat
		iEvent = WaitWindowEvent()
		
		If iEvent = #PB_Event_Gadget And EventGadget() = #Gadget_Button
			MessageRequester("DarkMode", "This requester should be dark and centred on the window.")
		EndIf
		
	Until iEvent = #PB_Event_CloseWindow
	
EndIf
