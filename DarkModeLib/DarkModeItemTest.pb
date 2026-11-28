; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
; =============================================================
; DarkModeItemTest.pb
; [ZC-ItemRemap] Added by Zeb & Claude
; Last updated:	2026-10-23
; Test for the DarkMode user library: a ComboBox with images and a popup
; image menu with a submenu (both used to stay white in dark mode).
; Right-click the window for the popup menu.
; [ZC-DarkFix2] also: icon colours in the combo list, its scroll bar (many items),
; disabled ListIconGadget / EditorGadget, and InputRequester().
; [ZC-DarkFix14] also: "always show selection" in the ListIcon and a Tree, with or without the
; "Explorer" theme - click elsewhere / disable them: the selected item must stay visible.
; [ZC-SelColour] also: own selection colour (blue) for the ListIcon and the Tree.
; =============================================================

EnableExplicit

DarkModeEnable()

Enumeration
	#Win_Main
EndEnumeration

Enumeration
	#Gad_Combo
	#Gad_ComboPlain
	#Gad_Info
	#Gad_List			; [ZC-DarkFix2]
	#Gad_Editor			; [ZC-DarkFix2]
	#Gad_Disable		; [ZC-DarkFix2]
	#Gad_Input			; [ZC-DarkFix2]
	#Gad_Tree			; [ZC-DarkFix14]
	#Gad_Explorer		; [ZC-DarkFix14]
	#Gad_OwnColour		; [ZC-SelColour]
EndEnumeration
Debug "a test"
Enumeration
	#Menu_Popup
EndEnumeration

Enumeration
	#Item_Install
	#Item_Add
	#Item_Delete
	#Item_NoLabel
	#Item_Red
	#Item_Green
	#Item_Blue
	#Item_Folder
EndEnumeration

; a small square image in one colour, for the combo and the menu
Procedure.i ColourImage(lColour.l)
	Protected iImage.i = CreateImage(#PB_Any, 16, 16, 32, #PB_Image_Transparent)

	If iImage And StartDrawing(ImageOutput(iImage))
		DrawingMode(#PB_2DDrawing_AllChannels)
		Box(2,	2,	12,	12,	RGBA(Red(lColour), Green(lColour), Blue(lColour), 255))
		StopDrawing()
	EndIf

	ProcedureReturn iImage
EndProcedure

Define iEvent.i
Define iLoop.i			; [ZC-DarkFix2]
Define sAnswer.s		; [ZC-DarkFix2]
Define iImgRed.i	= ColourImage(RGB(220, 60, 60))
Define iImgGreen.i	= ColourImage(RGB(60, 200, 60))
Define iImgBlue.i	= ColourImage(RGB(70, 110, 230))
Define iImgGrey.i	= ColourImage(RGB(160, 160, 160))

If OpenWindow(#Win_Main, 0, 0, 420, 530, "DarkMode item test", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)

	; combo WITH images (ComboBoxEx32) - its drop-down list used to stay white
	ComboBoxGadget(#Gad_Combo,		10,	10,	250,	24,	#PB_ComboBox_Image)
	AddGadgetItem(#Gad_Combo,		-1,	"ironwail.exe   [32bit]",	ImageID(iImgRed))
	AddGadgetItem(#Gad_Combo,		-1,	"ironwail.exe   [64bit]",	ImageID(iImgGreen))
	AddGadgetItem(#Gad_Combo,		-1,	"fteqw64.exe    [64bit]",	ImageID(iImgBlue))
	AddGadgetItem(#Gad_Combo,		-1,	"winquake.exe   [32bit]",	ImageID(iImgGrey))

	; [ZC-DarkFix2] enough items for a scroll bar in the drop-down list
	For iLoop = 1 To 30
		AddGadgetItem(#Gad_Combo,	-1,	"extra item " + Str(iLoop),	ImageID(iImgBlue))
	Next
	SetGadgetState(#Gad_Combo,		0)

	; plain combo, to compare
	ComboBoxGadget(#Gad_ComboPlain,	10,	44,	250,	24)
	AddGadgetItem(#Gad_ComboPlain,	-1,	"plain item 1")
	AddGadgetItem(#Gad_ComboPlain,	-1,	"plain item 2")
	SetGadgetState(#Gad_ComboPlain,	0)

	TextGadget(#Gad_Info,			10,	80,	400,	40,	"Open both combo lists, then right-click the window" + #LF$ + "and open the 'Color label' submenu. All should be dark.")

	; [ZC-DarkFix2] lists to disable, and InputRequester
	ListIconGadget(#Gad_List,		10,	130,	195,	150,	"Name",	120,	#PB_ListIcon_GridLines | #PB_ListIcon_AlwaysShowSelection | #PB_ListIcon_FullRowSelect)	; [ZC-DarkFix14] was only GridLines
	AddGadgetItem(#Gad_List,		-1,	"first line")
	AddGadgetItem(#Gad_List,		-1,	"second line")
	AddGadgetItem(#Gad_List,		-1,	"third line")		; [ZC-DarkFix14]
	SetGadgetState(#Gad_List,		1)					; [ZC-DarkFix14] a selected row
	EditorGadget(#Gad_Editor,		215,	130,	195,	150)
	SetGadgetText(#Gad_Editor,		"Some text in the editor")
	CheckBoxGadget(#Gad_Disable,	10,	290,	250,	24,	"Disable the list and the editor")
	ButtonGadget(#Gad_Input,		10,	330,	200,	30,	"InputRequester...")

	; [ZC-DarkFix14] a tree with "always show selection", and the "Explorer" theme on / off
	TreeGadget(#Gad_Tree,			10,	370,	195,	150,	#PB_Tree_AlwaysShowSelection)
	AddGadgetItem(#Gad_Tree,		-1,	"first node",	0,	0)
	AddGadgetItem(#Gad_Tree,		-1,	"child",		0,	1)
	AddGadgetItem(#Gad_Tree,		-1,	"second node",	0,	0)
	SetGadgetState(#Gad_Tree,		2)
	CheckBoxGadget(#Gad_Explorer,	215,	370,	195,	24,	#DQUOTE$ + "Explorer" + #DQUOTE$ + " theme")
	CheckBoxGadget(#Gad_OwnColour,	215,	400,	195,	24,	"Own selection colour (blue)")	; [ZC-SelColour]

	; popup image menu with a submenu - the submenu items used to stay white
	If CreatePopupImageMenu(#Menu_Popup)
		MenuItem(#Item_Install,		"Install from archive",	ImageID(iImgGrey))
		MenuItem(#Item_Add,			"Add mod",				ImageID(iImgGreen))
		MenuItem(#Item_Delete,		"Delete mod",			ImageID(iImgRed))
		MenuBar()
		OpenSubMenu("Color label",	ImageID(iImgBlue))
			MenuItem(#Item_NoLabel,	"No label",				ImageID(iImgGrey))
			MenuItem(#Item_Red,		"Red",					ImageID(iImgRed))
			MenuItem(#Item_Green,	"Green",				ImageID(iImgGreen))
			MenuItem(#Item_Blue,	"Blue",					ImageID(iImgBlue))
		CloseSubMenu()
		MenuItem(#Item_Folder,		"Open mod folder")
	EndIf

	Repeat
		iEvent = WaitWindowEvent()

		If iEvent = #PB_Event_RightClick
			DisplayPopupMenu(#Menu_Popup, WindowID(#Win_Main))
		EndIf

		; [ZC-DarkFix2]
		If iEvent = #PB_Event_Gadget

			Select EventGadget()
				Case #Gad_Disable
					DisableGadget(#Gad_List,	GetGadgetState(#Gad_Disable))
					DisableGadget(#Gad_Editor,	GetGadgetState(#Gad_Disable))
					DisableGadget(#Gad_Tree,	GetGadgetState(#Gad_Disable))		; [ZC-DarkFix14]
				CallDebugger
				Case #Gad_OwnColour		; [ZC-SelColour] -1 = every ListIcon / Tree; -1 as colour = the theme's again

					If GetGadgetState(#Gad_OwnColour)
						DarkModeSelectionColour(-1,	RGB(0, 120, 215))
					Else
						DarkModeSelectionColour(-1,	-1)
					EndIf

					InvalidateRect_(GadgetID(#Gad_List),	0,	#True)
					InvalidateRect_(GadgetID(#Gad_Tree),	0,	#True)
				Case #Gad_Explorer		; [ZC-DarkFix14] the theme a program may set itself

					If GetGadgetState(#Gad_Explorer)
						SetWindowTheme_(GadgetID(#Gad_List),	"Explorer",	0)
						SetWindowTheme_(GadgetID(#Gad_Tree),	"Explorer",	0)
					Else
						SetWindowTheme_(GadgetID(#Gad_List),	"DarkMode_ItemsView",	0)
						SetWindowTheme_(GadgetID(#Gad_Tree),	"DarkMode_Explorer",	0)
					EndIf

				Case #Gad_Input
					sAnswer = InputRequester("DarkMode test", "Type something:", "default text")
			EndSelect

		EndIf

	Until iEvent = #PB_Event_CloseWindow

EndIf

; cleanup
FreeMenu(#Menu_Popup)
FreeImage(iImgRed)
FreeImage(iImgGreen)
FreeImage(iImgBlue)
FreeImage(iImgGrey)

; IDE Options = PureBasic 6.50 beta 4 (Windows - x64)
; CursorPosition = 149
; FirstLine = 111
; Folding = -
; EnableXP
; DPIAware