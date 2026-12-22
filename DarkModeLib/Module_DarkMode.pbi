; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
; [ZC-DarkMode] New file - not part of the official PureBasic source. Dark theme module used by the IDE and debugger.
;
;  DarkMode.pbi  -  version 0.3.5 (01 Dec 2026)	[ZC-MenuBarFont] + MenuBarFont(), Alt+letter for the items it draws;		0.3.4 (30 Nov 2026)	[ZC-MenuFont] + SetMenuFont();		0.3.3 (22 Nov 2026) [ZC-StatusColour] + StatusTextColour();		[ZC-Version] was "0.2 (prototype, 7 Oct 2026)" - see #Version$ below
;
;  Dark theme for PureBasic programs on Windows 10 (1809) and later.
;
;  Use:
;      XIncludeFile "DarkMode.pbi"
;      DarkMode::Enable()
;
;  That's all. Call Enable() once, before or after opening windows.
;  Every PureBasic window and gadget made after that (also by the Dialog library)
;  is themed when it is created. No special ComboBox flags, no window callback taken over.
;
;  How it works:
;  - Windows has dark versions of most standard controls ("DarkMode_Explorer", "DarkMode_CFD",
;    "DarkMode_ItemsView"). They are switched on per control with SetWindowTheme().
;  - A WH_CBT hook sees every window this thread creates. Windows that belong to a PureBasic
;    window get a small subclass, which applies the right theme when the control is created
;    and answers the WM_CTLCOLOR* messages with dark colours.
;  - Painted here, because Windows has no dark version: CheckBox/Option, Frame captions,
;    Panel tabs, menu bar, StatusBar, ToolBar buttons, ShortcutGadget, ListIcon grid lines.
;  - Recoloured here (Windows paints them light, then the lightness of every pixel is turned
;    round): DateGadget and its drop-down calendar, CalendarGadget, Spin arrows.
;  - [ZC-ItemRemap] Recoloured the same way, one item at a time: the drop-down list of a ComboBox
;    with images (#PB_ComboBox_Image, a "ComboBoxEx32") and image menu items that come out light
;    (e.g. a submenu of CreatePopupImageMenu). Items already drawn dark are left alone.
;  - [ZC-DarkFix2] the icons in those items keep their own colours; the ComboBoxEx drop-down
;    gets a dark scroll bar; a disabled ListIconGadget / EditorGadget is recoloured instead of
;    going light; InputRequester (Static + Edit + Button dialog) is themed like MessageRequester.
;  - MessageRequester is dark too. The Open/Save dialogs are left light on purpose.
;  - Colours a program sets itself with SetGadgetColor() are kept.
;
;  [ZC-Centre] DarkMode::CentreRequesters(): from then on every requester / system dialog (MessageRequester,
;  Open/Save, Font, Colour, Path...) opens in the centre of the window it belongs to, not of the
;  screen. Works with or without Enable(), so it can be used on its own.
;
;  DarkMode::Pause(#True) / DarkMode::Pause(#False): windows opened in between keep the normal
;  light look, with all their gadgets (e.g. a designer's preview of the user's own dialogs).
;
;  [ZC-ComboScroll] (04/11/2026 21:55 UK) the drop-down list of a plain ComboBox gets a dark scroll bar.
;  [ZC-ListBoxSel] (05/11/2026) a ListViewGadget's (ListBox) selected rows are drawn here: with the XP theme on,
;  Windows drew them as a white bar with white text (forum: Jacobus, ChrisR; the IDE's Help search list).
;  [ZC-NoStyles] (05/11/2026) without the XP theme option (modern themes off) Windows' dark themes can't work: Enable()
;  says so in the debug output, the ListIcon header keeps black text (it was white on the light classic header).
;  [ZC-LiveSwitch] (04/11/2026 19:30 UK, 19:50: a Tree keeps its ticks too) DarkMode::SetDark(#Window, #False / #True): a window that is already open,
;  with all its gadgets, switched to the light look and back again, while it stays open (asked for on the forum:
;  "Stormy"'s main window). While it is light, the module's subclasses pass every message of that window straight
;  on to PureBasic / Windows, so nothing of it is painted dark; going dark again themes it the way Enable() does.
;  It also works for a window opened while paused (it is made a themed window then). Popup menus are one setting
;  for the whole program: they follow the last SetDark() call. DarkMode::IsDark(#Window) says how a window looks.
;
;  On Linux/macOS and Windows before 10, Enable() does nothing and returns #False.

DeclareModule DarkMode

	#BackColor   		= $202020   ;window / container background
	#ControlColor 		= $2B2B2B   ;edit, list and tree background
	#TextColor   		= $E6E6E6
	#GrayText    		= $8C8C8C   ;disabled text
	#BorderColor 		= $5A5A5A   ;frame lines, tab borders
	#SelectColor 		= $404040   ;selected panel tab
	#SelectInactive 	= $555555	;[ZC-DarkFix14] selected item of a list / tree that hasn't got the focus ("always show selection")

	;[ZC-Version] this DarkMode's version - quote it when reporting a problem; raised with every release
	;(listed at the top of CHANGES-DarkMode.txt). Library users: DarkModeVersion() gives #Version.
	#Version$	= "0.3.5"		;major.minor.patch	[ZC-MenuBarFont] was "0.3.4"
	#Version	= 304			;the same as a number: major * 10000 + minor * 100 + patch

	Declare.i iVersion()		;[ZC-Version] #Version, for code that only has the library

	Declare Enable()
	Declare IsEnabled()
	Declare Pause(bPause.i = #True)   ;#True: windows opened from now on are left light, #False: themed again
	Declare SetDark(iWindow.i, bDark.i = #True)   ;[ZC-LiveSwitch] an open window (and its gadgets) light (#False) or dark again (#True)
	Declare IsDark(iWindow.i)                     ;[ZC-LiveSwitch] #True when that window has the dark look
	Declare.l Shade(lColour.l, iPercent.i = 35)   ;a program's own light tint, made dark (unchanged when not enabled)
	Declare.l Text(lColour.l)                     ;a program's own text colour: #TextColor when enabled
	Declare CentreRequesters(bOn.i = #True)       ;[ZC-Centre] requesters open centred on their window (#False: Windows' own place)
	Declare SplitterLine(bOn.i = #True)           ;[ZC-SplitLine] splitters: drag a line, resize once when let go (#False: live)
	Declare SelectionColour(iGadget.i, lBack.l = -1, lText.l = -1)	;[ZC-SelColour] own colours for selected items of a ListIcon / Tree (-1 = all of them, lBack -1 = the theme's again)
	Declare FreeAll()								;[ZC-DMFree] at the very end: everything Enable() made freed again (brushes, pens, hook, libraries...)
	Declare SetMenuFont(hFont.i = 0)				;[ZC-MenuFont] drop-down menu items in this font (0 = Windows' own); dark mode only
	Declare SetMenuIconCallback(*Proc)			;[ZC-MenuFont4] Procedure.i Icon(iMenuItem.i): the ImageID of a menu item's picture (0 = none), for SetMenuFont()'s drawing
	Declare MenuFontPause(bPause.i = #True)		;[ZC-MenuFont] #True: menus opened now keep Windows' drawing (e.g. a shell context menu), #False: the font again
	Declare StatusTextColour(iStatusBar.i, iField.i, lColour.l = -1)	;[ZC-StatusColour] one StatusBar field's text in its own colour (-1 = the theme's again; dark mode only)
	Declare MenuBarFont(hWnd.i)					;[ZC-MenuBarFont] the window's menu bar (File, Edit ...) in SetMenuFont()'s font too - call after the menu is made; dark mode only

EndDeclareModule

Module DarkMode

	EnableExplicit

	;[ZC-Version] on every system (outside the Windows-only part below)
	Procedure.i iVersion()
		ProcedureReturn #Version
	EndProcedure

	CompilerIf #PB_Compiler_OS <> #PB_OS_Windows

		Procedure Enable()
			ProcedureReturn #False
		EndProcedure

		Procedure IsEnabled()
			ProcedureReturn #False
		EndProcedure
		
		Procedure Pause(bPause.i = #True)
		EndProcedure
		
		Procedure SetDark(iWindow.i, bDark.i = #True)	;[ZC-LiveSwitch] nothing to do outside Windows
			ProcedureReturn #False
		EndProcedure
		
		Procedure IsDark(iWindow.i)						;[ZC-LiveSwitch]
			ProcedureReturn #False
		EndProcedure
		
		Procedure.l Shade(lColour.l, iPercent.i = 35)
			ProcedureReturn lColour
		EndProcedure
		
		Procedure.l Text(lColour.l)
			ProcedureReturn lColour
		EndProcedure

		Procedure CentreRequesters(bOn.i = #True)   ;[ZC-Centre] nothing to do outside Windows
			ProcedureReturn #False
		EndProcedure

		Procedure SplitterLine(bOn.i = #True)   ;[ZC-SplitLine] nothing to do outside Windows
		EndProcedure

		Procedure SelectionColour(iGadget.i, lBack.l = -1, lText.l = -1)	;[ZC-SelColour] nothing to do outside Windows
		EndProcedure

		Procedure FreeAll()		;[ZC-DMFree] nothing to do outside Windows
		EndProcedure

		Procedure StatusTextColour(iStatusBar.i, iField.i, lColour.l = -1)	;[ZC-StatusColour] nothing to do outside Windows
		EndProcedure

		Procedure SetMenuFont(hFont.i = 0)	;[ZC-MenuFont] nothing to do outside Windows
		EndProcedure

		Procedure MenuFontPause(bPause.i = #True)	;[ZC-MenuFont] nothing to do outside Windows
		EndProcedure

		Procedure SetMenuIconCallback(*Proc)	;[ZC-MenuFont4] nothing to do outside Windows
		EndProcedure

		Procedure MenuBarFont(hWnd.i)			;[ZC-MenuBarFont] nothing to do outside Windows
		EndProcedure

	CompilerElse

		;- ----- Constants and structures -----

		#DWMWA_DarkTitle      = 20   ;DWMWA_USE_IMMERSIVE_DARK_MODE (Windows 10 2004 and later)
		#DWMWA_DarkTitleOld   = 19   ;same, Windows 10 1809 - 1909
		#AppMode_ForceDark    = 2
		#AppMode_Default      = 0   ;[ZC-LiveSwitch] popup menus as Windows has them (light)
		#DM_CLR_Default       = $FF000000   ;[ZC-LiveSwitch] CLR_DEFAULT: a control's own colour again
		#DM_TVM_GetNextItem   = $110A       ;[ZC-LiveSwitch] TVM_GETNEXTITEM
		#DM_TVM_GetItemState  = $1127       ;[ZC-LiveSwitch] TVM_GETITEMSTATE
		#DM_TVM_SetItemW      = $113F       ;[ZC-LiveSwitch] TVM_SETITEMW
		#DM_TVGN_Root         = 0
		#DM_TVGN_Next         = 1
		#DM_TVGN_Child        = 4
		#DM_TVIF_State        = $0008
		#DM_TVIS_StateMask    = $F000       ;TVIS_STATEIMAGEMASK: the tick is the state image

		;[ZC-OldPB] Windows constants an older PureBasic may not have (PB 6.30 has no #TVM_SETBKCOLOR):
		;each is only made here when PureBasic doesn't know it already
		CompilerIf Defined(TVM_SETBKCOLOR, #PB_Constant) = 0
			#TVM_SETBKCOLOR = $111D
		CompilerEndIf
		CompilerIf Defined(TVM_SETTEXTCOLOR, #PB_Constant) = 0
			#TVM_SETTEXTCOLOR = $111E
		CompilerEndIf
		CompilerIf Defined(TVM_GETITEM, #PB_Constant) = 0
			#TVM_GETITEM = $113E
		CompilerEndIf
		CompilerIf Defined(TVM_GETITEMRECT, #PB_Constant) = 0
			#TVM_GETITEMRECT = $1104
		CompilerEndIf
		CompilerIf Defined(TVIF_TEXT, #PB_Constant) = 0
			#TVIF_TEXT = $0001
		CompilerEndIf
		CompilerIf Defined(LVM_SETBKCOLOR, #PB_Constant) = 0
			#LVM_SETBKCOLOR = $1001
		CompilerEndIf
		CompilerIf Defined(LVM_GETIMAGELIST, #PB_Constant) = 0
			#LVM_GETIMAGELIST = $1002
		CompilerEndIf
		CompilerIf Defined(LVM_SETTEXTCOLOR, #PB_Constant) = 0
			#LVM_SETTEXTCOLOR = $1024
		CompilerEndIf
		CompilerIf Defined(LVM_SETTEXTBKCOLOR, #PB_Constant) = 0
			#LVM_SETTEXTBKCOLOR = $1026
		CompilerEndIf
		CompilerIf Defined(LVM_GETSUBITEMRECT, #PB_Constant) = 0
			#LVM_GETSUBITEMRECT = $1038
		CompilerEndIf
		CompilerIf Defined(LVM_GETITEM, #PB_Constant) = 0
			#LVM_GETITEM = $104B
		CompilerEndIf
		CompilerIf Defined(LVM_GETCOLUMN, #PB_Constant) = 0
			#LVM_GETCOLUMN = $105F
		CompilerEndIf
		CompilerIf Defined(LVM_GETITEMTEXT, #PB_Constant) = 0
			#LVM_GETITEMTEXT = $1073
		CompilerEndIf
		CompilerIf Defined(LVIF_TEXT, #PB_Constant) = 0
			#LVIF_TEXT = $0001
		CompilerEndIf
		CompilerIf Defined(LVIF_IMAGE, #PB_Constant) = 0
			#LVIF_IMAGE = $0002
		CompilerEndIf
		CompilerIf Defined(LVCF_FMT, #PB_Constant) = 0
			#LVCF_FMT = $0001
		CompilerEndIf
		CompilerIf Defined(LVSIL_SMALL, #PB_Constant) = 0
			#LVSIL_SMALL = 1
		CompilerEndIf
		CompilerIf Defined(HDM_GETITEMCOUNT, #PB_Constant) = 0
			#HDM_GETITEMCOUNT = $1200
		CompilerEndIf
		CompilerIf Defined(EM_GETCHARFORMAT, #PB_Constant) = 0
			#EM_GETCHARFORMAT = $043A
		CompilerEndIf
		CompilerIf Defined(EM_SETBKGNDCOLOR, #PB_Constant) = 0
			#EM_SETBKGNDCOLOR = $0443
		CompilerEndIf
		CompilerIf Defined(EM_SETCHARFORMAT, #PB_Constant) = 0
			#EM_SETCHARFORMAT = $0444
		CompilerEndIf
		CompilerIf Defined(CFE_AUTOCOLOR, #PB_Constant) = 0
			#CFE_AUTOCOLOR = $40000000
		CompilerEndIf
		CompilerIf Defined(CFM_COLOR, #PB_Constant) = 0
			#CFM_COLOR = $40000000
		CompilerEndIf
		CompilerIf Defined(SCF_DEFAULT, #PB_Constant) = 0
			#SCF_DEFAULT = 0
		CompilerEndIf
		CompilerIf Defined(SCF_ALL, #PB_Constant) = 0
			#SCF_ALL = 4
		CompilerEndIf
		CompilerIf Defined(CDRF_DODEFAULT, #PB_Constant) = 0
			#CDRF_DODEFAULT = 0
		CompilerEndIf
		CompilerIf Defined(CDRF_SKIPDEFAULT, #PB_Constant) = 0
			#CDRF_SKIPDEFAULT = 4
		CompilerEndIf
		CompilerIf Defined(TCN_SELCHANGE, #PB_Constant) = 0
			#TCN_SELCHANGE = -551
		CompilerEndIf
		CompilerIf Defined(TCIF_TEXT, #PB_Constant) = 0
			#TCIF_TEXT = $0001
		CompilerEndIf
		CompilerIf Defined(HOTKEYF_SHIFT, #PB_Constant) = 0
			#HOTKEYF_SHIFT = 1
		CompilerEndIf
		CompilerIf Defined(HOTKEYF_CONTROL, #PB_Constant) = 0
			#HOTKEYF_CONTROL = 2
		CompilerEndIf
		CompilerIf Defined(HOTKEYF_ALT, #PB_Constant) = 0
			#HOTKEYF_ALT = 4
		CompilerEndIf
		CompilerIf Defined(HOTKEYF_EXT, #PB_Constant) = 0
			#HOTKEYF_EXT = 8
		CompilerEndIf
		CompilerIf Defined(ILD_TRANSPARENT, #PB_Constant) = 0
			#ILD_TRANSPARENT = 1
		CompilerEndIf
		CompilerIf Defined(WM_UPDATEUISTATE, #PB_Constant) = 0
			#WM_UPDATEUISTATE = $0128
		CompilerEndIf
		CompilerIf Defined(WM_CAPTURECHANGED, #PB_Constant) = 0
			#WM_CAPTURECHANGED = $0215
		CompilerEndIf
		CompilerIf Defined(WM_MOUSELEAVE, #PB_Constant) = 0
			#WM_MOUSELEAVE = $02A3
		CompilerEndIf
		CompilerIf Defined(WM_PRINTCLIENT, #PB_Constant) = 0
			#WM_PRINTCLIENT = $0318
		CompilerEndIf
		CompilerIf Defined(TME_LEAVE, #PB_Constant) = 0
			#TME_LEAVE = 2
		CompilerEndIf
		CompilerIf Defined(WS_EX_NOACTIVATE, #PB_Constant) = 0
			#WS_EX_NOACTIVATE = $08000000
		CompilerEndIf
		CompilerIf Defined(MONITOR_DEFAULTTONEAREST, #PB_Constant) = 0
			#MONITOR_DEFAULTTONEAREST = 2
		CompilerEndIf
		CompilerIf Defined(LB_SETCARETINDEX, #PB_Constant) = 0
			#LB_SETCARETINDEX = $019E
		CompilerEndIf
		CompilerIf Defined(BS_PUSHLIKE, #PB_Constant) = 0
			#BS_PUSHLIKE = $1000
		CompilerEndIf
		CompilerIf Defined(BS_MULTILINE, #PB_Constant) = 0
			#BS_MULTILINE = $2000
		CompilerEndIf
		CompilerIf Defined(BST_INDETERMINATE, #PB_Constant) = 0
			#BST_INDETERMINATE = 2
		CompilerEndIf
		CompilerIf Defined(ODS_GRAYED, #PB_Constant) = 0
			#ODS_GRAYED = 2
		CompilerEndIf
		CompilerIf Defined(ODA_DRAWENTIRE, #PB_Constant) = 0
			#ODA_DRAWENTIRE = 1
		CompilerEndIf
		CompilerIf Defined(HCBT_CREATEWND, #PB_Constant) = 0
			#HCBT_CREATEWND = 3
		CompilerEndIf
		CompilerIf Defined(HCBT_DESTROYWND, #PB_Constant) = 0
			#HCBT_DESTROYWND = 4
		CompilerEndIf
		CompilerIf Defined(HCBT_ACTIVATE, #PB_Constant) = 0
			#HCBT_ACTIVATE = 5
		CompilerEndIf
		CompilerIf Defined(GA_ROOT, #PB_Constant) = 0
			#GA_ROOT = 2
		CompilerEndIf

		#Kind_None   = 0
		#Kind_Check  = 1
		#Kind_Radio  = 2
		#Kind_Group  = 3
		#Kind_Tab    = 4
		#Kind_Back   = 5            ;windows/containers: background filled in WM_ERASEBKGND
		#Kind_Status = 6            ;StatusBar: painted here
		#Kind_Remap  = 7            ;controls without any colour support (Date): painted by Windows, then recoloured
		#Kind_Hotkey = 8            ;ShortcutGadget: painted here
		#Kind_IP     = 9            ;IPAddressGadget: background, dots and border painted here, the 4 fields are Edits
		#Kind_Rich   = 10           ;EditorGadget: draws its frame again when it paints, so the flat frame follows
		#Kind_Split  = 11           ;SplitterGadget: background and separator painted here
		#Kind_Push		= 12		;[ZC-Classic] push button, XP theme off: painted here
		#Kind_Combo		= 13		;[ZC-Classic] ComboBox, XP theme off: border and arrow button painted over the classic ones
		#Kind_Scroll	= 14		;[ZC-Classic4] ScrollBarGadget, XP theme off: arrows and thumb painted over the classic ones

		;[ZC-Classic] header (ListIcon / ExplorerList column titles), XP theme off: painted here
		#DM_HDM_GetItemW	= $120B
		#DM_HDI_Text		= $0002
		#DM_HDI_Format		= $0004
		#DM_HDF_Right		= $0001
		#DM_HDF_Center		= $0002

		;[ZC-SpeedClass] control classes as numbers (kept in the "DM_Class" property), see iClassId()
		#Cls_Toolbar  = 1
		#Cls_Header   = 2
		#Cls_Trackbar = 3
		#Cls_List     = 4           ;SysListView32 (ListIcon)
		#Cls_Calendar = 5           ;SysMonthCal32
		#Cls_Date     = 6           ;SysDateTimePick32
		#Cls_ComboLB  = 7           ;ComboLBox (drop-down list of a combo)
		#Cls_ComboEx  = 8           ;ComboBoxEx32
		#Cls_Other    = 9
		#Cls_Tree     = 10          ;[ZC-DarkFix14] SysTreeView32
		#Cls_ListBox  = 11          ;[ZC-ListBoxSel] ListBox (ListViewGadget)
		#DM_ListBoxSelBack = $D77800	;[ZC-ListBoxSel] RGB(0, 120, 215): a ListBox's selection while it has the focus

		;Windows values PureBasic doesn't define (or not in every version)
		#DM_PBM_SetBkColor    = $2001   ;PBM_SETBKCOLOR
		#DM_PBM_SetBarColor   = $0409   ;PBM_SETBARCOLOR
		#DM_TVM_SetLineColor  = $1128   ;TVM_SETLINECOLOR
		#DM_CCS_NoDivider     = $0040   ;CCS_NODIVIDER
		#DM_TVM_SetImageList  = $1109   ;TVM_SETIMAGELIST
		#DM_LVM_SetImageList  = $1003   ;LVM_SETIMAGELIST
		#DM_LVM_SetExStyle    = $1036   ;LVM_SETEXTENDEDLISTVIEWSTYLE
		#DM_LVM_GetExStyle    = $1037   ;LVM_GETEXTENDEDLISTVIEWSTYLE
		#DM_LVS_EX_CheckBoxes = $0004
		#DM_TVS_CheckBoxes    = $0100
		#DM_ImageList_State   = 2       ;LVSIL_STATE / TVSIL_STATE
		#DM_ILC_Color24       = $0018
		#DM_ILC_Mask          = $0001
		#DM_TCM_GetItemCount  = $1304
		#DM_TCM_GetItemRect   = $130A
		#DM_TCM_GetCurSel     = $130B
		#DM_TCM_GetItemW      = $133C
		#DM_TCM_AdjustRect    = $1328
		#DM_TCM_GetImageList	= $1302		;[ZC-PanelImg] the image list of the tabs
		#DM_TCIF_Image			= $0002		;[ZC-PanelImg] TCIF_IMAGE
		#DM_WM_QueryUIState   = $0129
		#DM_UISF_HideFocus    = $0001
		#DM_BST_Pushed        = $0004
		#DM_ReTheme           = #WM_APP + $3D4   ;own message: apply colours again after PureBasic has set its own
		#DM_ScrollRepaint		= #WM_APP + $3D5	;[ZC-Classic4d] own message: paint a classic scroll bar dark again, once Windows has finished with it
		#DM_ScrollTimer			= $5A43				;[ZC-Classic4f] own timer on a classic scroll bar while the mouse is held on it
		#DM_ComboTimer			= $5A44				;[ZC-ComboHead5] own one-off timer on an image ComboBox: repaint it once more after theming
		#DM_RepaintTimer      = $D44A            ;own timer id: repaint a recoloured control after its animation
		#DM_RepaintDelay      = 400              ;ms, longer than the calendar's month slide
		
		;menu bar (undocumented "UAH" messages, also used by Notepad++)
		#DM_WM_UahDrawMenu     = $0091
		#DM_WM_UahDrawMenuItem = $0092
		#DM_ODS_HotLight       = $0040
		#DM_ODS_Inactive       = $0080
		#DM_ODS_NoAccel        = $0100
		#DM_OBJID_Menu         = -3
		#DM_MIIM_String        = $0040
		#DM_DT_HidePrefix      = $100000
		
		;status bar
		#DM_SB_GetParts      = $0406
		#DM_SB_GetRect       = $040A
		#DM_SB_GetTextLength = $040C   ;W
		#DM_SB_GetText       = $040D   ;W
		#DM_SBT_OwnerDraw    = $1000
		#DM_SBARS_SizeGrip   = $0100
		
		;custom draw
		#DM_NM_CustomDraw         = -12
		#DM_CDDS_PrePaint         = $00001
		#DM_CDDS_ItemPrePaint     = $10001
		#DM_CDRF_NotifyItemDraw   = $20
		#DM_TBCDRF_HiliteHotTrack = $20000
		#DM_TBCDRF_UseCDColors    = $800000
		#DM_CDDS_PostPaint        = $00002
		#DM_CDRF_NotifyPostPaint  = $10
		
		;ListIcon grid lines
		#DM_LVM_GetItemCount   = $1004
		#DM_LVM_GetItemRect    = $100E
		#DM_LVM_GetHeader      = $101F
		#DM_LVM_GetTopIndex    = $1027
		#DM_LVM_GetExStyle     = $1037
		#DM_LVS_EX_GridLines   = $0001
		#DM_LVM_GetBkColor     = $1000   ;LVM_GETBKCOLOR
		#DM_FontNameCombo      = 1136    ;Font dialog: cmb1 (font names), cmb2 (styles), cmb3 (sizes)
		#DM_ColorBox1          = 720     ;[ZC-ColorDlg] Colour dialog: COLOR_BOX1, the first basic colour box
		#DM_ColorCustom1       = 721     ;[ZC-ColorDlg] COLOR_CUSTOM1, the first custom colour box
		#DM_FontSizeCombo      = 1138
		#DM_FontColourCombo    = 1139    ;cmb4, only shown with #PB_FontRequester_Effects
		#DM_FontScriptCombo    = 1140    ;cmb5
		#DM_FontSample         = 1092    ;stc5: the hidden static the sample is drawn over
		#DM_ChooseFontGetLogFont = #WM_USER + 1   ;WM_CHOOSEFONT_GETLOGFONT
		#DM_CB_GetComboBoxInfo = $164    ;CB_GETCOMBOBOXINFO
		#DM_HDM_GetItemCount   = $1200
		#DM_HDM_GetItemRect    = $1207
		
		;date / calendar
		#DM_DTN_DropDown      = -754
		#DM_DTM_GetMonthCal   = $1008
		
		;shortcut gadget
		#DM_HKM_GetHotKey = $0402

		Structure DM_TCITEM         ;TCITEMW, laid out by hand so it is right on x86 and x64
			lMask.l
			lState.l
			lStateMask.l
			CompilerIf #PB_Compiler_Processor = #PB_Processor_x64
				lPad.l
			CompilerEndIf
			iText.i
			lTextMax.l
			lImage.l
			iParam.i
		EndStructure

		Structure DM_CREATESTRUCT   ;only the start of CREATESTRUCT is needed
			iCreateParams.i
			iInstance.i
			iMenu.i
			hwndParent.i
			lCy.l
			lCx.l
			lY.l
			lX.l
			lStyle.l
		EndStructure
		
		Structure DM_DllVersion		;[ZC-NoStyles] DLLVERSIONINFO
			lSize.l
			lMajor.l
			lMinor.l
			lBuild.l
			lPlatform.l
		EndStructure

		Structure DM_HDITEM			;[ZC-Classic] HDITEMW, laid out by hand so it is right on x86 and x64
			lMask.l
			lCxy.l
			iText.i
			iBitmap.i
			lTextMax.l
			lFormat.l
			iParam.i
			lImage.l
			lOrder.l
			lType.l
			CompilerIf #PB_Compiler_Processor = #PB_Processor_x64
				lPad.l
			CompilerEndIf
			iFilter.i
			lState.l
			CompilerIf #PB_Compiler_Processor = #PB_Processor_x64
				lPad2.l
			CompilerEndIf
		EndStructure

		Structure DM_COMBOBOXINFO   ;COMBOBOXINFO
			lSize.l
			rcItem.RECT
			rcButton.RECT
			lStateButton.l
			hwndCombo.i
			hwndItem.i
			hwndList.i
		EndStructure
		
		Structure DM_CBT_CREATEWND
			*lpcs.DM_CREATESTRUCT
			hwndInsertAfter.i
		EndStructure
		
		Structure DM_UAHDRAWMENU      ;UAHMENU
			hMenu.i
			hDC.i
			lFlags.l
		EndStructure
		
		Structure DM_UAHDRAWMENUITEM  ;DRAWITEMSTRUCT + UAHMENU + UAHMENUITEM (only the position is needed)
			dis.DRAWITEMSTRUCT
			hMenu.i
			hDC.i
			lFlags.l
			CompilerIf #PB_Compiler_Processor = #PB_Processor_x64
				lPad.l
			CompilerEndIf
			lPosition.l
		EndStructure
		
		Structure DM_MENUINFO Align #PB_Structure_AlignC	;[ZC-MenuBarFont] MENUINFO: a menu's background brush (SetMenuInfo)
			cbSize.l
			fMask.l
			dwStyle.l
			cyMax.l
			hbrBack.i
			dwContextHelpID.l
			dwMenuData.i
		EndStructure

		Structure DM_MENUBARINFO
			lSize.l
			rcBar.RECT
			CompilerIf #PB_Compiler_Processor = #PB_Processor_x64
				lPad.l
			CompilerEndIf
			hMenu.i
			hwndMenu.i
			lFlags.l
			CompilerIf #PB_Compiler_Processor = #PB_Processor_x64
				lPad2.l
			CompilerEndIf
		EndStructure
		
		Structure DM_NMTBCUSTOMDRAW
			nmcd.NMCUSTOMDRAW
			hbrMonoDither.i
			hbrLines.i
			hpenLines.i
			clrText.l
			clrMark.l
			clrTextHighlight.l
			clrBtnFace.l
			clrBtnHighlight.l
			clrHighlightHotTrack.l
			rcText.RECT
			nStringBkMode.l
			nHLStringBkMode.l
			iListGap.l
		EndStructure
		
		Prototype.i ProtoAllowDarkModeForWindow(hWnd.i, lAllow.l)
		Prototype.i ProtoSetPreferredAppMode(lMode.l)
		Prototype.i ProtoFlushMenuThemes()
		Prototype.l ProtoDwmSetWindowAttribute(hWnd.i, lAttribute.l, *Value, lSize.l)
		Prototype.l ProtoBufferedPaintStopAllAnimations(hWnd.i)
		Prototype.i ProtoGetWindowTheme(hWnd.i)		;[ZC-Classic2]

		Global fnAllowDarkModeForWindow.ProtoAllowDarkModeForWindow
		Global fnSetPreferredAppMode.ProtoSetPreferredAppMode
		Global fnFlushMenuThemes.ProtoFlushMenuThemes
		Global fnDwmSetWindowAttribute.ProtoDwmSetWindowAttribute
		Global fnStopAnimations.ProtoBufferedPaintStopAllAnimations
		Global fnGetWindowTheme.ProtoGetWindowTheme		;[ZC-Classic2] see bClassic()

		Global iHook.i
		Global iUxThemeLib.i		;[ZC-DMFree] the two libraries LoadApis() opens (were Protected there), closed by FreeAll()
		Global iDwmLib.i
		Global iBrushBack.i
		Global iBrushControl.i
		Global iBrushSelect.i
		Global iBrushBorder.i
		Global iPenBorder.i			;[ZC-SpeedPen] #BorderColor pen, made once (frames, grid lines, tabs, status bar)
		Global iAtomOld.i			;[ZC-SpeedProp] property atoms: GetProp_() with a name looks the name up every
		Global iAtomKind.i			;               time, and SubclassProc() reads two on every window message
		Global iAtomClass.i			;[ZC-SpeedClass] the control's class as a number, see iClassId()
		Global lSelBackAll.l = -1	;[ZC-SelColour] SelectionColour(-1, ...): selection colours for every ListIcon / Tree (-1 = none)
		Global lSelTextAll.l = -1	;[ZC-SelColour]
		Global Dim aZCRemap.i(255)	;[ZC-SpeedRemap] PaintRemap(): value + shift -> recoloured value (was 3 divisions per pixel)
		Global bEnabled.i
		Global hMenuFont.i			;[ZC-MenuFont] SetMenuFont(): the font for drop-down menu items (the caller's, 0 = Windows' own)
		Global bMenuFontPaused.i	;[ZC-MenuFont] MenuFontPause()

		Structure DM_MENUITEMINFO Align #PB_Structure_AlignC	;[ZC-MenuFont] MENUITEMINFO with hbmpItem, laid out as Windows has it
			cbSize.l
			fMask.l
			fType.l
			fState.l
			wID.l
			hSubMenu.i
			hbmpChecked.i
			hbmpUnchecked.i
			dwItemData.i
			dwTypeData.i
			cch.l
			hbmpItem.i
		EndStructure

		Structure DM_MenuItem		;[ZC-MenuFont] a menu item we draw: its menu, text (label Tab shortcut) and picture
			hMenu.i
			sText.s
			hBmp.i
			bSep.i				;[ZC-MenuFont2] a separator line
			bSub.i				;[ZC-MenuFont2] opens a submenu (we draw its arrow)
			bBar.i				;[ZC-MenuBarFont] a title on the menu bar (File, Edit ...)
		EndStructure

		Global NewList lstMenuItem.DM_MenuItem()	;[ZC-MenuFont] its address is the item's dwItemData
		Global NewMap mpMenuItem.i()				;[ZC-MenuFont2] the same addresses, for a quick "is it ours?" (was a walk through the list on every draw)
		Global hMenuBrushBack.i, hMenuBrushSel.i	;[ZC-MenuFont2] made once (were made and freed for every item drawn)
		Prototype.i ProtoAlphaBlend(hDest.i, x.l, y.l, w.l, h.l, hSrc.i, xs.l, ys.l, ws.l, hs.l, lBlend.l)	;[ZC-MenuFont]
		Global fnAlphaBlend.ProtoAlphaBlend		;[ZC-MenuFont] msimg32's AlphaBlend (the menu pictures have see-through parts)
		Global iMsImg32.i
		Prototype.i ProtoMenuIcon(iMenuItem.i)		;[ZC-MenuFont4]
		Global fnMenuIcon.ProtoMenuIcon				;[ZC-MenuFont4] SetMenuIconCallback(): the program says which picture an item has
		Global bStyles.i = #True	;[ZC-NoStyles] modern themes (visual styles, the XP theme option) are on
		Global bPaused.i   ;see Pause()
		Global iAtomLight.i		;[ZC-LiveSwitch] property "DM_Light": a window SetDark() has made light (on the window and each gadget)
		Global iLightCount.i	;[ZC-LiveSwitch] how many windows are light now (0: the check below costs nothing)
		Global hSwitchRoot.i	;[ZC-LiveSwitch] the window SetDark() is working on (for EnumOwned())
		Global bSwitchDark.i	;[ZC-LiveSwitch] and which way
		Global hRepaintLater.i   ;recoloured control to paint once more when #DM_RepaintTimer fires
		Global iCentreHook.i     ;[ZC-Centre] WH_CBT hook of CentreRequesters()

		Declare SubclassProc(hWnd, uMsg, wParam, lParam)
		Declare bSelectionColours(hWnd, lShowAlways.l, *lBack.Long, *lText.Long)	;[ZC-ListBoxSel] used by ListBoxSelPaint(), above it
		Declare GreyFont(hWnd, iFont)
		Declare GreyFontNow(hWnd)
		Declare RepaintLater(hWnd)

		;- ----- Small helpers -----

		Procedure.s ClassOf(hWnd)
			Protected sClass.s = Space(80)

			GetClassName_(hWnd, @sClass, 80)
			ProcedureReturn PeekS(@sClass)
		EndProcedure

		
		
		
		
		
		;[ZC-SpeedClass] the class as a number, worked out once per control and kept in a property.
		;ClassOf() makes two strings on each call, and was called for every NM_CUSTOMDRAW (each
		;item of each repaint of toolbars, headers, lists) and in the paint / message code.
		Procedure.i iClassId(hWnd)
			Protected iId.i = GetProp_(hWnd, iAtomClass)

			If iId = 0

				Select ClassOf(hWnd)
					Case "ToolbarWindow32"   : iId = #Cls_Toolbar
					Case "SysHeader32"       : iId = #Cls_Header
					Case "msctls_trackbar32" : iId = #Cls_Trackbar
					Case "SysListView32"     : iId = #Cls_List
					Case "SysMonthCal32"     : iId = #Cls_Calendar
					Case "SysDateTimePick32" : iId = #Cls_Date
					Case "ComboLBox"         : iId = #Cls_ComboLB
					Case "ComboBoxEx32"      : iId = #Cls_ComboEx
					Case "SysTreeView32"     : iId = #Cls_Tree		;[ZC-DarkFix14]
					Case "ListBox"           : iId = #Cls_ListBox	;[ZC-ListBoxSel]
					Default                  : iId = #Cls_Other
				EndSelect

				SetProp_(hWnd, iAtomClass, iId)
			EndIf

			ProcedureReturn iId
		EndProcedure

		Procedure IsPBWindowClass(sClass.s)
			ProcedureReturn Bool(Left(sClass, 12) = "WindowClass_")
		EndProcedure

		;[ZC-NoStyles] the common controls in use are version 6 (they are with the XP theme option, version 5 without)
		Procedure.i bCommonControls6()
			Protected hDll.i = GetModuleHandle_("comctl32.dll"), *fnVersion, dvi.DM_DllVersion

			If hDll = 0
				ProcedureReturn #False
			EndIf

			*fnVersion = GetProcAddress_(hDll, "DllGetVersion")

			If *fnVersion = 0
				ProcedureReturn #False
			EndIf

			dvi\lSize = SizeOf(DM_DllVersion)
			CallFunctionFast(*fnVersion, @dvi)
			ProcedureReturn Bool(dvi\lMajor >= 6)
		EndProcedure

		Procedure LoadApis()
			Protected iIndex.i		;[ZC-SpeedRemap]

			;[ZC-SpeedProp] the same atoms SetProp_() makes from these names, so old and new calls agree
			If iAtomOld = 0
				iAtomOld   = GlobalAddAtom_("DM_Old")
				iAtomKind  = GlobalAddAtom_("DM_Kind")
				iAtomClass = GlobalAddAtom_("DM_Class")   ;[ZC-SpeedClass]
				iAtomLight = GlobalAddAtom_("DM_Light")   ;[ZC-LiveSwitch]
			EndIf

			If ArraySize(aZCRemap()) <> 255		;[ZC-DMFree] freed by FreeAll(): made again when enabled again
				Dim aZCRemap.i(255)
			EndIf

			;[ZC-SpeedRemap] the recolour table: the same sum PaintRemap() did for every pixel
			For iIndex = 0 To 255
				aZCRemap(iIndex) = (#ControlColor & $FF) + (iIndex * ((#TextColor & $FF) - (#ControlColor & $FF))) / 255
			Next

			iUxThemeLib = OpenLibrary(#PB_Any, "uxtheme.dll")		;[ZC-DMFree] a Global now (was iUxTheme)

			If iUxThemeLib
				;these three are not exported by name, only by number (used the same way by Notepad++)
				fnAllowDarkModeForWindow = GetProcAddress_(LibraryID(iUxThemeLib), 133)
				fnSetPreferredAppMode    = GetProcAddress_(LibraryID(iUxThemeLib), 135)
				fnFlushMenuThemes        = GetProcAddress_(LibraryID(iUxThemeLib), 136)
				fnStopAnimations         = GetFunction(iUxThemeLib, "BufferedPaintStopAllAnimations")
				fnGetWindowTheme         = GetFunction(iUxThemeLib, "GetWindowTheme")		;[ZC-Classic2]

				;[ZC-NoStyles] visual styles only work with version 6 of the common controls (the XP theme option)
				If GetProcAddress_(LibraryID(iUxThemeLib), "IsAppThemed")
					bStyles = Bool(CallFunction(iUxThemeLib, "IsAppThemed") And bCommonControls6())
				EndIf
			EndIf

			iDwmLib = OpenLibrary(#PB_Any, "dwmapi.dll")		;[ZC-DMFree] a Global now (was iDwm)

			If iDwmLib
				fnDwmSetWindowAttribute = GetFunction(iDwmLib, "DwmSetWindowAttribute")
			EndIf

			;both libraries stay loaded until FreeAll()		;[ZC-DMFree] was "for the life of the program"
		EndProcedure

		;[ZC-Classic2] this control is drawn the classic way (no visual style): white 3D edges, light buttons.
		;Asked of the control itself when it paints: with the XP theme option off the program can still have
		;version 6 of the common controls loaded (bStyles then says "on"), but the controls have no theme.
		;[ZC-Classic9] asking each control was wrong: the combo inside an image ComboBox (ComboBoxEx) never has a
		;theme of its own, so in a themed program it was taken for classic and painted over (empty field).
		;Now the program itself is asked, once: does the .exe carry the manifest that switches the modern
		;controls on? That is what PureBasic's "Enable modern theme support" adds. hWnd is no longer used.
		Global iAppClassic.i = -1		;[ZC-Classic9] -1 not checked yet, then #True / #False

		Procedure.i bManifestModern()		;[ZC-Classic9]
			Protected hModule.i, hRes.i, hData.i, iSize.i, *Text, sText.s

			hModule	= GetModuleHandle_(0)
			hRes	= FindResource_(hModule, 1, 24)		;RT_MANIFEST, the program's own (ID 1)

			If hRes = 0
				hRes = FindResource_(hModule, 2, 24)		;ID 2 (a DLL's)
			EndIf

			If hRes = 0
				ProcedureReturn #False
			EndIf

			hData	= LoadResource_(hModule, hRes)
			iSize	= SizeofResource_(hModule, hRes)
			*Text	= LockResource_(hData)

			If *Text = 0 Or iSize <= 0
				ProcedureReturn #False
			EndIf

			sText = PeekS(*Text, iSize, #PB_UTF8 | #PB_ByteLength)
			ProcedureReturn Bool(FindString(sText, "Microsoft.Windows.Common-Controls", 1, #PB_String_NoCase))
		EndProcedure

		;[ZC-Classic10] the manifest check said "classic" with the XP theme on as well (PureBasic switches the modern
		;controls on another way), so each control is asked again, as in [ZC-Classic2] - with one exception:
		;the combo inside an image ComboBox (ComboBoxEx) has no theme of its own even when themed, so it asks
		;its ComboBoxEx which version of the common controls it is (CCM_GETVERSION: 6 = modern, 5 = classic).
		;bManifestModern() and iAppClassic are no longer used.
		;[ZC-Classic11] GetWindowTheme() was wrong as well: on Windows 11 a themed button can say it has no theme,
		;so DarkMode drew it itself, square-cornered (reported by Jacobus, PB 6.41). Now the DLL the control's
		;window class comes from decides: Button / Edit / ComboBox / ScrollBar ... from user32.dll are the
		;classic ones, the themed ones come from comctl32.dll version 6. A common control (Panel, ListIcon ...)
		;comes from comctl32.dll in both cases, so it is asked its version (CCM_GETVERSION: 5 classic, 6 themed).
		;[ZC-Classic12] ...but a classic header (comctl32 version 5) doesn't answer CCM_GETVERSION, and "no answer"
		;was taken as themed: its titles went light again. Now no answer is needed: version 6 of comctl32 is always
		;loaded from the WinSxS folder, version 5 from System32 - so the path of the DLL decides. Worked out once
		;per DLL (a program has at most the two comctl32s and user32), then remembered.
		Global hUser32.i		;[ZC-Classic11]
		Global hThemedDll.i		;[ZC-Classic12] the comctl32 found to be version 6 (WinSxS)
		Global hClassicDll.i	;[ZC-Classic12] the comctl32 found to be version 5 (System32)

		;[ZC-Classic14] a control from comctl32 version 6 is not always themed: with the XP theme option off, GadgetTest's
		;lists and headers came from version 6 yet were drawn the classic way (white headers again). So for those:
		;- Button, Edit, ComboBox, ListBox, ScrollBar, Static (the user32 kinds that version 6 takes over): themed -
		;  GetWindowTheme() can't be trusted for them (a themed Windows 11 button said "no theme", Jacobus' report)
		;- the native common controls (header, list, tab ...): classic when no theme is open - GetWindowTheme()
		;  has been right for these all along
		Procedure.i bClassicV6(hWnd)
			Protected sClass.s = ClassOf(hWnd)

			Select LCase(sClass)
				Case "button", "edit", "combobox", "listbox", "combolbox", "scrollbar", "static"
					ProcedureReturn #False
			EndSelect

			If fnGetWindowTheme = 0
				ProcedureReturn #False
			EndIf

			ProcedureReturn Bool(fnGetWindowTheme(hWnd) = 0)
		EndProcedure

		Procedure.i bClassic(hWnd)		;[ZC-Probe] the temporary probe is gone again
			Protected hModule.i, sPath.s		;[ZC-Classic15] sPath again, DllGetVersion's dvi gone

			If bStyles = #False
				ProcedureReturn #True
			EndIf

			If hUser32 = 0
				hUser32 = GetModuleHandle_("user32.dll")
			EndIf

			hModule = GetClassLongPtr_(hWnd, -16)		;GCLP_HMODULE: where the window class is from

			If hModule = 0 Or hModule = hUser32 Or hModule = hClassicDll		;user32 or comctl32 v5: classic
				ProcedureReturn Bool(hModule <> 0)
			EndIf

			If hModule = hThemedDll
				ProcedureReturn bClassicV6(hWnd)		;[ZC-Classic14] was: #False
			EndIf

			;[ZC-Classic15] a DLL not seen yet: its version is read from the WinSxS folder name. DllGetVersion
			;([ZC-Classic13]) came back empty for every DLL (the probe showed v0.0); the folder names are clear:
			;...common-controls_6595b64144ccf1df_6.0... is version 6, ..._5.82... version 5 (both in WinSxS),
			;and a comctl32.dll anywhere else (System32, older Windows) is version 5.
			sPath = Space(1024)
			GetModuleFileName_(hModule, @sPath, 1024)

			If FindString(sPath, "common-controls_6595b64144ccf1df_6.", 1, #PB_String_NoCase)
				hThemedDll = hModule
				ProcedureReturn bClassicV6(hWnd)
			EndIf

			If LCase(GetFilePart(sPath)) = "comctl32.dll"
				hClassicDll = hModule
				ProcedureReturn #True
			EndIf

			ProcedureReturn #False		;some other DLL's control: leave it themed (as before 0.3.0)
		EndProcedure

		;[ZC-LiveSwitch] a window / gadget SetDark() has made light: it, or the window it is on, has "DM_Light".
		;The subclasses then pass its messages straight on (only looked at while a window is light).
		Procedure.i bLightHere(hWnd)

			If GetProp_(hWnd, iAtomLight)
				ProcedureReturn #True
			EndIf

			ProcedureReturn Bool(GetProp_(GetAncestor_(hWnd, #GA_ROOT), iAtomLight) <> 0)
		EndProcedure

		Procedure Subclass(hWnd)
			Protected iOld.i

			If GetProp_(hWnd, iAtomOld) = 0   ;[ZC-SpeedProp] atom (was the name)
				iOld = SetWindowLongPtr_(hWnd, #GWLP_WNDPROC, @SubclassProc())
				SetProp_(hWnd, iAtomOld, iOld)   ;[ZC-SpeedProp] atom (was the name)
			EndIf
		EndProcedure

		Procedure DarkTitle(hWnd, lOn.l = 1)	;[ZC-LiveSwitch] + lOn (0: the light title bar again), was Protected lOn.l = 1

			If fnDwmSetWindowAttribute

				If fnDwmSetWindowAttribute(hWnd, #DWMWA_DarkTitle, @lOn, SizeOf(lOn)) <> 0
					fnDwmSetWindowAttribute(hWnd, #DWMWA_DarkTitleOld, @lOn, SizeOf(lOn))
				EndIf

			EndIf
		EndProcedure
		
		;- ----- Theme one window / control -----

		;[ZC-ComboScroll] the drop-down list of a plain ComboBox is a window of its own (not a child of the window), so it
		;was never themed: its background came out dark (WM_CTLCOLORLISTBOX) but its scroll bar stayed white (Zeb:
		;Preferences > Toolbar, the long Menu Item list). Done once per list, the scroll bar drawn again.
		Procedure ComboListDark(hCombo)
			Protected cbi.DM_COMBOBOXINFO

			cbi\lSize = SizeOf(DM_COMBOBOXINFO)

			If SendMessage_(hCombo, #DM_CB_GetComboBoxInfo, 0, @cbi) And cbi\hwndList And GetProp_(cbi\hwndList, "DM_ListDark") = 0
				SetProp_(cbi\hwndList, "DM_ListDark", 1)

				If fnAllowDarkModeForWindow
					fnAllowDarkModeForWindow(cbi\hwndList, #True)
				EndIf

				SetWindowTheme_(cbi\hwndList, "DarkMode_Explorer", 0)
				SetWindowPos_(cbi\hwndList, 0, 0, 0, 0, 0, #SWP_NOMOVE | #SWP_NOSIZE | #SWP_NOZORDER | #SWP_NOACTIVATE | #SWP_FRAMECHANGED)
			EndIf

		EndProcedure

		Procedure ApplyTheme(hWnd)
			Protected sClass.s, lStyle.l, lType.l, iKind.i = #Kind_None

			sClass = ClassOf(hWnd)
			lStyle = GetWindowLong_(hWnd, #GWL_STYLE)

			If fnAllowDarkModeForWindow
				fnAllowDarkModeForWindow(hWnd, #True)
			EndIf

			Select sClass

				Case "Button"
					lType = lStyle & $F

					If lStyle & #BS_PUSHLIKE
						SetWindowTheme_(hWnd, "DarkMode_Explorer", 0)

						If lStyle & (#BS_BITMAP | #BS_ICON) = 0		;[ZC-Classic] toggle button  [ZC-Classic2] always (was only when bStyles = #False): bClassic() decides when it paints
							iKind = #Kind_Push
						EndIf

					Else

						Select lType
							Case #BS_GROUPBOX
								iKind = #Kind_Group
							Case #BS_CHECKBOX, #BS_AUTOCHECKBOX, #BS_3STATE, #BS_AUTO3STATE
								iKind = #Kind_Check
								SetWindowTheme_(hWnd, "DarkMode_Explorer", 0)
							Case #BS_RADIOBUTTON, #BS_AUTORADIOBUTTON
								iKind = #Kind_Radio
								SetWindowTheme_(hWnd, "DarkMode_Explorer", 0)
							Case #BS_OWNERDRAW
								;the program draws it itself
							Default
								SetWindowTheme_(hWnd, "DarkMode_Explorer", 0)

								;[ZC-Classic] XP theme off: a plain push button (not one with a picture) is painted here
								If lType <= #BS_DEFPUSHBUTTON And lStyle & (#BS_BITMAP | #BS_ICON) = 0		;[ZC-Classic2] was also bStyles = #False
									iKind = #Kind_Push
								EndIf

						EndSelect

					EndIf

				Case "Edit", "ComboBox"
					SetWindowTheme_(hWnd, "DarkMode_CFD", 0)

					If sClass = "ComboBox"		;[ZC-ComboScroll] its drop-down list too (dark scroll bar)
						ComboListDark(hWnd)
						iKind = #Kind_Combo		;[ZC-Classic] edge and drop button painted over, see PaintComboClassic()   [ZC-Classic2] always (was only when bStyles = #False): bClassic() decides when it paints
					EndIf

				Case "ListBox", "ComboLBox", "ScrollBar", "tooltips_class32", "msctls_trackbar32"
					SetWindowTheme_(hWnd, "DarkMode_Explorer", 0)

					If sClass = "ScrollBar"		;[ZC-Classic4] bClassic() decides when it paints, see PaintScrollClassic()
						iKind = #Kind_Scroll
					EndIf

				Case "SysListView32"
					SetWindowTheme_(hWnd, "DarkMode_Explorer", 0)
					SendMessage_(hWnd, #LVM_SETBKCOLOR,     0, #ControlColor)
					SendMessage_(hWnd, #LVM_SETTEXTBKCOLOR, 0, $FFFFFFFF)   ;CLR_NONE: an explicit colour hides the selection
					SendMessage_(hWnd, #LVM_SETTEXTCOLOR,   0, #TextColor)
					SendMessage_(hWnd, $1036, $10000, $10000)		;[ZC-ListBuffer] LVM_SETEXTENDEDLISTVIEWSTYLE: LVS_EX_DOUBLEBUFFER
					PostMessage_(GetAncestor_(hWnd, #GA_ROOT), #DM_ReTheme, 4, hWnd)   ;grid lines, see ListProc()

				Case "SysHeader32"
					SetWindowTheme_(hWnd, "DarkMode_ItemsView", 0)

				Case "SysTreeView32"
					SetWindowTheme_(hWnd, "DarkMode_Explorer", 0)
					SendMessage_(hWnd, #TVM_SETBKCOLOR,   0, #ControlColor)
					SendMessage_(hWnd, #TVM_SETTEXTCOLOR, 0, #TextColor)
					SendMessage_(hWnd, #DM_TVM_SetLineColor, 0, #BorderColor)
					PostMessage_(GetAncestor_(hWnd, #GA_ROOT), #DM_ReTheme, 5, hWnd)   ;check boxes, see DarkCheckBoxes()

				Case "RICHEDIT50W", "RichEdit50W", "RichEdit20W"
					iKind = #Kind_Rich
					SetWindowTheme_(hWnd, "DarkMode_Explorer", 0)
					SendMessage_(hWnd, #EM_SETBKGNDCOLOR, 0, #ControlColor)
					PostMessage_(hWnd, #DM_ReTheme, 0, 0)   ;PureBasic sets the text colour after creating it

				Case "msctls_progress32"
					SetWindowTheme_(hWnd, "", "")   ;classic look, so the colours below are used
					SendMessage_(hWnd, #DM_PBM_SetBkColor,  0, #ControlColor)
					SendMessage_(hWnd, #DM_PBM_SetBarColor, 0, $D77800)

				Case "SysTabControl32"
					iKind = #Kind_Tab

				Case "Static"
					;a TextGadget is coloured through WM_CTLCOLORSTATIC of its parent.
					;A "Static" directly on a tab control is a Panel page: PureBasic subclasses it after
					;this point and answers the colour messages of its gadgets itself, so a second
					;subclass goes on top of PureBasic's once it is finished.
					If ClassOf(GetParent_(hWnd)) = "SysTabControl32"
						PostMessage_(GetAncestor_(hWnd, #GA_ROOT), #DM_ReTheme, 1, hWnd)   ;the window itself is ours from the top
					Else
						PostMessage_(GetAncestor_(hWnd, #GA_ROOT), #DM_ReTheme, 3, hWnd)   ;might be a HyperLinkGadget, see HyperLinkColour()
					EndIf
					
				Case "msctls_statusbar32"
					iKind = #Kind_Status
					
				Case "ToolbarWindow32"
					SetWindowTheme_(hWnd, "DarkMode_Explorer", 0)
					
					;no light 3D groove along the top of the toolbar
					If lStyle & #DM_CCS_NoDivider = 0
						SetWindowLong_(hWnd, #GWL_STYLE, lStyle | #DM_CCS_NoDivider)
						SetWindowPos_(hWnd, 0, 0, 0, 0, 0, #SWP_NOMOVE | #SWP_NOSIZE | #SWP_NOZORDER | #SWP_NOACTIVATE | #SWP_FRAMECHANGED)
					EndIf
					
					iKind = #Kind_Back   ;buttons: NM_CUSTOMDRAW in the parent, see ToolbarDraw()
					
				Case "SysDateTimePick32", "msctls_updown32", "SysMonthCal32"
					iKind = #Kind_Remap   ;DateGadget, CalendarGadget and the arrows of a SpinGadget
					
				Case "msctls_hotkey32"
					iKind = #Kind_Hotkey
					
				Case "SysIPAddress32"
					iKind = #Kind_IP
					
				Case "PureSplitter"
					iKind = #Kind_Split

					;[ZC-SplitClip] was: WS_CLIPCHILDREN added here ("belt and braces"). Added to a splitter after it was made,
					;it made the debugger's Variable window go blank while the window was dragged (its splitters sit on
					;Panel pages). Not needed: PaintSplitter() clips the two gadgets out itself before it fills.

				Case "Scintilla", "PureCanvas"
					;they paint every pixel themselves and never erase. Left to the Default branch they
					;become #Kind_Back, so a resize fills them with #BackColor at once, and while a
					;splitter is dragged their own repaint waits until the mouse stops: they stay blank
					SetWindowTheme_(hWnd, "DarkMode_Explorer", 0)   ;dark scrollbars (ScintillaGadget)

				Case "#32770"
					;a system dialog: themed at WM_INITDIALOG, and only if it is a simple one (MessageRequester)
					
				Case "ReBarWindow32"
					;not done yet

				Case "ComboBoxEx32"						;[ZC-DarkFix2] ComboBox with images
					iKind = #Kind_Back						;as the Default branch below
					SetWindowTheme_(hWnd, "DarkMode_Explorer", 0)

					;[ZC-ComboHead2] its background is painted dark (#Kind_Back), and without WS_CLIPCHILDREN that
					;paint went over the inner combo, which draws the head: icon and text vanished from the head
					;(reported by two users; the drop-down list, a window of its own, was fine)
					SetWindowLong_(hWnd, #GWL_STYLE, GetWindowLong_(hWnd, #GWL_STYLE) | #WS_CLIPCHILDREN)
					PostMessage_(GetAncestor_(hWnd, #GA_ROOT), #DM_ReTheme, 6, hWnd)   ;its drop-down list (scroll bar), see ComboExList()

				Default
					;PureBasic windows and its own container classes (Container, ScrollArea, Panel pages, ...)
					iKind = #Kind_Back
					SetWindowTheme_(hWnd, "DarkMode_Explorer", 0)   ;dark scrollbars (ScrollArea)

					If IsPBWindowClass(sClass)
						DarkTitle(hWnd)
					ElseIf lStyle & #WS_CHILD = 0 And lStyle & #WS_CAPTION = #WS_CAPTION
						;[ZC-DarkFix4] a top-level window with a title bar that belongs to one of the program's
						;windows, but isn't a PureBasic window class: PureBasic's InputRequester (class
						;"InputRequester"). Dark title bar, and marked as ours so the controls made in it
						;(Static, Edit, Button) are themed as well.
						SetProp_(hWnd, "DM_Root", 1)
						DarkTitle(hWnd)
					EndIf

			EndSelect

			If iKind <> #Kind_None
				SetProp_(hWnd, iAtomKind, iKind)   ;[ZC-SpeedProp] atom (was the name)
			EndIf
			
			If iKind = #Kind_Remap
				GreyFontNow(hWnd)
			EndIf
		EndProcedure

		;EditorGadget: text colour, unless the program has set its own
		Procedure EditorTextColour(hWnd)
			Protected cf.CHARFORMAT
			
			cf\cbSize = SizeOf(CHARFORMAT)
			cf\dwMask = #CFM_COLOR
			SendMessage_(hWnd, #EM_GETCHARFORMAT, #SCF_DEFAULT, @cf)
			
			If cf\dwEffects & #CFE_AUTOCOLOR Or cf\crTextColor = 0 Or cf\crTextColor = GetSysColor_(#COLOR_WINDOWTEXT)
				cf\dwMask      = #CFM_COLOR
				cf\dwEffects   = 0
				cf\crTextColor = #TextColor
				SendMessage_(hWnd, #EM_SETCHARFORMAT, #SCF_DEFAULT, @cf)
				SendMessage_(hWnd, #EM_SETCHARFORMAT, #SCF_ALL, @cf)
				SetProp_(hWnd, "DM_AutoText", 1)   ;later black text is made #TextColor too, see SubclassProc()
			EndIf
		EndProcedure
		
		;A HyperLinkGadget draws its text itself, in black, so WM_CTLCOLORSTATIC doesn't help.
		;PureBasic's own SetGadgetColor() is used instead, unless the program has set a colour.
		Procedure HyperLinkColour(hWnd)
			Protected iGadget.i = GetProp_(hWnd, "PB_ID")
			
			If IsGadget(iGadget) And GadgetID(iGadget) = hWnd
				
				If GadgetType(iGadget) = #PB_GadgetType_HyperLink
					
					If GetGadgetColor(iGadget, #PB_Gadget_FrontColor) <= 0   ;black or not set
						SetGadgetColor(iGadget, #PB_Gadget_FrontColor, #TextColor)
					EndIf
					
				EndIf
				
			EndIf
		EndProcedure
		
		;- ----- WM_CTLCOLOR* -----

		;Lets PureBasic answer first. If the program gave the gadget its own colours (SetGadgetColor,
		;HyperLinkGadget) they are kept, otherwise the dark colours are used.
		Procedure CtlColor(iOld, hWnd, uMsg, hDC, hControl, bForce = #False)
			Protected iResult.i, lText.l, lBack.l, bEditLike.i

			iResult = CallWindowProc_(iOld, hWnd, uMsg, hDC, hControl)
			lText   = GetTextColor_(hDC)
			lBack   = GetBkColor_(hDC)

			Select uMsg
				Case #WM_CTLCOLOREDIT, #WM_CTLCOLORLISTBOX
					bEditLike = #True
				Case #WM_CTLCOLORSTATIC
					bEditLike = Bool(ClassOf(hControl) = "Edit")   ;read-only or disabled StringGadget
			EndSelect

			;own background colour set by the program -> leave everything as it is
			If bForce = #False And lBack <> GetSysColor_(#COLOR_BTNFACE) And lBack <> GetSysColor_(#COLOR_WINDOW)
				ProcedureReturn iResult
			EndIf

			;own text colour set by the program -> keep it, only change the background
			If lText = GetSysColor_(#COLOR_WINDOWTEXT) Or lText = GetSysColor_(#COLOR_BTNTEXT)

				If IsWindowEnabled_(hControl)
					SetTextColor_(hDC, #TextColor)
				Else
					SetTextColor_(hDC, #GrayText)
				EndIf

			EndIf

			If bEditLike
				SetBkColor_(hDC, #ControlColor)
				ProcedureReturn iBrushControl
			EndIf

			SetBkColor_(hDC, #BackColor)
			ProcedureReturn iBrushBack
		EndProcedure

		;the brush (and text colour) the parent would give this control
		Procedure ParentBrush(hWnd, hDC)
			Protected iBrush.i

			iBrush = SendMessage_(GetParent_(hWnd), #WM_CTLCOLORSTATIC, hDC, hWnd)

			If iBrush = 0
				SetTextColor_(hDC, #TextColor)
				iBrush = iBrushBack
			EndIf

			ProcedureReturn iBrush
		EndProcedure

		;- ----- Painting: CheckBox / Option -----

		Procedure PaintCheck(hWnd, bRadio)
			Protected ps.PAINTSTRUCT, rc.RECT, rcBox.RECT, rcText.RECT, sz.SIZE
			Protected hDC.i, iFont.i, iOldFont.i, lTextColor.l, rcMark.RECT
			Protected iCheck.i, lStyle.l, lFlags.l, sText.s
			Protected iSize.i, iDot.i, lLine.l, lMark.l, lFill.l, iPen.i, iBrush.i, iOldPen.i, iOldBrush.i
			Protected Dim pt.POINT(2)

			hDC = BeginPaint_(hWnd, @ps)
			GetClientRect_(hWnd, @rc)
			FillRect_(hDC, @rc, ParentBrush(hWnd, hDC))
			lTextColor = GetTextColor_(hDC)

			iCheck = SendMessage_(hWnd, #BM_GETCHECK, 0, 0)
			lStyle = GetWindowLong_(hWnd, #GWL_STYLE)

			;the box (or circle) is drawn here: the dark Explorer theme of Windows 10 still has a white box
			iSize        = DesktopScaledX(13)
			rcBox\left   = 0
			rcBox\top    = (rc\bottom - iSize) / 2
			rcBox\right  = iSize
			rcBox\bottom = rcBox\top + iSize
			
			If IsWindowEnabled_(hWnd) = 0
				lLine = #BorderColor
				lMark = #GrayText
				lFill = #BackColor
			ElseIf SendMessage_(hWnd, #BM_GETSTATE, 0, 0) & #DM_BST_Pushed
				lLine = #TextColor
				lMark = #TextColor
				lFill = #SelectColor
			ElseIf GetProp_(hWnd, "DM_Hot")
				lLine = #TextColor
				lMark = #TextColor
				lFill = #ControlColor
			Else
				lLine = $A0A0A0
				lMark = #TextColor
				lFill = #ControlColor
			EndIf
			
			iPen     = CreatePen_(#PS_SOLID, 1, lLine)
			iBrush   = CreateSolidBrush_(lFill)
			iOldPen  = SelectObject_(hDC, iPen)
			iOldBrush = SelectObject_(hDC, iBrush)
			
			If bRadio
				Ellipse_(hDC, rcBox\left, rcBox\top, rcBox\right, rcBox\bottom)
			Else
				Rectangle_(hDC, rcBox\left, rcBox\top, rcBox\right, rcBox\bottom)
			EndIf
			
			SelectObject_(hDC, iOldPen)
			SelectObject_(hDC, iOldBrush)
			DeleteObject_(iPen)
			DeleteObject_(iBrush)
			
			If iCheck = #BST_CHECKED
				
				If bRadio
					;a dot in the middle
					iBrush    = CreateSolidBrush_(lMark)
					iPen      = CreatePen_(#PS_SOLID, 1, lMark)
					iOldPen   = SelectObject_(hDC, iPen)
					iOldBrush = SelectObject_(hDC, iBrush)
					iDot      = iSize * 3 / 13
					Ellipse_(hDC, rcBox\left + iDot, rcBox\top + iDot, rcBox\right - iDot, rcBox\bottom - iDot)
					SelectObject_(hDC, iOldPen)
					SelectObject_(hDC, iOldBrush)
					DeleteObject_(iPen)
					DeleteObject_(iBrush)
				Else
					;a tick, 2 lines
					iPen    = CreatePen_(#PS_SOLID, DesktopScaledX(2), lMark)
					iOldPen = SelectObject_(hDC, iPen)
					pt(0)\x = rcBox\left + iSize * 3 / 13 : pt(0)\y = rcBox\top + iSize * 6 / 13
					pt(1)\x = rcBox\left + iSize * 5 / 13 : pt(1)\y = rcBox\top + iSize * 9 / 13
					pt(2)\x = rcBox\left + iSize * 10 / 13 : pt(2)\y = rcBox\top + iSize * 3 / 13
					Polyline_(hDC, @pt(), 3)
					SelectObject_(hDC, iOldPen)
					DeleteObject_(iPen)
				EndIf
				
			ElseIf iCheck = #BST_INDETERMINATE And bRadio = #False
				;a small square
				iBrush = CreateSolidBrush_(lMark)
				iDot   = iSize * 4 / 13
				SetRect_(@rcMark, rcBox\left + iDot, rcBox\top + iDot, rcBox\right - iDot, rcBox\bottom - iDot)
				FillRect_(hDC, @rcMark, iBrush)
				DeleteObject_(iBrush)
			EndIf
			
			sText = Space(GetWindowTextLength_(hWnd) + 1)
			GetWindowText_(hWnd, @sText, Len(sText))
			iFont    = SendMessage_(hWnd, #WM_GETFONT, 0, 0)
			iOldFont = SelectObject_(hDC, iFont)
			SetBkMode_(hDC, #TRANSPARENT)

			If IsWindowEnabled_(hWnd)
				SetTextColor_(hDC, lTextColor)
			Else
				SetTextColor_(hDC, #GrayText)
			EndIf

			rcText\left   = rcBox\right + DesktopScaledX(4)
			rcText\top    = 0
			rcText\right  = rc\right
			rcText\bottom = rc\bottom

			If lStyle & #BS_MULTILINE
				lFlags = #DT_WORDBREAK | #DT_VCENTER
			Else
				lFlags = #DT_SINGLELINE | #DT_VCENTER
			EndIf

			DrawText_(hDC, @sText, -1, @rcText, lFlags)

			If GetFocus_() = hWnd And (SendMessage_(hWnd, #DM_WM_QueryUIState, 0, 0) & #DM_UISF_HideFocus) = 0
				DrawText_(hDC, @sText, -1, @rcText, lFlags | #DT_CALCRECT)
				InflateRect_(@rcText, 1, 0)
				DrawFocusRect_(hDC, @rcText)
			EndIf

			SelectObject_(hDC, iOldFont)
			EndPaint_(hWnd, @ps)
		EndProcedure

		;- ----- Painting: Frame -----

		;[ZC-Classic] push button (ButtonGadget, toggle button) with the XP theme off: the classic button is a
		;light 3D block that no colour message can change, so it is painted here - a flat dark face with a line round it
		Procedure PaintPush(hWnd)
			Protected ps.PAINTSTRUCT, rc.RECT, hDC.i, iFont.i, iOldFont.i, iBrush.i, lFace.l, lLine.l, lText.l
			Protected lStyle.l, lFlags.l, bPushed.i, bChecked.i, sText.s, iLength.i
			Protected hImage.i, bIcon.i, iImgW.i, iImgH.i, iGap.i, x.i, y.i, rcCalc.RECT, ii.ICONINFO, bm.BITMAP, hList.i		;[ZC-PushImage]

			hDC = BeginPaint_(hWnd, @ps)
			GetClientRect_(hWnd, @rc)
			FillRect_(hDC, @rc, ParentBrush(hWnd, hDC))		;the corners

			lStyle		= GetWindowLong_(hWnd, #GWL_STYLE)
			bPushed		= Bool(SendMessage_(hWnd, #BM_GETSTATE, 0, 0) & #DM_BST_Pushed)
			bChecked	= Bool(lStyle & #BS_PUSHLIKE And SendMessage_(hWnd, #BM_GETCHECK, 0, 0) = #BST_CHECKED)		;toggle button down

			If IsWindowEnabled_(hWnd) = 0
				lFace = #BackColor
				lLine = #BorderColor
				lText = #GrayText
			ElseIf bPushed Or bChecked
				lFace = #SelectColor
				lLine = #TextColor
				lText = #TextColor
			ElseIf GetProp_(hWnd, "DM_Hot")
				lFace = $3A3A3A		;a little lighter than #ControlColor (lMixColour() comes later in the file)
				lLine = #TextColor
				lText = #TextColor
			ElseIf GetFocus_() = hWnd Or lStyle & $F = #BS_DEFPUSHBUTTON
				lFace = #ControlColor
				lLine = $A0A0A0
				lText = #TextColor
			Else
				lFace = #ControlColor
				lLine = #BorderColor
				lText = #TextColor
			EndIf

			;face and frame
			iBrush = CreateSolidBrush_(lFace)
			FillRect_(hDC, @rc, iBrush)
			DeleteObject_(iBrush)
			iBrush = CreateSolidBrush_(lLine)
			FrameRect_(hDC, @rc, iBrush)
			DeleteObject_(iBrush)

			;text, centred unless the button says otherwise
			iLength = GetWindowTextLength_(hWnd)
			sText	= Space(iLength + 1)
			GetWindowText_(hWnd, @sText, iLength + 1)

			Select lStyle & #BS_CENTER
				Case #BS_LEFT	: lFlags = #DT_LEFT
				Case #BS_RIGHT	: lFlags = #DT_RIGHT
				Default			: lFlags = #DT_CENTER
			EndSelect

			If lStyle & #BS_MULTILINE = 0
				lFlags | #DT_SINGLELINE | #DT_VCENTER
			Else
				lFlags | #DT_WORDBREAK
			EndIf

			InflateRect_(@rc, -DesktopScaledX(4), 0)
			iFont		= SendMessage_(hWnd, #WM_GETFONT, 0, 0)
			iOldFont	= SelectObject_(hDC, iFont)
			SetBkMode_(hDC, #TRANSPARENT)
			SetTextColor_(hDC, lText)

			;[ZC-PushImage] a picture given with BM_SETIMAGE (an icon or a bitmap): drawn as well - centred when there
			;is no text; with BS_TOP (and room for both) above the text; otherwise to the left of it, the two centred
			;together. Before this only the text was drawn ("Mes fichiers" lost its icon, reported).
			hImage = SendMessage_(hWnd, #BM_GETIMAGE, #IMAGE_ICON, 0)
			bIcon  = Bool(hImage <> 0)

			If hImage = 0
				hImage = SendMessage_(hWnd, #BM_GETIMAGE, #IMAGE_BITMAP, 0)
			EndIf

			If hImage

				If bIcon

					If GetIconInfo_(hImage, @ii)

						If ii\hbmColor
							GetObject_(ii\hbmColor, SizeOf(BITMAP), @bm)
							iImgW = bm\bmWidth
							iImgH = bm\bmHeight
						ElseIf ii\hbmMask		;a black and white icon: its mask is twice as high
							GetObject_(ii\hbmMask, SizeOf(BITMAP), @bm)
							iImgW = bm\bmWidth
							iImgH = bm\bmHeight / 2
						EndIf

						If ii\hbmColor
							DeleteObject_(ii\hbmColor)
						EndIf

						If ii\hbmMask
							DeleteObject_(ii\hbmMask)
						EndIf

					EndIf

				ElseIf GetObject_(hImage, SizeOf(BITMAP), @bm)
					iImgW = bm\bmWidth
					iImgH = bm\bmHeight
				EndIf

			EndIf

			If hImage And iImgW > 0 And iImgH > 0
				iGap = DesktopScaledX(4)
				CopyMemory(@rc, @rcCalc, SizeOf(RECT))
				DrawText_(hDC, @sText, -1, @rcCalc, #DT_SINGLELINE | #DT_CALCRECT)

				If iLength = 0		;picture only
					x = (rc\left + rc\right - iImgW) / 2
					y = (rc\top + rc\bottom - iImgH) / 2
				ElseIf lStyle & #BS_TOP And rc\bottom - rc\top >= iImgH + (rcCalc\bottom - rcCalc\top) + iGap * 2		;above the text
					x		= (rc\left + rc\right - iImgW) / 2
					y		= rc\top + iGap
					rc\top	= y + iImgH
					lFlags	= (lFlags & ~(#DT_LEFT | #DT_RIGHT)) | #DT_CENTER
				Else				;to the left of the text, both centred together
					x		= (rc\left + rc\right - (iImgW + iGap + rcCalc\right - rcCalc\left)) / 2

					If x < rc\left
						x = rc\left
					EndIf

					y		= (rc\top + rc\bottom - iImgH) / 2
					rc\left	= x + iImgW + iGap
					lFlags	= (lFlags & ~(#DT_CENTER | #DT_RIGHT)) | #DT_LEFT
				EndIf

				If bIcon
					DrawIconEx_(hDC, x, y, hImage, iImgW, iImgH, 0, 0, #DI_NORMAL)
				Else		;a bitmap, through an image list so a 32-bit one keeps its transparency
					hList = ImageList_Create_(iImgW, iImgH, #ILC_COLOR32, 1, 0)

					If hList
						ImageList_Add_(hList, hImage, 0)
						ImageList_Draw_(hList, 0, hDC, x, y, #ILD_TRANSPARENT)
						ImageList_Destroy_(hList)
					EndIf

				EndIf

			EndIf

			DrawText_(hDC, @sText, -1, @rc, lFlags)
			SelectObject_(hDC, iOldFont)

			EndPaint_(hWnd, @ps)
		EndProcedure

		Procedure PaintGroup(hWnd)
			Protected ps.PAINTSTRUCT, rc.RECT, rcText.RECT, sz.SIZE
			Protected hDC.i, iFont.i, iOldFont.i, iPen.i, iOldPen.i, iBrush.i, lTextColor.l, sText.s

			hDC = BeginPaint_(hWnd, @ps)
			GetClientRect_(hWnd, @rc)
			iBrush     = ParentBrush(hWnd, hDC)
			lTextColor = GetTextColor_(hDC)

			sText = Space(GetWindowTextLength_(hWnd) + 1)
			GetWindowText_(hWnd, @sText, Len(sText))
			sText    = PeekS(@sText)
			iFont    = SendMessage_(hWnd, #WM_GETFONT, 0, 0)
			iOldFont = SelectObject_(hDC, iFont)
			GetTextExtentPoint32_(hDC, @"Ag", 2, @sz)

			iPen    = iPenBorder	;[ZC-SpeedPen] made once in Enable() (was CreatePen_ on every paint)
			iOldPen = SelectObject_(hDC, iPen)
			SelectObject_(hDC, GetStockObject_(#NULL_BRUSH))
			Rectangle_(hDC, 0, sz\cy / 2, rc\right, rc\bottom)
			SelectObject_(hDC, iOldPen)
			;[ZC-SpeedPen] the shared pen is kept (was DeleteObject_(iPen))

			If sText <> ""
				GetTextExtentPoint32_(hDC, @sText, Len(sText), @sz)
				rcText\left   = DesktopScaledX(6)
				rcText\top    = 0
				rcText\right  = rcText\left + sz\cx + DesktopScaledX(4)
				rcText\bottom = sz\cy
				FillRect_(hDC, @rcText, iBrush)
				SetBkMode_(hDC, #TRANSPARENT)

				If IsWindowEnabled_(hWnd)
					SetTextColor_(hDC, lTextColor)
				Else
					SetTextColor_(hDC, #GrayText)
				EndIf

				rcText\left + DesktopScaledX(2)
				DrawText_(hDC, @sText, -1, @rcText, #DT_SINGLELINE | #DT_TOP)
			EndIf

			SelectObject_(hDC, iOldFont)
			EndPaint_(hWnd, @ps)
		EndProcedure

		;- ----- Painting: Panel tabs -----

		Procedure PaintTabs(hWnd)
			Protected ps.PAINTSTRUCT, rc.RECT, rcTab.RECT, rcPage.RECT, tci.DM_TCITEM
			Protected hDC.i, iFont.i, iOldFont.i, iPen.i, iOldPen.i, iCount.i, iSelected.i, i.i
			Protected sBuffer.s = Space(260)
			Protected rcText.RECT, hImages.i, iImgWidth.l, iImgHeight.l, iGap.i, x.i, y.i		;[ZC-PanelImg]

			hDC = BeginPaint_(hWnd, @ps)
			GetClientRect_(hWnd, @rc)
			FillRect_(hDC, @rc, iBrushBack)

			iFont    = SendMessage_(hWnd, #WM_GETFONT, 0, 0)
			iOldFont = SelectObject_(hDC, iFont)
			iPen     = iPenBorder	;[ZC-SpeedPen] made once in Enable() (was CreatePen_ on every paint)
			iOldPen  = SelectObject_(hDC, iPen)
			SelectObject_(hDC, GetStockObject_(#NULL_BRUSH))
			SetBkMode_(hDC, #TRANSPARENT)

			;frame around the page area
			CopyMemory(@rc, @rcPage, SizeOf(RECT))
			SendMessage_(hWnd, #DM_TCM_AdjustRect, #False, @rcPage)
			Rectangle_(hDC, rcPage\left - 1, rcPage\top - 1, rcPage\right + 1, rcPage\bottom + 1)

			iCount    = SendMessage_(hWnd, #DM_TCM_GetItemCount, 0, 0)
			iSelected = SendMessage_(hWnd, #DM_TCM_GetCurSel, 0, 0)
			hImages   = SendMessage_(hWnd, #DM_TCM_GetImageList, 0, 0)		;[ZC-PanelImg] tab images (AddGadgetItem() with an image)

			If hImages		;[ZC-PanelImg]
				ImageList_GetIconSize_(hImages, @iImgWidth, @iImgHeight)
			EndIf

			For i = 0 To iCount - 1
				SendMessage_(hWnd, #DM_TCM_GetItemRect, i, @rcTab)

				If i = iSelected
					rcTab\top - DesktopScaledY(2)
					FillRect_(hDC, @rcTab, iBrushSelect)
				Else
					FillRect_(hDC, @rcTab, iBrushControl)
				EndIf

				Rectangle_(hDC, rcTab\left, rcTab\top, rcTab\right, rcTab\bottom)

				tci\lMask    = #TCIF_TEXT | #DM_TCIF_Image		;[ZC-PanelImg] + the image, was #TCIF_TEXT
				tci\iText    = @sBuffer
				tci\lTextMax = 260
				tci\lImage   = -1							;[ZC-PanelImg] no image unless the tab has one
				SendMessage_(hWnd, #DM_TCM_GetItemW, i, @tci)

				If IsWindowEnabled_(hWnd)
					SetTextColor_(hDC, #TextColor)
				Else
					SetTextColor_(hDC, #GrayText)
				EndIf

				;[ZC-PanelImg] a tab with an image: image and text side by side, centred together on the tab
				If hImages And tci\lImage >= 0
					CopyMemory(@rcTab, @rcText, SizeOf(RECT))
					DrawText_(hDC, @sBuffer, -1, @rcText, #DT_SINGLELINE | #DT_CALCRECT)
					iGap	= DesktopScaledX(4)
					x		= rcTab\left + (rcTab\right - rcTab\left - (iImgWidth + iGap + rcText\right - rcText\left)) / 2
					y		= rcTab\top + (rcTab\bottom - rcTab\top - iImgHeight) / 2
					ImageList_Draw_(hImages, tci\lImage, hDC, x, y, #ILD_TRANSPARENT)
					CopyMemory(@rcTab, @rcText, SizeOf(RECT))
					rcText\left = x + iImgWidth + iGap
					DrawText_(hDC, @sBuffer, -1, @rcText, #DT_SINGLELINE | #DT_VCENTER | #DT_LEFT)
				Else
					DrawText_(hDC, @sBuffer, -1, @rcTab, #DT_SINGLELINE | #DT_VCENTER | #DT_CENTER)
				EndIf

			Next

			SelectObject_(hDC, iOldPen)
			;[ZC-SpeedPen] the shared pen is kept (was DeleteObject_(iPen))
			SelectObject_(hDC, iOldFont)
			EndPaint_(hWnd, @ps)
		EndProcedure

		;- ----- Check boxes in ListIconGadget / TreeGadget -----
		
		;the lists draw their check boxes from an image list Windows fills with light boxes,
		;so they get one with dark boxes, drawn like PaintCheck() draws a CheckBoxGadget
		Procedure CheckImages(bTree)
			Protected hList.i, iImage.i, iSize.i, iBox.i, iX.i, i.i, bChecked.i, iMask.i = $FF00FF
			Protected iX1.i, iY1.i, iX2.i, iY2.i, iX3.i, iY3.i
			
			iSize = DesktopScaledX(16)
			iBox  = DesktopScaledX(13)
			iX    = (iSize - iBox) / 2
			hList = ImageList_Create_(iSize, iSize, #DM_ILC_Color24 | #DM_ILC_Mask, 3, 0)
			
			For i = 0 To 2
				
				;a tree uses images 1 and 2 (0 = no box), a list images 0 and 1
				If bTree
					bChecked = Bool(i = 2)
				Else
					bChecked = Bool(i = 1)
				EndIf
				
				iImage = CreateImage(#PB_Any, iSize, iSize, 24, iMask)
				
				If iImage
					
					If StartDrawing(ImageOutput(iImage))
						
						If bTree = #False Or i > 0
							Box(iX,     iX,     iBox,     iBox,     $A0A0A0)
							Box(iX + 1, iX + 1, iBox - 2, iBox - 2, #ControlColor)
							
							If bChecked
								iX1 = iX + iBox * 3 / 13  : iY1 = iX + iBox * 6 / 13
								iX2 = iX + iBox * 5 / 13  : iY2 = iX + iBox * 9 / 13
								iX3 = iX + iBox * 10 / 13 : iY3 = iX + iBox * 3 / 13
								LineXY(iX1, iY1,     iX2, iY2,     #TextColor)
								LineXY(iX2, iY2,     iX3, iY3,     #TextColor)
								LineXY(iX1, iY1 + 1, iX2, iY2 + 1, #TextColor)   ;2 pixels thick
								LineXY(iX2, iY2 + 1, iX3, iY3 + 1, #TextColor)
							EndIf
							
						EndIf
						
						StopDrawing()
					EndIf
					
					ImageList_AddMasked_(hList, ImageID(iImage), iMask)
					FreeImage(iImage)
				EndIf
				
				If bTree = #False And i = 1
					Break
				EndIf
				
			Next
			
			ProcedureReturn hList
		EndProcedure
		
		Procedure DarkCheckBoxes(hWnd)
			
			If IsWindow_(hWnd) = 0
				ProcedureReturn
			EndIf
			
			Select ClassOf(hWnd)
				Case "SysListView32"
					
					If SendMessage_(hWnd, #DM_LVM_GetExStyle, 0, 0) & #DM_LVS_EX_CheckBoxes
						SendMessage_(hWnd, #DM_LVM_SetImageList, #DM_ImageList_State, CheckImages(#False))
					EndIf
					
				Case "SysTreeView32"
					
					If GetWindowLong_(hWnd, #GWL_STYLE) & #DM_TVS_CheckBoxes
						SendMessage_(hWnd, #DM_TVM_SetImageList, #DM_ImageList_State, CheckImages(#True))
					EndIf
					
			EndSelect
			
		EndProcedure
		
		;- ----- Painting: StatusBar -----
		
		Procedure PaintStatusBar(hWnd)
			Protected ps.PAINTSTRUCT, rc.RECT, rcPart.RECT, rcText.RECT, dis.DRAWITEMSTRUCT
			Protected hDC.i, iFont.i, iOldFont.i, iPen.i, iOldPen.i, iParts.i, i.i, iInfo.i, iLength.i
			Protected iTabs.i, lFlags.l, sText.s, x.i, y.i, iDot.i
			Protected iSaved.i		;[ZC-StatusImg]
			Protected lOwn.l			;[ZC-StatusColour] a field's own text colour
			
			hDC = BeginPaint_(hWnd, @ps)
			GetClientRect_(hWnd, @rc)
			FillRect_(hDC, @rc, iBrushBack)
			
			iFont    = SendMessage_(hWnd, #WM_GETFONT, 0, 0)
			iOldFont = SelectObject_(hDC, iFont)
			iPen     = iPenBorder	;[ZC-SpeedPen] made once in Enable() (was CreatePen_ on every paint)
			iOldPen  = SelectObject_(hDC, iPen)
			SetBkMode_(hDC, #TRANSPARENT)
			
			;thin line along the top, so the bar is set off from the window
			MoveToEx_(hDC, 0, 0, 0)
			LineTo_(hDC, rc\right, 0)
			
			iParts = SendMessage_(hWnd, #DM_SB_GetParts, 0, 0)
			
			For i = 0 To iParts - 1
				SendMessage_(hWnd, #DM_SB_GetRect, i, @rcPart)
				iInfo = SendMessage_(hWnd, #DM_SB_GetTextLength, i, 0)
				
				If (iInfo >> 16) & #DM_SBT_OwnerDraw
					;image or progress field: PureBasic draws it, on our background
					dis\CtlType    = 0
					dis\CtlID      = GetDlgCtrlID_(hWnd)
					dis\itemID     = i
					dis\itemAction = #ODA_DRAWENTIRE
					dis\itemState  = 0
					dis\hwndItem   = hWnd
					dis\hDC        = hDC
					dis\itemData   = SendMessage_(hWnd, #DM_SB_GetText, i, 0)
					CopyMemory(@rcPart, @dis\rcItem, SizeOf(RECT))

					;[ZC-StatusImg] PureBasic's image drawing leaves the DC changed (clip region, font, colours), so
					;every field after the first image came out empty: the DC is saved first and put back after
					iSaved = SaveDC_(hDC)
					SendMessage_(GetParent_(hWnd), #WM_DRAWITEM, dis\CtlID, @dis)
					RestoreDC_(hDC, iSaved)
					SetBkMode_(hDC, #TRANSPARENT)
				Else
					iLength = iInfo & $FFFF
					sText   = Space(iLength + 1)
					SendMessage_(hWnd, #DM_SB_GetText, i, @sText)
					sText = PeekS(@sText)
					
					;one leading Tab = centred, two = right aligned (as StatusBarText() does it)
					iTabs = 0
					
					While Left(sText, 1) = #TAB$ And iTabs < 2
						sText = Mid(sText, 2)
						iTabs + 1
					Wend
					
					Select iTabs
						Case 1 : lFlags = #DT_CENTER
						Case 2 : lFlags = #DT_RIGHT
						Default: lFlags = #DT_LEFT
					EndSelect
					
					CopyMemory(@rcPart, @rcText, SizeOf(RECT))
					InflateRect_(@rcText, -DesktopScaledX(4), 0)
					lOwn = GetProp_(hWnd, "DM_SBText" + Str(i))		;[ZC-StatusColour] its own colour, if StatusTextColour() gave it one

					If lOwn & $1000000
						SetTextColor_(hDC, lOwn & $FFFFFF)
					Else
						SetTextColor_(hDC, #TextColor)
					EndIf

					DrawText_(hDC, @sText, -1, @rcText, lFlags | #DT_SINGLELINE | #DT_VCENTER | #DT_END_ELLIPSIS)
				EndIf
				
				If i < iParts - 1 And rcPart\right > 0
					MoveToEx_(hDC, rcPart\right, rcPart\top + 2, 0)
					LineTo_(hDC, rcPart\right, rcPart\bottom - 2)
				EndIf
				
			Next
			
			;size grip: small dots in the bottom right corner
			If GetWindowLong_(hWnd, #GWL_STYLE) & #DM_SBARS_SizeGrip
				iDot = DesktopScaledX(2)
				
				For y = 0 To 2
					
					For x = 0 To y
						rcText\left   = rc\right - (x + 1) * iDot * 2
						rcText\top    = rc\bottom - (3 - y) * iDot * 2
						rcText\right  = rcText\left + iDot
						rcText\bottom = rcText\top + iDot
						FillRect_(hDC, @rcText, iBrushSelect)
					Next
					
				Next
				
			EndIf
			
			SelectObject_(hDC, iOldPen)
			;[ZC-SpeedPen] the shared pen is kept (was DeleteObject_(iPen))
			SelectObject_(hDC, iOldFont)
			EndPaint_(hWnd, @ps)
		EndProcedure
		
		;- ----- Painting: controls with no colour support at all (DateGadget, Spin arrows) -----
		
		;a copy of the font with grey (not ClearType) smoothing, kept until the control is destroyed
		Procedure GreyFont(hWnd, iFont)
			Protected lf.LOGFONT, iGrey.i
			
			If GetObject_(iFont, SizeOf(LOGFONT), @lf) = 0
				ProcedureReturn iFont
			EndIf
			
			lf\lfQuality = #ANTIALIASED_QUALITY
			iGrey = CreateFontIndirect_(@lf)		; [Freed] kept on the control as "DM_Font", deleted at WM_NCDESTROY or by FreeOne() [ZC-DMFree2]
			
			If iGrey = 0
				ProcedureReturn iFont
			EndIf
			
			If GetProp_(hWnd, "DM_Font")
				DeleteObject_(GetProp_(hWnd, "DM_Font"))
			EndIf
			
			SetProp_(hWnd, "DM_Font", iGrey)
			ProcedureReturn iGrey
		EndProcedure
		
		;give the control a grey-smoothed copy of the font it has now (the subclass makes the copy)
		Procedure GreyFontNow(hWnd)
			Protected iFont.i = SendMessage_(hWnd, #WM_GETFONT, 0, 0)
			
			If iFont = 0
				iFont = GetStockObject_(#DEFAULT_GUI_FONT)
			EndIf
			
			SendMessage_(hWnd, #WM_SETFONT, iFont, #True)
		EndProcedure
		
		;Windows paints the control into a bitmap, then the lightness of every pixel is turned round
		;while its colour is kept: white -> dark background, black -> light text, light blue -> dark blue.
		;Every pixel is treated the same way, so the coloured ClearType edges of the letters stay clean.
		;  c' = c + 255 - max(r,g,b) - min(r,g,b)    (lightness 255 - L, same hue)
		;  then scaled into the range #ControlColor .. #TextColor
		;Calendar: Windows draws its text with ClearType whatever font it is given, and the coloured
		;letter edges turn pinkish when turned round. The calendar itself only uses a few blues
		;(today's frame, the selected day, the hover fill), so only those keep their colour.
		Procedure CalendarBlue(lColour.l)
			Protected iR.i = (lColour >> 16) & $FF, iG.i = (lColour >> 8) & $FF, iB.i = lColour & $FF
			Protected iBlueR.i, iBlueG.i, iBlueB.i
			
			Restore DM_CalendarBlues
			
			Repeat
				Read.i iBlueR
				
				If iBlueR < 0
					Break
				EndIf
				
				Read.i iBlueG
				Read.i iBlueB
				
				If Abs(iR - iBlueR) < 22 And Abs(iG - iBlueG) < 22 And Abs(iB - iBlueB) < 22
					ProcedureReturn #True
				EndIf
				
			ForEver
			
			ProcedureReturn #False
		EndProcedure
		
		Procedure PaintRemap(hWnd, iOld, hTarget = 0, bPrintClient = #False, bBright = #False)   ;hTarget: paint into this DC instead of BeginPaint
			;[ZC-DarkFix5] bBright: a disabled ListIcon / Editor - its grey text is lifted, it came out too dim
			Protected hHeader.i, rcHeader.RECT
			Protected iBack.i		;[ZC-DarkFix6] background brightness of a disabled list / editor
			Protected iTop.i, iAim.i		;[ZC-DarkFix8] lightest pixel above the background, and where it should end up
			;[ZC-DarkFix2] bPrintClient: ask with WM_PRINTCLIENT (RichEdit) instead of WM_PAINT with a DC
			Protected ps.PAINTSTRUCT, rc.RECT, bmi.BITMAPINFO
			Protected hDC.i, hMemDC.i, hBitmap.i, hOldBitmap.i, *Bits, *Pixel.Long
			Protected iWidth.i, iHeight.i, x.i, y.i, lColour.l, iR.i, iG.i, iB.i, iMax.i, iMin.i, iShift.i
			Protected iLow.i = #ControlColor & $FF, iRange.i = (#TextColor & $FF) - (#ControlColor & $FF)
			Protected bCalendar.i, iLum.i
			Protected iEdge.i, iInner.i, iBoxL.i, iBoxT.i, iBoxR.i, iBoxB.i, iBoxCount.i
			Protected iX0.i, iY0.i, iX1.i, iY1.i		;[ZC-SpeedRemap] the part to recolour
			
			;the calendar slides the months across when they change. That animation draws straight
			;onto the screen and never finishes when painted into a bitmap (the calendar kept showing
			;the old month), so it is stopped: the new month just appears.
			If fnStopAnimations
				fnStopAnimations(hWnd)
			EndIf
			
			If hTarget
				hDC = hTarget
			Else
				hDC = BeginPaint_(hWnd, @ps)
			EndIf
			
			GetClientRect_(hWnd, @rc)
			iWidth  = rc\right
			iHeight = rc\bottom
			
			If iWidth > 0 And iHeight > 0
				bmi\bmiHeader\biSize     = SizeOf(BITMAPINFOHEADER)
				bmi\bmiHeader\biWidth    = iWidth
				bmi\bmiHeader\biHeight   = -iHeight   ;top-down
				bmi\bmiHeader\biPlanes   = 1
				bmi\bmiHeader\biBitCount = 32
				
				hMemDC     = CreateCompatibleDC_(hDC)
				hBitmap    = CreateDIBSection_(hDC, @bmi, #DIB_RGB_COLORS, @*Bits, 0, 0)
				hOldBitmap = SelectObject_(hMemDC, hBitmap)
				
				SendMessage_(hWnd, #WM_ERASEBKGND, hMemDC, 0)
				If bPrintClient		;[ZC-DarkFix2]
					CallWindowProc_(iOld, hWnd, #WM_PRINTCLIENT, hMemDC, $4)   ;$4 = PRF_CLIENT
				Else
					CallWindowProc_(iOld, hWnd, #WM_PAINT, hMemDC, 0)   ;common controls paint into a DC given in wParam
				EndIf
				GdiFlush_()
				
				
				;DateGadget: the selected part (day, month or year) is white on the highlight blue.
				;That area is left exactly as Windows drew it, turned round it would be dark on light blue.
				iBoxR = -1
				
				If iClassId(hWnd) = #Cls_Date   ;[ZC-SpeedClass] was ClassOf()
					iEdge  = iWidth - GetSystemMetrics_(#SM_CXVSCROLL) - 4   ;the drop-down button is left out
					iInner = DesktopScaledX(3)                                ;and the blue focus border round the field
					iBoxL  = iWidth
					iBoxT  = iHeight
					iBoxB  = -1
					*Pixel = *Bits
					
					For y = 0 To iHeight - 1
						
						For x = 0 To iWidth - 1
							lColour = *Pixel\l
							iB      = lColour & $FF
							iG      = (lColour >> 8) & $FF
							iR      = (lColour >> 16) & $FF
							
							;a strong blue (the highlight is blue in every Windows accent setting we know of)
							If x >= iInner And x < iEdge And y >= iInner And y < iHeight - iInner And iB > 150 And iB - iR > 100 And iB - iG > 40
								iBoxCount + 1
								If x < iBoxL : iBoxL = x : EndIf
								If x > iBoxR : iBoxR = x : EndIf
								If y < iBoxT : iBoxT = y : EndIf
								If y > iBoxB : iBoxB = y : EndIf
							EndIf
							
							*Pixel + 4
						Next
						
					Next
					
					If iBoxCount < 20   ;no real highlight, just a few pixels of that colour
						iBoxR = -1
					EndIf
					
				EndIf
				
				bCalendar = Bool(iClassId(hWnd) = #Cls_Calendar)   ;[ZC-SpeedClass] was ClassOf()
				
				;[ZC-SpeedRemap] only the part Windows asked to repaint (ps\rcPaint) is recoloured and copied:
				;the whole control was done on every paint. A DC we were given, or the brighter disabled
				;text (it measures the whole picture), still does all of it.
				iX0 = 0
				iY0 = 0
				iX1 = iWidth
				iY1 = iHeight
				
				If hTarget = 0 And bBright = #False
					If ps\rcPaint\left   > iX0 : iX0 = ps\rcPaint\left   : EndIf
					If ps\rcPaint\top    > iY0 : iY0 = ps\rcPaint\top    : EndIf
					If ps\rcPaint\right  < iX1 : iX1 = ps\rcPaint\right  : EndIf
					If ps\rcPaint\bottom < iY1 : iY1 = ps\rcPaint\bottom : EndIf
				EndIf
				;[ZC-SpeedRemap] end
				
				For y = iY0 To iY1 - 1		;[ZC-SpeedRemap] was 0 To iHeight - 1
					*Pixel = *Bits + (y * iWidth + iX0) * 4		;[ZC-SpeedRemap] start of this row's part
					
					For x = iX0 To iX1 - 1		;[ZC-SpeedRemap] was 0 To iWidth - 1
						
						If iBoxR < 0 Or x < iBoxL Or x > iBoxR Or y < iBoxT Or y > iBoxB
							lColour = *Pixel\l
							iB = lColour & $FF
							iG = (lColour >> 8) & $FF
							iR = (lColour >> 16) & $FF
							
							;calendar: a coloured pixel that isn't one of its own blues (a ClearType letter edge) becomes grey
							If bCalendar And (iR <> iG Or iG <> iB) And CalendarBlue(lColour) = #False
								iLum = (iR * 299 + iG * 587 + iB * 114) / 1000
								iR   = iLum
								iG   = iLum
								iB   = iLum
							EndIf
							
							iMax = iR
							iMin = iR
							
							If iG > iMax : iMax = iG : EndIf
							If iB > iMax : iMax = iB : EndIf
							If iG < iMin : iMin = iG : EndIf
							If iB < iMin : iMin = iB : EndIf
							
							iShift = 255 - iMax - iMin
							iR     = aZCRemap(iR + iShift)		;[ZC-SpeedRemap] table (was iLow + ((iR + iShift) * iRange) / 255)
							iG     = aZCRemap(iG + iShift)		;[ZC-SpeedRemap]
							iB     = aZCRemap(iB + iShift)		;[ZC-SpeedRemap]
							
							*Pixel\l = iB | (iG << 8) | (iR << 16)
						EndIf
						
						*Pixel + 4
					Next
					
				Next
				
				;[ZC-DarkFix6] disabled list / editor: the text is stretched away from the background (measured in the
				;bottom right corner), so it stays readable; the background itself is not changed
				If bBright And iWidth > 2 And iHeight > 2
					*Pixel = *Bits + ((iHeight - 2) * iWidth + iWidth - 2) * 4
					iBack  = *Pixel\l & $FF
					
					;[ZC-DarkFix8] a fixed boost wasn't enough (disabled text is only a little darker than its
					;background, so after turning round it is only a little lighter). Find how far the lightest
					;pixel is from the background, and scale so that one becomes #GrayText + a bit.
					iTop   = 0
					*Pixel = *Bits
					
					For y = 0 To iHeight - 1
						
						For x = 0 To iWidth - 1
							iB = *Pixel\l & $FF
							
							If iB - iBack > iTop
								iTop = iB - iBack
							EndIf
							
							*Pixel + 4
						Next
						
					Next
					
					iAim = 190 - iBack		;the lightest text pixel ends up at 190
					
					If iTop > 4 And iAim > iTop
						*Pixel = *Bits
						
						For y = 0 To iHeight - 1
							
							For x = 0 To iWidth - 1
								lColour = *Pixel\l
								iB      = lColour & $FF
								iG      = (lColour >> 8) & $FF
								iR      = (lColour >> 16) & $FF
								
								If iB > iBack : iB = iBack + ((iB - iBack) * iAim) / iTop : EndIf
								If iG > iBack : iG = iBack + ((iG - iBack) * iAim) / iTop : EndIf
								If iR > iBack : iR = iBack + ((iR - iBack) * iAim) / iTop : EndIf
								If iB > 255 : iB = 255 : EndIf
								If iG > 255 : iG = 255 : EndIf
								If iR > 255 : iR = 255 : EndIf
								
								*Pixel\l = iB | (iG << 8) | (iR << 16)
								*Pixel + 4
							Next
							
						Next
						
					EndIf
					
				EndIf
				
				;[ZC-DarkFix5] a ListIcon's column header is a window inside the list: keep off it, it draws itself
				If iClassId(hWnd) = #Cls_List   ;[ZC-SpeedClass] was ClassOf()
					hHeader = SendMessage_(hWnd, $101F, 0, 0)   ;LVM_GETHEADER
					
					If hHeader And IsWindowVisible_(hHeader)
						GetWindowRect_(hHeader, @rcHeader)
						MapWindowPoints_(0, hWnd, @rcHeader, 2)
						ExcludeClipRect_(hDC, rcHeader\left, rcHeader\top, rcHeader\right, rcHeader\bottom)
					EndIf
					
				EndIf
				
				BitBlt_(hDC, iX0, iY0, iX1 - iX0, iY1 - iY0, hMemDC, iX0, iY0, #SRCCOPY)		;[ZC-SpeedRemap] only the recoloured part (was the whole control)
				SelectObject_(hMemDC, hOldBitmap)
				DeleteObject_(hBitmap)
				DeleteDC_(hMemDC)
			EndIf
			
			If hTarget = 0
				EndPaint_(hWnd, @ps)
			EndIf
		EndProcedure
		
		;the timer runs on the main window: PureBasic doesn't pass WM_TIMER on to the control itself
		;[ZC-DarkFix2] the drop-down list of a ComboBoxEx (ComboBox with images) isn't made by a PureBasic
		;window, so it never got the dark theme: its scroll bar stayed light. Done once per list.
		Procedure ComboExList(hEx)
			Protected hCombo.i, cbi.DM_COMBOBOXINFO
			
			hCombo = SendMessage_(hEx, #WM_USER + 6, 0, 0)   ;CBEM_GETCOMBOCONTROL
			
			;[ZC-DarkFix3] once per combo (a theme change repaints it, and this runs while it paints its items):
			;the ComboBoxEx passes a theme on to its inner combo itself (CBEM_SETWINDOWTHEME)
			If hCombo And GetProp_(hEx, "DM_ExDark") = 0
				SetProp_(hEx, "DM_ExDark", 1)
				SendMessage_(hEx, $200B, 0, @"DarkMode_CFD")   ;$200B = CCM_SETWINDOWTHEME
				
				If fnAllowDarkModeForWindow		;the inner combo itself, like a plain ComboBox
					fnAllowDarkModeForWindow(hCombo, #True)
				EndIf
				
				SetWindowTheme_(hCombo, "DarkMode_CFD", 0)

				;[ZC-ComboHead3] with WS_CLIPCHILDREN ([ZC-ComboHead2]) the inner combo must paint its head itself,
				;and on the window's first showing it wasn't told to (no frame, arrow or head until the mouse
				;passed over it): the whole combo is repainted once here, its children included
				RedrawWindow_(hEx, 0, 0, #RDW_INVALIDATE | #RDW_ERASE | #RDW_FRAME | #RDW_ALLCHILDREN)

				;[ZC-ComboHead5] ...and once more shortly after, see the #DM_ComboTimer part of SubclassProc()
				SetTimer_(hEx, #DM_ComboTimer, 200, 0)
			EndIf

			If hCombo

				cbi\lSize = SizeOf(DM_COMBOBOXINFO)
				
				If SendMessage_(hCombo, #DM_CB_GetComboBoxInfo, 0, @cbi) And cbi\hwndList And GetProp_(cbi\hwndList, "DM_ListDark") = 0
					SetProp_(cbi\hwndList, "DM_ListDark", 1)
					
					If fnAllowDarkModeForWindow
						fnAllowDarkModeForWindow(cbi\hwndList, #True)
					EndIf
					
					SetWindowTheme_(cbi\hwndList, "DarkMode_Explorer", 0)
					SetWindowPos_(cbi\hwndList, 0, 0, 0, 0, 0, #SWP_NOMOVE | #SWP_NOSIZE | #SWP_NOZORDER | #SWP_NOACTIVATE | #SWP_FRAMECHANGED)	;[ZC-DarkFix3] scroll bar drawn again
				EndIf
				
			EndIf
			
		EndProcedure
		
		;[ZC-DarkFix2] how wide the icon part at the left of an item is (those pixels keep their colours)
		Procedure RemapIconZone(hWnd, *dis.DRAWITEMSTRUCT)
			Protected hImageList.i, iCx.l, iCy.l
			
			If *dis\CtlType = #ODT_COMBOBOX
				hImageList = SendMessage_(hWnd, #WM_USER + 3, 0, 0)   ;CBEM_GETIMAGELIST
				
				If hImageList And ImageList_GetIconSize_(hImageList, @iCx, @iCy)
					ProcedureReturn iCx + 4		;[ZC-DarkFix4] was + 10: reached into the first letter of the text
				EndIf
				
				ProcedureReturn 0
			EndIf
			
			ProcedureReturn DesktopScaledX(24)   ;image menu: icon column at the left   [ZC-DarkFix4] was 28, kept clear of the text
		EndProcedure
		
		;[ZC-ItemRemap] an owner-drawn item (WM_DRAWITEM) that Windows or PureBasic draws light:
		;let it draw into a bitmap first, and if it came out light, turn the lightness of every
		;pixel round (as PaintRemap() does), then put it on the screen. The colours of icons stay,
		;dark text on white becomes light text on dark. Items that are already dark are not touched.
		Procedure RemapDrawItem(iOld, hWnd, uMsg, wParam, *dis.DRAWITEMSTRUCT, iZone.i = 0)   ;[ZC-DarkFix2] iZone: icon part, kept
			Protected lBack.l, iDiff.i, iGap.i		;[ZC-DarkFix2] [ZC-DarkFix3] iGap
			Protected dis.DRAWITEMSTRUCT, bmi.BITMAPINFO
			Protected hMemDC.i, hBitmap.i, hOldBitmap.i, hOldFont.i, *Bits, *Pixel.Long
			Protected iWidth.i, iHeight.i, iResult.i, x.i, y.i, lColour.l
			Protected iR.i, iG.i, iB.i, iMax.i, iMin.i, iShift.i, iLight.i
			Protected iLow.i = #ControlColor & $FF, iRange.i = (#TextColor & $FF) - (#ControlColor & $FF)
			Protected iSpanLeft.i, iSpanRight.i, iCount.i		;[ZC-Classic] the white box in a dark ComboBoxEx field
			Protected iBackLum.i, iLum.i, iValue.i				;[ZC-ComboText] dark text on a dark field

			iWidth  = *dis\rcItem\right - *dis\rcItem\left
			iHeight = *dis\rcItem\bottom - *dis\rcItem\top
			
			If iWidth <= 0 Or iHeight <= 0 Or bEnabled = #False
				ProcedureReturn CallWindowProc_(iOld, hWnd, uMsg, wParam, *dis)
			EndIf
			
			bmi\bmiHeader\biSize     = SizeOf(BITMAPINFOHEADER)
			bmi\bmiHeader\biWidth    = iWidth
			bmi\bmiHeader\biHeight   = -iHeight   ;top-down
			bmi\bmiHeader\biPlanes   = 1
			bmi\bmiHeader\biBitCount = 32
			
			hMemDC  = CreateCompatibleDC_(*dis\hDC)
			hBitmap = CreateDIBSection_(*dis\hDC, @bmi, #DIB_RGB_COLORS, @*Bits, 0, 0)
			
			If hMemDC = 0 Or hBitmap = 0
				If hBitmap : DeleteObject_(hBitmap) : EndIf
				If hMemDC  : DeleteDC_(hMemDC)      : EndIf
				ProcedureReturn CallWindowProc_(iOld, hWnd, uMsg, wParam, *dis)
			EndIf
			
			hOldBitmap = SelectObject_(hMemDC, hBitmap)
			hOldFont   = SelectObject_(hMemDC, GetCurrentObject_(*dis\hDC, #OBJ_FONT))

			
			;[ZC-ComboHead] the head (field) of an image ComboBox (ODS_COMBOBOXEDIT): Windows doesn't draw it into the
			;bitmap handed over but straight onto the combo, so copying the bitmap back left the head empty (no
			;icon, no text - reported by two users). For the head, Windows draws onto the real DC first; that is
			;then read back into the bitmap, recoloured below if needed, and put back. List items as before.
			If *dis\CtlType = #ODT_COMBOBOX And *dis\itemState & $1000		;ODS_COMBOBOXEDIT
				iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, *dis)
				GdiFlush_()
				BitBlt_(hMemDC, 0, 0, iWidth, iHeight, *dis\hDC, *dis\rcItem\left, *dis\rcItem\top, #SRCCOPY)
				GdiFlush_()
			Else

				;start from what is on the screen there, for a drawer that only paints part of the item
				BitBlt_(hMemDC, 0, 0, iWidth, iHeight, *dis\hDC, *dis\rcItem\left, *dis\rcItem\top, #SRCCOPY)

				;the same item, drawn into the bitmap (its rectangle moved to 0,0)
				CopyMemory(*dis, @dis, SizeOf(DRAWITEMSTRUCT))
				dis\hDC = hMemDC
				OffsetRect_(@dis\rcItem, -*dis\rcItem\left, -*dis\rcItem\top)

				iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, @dis)
				GdiFlush_()
			EndIf
			
			;light or already dark? Two background points: near the left edge and the right end
			*Pixel  = *Bits + ((iHeight / 2) * iWidth + 1) * 4
			lColour = *Pixel\l
			iLight  = ((lColour >> 16) & $FF) * 299 + ((lColour >> 8) & $FF) * 587 + (lColour & $FF) * 114
			*Pixel  = *Bits + ((iHeight / 2) * iWidth + iWidth - 2) * 4
			lColour = *Pixel\l
			iLight  = (iLight + ((lColour >> 16) & $FF) * 299 + ((lColour >> 8) & $FF) * 587 + (lColour & $FF) * 114) / 2000

			iSpanLeft	= 0				;[ZC-Classic] the part turned round: all of it ...
			iSpanRight	= iWidth - 1

			;[ZC-Classic] ... or, when the item is dark at both ends: XP theme off, the field of a ComboBoxEx
			;(image ComboBox, ExplorerCombo) draws its text black on a white box. Find that box along the
			;middle row - it is light for more than half its width (white text on a blue selection isn't) -
			;and turn only that round.
			;[ZC-Classic9] classic only: a themed one draws as before   [ZC-Classic10] asked of the ComboBoxEx itself
			If iLight <= 150 And *dis\CtlType = #ODT_COMBOBOX And SendMessage_(hWnd, $2008, 0, 0) < 6		;CCM_GETVERSION
				iSpanLeft	= -1
				iCount		= 0
				*Pixel		= *Bits + (iHeight / 2) * iWidth * 4

				For x = 0 To iWidth - 1
					lColour = *Pixel\l

					If ((lColour >> 16) & $FF) * 299 + ((lColour >> 8) & $FF) * 587 + (lColour & $FF) * 114 > 200000

						If iSpanLeft = -1
							iSpanLeft = x
						EndIf

						iSpanRight	= x
						iCount		+ 1
					EndIf

					*Pixel + 4
				Next

				If iSpanLeft >= 0 And iSpanRight - iSpanLeft > 4 And iCount * 2 > iSpanRight - iSpanLeft + 1
					iLight = 151
				EndIf

			EndIf

			If iLight > 150
				*Pixel = *Bits + ((iHeight / 2) * iWidth + iSpanLeft + 1) * 4		;[ZC-DarkFix2] the item's background colour   [ZC-Classic] + iSpanLeft
				lBack  = *Pixel\l
				*Pixel = *Bits
				
				For y = 0 To iHeight - 1
					
					For x = 0 To iWidth - 1
						lColour = *Pixel\l
						iB      = lColour & $FF
						iG      = (lColour >> 8) & $FF
						iR      = (lColour >> 16) & $FF

						;[ZC-Classic] outside the white box: already dark, left as it is
						If x < iSpanLeft Or x > iSpanRight
							*Pixel + 4
							Continue
						EndIf

						;[ZC-DarkFix2] in the icon part, a pixel that isn't background is part of the icon: left as it is
						If x < iZone
							;[ZC-DarkFix3] whole numbers only (Abs() works in floats, which can't be used with & and >>)
							iDiff = iB - (lBack & $FF)
							If iDiff < 0 : iDiff = -iDiff : EndIf
							iGap  = iG - ((lBack >> 8) & $FF)
							If iGap < 0 : iGap = -iGap : EndIf
							If iGap > iDiff : iDiff = iGap : EndIf
							iGap  = iR - ((lBack >> 16) & $FF)
							If iGap < 0 : iGap = -iGap : EndIf
							If iGap > iDiff : iDiff = iGap : EndIf
							
							If iDiff > 40
								*Pixel + 4
								Continue
							EndIf
							
						EndIf
						
						;[ZC-DarkFix3] text part: grey first, so the colour fringes of ClearType letters don't turn orange / blue
						If x >= iZone
							iR = (iR * 299 + iG * 587 + iB * 114) / 1000
							iG = iR
							iB = iR
						EndIf
						
						iMax    = iR
						iMin    = iR
						
						If iG > iMax : iMax = iG : EndIf
						If iB > iMax : iMax = iB : EndIf
						If iG < iMin : iMin = iG : EndIf
						If iB < iMin : iMin = iB : EndIf
						
						iShift   = 255 - iMax - iMin
						iR       = aZCRemap(iR + iShift)		;[ZC-SpeedRemap] table (was iLow + ((iR + iShift) * iRange) / 255)
						iG       = aZCRemap(iG + iShift)		;[ZC-SpeedRemap]
						iB       = aZCRemap(iB + iShift)		;[ZC-SpeedRemap]
						*Pixel\l = iB | (iG << 8) | (iR << 16)
						*Pixel + 4
					Next
					
				Next
				
			EndIf

			;[ZC-ComboText] the head (field) of an image ComboBox can come out with a dark background but its
			;text drawn black on it - so it looks empty, or wrongly coloured (reported by two users). A dark item,
			;grey pixels clearly darker than its background are text: they are turned light, darkest -> text colour.
			;White text, coloured pixels (icons, a blue selection) and the background itself are left alone.
			If iLight <= 150 And *dis\CtlType = #ODT_COMBOBOX
				*Pixel		= *Bits + ((iHeight / 2) * iWidth + iWidth - 2) * 4		;the background, at the right-hand end
				lBack		= *Pixel\l
				iBackLum	= (((lBack >> 16) & $FF) * 299 + ((lBack >> 8) & $FF) * 587 + (lBack & $FF) * 114) / 1000
				*Pixel		= *Bits

				For y = 0 To iHeight - 1

					For x = 0 To iWidth - 1

						If x >= iZone
							lColour	= *Pixel\l
							iB		= lColour & $FF
							iG		= (lColour >> 8) & $FF
							iR		= (lColour >> 16) & $FF
							iMax	= iR
							iMin	= iR

							If iG > iMax : iMax = iG : EndIf
							If iB > iMax : iMax = iB : EndIf
							If iG < iMin : iMin = iG : EndIf
							If iB < iMin : iMin = iB : EndIf

							iLum = (iR * 299 + iG * 587 + iB * 114) / 1000

							If iLum + 16 < iBackLum And iMax - iMin < 40
								iValue		= aZCRemap(255 - iLum)
								*Pixel\l	= iValue | (iValue << 8) | (iValue << 16)
							EndIf

						EndIf

						*Pixel + 4
					Next

				Next

			EndIf

			BitBlt_(*dis\hDC, *dis\rcItem\left, *dis\rcItem\top, iWidth, iHeight, hMemDC, 0, 0, #SRCCOPY)

			SelectObject_(hMemDC, hOldFont)
			SelectObject_(hMemDC, hOldBitmap)
			DeleteObject_(hBitmap)
			DeleteDC_(hMemDC)
			
			ProcedureReturn iResult
		EndProcedure
		
		Procedure RepaintLater(hWnd)
			hRepaintLater = hWnd
			SetTimer_(GetAncestor_(hWnd, #GA_ROOT), #DM_RepaintTimer, #DM_RepaintDelay, 0)
		EndProcedure
		
		;Recoloured controls draw some changes (a new month in the calendar, a changed date field)
		;straight onto the screen in light colours. After a click or key: stop any animation and
		;paint the dark version over it at once.
		Procedure RemapInput(iOld, hWnd, uMsg, wParam, lParam)
			Protected iResult.i, bHidden.i
			
			;calendar: a new month slides in, drawn light straight onto the screen. While it handles the
			;key, click or timer it is made "invisible" (WM_SETREDRAW through DefWindowProc, so the window
			;stays where it is), then the new month is painted dark in one go.
			If iClassId(hWnd) = #Cls_Calendar And IsWindowVisible_(hWnd)   ;[ZC-SpeedClass] was ClassOf()
				bHidden = #True
				DefWindowProc_(hWnd, #WM_SETREDRAW, #False, 0)
			EndIf
			
			iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
			
			If bHidden
				DefWindowProc_(hWnd, #WM_SETREDRAW, #True, 0)
			EndIf
			
			If fnStopAnimations
				fnStopAnimations(hWnd)
			EndIf
			
			RedrawWindow_(hWnd, 0, 0, #RDW_INVALIDATE | #RDW_UPDATENOW)
			
			;the calendar's month slide still draws its last frame light, straight onto the screen,
			;so paint once more when it has finished
			RepaintLater(hWnd)
			ProcedureReturn iResult
		EndProcedure
		
		;- ----- Painting: ShortcutGadget -----
		
		Procedure.s HotkeyText(hWnd)
			Protected iHotkey.i, iKey.i, iMods.i, iScan.i, sText.s, sKey.s = Space(64)
			
			iHotkey = SendMessage_(hWnd, #DM_HKM_GetHotKey, 0, 0)
			iKey    = iHotkey & $FF
			iMods   = (iHotkey >> 8) & $FF
			
			If iKey = 0
				ProcedureReturn "None"
			EndIf
			
			If iMods & #HOTKEYF_CONTROL : sText + "Ctrl + "  : EndIf
			If iMods & #HOTKEYF_SHIFT   : sText + "Shift + " : EndIf
			If iMods & #HOTKEYF_ALT     : sText + "Alt + "   : EndIf
			
			iScan = MapVirtualKey_(iKey, 0)
			
			If iMods & #HOTKEYF_EXT
				iScan | $100
			EndIf
			
			GetKeyNameText_(iScan << 16, @sKey, 64)
			ProcedureReturn sText + PeekS(@sKey)
		EndProcedure
		
		Procedure PaintHotkey(hWnd)
			Protected ps.PAINTSTRUCT, rc.RECT, hDC.i, iFont.i, iOldFont.i, sText.s
			
			hDC = BeginPaint_(hWnd, @ps)
			GetClientRect_(hWnd, @rc)
			FillRect_(hDC, @rc, iBrushControl)
			
			sText    = HotkeyText(hWnd)
			iFont    = SendMessage_(hWnd, #WM_GETFONT, 0, 0)
			iOldFont = SelectObject_(hDC, iFont)
			SetBkMode_(hDC, #TRANSPARENT)
			
			If IsWindowEnabled_(hWnd)
				SetTextColor_(hDC, #TextColor)
			Else
				SetTextColor_(hDC, #GrayText)
			EndIf
			
			rc\left + 1
			DrawText_(hDC, @sText, -1, @rc, #DT_SINGLELINE | #DT_VCENTER | #DT_LEFT)
			SelectObject_(hDC, iOldFont)
			EndPaint_(hWnd, @ps)
		EndProcedure
		
		;Gadget frames: Windows draws them three ways (a 3D sunken edge, a thick 2 pixel frame or a
		;thin themed line). Every gadget with a border gets the same flat look here: a 1 pixel line
		;in #BorderColor, the rest of the border thickness in the gadget's own background colour.
		;Edit and ComboBox keep their themed line, it lights up when they have the focus.
		Procedure FlatFrame(hWnd)
			Protected sClass.s
			
			If GetWindowLong_(hWnd, #GWL_STYLE) & #WS_CHILD = 0
				ProcedureReturn #False   ;windows and dialogs keep their own frame
			EndIf
			
			sClass = ClassOf(hWnd)
			
			If sClass = "Button"		;[ZC-Classic] was: Edit, ComboBox or Button
				ProcedureReturn #False
			EndIf

			;[ZC-Classic] the themed line only exists with the XP theme on; without it Windows draws a
			;white 3D edge, so Edit (StringGadget, SpinGadget) gets the flat frame as well
			If (sClass = "Edit" Or sClass = "ComboBox") And bClassic(hWnd) = #False		;[ZC-Classic2] was And bStyles
				ProcedureReturn #False
			EndIf
			
			ProcedureReturn #True
		EndProcedure
		
		Procedure PaintFrame(hWnd, iKind)
			Protected rc.RECT, pt.POINT, hDC.i, iWidth.i, iBrush.i, rcStrip.RECT
			
			GetWindowRect_(hWnd, @rc)
			ClientToScreen_(hWnd, @pt)
			iWidth = pt\x - rc\left   ;border thickness (scroll bars are on the right and bottom only)
			
			If iWidth <= 0 Or iWidth > 4
				ProcedureReturn
			EndIf
			
			OffsetRect_(@rc, -rc\left, -rc\top)
			hDC = GetWindowDC_(hWnd)
			
			If iKind = #Kind_Back
				iBrush = iBrushBack
			Else
				iBrush = iBrushControl
			EndIf
			
			;the inner part of the border, between the line and the client area
			If iWidth > 1
				SetRect_(@rcStrip, rc\left + 1, rc\top + 1, rc\right - 1, rc\top + iWidth)               ;top
				FillRect_(hDC, @rcStrip, iBrush)
				SetRect_(@rcStrip, rc\left + 1, rc\bottom - iWidth, rc\right - 1, rc\bottom - 1)         ;bottom
				FillRect_(hDC, @rcStrip, iBrush)
				SetRect_(@rcStrip, rc\left + 1, rc\top + 1, rc\left + iWidth, rc\bottom - 1)             ;left
				FillRect_(hDC, @rcStrip, iBrush)
				SetRect_(@rcStrip, rc\right - iWidth, rc\top + 1, rc\right - 1, rc\bottom - 1)           ;right
				FillRect_(hDC, @rcStrip, iBrush)
			EndIf
			
			FrameRect_(hDC, @rc, iBrushBorder)
			ReleaseDC_(hWnd, hDC)
		EndProcedure
		
		;[ZC-Classic] a small arrow in the middle of *rc (ComboBox drop button)
		;[ZC-Classic3] iWay: 0 down (as before), 1 up, 2 left, 3 right (Spin and Panel tab arrows); smaller in small boxes
		#DM_ArrowDown	= 0
		#DM_ArrowUp		= 1
		#DM_ArrowLeft	= 2
		#DM_ArrowRight	= 3

		Procedure DrawArrow(hDC, *rc.RECT, lColour.l, iWay.i = #DM_ArrowDown)		;[ZC-Classic3] was DrawDownArrow(hDC, *rc, lColour)
			Protected iPen.i, iBrush.i, iOldPen.i, iOldBrush.i, iSize.i, x.i, y.i
			Protected Dim pt.POINT(2)

			iSize	= DesktopScaledX(4)
			x		= (*rc\left + *rc\right) / 2
			y		= (*rc\top + *rc\bottom) / 2

			;[ZC-Classic3] a box too small for it (a Spin half) gets a smaller arrow
			If iSize * 2 + 2 > *rc\bottom - *rc\top And iWay <= #DM_ArrowUp
				iSize = (*rc\bottom - *rc\top - 2) / 2
			EndIf

			If iSize < 2
				iSize = 2
			EndIf

			Select iWay		;[ZC-Classic3]
				Case #DM_ArrowUp
					pt(0)\x = x - iSize	: pt(0)\y = y + iSize / 2
					pt(1)\x = x + iSize	: pt(1)\y = y + iSize / 2
					pt(2)\x = x			: pt(2)\y = y - iSize / 2
				Case #DM_ArrowLeft
					pt(0)\x = x + iSize / 2	: pt(0)\y = y - iSize
					pt(1)\x = x + iSize / 2	: pt(1)\y = y + iSize
					pt(2)\x = x - iSize / 2	: pt(2)\y = y
				Case #DM_ArrowRight
					pt(0)\x = x - iSize / 2	: pt(0)\y = y - iSize
					pt(1)\x = x - iSize / 2	: pt(1)\y = y + iSize
					pt(2)\x = x + iSize / 2	: pt(2)\y = y
				Default
					pt(0)\x = x - iSize	: pt(0)\y = y - iSize / 2
					pt(1)\x = x + iSize	: pt(1)\y = y - iSize / 2
					pt(2)\x = x			: pt(2)\y = y + iSize / 2
			EndSelect

			iPen		= CreatePen_(#PS_SOLID, 1, lColour)
			iBrush		= CreateSolidBrush_(lColour)
			iOldPen		= SelectObject_(hDC, iPen)
			iOldBrush	= SelectObject_(hDC, iBrush)
			Polygon_(hDC, @pt(0), 3)
			SelectObject_(hDC, iOldPen)
			SelectObject_(hDC, iOldBrush)
			DeleteObject_(iPen)
			DeleteObject_(iBrush)
			FreeArray(pt())
		EndProcedure

		;[ZC-Classic3] the field of a ComboBoxEx (image ComboBox) with the XP theme off: its text comes out black
		;on a white box. The field is read back from the screen, the box is found along the middle row (light for
		;more than half its width - white text on a blue selection isn't) and its lightness is turned round,
		;the same sum RemapDrawItem() uses. Nothing else in the field is touched.
		Procedure RemapLightBox(hDC, *rc.RECT)
			Protected bmi.BITMAPINFO, hMemDC.i, hBitmap.i, hOldBitmap.i, *Bits, *Pixel.Long
			Protected iWidth.i, iHeight.i, x.i, y.i, lColour.l, iGrey.i, iValue.i
			Protected iSpanLeft.i = -1, iSpanRight.i, iCount.i

			iWidth  = *rc\right - *rc\left
			iHeight = *rc\bottom - *rc\top

			If iWidth <= 0 Or iHeight <= 0
				ProcedureReturn
			EndIf

			bmi\bmiHeader\biSize		= SizeOf(BITMAPINFOHEADER)
			bmi\bmiHeader\biWidth		= iWidth
			bmi\bmiHeader\biHeight		= -iHeight		;top-down
			bmi\bmiHeader\biPlanes		= 1
			bmi\bmiHeader\biBitCount	= 32

			hMemDC  = CreateCompatibleDC_(hDC)
			hBitmap = CreateDIBSection_(hDC, @bmi, #DIB_RGB_COLORS, @*Bits, 0, 0)

			If hMemDC = 0 Or hBitmap = 0

				If hBitmap
					DeleteObject_(hBitmap)
				EndIf

				If hMemDC
					DeleteDC_(hMemDC)
				EndIf

				ProcedureReturn
			EndIf

			hOldBitmap = SelectObject_(hMemDC, hBitmap)
			BitBlt_(hMemDC, 0, 0, iWidth, iHeight, hDC, *rc\left, *rc\top, #SRCCOPY)
			GdiFlush_()

			;the white box along the middle row
			*Pixel = *Bits + (iHeight / 2) * iWidth * 4

			For x = 0 To iWidth - 1
				lColour = *Pixel\l

				If ((lColour >> 16) & $FF) * 299 + ((lColour >> 8) & $FF) * 587 + (lColour & $FF) * 114 > 200000

					If iSpanLeft = -1
						iSpanLeft = x
					EndIf

					iSpanRight	= x
					iCount		+ 1
				EndIf

				*Pixel + 4
			Next

			If iSpanLeft >= 0 And iSpanRight - iSpanLeft > 4 And iCount * 2 > iSpanRight - iSpanLeft + 1

				For y = 0 To iHeight - 1
					*Pixel = *Bits + (y * iWidth + iSpanLeft) * 4

					For x = iSpanLeft To iSpanRight
						lColour		= *Pixel\l
						iGrey		= (((lColour >> 16) & $FF) * 299 + ((lColour >> 8) & $FF) * 587 + (lColour & $FF) * 114) / 1000
						iValue		= aZCRemap(255 - iGrey)		;white -> the field colour, black -> the text colour
						*Pixel\l	= iValue | (iValue << 8) | (iValue << 16)
						*Pixel + 4
					Next

				Next

				BitBlt_(hDC, *rc\left, *rc\top, iWidth, iHeight, hMemDC, 0, 0, #SRCCOPY)
			EndIf

			SelectObject_(hMemDC, hOldBitmap)
			DeleteObject_(hBitmap)
			DeleteDC_(hMemDC)
		EndProcedure

		;[ZC-Classic] ComboBox with the XP theme off: Windows draws a white 3D edge and a light drop button
		;inside the combo itself. Once it has painted, both are painted over here (the text stays Windows').
		Procedure PaintComboClassic(hWnd)
			Protected rc.RECT, rcInner.RECT, rcButton.RECT, cbi.DM_COMBOBOXINFO, hDC.i, iOldPen.i, lArrow.l

			hDC = GetDC_(hWnd)

			If hDC = 0
				ProcedureReturn
			EndIf

			;the 2 pixel edge: a flat line outside, the field colour inside it
			GetClientRect_(hWnd, @rc)
			FrameRect_(hDC, @rc, iBrushBorder)
			CopyMemory(@rc, @rcInner, SizeOf(RECT))
			InflateRect_(@rcInner, -1, -1)
			FrameRect_(hDC, @rcInner, iBrushControl)

			;the drop button
			cbi\lSize = SizeOf(DM_COMBOBOXINFO)

			If SendMessage_(hWnd, #DM_CB_GetComboBoxInfo, 0, @cbi)
				CopyMemory(@cbi\rcButton, @rcButton, SizeOf(RECT))

				If cbi\lStateButton & $0008		;STATE_SYSTEM_PRESSED
					FillRect_(hDC, @rcButton, iBrushSelect)
				Else
					FillRect_(hDC, @rcButton, iBrushControl)
				EndIf

				iOldPen = SelectObject_(hDC, iPenBorder)
				MoveToEx_(hDC, rcButton\left, rcButton\top, 0)
				LineTo_(hDC, rcButton\left, rcButton\bottom)
				SelectObject_(hDC, iOldPen)

				If IsWindowEnabled_(hWnd)
					lArrow = #TextColor
				Else
					lArrow = #GrayText
				EndIf

				DrawArrow(hDC, @rcButton, lArrow)		;[ZC-Classic3] was DrawDownArrow()

				;[ZC-Classic3] the inner combo of a ComboBoxEx (image ComboBox, ExplorerCombo): the white box behind the text
				If iClassId(GetParent_(hWnd)) = #Cls_ComboEx
					RemapLightBox(hDC, @cbi\rcItem)
				EndIf

			EndIf

			ReleaseDC_(hWnd, hDC)
		EndProcedure

		;[ZC-Classic3] up-down arrows with the XP theme off (the arrows of a SpinGadget, the scroll arrows of a
		;Panel with more tabs than fit): two flat dark halves, each with its arrow; the half being held down is lighter
		#DM_UDS_Horz = $0040

		Procedure PaintUpDown(hWnd)
			Protected ps.PAINTSTRUCT, rc.RECT, rcHalf.RECT, pt.POINT, hDC.i, lArrow.l, bHorz.i, bHeld.i, i.i, iWay.i

			hDC		= BeginPaint_(hWnd, @ps)
			GetClientRect_(hWnd, @rc)
			bHorz	= Bool(GetWindowLong_(hWnd, #GWL_STYLE) & #DM_UDS_Horz)
			bHeld	= Bool(GetCapture_() = hWnd)
			GetCursorPos_(@pt)
			ScreenToClient_(hWnd, @pt)

			If IsWindowEnabled_(hWnd)
				lArrow = #TextColor
			Else
				lArrow = #GrayText
			EndIf

			For i = 0 To 1
				CopyMemory(@rc, @rcHalf, SizeOf(RECT))

				If bHorz

					If i = 0
						rcHalf\right	= (rc\left + rc\right) / 2
						iWay			= #DM_ArrowLeft
					Else
						rcHalf\left		= (rc\left + rc\right) / 2
						iWay			= #DM_ArrowRight
					EndIf

				Else

					If i = 0
						rcHalf\bottom	= (rc\top + rc\bottom) / 2
						iWay			= #DM_ArrowUp
					Else
						rcHalf\top		= (rc\top + rc\bottom) / 2
						iWay			= #DM_ArrowDown
					EndIf

				EndIf

				If bHeld And pt\x >= rcHalf\left And pt\x < rcHalf\right And pt\y >= rcHalf\top And pt\y < rcHalf\bottom
					FillRect_(hDC, @rcHalf, iBrushSelect)
				Else
					FillRect_(hDC, @rcHalf, iBrushControl)
				EndIf

				FrameRect_(hDC, @rcHalf, iBrushBorder)
				DrawArrow(hDC, @rcHalf, lArrow, iWay)
			Next

			EndPaint_(hWnd, @ps)
		EndProcedure

		;[ZC-Classic4] ScrollBarGadget with the XP theme off: the track is dark through WM_CTLCOLORSCROLLBAR, the
		;two arrow buttons and the thumb are light 3D blocks. Once Windows has drawn, they are painted over here,
		;where GetScrollBarInfo() says they are. A part being held down is lighter.
		Structure DM_SCROLLBARINFO		;SCROLLBARINFO (no pointers in it: the same on x86 and x64)
			lSize.l
			rcScrollBar.RECT
			lLineButton.l
			lThumbTop.l
			lThumbBottom.l
			lReserved.l
			lState.l[6]
		EndStructure

		;[ZC-Classic7] which part of a scroll bar a point along it is on: 1 left / up arrow, 2 right / down arrow,
		;3 track before the thumb, 4 track after it, 5 the thumb, 0 none
		Procedure.i iScrollPart(hWnd, iAlong.i)
			Protected sbi.DM_SCROLLBARINFO, rc.RECT, iLength.i

			sbi\lSize = SizeOf(DM_SCROLLBARINFO)

			If GetScrollBarInfo_(hWnd, $FFFFFFFC, @sbi) = 0
				ProcedureReturn 0
			EndIf

			GetClientRect_(hWnd, @rc)

			If GetWindowLong_(hWnd, #GWL_STYLE) & $0001		;SBS_VERT
				iLength = rc\bottom - rc\top
			Else
				iLength = rc\right - rc\left
			EndIf

			If iAlong < 0 Or iAlong >= iLength
				ProcedureReturn 0
			ElseIf iAlong < sbi\lLineButton
				ProcedureReturn 1
			ElseIf iAlong >= iLength - sbi\lLineButton
				ProcedureReturn 2
			ElseIf sbi\lThumbBottom <= sbi\lThumbTop
				ProcedureReturn 0
			ElseIf iAlong < sbi\lThumbTop
				ProcedureReturn 3
			ElseIf iAlong >= sbi\lThumbBottom
				ProcedureReturn 4
			EndIf

			ProcedureReturn 5
		EndProcedure

		;[ZC-Classic7] the part the mouse is over now (0 when it is off the bar)
		Procedure.i iScrollCursorPart(hWnd)
			Protected pt.POINT, rc.RECT

			GetCursorPos_(@pt)
			ScreenToClient_(hWnd, @pt)
			GetClientRect_(hWnd, @rc)

			If pt\x < rc\left Or pt\x >= rc\right Or pt\y < rc\top Or pt\y >= rc\bottom
				ProcedureReturn 0
			EndIf

			If GetWindowLong_(hWnd, #GWL_STYLE) & $0001
				ProcedureReturn iScrollPart(hWnd, pt\y)
			EndIf

			ProcedureReturn iScrollPart(hWnd, pt\x)
		EndProcedure

		Procedure PaintScrollClassic(hWnd)
			Protected sbi.DM_SCROLLBARINFO, rc.RECT, rcPart.RECT, hDC.i, bVert.i, lArrow.l, iThumb.i, iLength.i
			Protected bFocus.i, iHeld.i, iOver.i		;[ZC-Classic4g]   [ZC-Classic7] iHeld, iOver

			;[ZC-Classic7] a part held down by DarkMode's own click handling is drawn pressed while the mouse is on it
			iHeld = GetProp_(hWnd, "DM_Hold")

			If iHeld
				iOver = iScrollCursorPart(hWnd)
			EndIf

			;[ZC-Classic4g] a classic scroll bar with the focus shows it with a blinking caret over the thumb, which
			;Windows inverts on its own every half second (the white flashing). The caret goes; the thumb is
			;drawn a little lighter instead while the bar has the focus.
			If GetFocus_() = hWnd
				bFocus = #True
				DestroyCaret_()
			EndIf

			sbi\lSize = SizeOf(DM_SCROLLBARINFO)

			If GetScrollBarInfo_(hWnd, $FFFFFFFC, @sbi) = 0		;OBJID_CLIENT: the scroll bar control itself
				ProcedureReturn
			EndIf

			hDC = GetDC_(hWnd)

			If hDC = 0
				ProcedureReturn
			EndIf

			GetClientRect_(hWnd, @rc)
			bVert = Bool(GetWindowLong_(hWnd, #GWL_STYLE) & $0001)		;SBS_VERT

			If IsWindowEnabled_(hWnd) And sbi\lState[0] & $0001 = 0		;STATE_SYSTEM_UNAVAILABLE
				lArrow = #TextColor
			Else
				lArrow = #GrayText
			EndIf

			;[ZC-Classic4c] the track itself, both sides of the thumb: held down, Windows fills it with a dotted
			;pattern, so it is filled here - dark, or lighter on the side being held (lState[2] / lState[4])
			If sbi\lThumbBottom > sbi\lThumbTop
				CopyMemory(@rc, @rcPart, SizeOf(RECT))

				If bVert
					rcPart\top		= rc\top + sbi\lLineButton
					rcPart\bottom	= rc\top + sbi\lThumbTop
				Else
					rcPart\left		= rc\left + sbi\lLineButton
					rcPart\right	= rc\left + sbi\lThumbTop
				EndIf

				If sbi\lState[2] & $0008 Or (iHeld = 3 And iOver = 3)		;[ZC-Classic7] + our own hold
					FillRect_(hDC, @rcPart, iBrushSelect)
				Else
					FillRect_(hDC, @rcPart, iBrushControl)
				EndIf

				CopyMemory(@rc, @rcPart, SizeOf(RECT))

				If bVert
					rcPart\top		= rc\top + sbi\lThumbBottom
					rcPart\bottom	= rc\bottom - sbi\lLineButton
				Else
					rcPart\left		= rc\left + sbi\lThumbBottom
					rcPart\right	= rc\right - sbi\lLineButton
				EndIf

				If sbi\lState[4] & $0008 Or (iHeld = 4 And iOver = 4)		;[ZC-Classic7] + our own hold
					FillRect_(hDC, @rcPart, iBrushSelect)
				Else
					FillRect_(hDC, @rcPart, iBrushControl)
				EndIf

			Else		;no thumb (disabled, or nothing to scroll): all of the track
				FillRect_(hDC, @rc, iBrushControl)
			EndIf

			;[ZC-Classic4b] the classic track has a white line along each long edge: a frame line over them
			FrameRect_(hDC, @rc, iBrushBorder)

			;first arrow button (left / up): lState[1]
			CopyMemory(@rc, @rcPart, SizeOf(RECT))

			If bVert
				rcPart\bottom = rc\top + sbi\lLineButton
			Else
				rcPart\right = rc\left + sbi\lLineButton
			EndIf

			If sbi\lState[1] & $0008 Or (iHeld = 1 And iOver = 1)		;STATE_SYSTEM_PRESSED   [ZC-Classic7] + our own hold
				FillRect_(hDC, @rcPart, iBrushSelect)
			Else
				FillRect_(hDC, @rcPart, iBrushControl)
			EndIf

			FrameRect_(hDC, @rcPart, iBrushBorder)

			If bVert
				DrawArrow(hDC, @rcPart, lArrow, #DM_ArrowUp)
			Else
				DrawArrow(hDC, @rcPart, lArrow, #DM_ArrowLeft)
			EndIf

			;second arrow button (right / down): lState[5]
			CopyMemory(@rc, @rcPart, SizeOf(RECT))

			If bVert
				rcPart\top = rc\bottom - sbi\lLineButton
			Else
				rcPart\left = rc\right - sbi\lLineButton
			EndIf

			If sbi\lState[5] & $0008 Or (iHeld = 2 And iOver = 2)		;[ZC-Classic7] + our own hold
				FillRect_(hDC, @rcPart, iBrushSelect)
			Else
				FillRect_(hDC, @rcPart, iBrushControl)
			EndIf

			FrameRect_(hDC, @rcPart, iBrushBorder)

			If bVert
				DrawArrow(hDC, @rcPart, lArrow, #DM_ArrowDown)
			Else
				DrawArrow(hDC, @rcPart, lArrow, #DM_ArrowRight)
			EndIf

			;the thumb (none when the bar is disabled or the range is empty): lState[3]
			iLength = sbi\lThumbBottom - sbi\lThumbTop

			If iLength > 0 And lArrow = #TextColor
				CopyMemory(@rc, @rcPart, SizeOf(RECT))

				If bVert
					rcPart\top		= rc\top + sbi\lThumbTop
					rcPart\bottom	= rc\top + sbi\lThumbBottom
				Else
					rcPart\left		= rc\left + sbi\lThumbTop
					rcPart\right	= rc\left + sbi\lThumbBottom
				EndIf

				If sbi\lState[3] & $0008 Or GetProp_(hWnd, "DM_Drag")		;[ZC-Classic5] + DarkMode's own drag
					iThumb = CreateSolidBrush_($7A7A7A)		;being dragged: lighter
				ElseIf bFocus								;[ZC-Classic4g] has the focus: a little lighter
					iThumb = CreateSolidBrush_($6A6A6A)
				Else
					iThumb = CreateSolidBrush_($5A5A5A)
				EndIf

				FillRect_(hDC, @rcPart, iThumb)
				DeleteObject_(iThumb)
			EndIf

			ReleaseDC_(hWnd, hDC)
		EndProcedure

		;[ZC-Classic5] DarkMode's own thumb drag on a classic ScrollBarGadget. Windows' drag runs a loop of its own
		;that draws a light thumb on every mouse move before anything reaches us, so a drag that starts on the
		;thumb is done here instead: the mouse is captured, the thumb follows it (painted dark), and the parent
		;gets the same WM_HSCROLL / WM_VSCROLL messages Windows would send (SB_THUMBTRACK, SB_THUMBPOSITION,
		;SB_ENDSCROLL). The "DM_Drag" property holds where on the thumb it was taken (+ 1) while it lasts.

		;the mouse position (from lParam) along the bar: x for a horizontal bar, y for a vertical one
		Procedure.i iScrollAlong(hWnd, lParam)
			Protected wX.w, wY.w

			wX = lParam & $FFFF
			wY = (lParam >> 16) & $FFFF

			If GetWindowLong_(hWnd, #GWL_STYLE) & $0001		;SBS_VERT
				ProcedureReturn wY
			EndIf

			ProcedureReturn wX
		EndProcedure

		;where on the thumb a point along the bar is (+ 1), or 0 when it is not on the thumb
		Procedure.i iScrollThumbHit(hWnd, iAlong.i)
			Protected sbi.DM_SCROLLBARINFO

			sbi\lSize = SizeOf(DM_SCROLLBARINFO)

			If GetScrollBarInfo_(hWnd, $FFFFFFFC, @sbi) And sbi\lThumbBottom > sbi\lThumbTop

				If iAlong >= sbi\lThumbTop And iAlong < sbi\lThumbBottom
					ProcedureReturn iAlong - sbi\lThumbTop + 1
				EndIf

			EndIf

			ProcedureReturn 0
		EndProcedure

		;tell the parent, as Windows would
		Procedure ScrollSend(hWnd, iCode.i, iPos.i)
			Protected iMessage.i = #WM_HSCROLL

			If GetWindowLong_(hWnd, #GWL_STYLE) & $0001		;SBS_VERT
				iMessage = #WM_VSCROLL
			EndIf

			SendMessage_(GetParent_(hWnd), iMessage, (iCode & $FFFF) | ((iPos & $FFFF) << 16), hWnd)
		EndProcedure

		;the mouse has moved during the drag: the new position from where the thumb's top edge now is
		Procedure ScrollDragTo(hWnd, iAlong.i)
			Protected sbi.DM_SCROLLBARINFO, si.SCROLLINFO, rc.RECT
			Protected iLength.i, iThumb.i, iTrack.i, iTop.i, iMaxPos.i, iPos.i

			sbi\lSize = SizeOf(DM_SCROLLBARINFO)

			If GetScrollBarInfo_(hWnd, $FFFFFFFC, @sbi) = 0
				ProcedureReturn
			EndIf

			si\cbSize	= SizeOf(SCROLLINFO)
			si\fMask	= $0017		;SIF_ALL
			GetScrollInfo_(hWnd, 2, @si)		;SB_CTL
			GetClientRect_(hWnd, @rc)

			If GetWindowLong_(hWnd, #GWL_STYLE) & $0001
				iLength = rc\bottom - rc\top
			Else
				iLength = rc\right - rc\left
			EndIf

			iThumb	= sbi\lThumbBottom - sbi\lThumbTop
			iTrack	= iLength - 2 * sbi\lLineButton - iThumb		;how far the thumb can travel
			iMaxPos	= si\nMax

			If si\nPage > 0
				iMaxPos = si\nMax - si\nPage + 1
			EndIf

			If iTrack <= 0 Or iMaxPos <= si\nMin
				ProcedureReturn
			EndIf

			iTop = iAlong - (GetProp_(hWnd, "DM_Drag") - 1) - sbi\lLineButton

			If iTop < 0
				iTop = 0
			ElseIf iTop > iTrack
				iTop = iTrack
			EndIf

			iPos = si\nMin + (iTop * (iMaxPos - si\nMin) + iTrack / 2) / iTrack

			If iPos <> si\nPos
				SendMessage_(hWnd, $00E0, iPos, #False)		;SBM_SETPOS without Windows drawing: the bar is painted dark
				ScrollSend(hWnd, 5, iPos)					;SB_THUMBTRACK
			EndIf

		EndProcedure

		;the drag is over (button let go, or the mouse capture lost)
		Procedure ScrollDragEnd(hWnd)
			Protected iPos.i

			If GetProp_(hWnd, "DM_Drag") = 0
				ProcedureReturn
			EndIf

			RemoveProp_(hWnd, "DM_Drag")
			iPos = GetScrollPos_(hWnd, 2)		;SB_CTL
			ScrollSend(hWnd, 4, iPos)			;SB_THUMBPOSITION
			ScrollSend(hWnd, 8, 0)				;SB_ENDSCROLL
			PaintScrollClassic(hWnd)
		EndProcedure

		;[ZC-Classic7] DarkMode's own arrow and track clicks on a classic ScrollBarGadget: Windows' click loop draws
		;the arrow light again when the mouse slides off it while held, so these are done here as well. The part
		;held ("DM_Hold": 1 - 4, see iScrollPart()) scrolls once at once, then repeats - after 400 ms, then every
		;50 ms - for as long as the mouse is still on it, as Windows does. The parent gets SB_LINELEFT / UP,
		;SB_LINERIGHT / DOWN, SB_PAGELEFT / UP or SB_PAGERIGHT / DOWN (the part - 1), and SB_ENDSCROLL at the end.

		Procedure ScrollHoldStart(hWnd, iPart.i)
			SetProp_(hWnd, "DM_Hold", iPart)
			SetCapture_(hWnd)
			ScrollSend(hWnd, iPart - 1, 0)
			SetTimer_(hWnd, #DM_ScrollTimer, 400, 0)
			PaintScrollClassic(hWnd)
		EndProcedure

		Procedure ScrollHoldTick(hWnd)
			Protected iPart.i = GetProp_(hWnd, "DM_Hold")

			SetTimer_(hWnd, #DM_ScrollTimer, 50, 0)		;from now on, quicker

			If iPart And iScrollCursorPart(hWnd) = iPart
				ScrollSend(hWnd, iPart - 1, 0)
			EndIf

			PaintScrollClassic(hWnd)
		EndProcedure

		Procedure ScrollHoldEnd(hWnd)

			If GetProp_(hWnd, "DM_Hold") = 0
				ProcedureReturn
			EndIf

			KillTimer_(hWnd, #DM_ScrollTimer)
			RemoveProp_(hWnd, "DM_Hold")
			ScrollSend(hWnd, 8, 0)		;SB_ENDSCROLL
			PaintScrollClassic(hWnd)
		EndProcedure

		;[ZC-Classic3] the drop button of a DateGadget with the XP theme off, painted over after the date has been recoloured
		Structure DM_DTPINFO		;DATETIMEPICKERINFO, laid out by hand so it is right on x86 and x64
			lSize.l
			rcCheck.RECT
			lStateCheck.l
			rcButton.RECT
			lStateButton.l
			CompilerIf #PB_Compiler_Processor = #PB_Processor_x64
				lPad.l
			CompilerEndIf
			hEdit.i
			hUpDown.i
			hDropDown.i
		EndStructure

		Procedure PaintDateButton(hWnd)
			Protected dtp.DM_DTPINFO, rcButton.RECT, hDC.i, iOldPen.i, lArrow.l

			If GetWindowLong_(hWnd, #GWL_STYLE) & $0001		;DTS_UPDOWN: arrows instead of a drop button (they are an up-down of their own)
				ProcedureReturn
			EndIf

			dtp\lSize = SizeOf(DM_DTPINFO)
			SendMessage_(hWnd, $100E, 0, @dtp)		;DTM_GETDATETIMEPICKERINFO
			CopyMemory(@dtp\rcButton, @rcButton, SizeOf(RECT))

			;not answered (older common controls): the button is a scroll bar's width at the right
			If rcButton\right <= rcButton\left
				GetClientRect_(hWnd, @rcButton)
				rcButton\left = rcButton\right - GetSystemMetrics_(#SM_CXVSCROLL)
			EndIf

			hDC = GetDC_(hWnd)

			If hDC = 0
				ProcedureReturn
			EndIf

			FillRect_(hDC, @rcButton, iBrushControl)
			iOldPen = SelectObject_(hDC, iPenBorder)
			MoveToEx_(hDC, rcButton\left, rcButton\top, 0)
			LineTo_(hDC, rcButton\left, rcButton\bottom)
			SelectObject_(hDC, iOldPen)

			If IsWindowEnabled_(hWnd)
				lArrow = #TextColor
			Else
				lArrow = #GrayText
			EndIf

			DrawArrow(hDC, @rcButton, lArrow)
			ReleaseDC_(hWnd, hDC)
		EndProcedure

		;- ----- Painting: IPAddressGadget -----
		
		;Windows paints the gaps between the 4 fields (and its border) light: the background and
		;the dots are painted here, the fields themselves are Edits coloured through WM_CTLCOLOREDIT
		Procedure PaintIP(hWnd)
			Protected ps.PAINTSTRUCT, rc.RECT, rcField.RECT, rcDot.RECT
			Protected hDC.i, hChild.i, iFont.i, iOldFont.i, iCount.i, i.i, j.i, sDot.s = "."
			Protected Dim aLeft.i(7)
			Protected Dim aRight.i(7)
			Protected Dim aTop.i(7)
			Protected Dim aBottom.i(7)
			
			hDC = BeginPaint_(hWnd, @ps)
			GetClientRect_(hWnd, @rc)
			FillRect_(hDC, @rc, iBrushControl)
			
			;the fields, left to right
			hChild = GetWindow_(hWnd, #GW_CHILD)
			
			While hChild And iCount < 8
				GetWindowRect_(hChild, @rcField)
				MapWindowPoints_(0, hWnd, @rcField, 2)
				aLeft(iCount)   = rcField\left
				aRight(iCount)  = rcField\right
				aTop(iCount)    = rcField\top
				aBottom(iCount) = rcField\bottom
				iCount + 1
				hChild = GetWindow_(hChild, #GW_HWNDNEXT)
			Wend
			
			For i = 0 To iCount - 2
				
				For j = i + 1 To iCount - 1
					
					If aLeft(j) < aLeft(i)
						Swap aLeft(i),   aLeft(j)
						Swap aRight(i),  aRight(j)
						Swap aTop(i),    aTop(j)
						Swap aBottom(i), aBottom(j)
					EndIf
					
				Next
				
			Next
			
			iFont    = SendMessage_(hWnd, #WM_GETFONT, 0, 0)
			iOldFont = SelectObject_(hDC, iFont)
			SetBkMode_(hDC, #TRANSPARENT)
			
			If IsWindowEnabled_(hWnd)
				SetTextColor_(hDC, #TextColor)
			Else
				SetTextColor_(hDC, #GrayText)
			EndIf
			
			;a dot in the gap between two fields, on the same line as their text
			For i = 0 To iCount - 2
				rcDot\left   = aRight(i)
				rcDot\right  = aLeft(i + 1)
				rcDot\top    = aTop(i)
				rcDot\bottom = aBottom(i)
				DrawText_(hDC, @sDot, 1, @rcDot, #DT_SINGLELINE | #DT_CENTER | #DT_VCENTER | #DT_NOCLIP)
			Next
			
			SelectObject_(hDC, iOldFont)
			EndPaint_(hWnd, @ps)
		EndProcedure
		
		;- ----- Painting: SplitterGadget -----
		
		;PureBasic draws the separator as a thick light bar: the gap between the two gadgets is
		;filled with the window colour here, with a thin line down (or across) the middle.
		;The two gadgets are clipped out first: without that the fill paints over them, and as
		;they are not told to repaint they stay blank (an editor shows only its caret line)
		Procedure PaintSplitter(hWnd)
			Protected ps.PAINTSTRUCT, rc.RECT, rcFirst.RECT, rcSecond.RECT, rcLine.RECT, rcChild.RECT
			Protected hDC.i, hFirst.i, hSecond.i, iMiddle.i, hChild.i

			hDC = BeginPaint_(hWnd, @ps)
			GetClientRect_(hWnd, @rc)

			hChild = GetWindow_(hWnd, #GW_CHILD)

			While hChild

				If IsWindowVisible_(hChild)
					GetWindowRect_(hChild, @rcChild)
					MapWindowPoints_(0, hWnd, @rcChild, 2)
					ExcludeClipRect_(hDC, rcChild\left, rcChild\top, rcChild\right, rcChild\bottom)
				EndIf

				hChild = GetWindow_(hChild, #GW_HWNDNEXT)
			Wend

			FillRect_(hDC, @rc, iBrushBack)
			
			hFirst  = GetWindow_(hWnd, #GW_CHILD)
			hSecond = GetWindow_(hFirst, #GW_HWNDNEXT)
			
			If hFirst And hSecond
				GetWindowRect_(hFirst,  @rcFirst)
				GetWindowRect_(hSecond, @rcSecond)
				
				;first = the left (or top) one
				If rcSecond\left < rcFirst\left Or rcSecond\top < rcFirst\top
					Swap hFirst, hSecond
					GetWindowRect_(hFirst,  @rcFirst)
					GetWindowRect_(hSecond, @rcSecond)
				EndIf
				
				MapWindowPoints_(0, hWnd, @rcFirst,  2)
				MapWindowPoints_(0, hWnd, @rcSecond, 2)
				
				If rcSecond\left >= rcFirst\right   ;side by side: a line down the middle of the gap
					iMiddle = (rcFirst\right + rcSecond\left) / 2
					SetRect_(@rcLine, iMiddle, rc\top, iMiddle + 1, rc\bottom)
				Else                                 ;one above the other: a line across
					iMiddle = (rcFirst\bottom + rcSecond\top) / 2
					SetRect_(@rcLine, rc\left, iMiddle, rc\right, iMiddle + 1)
				EndIf
				
				FillRect_(hDC, @rcLine, iBrushBorder)
			EndIf
			
			EndPaint_(hWnd, @ps)
		EndProcedure
		
		;- ----- Menu bar -----
		
		Procedure MenuBarDraw(hWnd, *Menu.DM_UAHDRAWMENU)
			Protected mbi.DM_MENUBARINFO, rcWindow.RECT
			
			mbi\lSize = SizeOf(DM_MENUBARINFO)
			
			If GetMenuBarInfo_(hWnd, #DM_OBJID_Menu, 0, @mbi)
				GetWindowRect_(hWnd, @rcWindow)
				OffsetRect_(@mbi\rcBar, -rcWindow\left, -rcWindow\top)
				FillRect_(*Menu\hDC, @mbi\rcBar, iBrushBack)
			EndIf
		EndProcedure
		
		Procedure MenuBarDrawItem(hWnd, *Item.DM_UAHDRAWMENUITEM)
			Protected mii.MENUITEMINFO, lFlags.l, lState.l
			Protected sText.s = Space(256)
			
			mii\cbSize     = SizeOf(MENUITEMINFO)
			mii\fMask      = #DM_MIIM_String
			mii\dwTypeData = @sText
			mii\cch        = 255
			GetMenuItemInfo_(*Item\hMenu, *Item\lPosition, #True, @mii)
			
			lState = *Item\dis\itemState
			
			If lState & (#DM_ODS_HotLight | #ODS_SELECTED)
				FillRect_(*Item\dis\hDC, @*Item\dis\rcItem, iBrushSelect)
			Else
				FillRect_(*Item\dis\hDC, @*Item\dis\rcItem, iBrushBack)
			EndIf
			
			If lState & (#DM_ODS_Inactive | #ODS_GRAYED | #ODS_DISABLED)
				SetTextColor_(*Item\dis\hDC, #GrayText)
			Else
				SetTextColor_(*Item\dis\hDC, #TextColor)
			EndIf
			
			lFlags = #DT_CENTER | #DT_SINGLELINE | #DT_VCENTER
			
			If lState & #DM_ODS_NoAccel
				lFlags | #DM_DT_HidePrefix
			EndIf
			
			SetBkMode_(*Item\dis\hDC, #TRANSPARENT)
			DrawText_(*Item\dis\hDC, @sText, -1, @*Item\dis\rcItem, lFlags)
		EndProcedure
		
		;[ZC-MenuBarFont] added 02/12/2026 - with the titles drawn by us (MenuBarFont()) Windows paints the rest of the bar itself,
		;light: painted dark here, from the last title to the bar's right end (each row of titles, if the bar wraps)
		Declare.i MenuBarItemOurs(hMenu.i, iPos.i)	;[ZC-MenuBarFont] (further down)

		Procedure MenuBarRest(hWnd, hDC, *rcWindow.RECT)
			Protected mbi.DM_MENUBARINFO, mbiItem.DM_MENUBARINFO, rc.RECT, iCount.i, i.i, hMenu.i = GetMenu_(hWnd)

			If hMenuFont = 0 Or hMenu = 0 Or MenuBarItemOurs(hMenu, 0) = #False
				ProcedureReturn
			EndIf

			mbi\lSize = SizeOf(DM_MENUBARINFO)

			If GetMenuBarInfo_(hWnd, #DM_OBJID_Menu, 0, @mbi) = 0
				ProcedureReturn
			EndIf

			iCount = GetMenuItemCount_(hMenu)

			For i = 1 To iCount												;the last title of each row: the space after it
				mbiItem\lSize = SizeOf(DM_MENUBARINFO)

				If GetMenuBarInfo_(hWnd, #DM_OBJID_Menu, i, @mbiItem)
					mbi\lSize = SizeOf(DM_MENUBARINFO)

					If i = iCount Or GetMenuBarInfo_(hWnd, #DM_OBJID_Menu, i + 1, @mbi) = 0 Or mbi\rcBar\top <> mbiItem\rcBar\top
						GetMenuBarInfo_(hWnd, #DM_OBJID_Menu, 0, @mbi)		;the whole bar again
						rc\left	= mbiItem\rcBar\right - *rcWindow\left
						rc\top		= mbiItem\rcBar\top - *rcWindow\top
						rc\bottom	= mbiItem\rcBar\bottom - *rcWindow\top
						rc\right	= mbi\rcBar\right - *rcWindow\left
						FillRect_(hDC, @rc, iBrushBack)
					EndIf

				EndIf

			Next

		EndProcedure

		;Windows draws a light line between the menu bar and the window contents, paint over it
		Procedure MenuBarLine(hWnd)
			Protected rcClient.RECT, rcWindow.RECT, rcLine.RECT, hDC.i
			
			If GetMenu_(hWnd)
				GetClientRect_(hWnd, @rcClient)
				MapWindowPoints_(hWnd, 0, @rcClient, 2)
				GetWindowRect_(hWnd, @rcWindow)
				OffsetRect_(@rcClient, -rcWindow\left, -rcWindow\top)
				rcLine\left   = rcClient\left
				rcLine\right  = rcClient\right
				rcLine\bottom = rcClient\top
				rcLine\top    = rcClient\top - 1
				hDC = GetWindowDC_(hWnd)
				FillRect_(hDC, @rcLine, iBrushBack)
				MenuBarRest(hWnd, hDC, @rcWindow)	;[ZC-MenuBarFont] the bar's empty part, right of the last title
				ReleaseDC_(hWnd, hDC)
			EndIf
		EndProcedure
		
		;- ----- WM_NOTIFY: toolbar buttons, ListIcon headings, Date drop-down -----
		
		Procedure ToolbarDraw(*tb.DM_NMTBCUSTOMDRAW)
			
			Select *tb\nmcd\dwDrawStage
				Case #DM_CDDS_PrePaint
					FillRect_(*tb\nmcd\hdc, @*tb\nmcd\rc, iBrushBack)
					ProcedureReturn #DM_CDRF_NotifyItemDraw
				Case #DM_CDDS_ItemPrePaint
					*tb\clrText              = #TextColor
					*tb\clrBtnFace           = #BackColor
					*tb\clrHighlightHotTrack = #SelectColor
					*tb\nStringBkMode        = #TRANSPARENT
					ProcedureReturn #DM_TBCDRF_UseCDColors | #DM_TBCDRF_HiliteHotTrack
			EndSelect
			
			ProcedureReturn #CDRF_DODEFAULT
		EndProcedure
		
		;TrackBar: the track (channel) is drawn light grey by Windows, draw it dark. Thumb and ticks stay.
		;[ZC-Classic6] the TrackBar's thumb with the XP theme off: Windows draws a light 3D pointer, so it is drawn
		;here in the scroll bar thumb's grey - lighter while held or while the TrackBar has the focus - in the
		;same shape: pointing at the ticks (bottom / right by default, top / left with TBS_TOP), or a plain
		;block with ticks on both sides or none
		Procedure TrackBarThumbClassic(*cd.NMCUSTOMDRAW)
			Protected rc.RECT, lStyle.l, lFill.l, iPen.i, iBrush.i, iOldPen.i, iOldBrush.i, iTip.i, iMid.i
			Protected Dim pt.POINT(4)

			CopyMemory(@*cd\rc, @rc, SizeOf(RECT))
			lStyle = GetWindowLong_(*cd\hdr\hwndFrom, #GWL_STYLE)

			If IsWindowEnabled_(*cd\hdr\hwndFrom) = 0
				lFill = #BorderColor
			ElseIf *cd\uItemState & #CDIS_SELECTED Or GetCapture_() = *cd\hdr\hwndFrom		;being dragged
				lFill = $7A7A7A
			ElseIf GetFocus_() = *cd\hdr\hwndFrom
				lFill = $6A6A6A
			Else
				lFill = $5A5A5A
			EndIf

			iPen		= CreatePen_(#PS_SOLID, 1, $8C8C8C)
			iBrush		= CreateSolidBrush_(lFill)
			iOldPen		= SelectObject_(*cd\hdc, iPen)
			iOldBrush	= SelectObject_(*cd\hdc, iBrush)

			rc\right - 1
			rc\bottom - 1

			If lStyle & ($0008 | $0010)		;TBS_BOTH, TBS_NOTICKS: a plain block
				Rectangle_(*cd\hdc, rc\left, rc\top, rc\right + 1, rc\bottom + 1)

			ElseIf lStyle & $0002			;TBS_VERT: pointing right (or left with TBS_LEFT)
				iTip = (rc\bottom - rc\top) / 2
				iMid = (rc\top + rc\bottom) / 2

				If lStyle & $0004			;TBS_LEFT
					pt(0)\x = rc\right				: pt(0)\y = rc\top
					pt(1)\x = rc\right				: pt(1)\y = rc\bottom
					pt(2)\x = rc\left + iTip		: pt(2)\y = rc\bottom
					pt(3)\x = rc\left				: pt(3)\y = iMid
					pt(4)\x = rc\left + iTip		: pt(4)\y = rc\top
				Else
					pt(0)\x = rc\left				: pt(0)\y = rc\top
					pt(1)\x = rc\right - iTip		: pt(1)\y = rc\top
					pt(2)\x = rc\right				: pt(2)\y = iMid
					pt(3)\x = rc\right - iTip		: pt(3)\y = rc\bottom
					pt(4)\x = rc\left				: pt(4)\y = rc\bottom
				EndIf

				Polygon_(*cd\hdc, @pt(0), 5)

			Else							;horizontal: pointing down (or up with TBS_TOP)
				iTip = (rc\right - rc\left) / 2
				iMid = (rc\left + rc\right) / 2

				If lStyle & $0004			;TBS_TOP
					pt(0)\x = rc\left				: pt(0)\y = rc\bottom
					pt(1)\x = rc\left				: pt(1)\y = rc\top + iTip
					pt(2)\x = iMid					: pt(2)\y = rc\top
					pt(3)\x = rc\right				: pt(3)\y = rc\top + iTip
					pt(4)\x = rc\right				: pt(4)\y = rc\bottom
				Else
					pt(0)\x = rc\left				: pt(0)\y = rc\top
					pt(1)\x = rc\right				: pt(1)\y = rc\top
					pt(2)\x = rc\right				: pt(2)\y = rc\bottom - iTip
					pt(3)\x = iMid					: pt(3)\y = rc\bottom
					pt(4)\x = rc\left				: pt(4)\y = rc\bottom - iTip
				EndIf

				Polygon_(*cd\hdc, @pt(0), 5)
			EndIf

			SelectObject_(*cd\hdc, iOldPen)
			SelectObject_(*cd\hdc, iOldBrush)
			DeleteObject_(iPen)
			DeleteObject_(iBrush)
			FreeArray(pt())
		EndProcedure

		Procedure TrackBarDraw(*cd.NMCUSTOMDRAW)

			Select *cd\dwDrawStage
				Case #DM_CDDS_PrePaint
					ProcedureReturn #DM_CDRF_NotifyItemDraw
				Case #DM_CDDS_ItemPrePaint

					If *cd\dwItemSpec = 3   ;TBCD_CHANNEL
						FillRect_(*cd\hdc, @*cd\rc, iBrushSelect)
						ProcedureReturn #CDRF_SKIPDEFAULT
					EndIf

					;[ZC-Classic6] the thumb, XP theme off: drawn here instead of Windows' light 3D one
					If *cd\dwItemSpec = 2 And bClassic(*cd\hdr\hwndFrom)		;TBCD_THUMB
						TrackBarThumbClassic(*cd)
						ProcedureReturn #CDRF_SKIPDEFAULT
					EndIf

			EndSelect
			
			ProcedureReturn #CDRF_DODEFAULT
		EndProcedure
		
		;[ZC-Classic] one column title of a classic header (XP theme off): Windows would draw it light,
		;so it is drawn here - dark face, a line at the right and along the bottom, the title text
		Procedure HeaderItemClassic(*cd.NMCUSTOMDRAW)
			Protected rc.RECT, hdi.DM_HDITEM, lFlags.l, iOldPen.i, sBuffer.s = Space(260)

			CopyMemory(@*cd\rc, @rc, SizeOf(RECT))

			If *cd\uItemState & #CDIS_SELECTED		;being clicked
				FillRect_(*cd\hdc, @rc, iBrushSelect)
			Else
				FillRect_(*cd\hdc, @rc, iBrushControl)
			EndIf

			iOldPen = SelectObject_(*cd\hdc, iPenBorder)
			MoveToEx_(*cd\hdc, rc\right - 1, rc\top + 2, 0)
			LineTo_(*cd\hdc, rc\right - 1, rc\bottom - 2)
			MoveToEx_(*cd\hdc, rc\left, rc\bottom - 1, 0)
			LineTo_(*cd\hdc, rc\right, rc\bottom - 1)
			SelectObject_(*cd\hdc, iOldPen)

			hdi\lMask		= #DM_HDI_Text | #DM_HDI_Format
			hdi\iText		= @sBuffer
			hdi\lTextMax	= 260
			SendMessage_(*cd\hdr\hwndFrom, #DM_HDM_GetItemW, *cd\dwItemSpec, @hdi)

			If hdi\lFormat & #DM_HDF_Center
				lFlags = #DT_CENTER
			ElseIf hdi\lFormat & #DM_HDF_Right
				lFlags = #DT_RIGHT
			Else
				lFlags = #DT_LEFT
			EndIf

			InflateRect_(@rc, -DesktopScaledX(6), 0)
			SetBkMode_(*cd\hdc, #TRANSPARENT)

			If IsWindowEnabled_(*cd\hdr\hwndFrom)
				SetTextColor_(*cd\hdc, #TextColor)
			Else
				SetTextColor_(*cd\hdc, #GrayText)
			EndIf

			DrawText_(*cd\hdc, @sBuffer, -1, @rc, lFlags | #DT_SINGLELINE | #DT_VCENTER | #DT_END_ELLIPSIS)
		EndProcedure

		;[ZC-Classic] XP theme off: the empty part right of the last column, painted dark after the titles
		Procedure HeaderFillerClassic(*cd.NMCUSTOMDRAW)
			Protected rc.RECT, rcLast.RECT, iCount.i, iIndex.i, iOldPen.i

			GetClientRect_(*cd\hdr\hwndFrom, @rc)
			iCount = SendMessage_(*cd\hdr\hwndFrom, $1200, 0, 0)		;HDM_GETITEMCOUNT

			If iCount > 0
				iIndex = SendMessage_(*cd\hdr\hwndFrom, $120F, iCount - 1, 0)		;HDM_ORDERTOINDEX: the column shown last
				SendMessage_(*cd\hdr\hwndFrom, $1207, iIndex, @rcLast)			;HDM_GETITEMRECT
				rc\left = rcLast\right
			EndIf

			If rc\right > rc\left
				FillRect_(*cd\hdc, @rc, iBrushControl)
				iOldPen = SelectObject_(*cd\hdc, iPenBorder)
				MoveToEx_(*cd\hdc, rc\left, rc\bottom - 1, 0)
				LineTo_(*cd\hdc, rc\right, rc\bottom - 1)
				SelectObject_(*cd\hdc, iOldPen)
			EndIf

			;[ZC-HeaderLine] a header can be a pixel or two taller than its column titles: that strip along the
			;bottom kept Windows' light 3D edge (a white line under a ListIcon's header). Painted dark, the whole
			;width, with the border line along the very bottom.
			GetClientRect_(*cd\hdr\hwndFrom, @rc)

			If iCount > 0 And rcLast\bottom < rc\bottom
				rc\top = rcLast\bottom
				FillRect_(*cd\hdc, @rc, iBrushControl)
				GetClientRect_(*cd\hdr\hwndFrom, @rc)
			EndIf

			iOldPen = SelectObject_(*cd\hdc, iPenBorder)
			MoveToEx_(*cd\hdc, rc\left, rc\bottom - 1, 0)
			LineTo_(*cd\hdc, rc\right, rc\bottom - 1)
			SelectObject_(*cd\hdc, iOldPen)
		EndProcedure

		Procedure HeaderDraw(*cd.NMCUSTOMDRAW)

			Select *cd\dwDrawStage
				;[ZC-Classic15] the column titles are always drawn here now, themed or classic: the probe showed classic-
				;looking headers that are comctl32 version 6 and have a theme open, so no check can tell them apart.
				;Drawn here they are dark either way (the same look as Windows' own dark headers).
				Case #DM_CDDS_PrePaint
					ProcedureReturn #DM_CDRF_NotifyItemDraw | #DM_CDRF_NotifyPostPaint		;the empty part after the titles as well
				Case #DM_CDDS_PostPaint		;[ZC-Classic]
					HeaderFillerClassic(*cd)
				Case #DM_CDDS_ItemPrePaint
					HeaderItemClassic(*cd)		;[ZC-Classic15] was: only when bClassic(), otherwise a light text colour only
					ProcedureReturn #CDRF_SKIPDEFAULT

			EndSelect
			
			ProcedureReturn #CDRF_DODEFAULT
		EndProcedure

		;[ZC-ListBoxSel] a ListBox's (ListViewGadget) selected rows, drawn over what Windows has drawn: with the dark
		;theme Windows made them a white bar with white text. Blue with the focus, #SelectInactive without it, grey
		;text when disabled, or the colours SelectionColour() gives. Owner-drawn lists are left to their program.
		Procedure ListBoxSelPaint(hWnd)
			Protected hDC.i, hOldFont.i, hBrush.i, iItem.i, iCount.i, rc.RECT, rcClient.RECT, sText.s, iLen.i
			Protected lBack.l, lText.l

			If bStyles = #False Or GetWindowLong_(hWnd, #GWL_STYLE) & (#LBS_OWNERDRAWFIXED | #LBS_OWNERDRAWVARIABLE)
				ProcedureReturn		;classic controls draw their selection blue themselves
			EndIf

			If bSelectionColours(hWnd, -1, @lBack, @lText) = #False		;-1: a ListBox always shows its selection
				lBack = #DM_ListBoxSelBack								;the focus, no colours of the program's own
				lText = $FFFFFF
			EndIf

			iCount = SendMessage_(hWnd, #LB_GETCOUNT, 0, 0)

			If iCount <= 0
				ProcedureReturn
			EndIf

			GetClientRect_(hWnd, @rcClient)
			hDC			= GetDC_(hWnd)
			hOldFont	= SelectObject_(hDC, SendMessage_(hWnd, #WM_GETFONT, 0, 0))
			hBrush		= CreateSolidBrush_(lBack)
			SetBkMode_(hDC, #TRANSPARENT)
			SetTextColor_(hDC, lText)

			For iItem = SendMessage_(hWnd, #LB_GETTOPINDEX, 0, 0) To iCount - 1
				SendMessage_(hWnd, #LB_GETITEMRECT, iItem, @rc)

				If rc\top >= rcClient\bottom		;below the visible part
					Break
				EndIf

				If SendMessage_(hWnd, #LB_GETSEL, iItem, 0) > 0
					FillRect_(hDC, @rc, hBrush)
					iLen = SendMessage_(hWnd, #LB_GETTEXTLEN, iItem, 0)

					If iLen > 0
						sText = Space(iLen + 1)
						SendMessage_(hWnd, #LB_GETTEXT, iItem, @sText)
						rc\left + DesktopScaledX(2)
						DrawText_(hDC, @sText, -1, @rc, #DT_SINGLELINE | #DT_VCENTER | #DT_NOPREFIX | #DT_EXPANDTABS)
					EndIf

				EndIf

			Next

			DeleteObject_(hBrush)
			SelectObject_(hDC, hOldFont)
			ReleaseDC_(hWnd, hDC)
		EndProcedure
		
		;[ZC-SelColour] iPercent of lFirst mixed with the rest of lSecond
		Procedure.l lMixColour(lFirst.l, lSecond.l, iPercent.i)
			Protected iRed.i	= (Red(lFirst)		* iPercent + Red(lSecond)	* (100 - iPercent)) / 100
			Protected iGreen.i	= (Green(lFirst)	* iPercent + Green(lSecond)	* (100 - iPercent)) / 100
			Protected iBlue.i	= (Blue(lFirst)		* iPercent + Blue(lSecond)	* (100 - iPercent)) / 100
			
			ProcedureReturn RGB(iRed, iGreen, iBlue)
		EndProcedure
		
		;[ZC-SelColour] does the program want its own selection colours for this list / tree?
		Procedure bAnySelColour(hWnd)
			ProcedureReturn Bool(lSelBackAll <> -1 Or GetProp_(hWnd, "DM_SelBack"))
		EndProcedure
		
		;[ZC-SelColour] colours for a selected item of this list / tree. #False: Windows' (or the theme's) own
		;selection is used, or no selection is shown (no focus, no "always show selection").
		;The program's own colours (SelectionColour()) are used with and without the focus, a bit
		;darker without it; disabled, the grey text on a darker version.
		Procedure bSelectionColours(hWnd, lShowAlways.l, *lBack.Long, *lText.Long)
			Protected lBack.l	= lSelBackAll
			Protected lText.l	= lSelTextAll
			Protected iProp.i
			Protected bFocus.i	= Bool(GetFocus_() = hWnd)
			Protected bOn.i		= Bool(IsWindowEnabled_(hWnd))
			
			If bFocus = #False And (GetWindowLong_(hWnd, #GWL_STYLE) & lShowAlways) = 0
				ProcedureReturn #False
			EndIf
			
			iProp = GetProp_(hWnd, "DM_SelBack")		;this gadget's own: $1000000 | colour, or $2000000 = the theme's
			
			If iProp & $2000000
				lBack = -1
			ElseIf iProp & $1000000
				lBack = iProp & $FFFFFF
			EndIf
			
			iProp = GetProp_(hWnd, "DM_SelText")
			
			If iProp & $2000000
				lText = -1
			ElseIf iProp & $1000000
				lText = iProp & $FFFFFF
			EndIf
			
			If lBack = -1		;no colours of the program's own: [ZC-DarkFix14] ours without the focus / disabled
				
				If bOn = #False
					*lBack\l = #SelectColor
					*lText\l = $A0A0A0
				ElseIf bFocus = #False
					*lBack\l = #SelectInactive
					*lText\l = #TextColor
				Else
					ProcedureReturn #False
				EndIf
				
				ProcedureReturn #True
			EndIf
			
			If lText = -1
				lText = #TextColor
			EndIf
			
			If bOn = #False
				*lBack\l = lMixColour(lBack, #ControlColor, 40)
				*lText\l = $A0A0A0
			ElseIf bFocus = #False
				*lBack\l = lMixColour(lBack, #ControlColor, 65)
				*lText\l = lText
			Else
				*lBack\l = lBack
				*lText\l = lText
			EndIf
			
			ProcedureReturn #True
		EndProcedure
		
		;[ZC-MenuFont] DarkMode::SetMenuFont(): drop-down menu items in hFont (a FontID the caller keeps until it sets another;
		;0 = Windows' own drawing). Windows draws the IDE's menu items itself in its menu font, which can't be changed for one
		;program, so on WM_INITMENUPOPUP each item of the menu opening is made owner-drawn (MFT_OWNERDRAW, its text and
		;picture kept in lstMenuItem()) and WM_MEASUREITEM / WM_DRAWITEM size and draw it here. Separators and items that
		;are owner-drawn by someone else are left alone. A menu made again starts with Windows' drawing until it opens.
		Procedure SetMenuFont(hFont.i = 0)
			hMenuFont = hFont

			If hFont And iMsImg32 = 0
				iMsImg32 = OpenLibrary(#PB_Any, "msimg32.dll")

				If iMsImg32
					fnAlphaBlend = GetFunction(iMsImg32, "AlphaBlend")
				EndIf

			EndIf

		EndProcedure

		Procedure MenuFontPause(bPause.i = #True)	;[ZC-MenuFont]
			bMenuFontPaused = bPause
		EndProcedure

		;[ZC-MenuFont4] PureBasic's image menus keep their pictures to themselves (the items hold no bitmap: tested), so the
		;program tells us: *Proc is Procedure.i Icon(iMenuItem.i) returning an ImageID (32-bit with alpha), 0 = none
		Procedure SetMenuIconCallback(*Proc)
			fnMenuIcon = *Proc
		EndProcedure

		;[ZC-MenuFont5] paint a menu window's frame (the part outside its items) dark, with a thin grey line round it
		Procedure MenuFramePaint(hWnd.i, hDC.i)
			Protected rcWin.RECT, rcCli.RECT, pt.POINT, hBrush.i, bOwnDC.i

			If hDC = 0
				hDC		= GetWindowDC_(hWnd)
				bOwnDC	= #True
			EndIf

			If hDC = 0
				ProcedureReturn
			EndIf

			GetWindowRect_(hWnd, @rcWin)
			GetClientRect_(hWnd, @rcCli)
			ClientToScreen_(hWnd, @pt)							;the client area's place inside the window
			OffsetRect_(@rcCli, pt\x - rcWin\left, pt\y - rcWin\top)
			OffsetRect_(@rcWin, -rcWin\left, -rcWin\top)

			SaveDC_(hDC)
			ExcludeClipRect_(hDC, rcCli\left, rcCli\top, rcCli\right, rcCli\bottom)
			hBrush = CreateSolidBrush_(#ControlColor)
			FillRect_(hDC, @rcWin, hBrush)
			DeleteObject_(hBrush)
			hBrush = CreateSolidBrush_($505050)
			FrameRect_(hDC, @rcWin, hBrush)
			DeleteObject_(hBrush)
			RestoreDC_(hDC, -1)

			If bOwnDC
				ReleaseDC_(hWnd, hDC)
			EndIf

		EndProcedure

		;[ZC-MenuFont5] a drop-down menu's window: Windows paints, then the frame is painted over dark
		Procedure MenuWndProc(hWnd, uMsg, wParam, lParam)
			Protected iOld.i = GetProp_(hWnd, "DM_MenuOld"), iResult.i

			Select uMsg
				Case #WM_NCPAINT
					iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
					MenuFramePaint(hWnd, 0)
					ProcedureReturn iResult

				Case #WM_PRINT										;the opening animation draws the menu into a picture first
					iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)

					If lParam & #PRF_NONCLIENT
						MenuFramePaint(hWnd, wParam)
					EndIf

					ProcedureReturn iResult

				Case #WM_NCDESTROY
					SetWindowLongPtr_(hWnd, #GWLP_WNDPROC, iOld)
					RemoveProp_(hWnd, "DM_MenuOld")
			EndSelect

			ProcedureReturn CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
		EndProcedure

		;[ZC-MenuFont6] draw a menu picture with its see-through parts: AlphaBlend wants the colours already multiplied by the
		;alpha (premultiplied); PureBasic's 32-bit images aren't always (the see-through parts came out as white boxes), so a
		;copy is made and multiplied when needed. iAlpha: 255 = full, less = faint (greyed item).
		Procedure MenuBlendIcon(hDC.i, iX.i, iY.i, hBmp.i, iW.i, iH.i, iAlpha.i)
			Protected bmi.BITMAPINFO, *Bits, hCopy.i, hMemDC.i, hOld.i, hScreen.i, i.i, *Px.Long, lPx.l, iA.i, bPre.i = #True

			If fnAlphaBlend = 0 Or iW <= 0 Or iH <= 0
				ProcedureReturn
			EndIf

			bmi\bmiHeader\biSize			= SizeOf(BITMAPINFOHEADER)
			bmi\bmiHeader\biWidth			= iW
			bmi\bmiHeader\biHeight		= -iH
			bmi\bmiHeader\biPlanes		= 1
			bmi\bmiHeader\biBitCount		= 32
			bmi\bmiHeader\biCompression	= #BI_RGB

			hScreen	= GetDC_(0)
			hCopy	= CreateDIBSection_(hScreen, @bmi, #DIB_RGB_COLORS, @*Bits, 0, 0)

			If hCopy And *Bits And GetDIBits_(hScreen, hBmp, 0, iH, *Bits, @bmi, #DIB_RGB_COLORS)

				For i = 0 To iW * iH - 1									;premultiplied already? (no colour above its alpha)
					lPx	= PeekL(*Bits + i * 4)
					iA	= (lPx >> 24) & $FF

					If ((lPx >> 16) & $FF) > iA Or ((lPx >> 8) & $FF) > iA Or (lPx & $FF) > iA
						bPre = #False
						Break
					EndIf

				Next

				If bPre = #False

					For i = 0 To iW * iH - 1
						*Px	= *Bits + i * 4
						lPx	= *Px\l
						iA	= (lPx >> 24) & $FF
						*Px\l = (iA << 24) | (((((lPx >> 16) & $FF) * iA) / 255) << 16) | (((((lPx >> 8) & $FF) * iA) / 255) << 8) | (((lPx & $FF) * iA) / 255)
					Next

				EndIf

				hMemDC = CreateCompatibleDC_(hDC)

				If hMemDC
					hOld = SelectObject_(hMemDC, hCopy)
					fnAlphaBlend(hDC, iX, iY, iW, iH, hMemDC, 0, 0, iW, iH, $01000000 | ((iAlpha & $FF) << 16))	;AC_SRC_ALPHA, constant alpha
					SelectObject_(hMemDC, hOld)
					DeleteDC_(hMemDC)
				EndIf

			EndIf

			If hCopy
				DeleteObject_(hCopy)
			EndIf

			ReleaseDC_(0, hScreen)
		EndProcedure

		;[ZC-MenuFont] the bigger of two numbers
		Procedure.i iMenuMax(iA.i, iB.i)

			If iA > iB
				ProcedureReturn iA
			EndIf

			ProcedureReturn iB
		EndProcedure

		;[ZC-MenuFont] #True when *Item is one of our menu items (an address in lstMenuItem())
		Procedure.i MenuItemOurs(*Item)

			If *Item = 0 Or hMenuFont = 0
				ProcedureReturn #False
			EndIf

			ProcedureReturn Bool(FindMapElement(mpMenuItem(), Str(*Item)))	;[ZC-MenuFont2] was a walk through lstMenuItem()
		EndProcedure

		;[ZC-MenuFont] a menu about to open: forget the items of menus that are gone, then make this menu's items ours
		Procedure MenuOwnerDraw(hMenu.i)
			Protected mii.DM_MENUITEMINFO, iCount.i, i.i, sBuf.s = Space(512)

			ForEach lstMenuItem()

				If IsMenu_(lstMenuItem()\hMenu) = 0
					DeleteMapElement(mpMenuItem(), Str(@lstMenuItem()))	;[ZC-MenuFont2]
					DeleteElement(lstMenuItem())
				EndIf

			Next

			iCount = GetMenuItemCount_(hMenu)

			For i = 0 To iCount - 1
				mii\cbSize		= SizeOf(DM_MENUITEMINFO)
				mii\fMask		= $100 | $20 | $80 | $40 | $1 | $4 | $2	;[ZC-MenuFont4] + MIIM_ID MIIM_FTYPE | MIIM_DATA | MIIM_BITMAP | MIIM_STRING | [ZC-MenuFont2] MIIM_CHECKMARKS | MIIM_SUBMENU
				mii\dwTypeData	= @sBuf
				mii\cch			= 511

				If GetMenuItemInfo_(hMenu, i, #True, @mii) = 0		;[ZC-MenuFont2] separators too now (Windows drew them thick and light next to ours)
					Continue
				EndIf


				If mii\fType & $100										;MFT_OWNERDRAW: ours (text / picture may have changed) or someone else's

					If MenuItemOurs(mii\dwItemData)
						ChangeCurrentElement(lstMenuItem(), mii\dwItemData)

						If mii\cch > 0
							lstMenuItem()\sText = PeekS(@sBuf, mii\cch)
						EndIf

						lstMenuItem()\hBmp = mii\hbmpItem

						If lstMenuItem()\hBmp = 0							;[ZC-MenuFont3] the check-mark bitmap here too (this cleared the picture on the 2nd opening)
							lstMenuItem()\hBmp = mii\hbmpUnchecked
						EndIf

						If lstMenuItem()\hBmp = 0 And fnMenuIcon And lstMenuItem()\bSep = #False And lstMenuItem()\bSub = #False	;[ZC-MenuFont4]
							lstMenuItem()\hBmp = fnMenuIcon(mii\wID)
						EndIf

					EndIf

					Continue
				EndIf

				If MenuItemOurs(mii\dwItemData)							;ours, but its text was changed (that takes the owner-draw off): ours again
					ChangeCurrentElement(lstMenuItem(), mii\dwItemData)
				ElseIf mii\dwItemData										;someone keeps their own data in it: leave it
					Continue
				Else
					AddElement(lstMenuItem())
					mpMenuItem(Str(@lstMenuItem())) = 1				;[ZC-MenuFont2]
				EndIf

				lstMenuItem()\hMenu	= hMenu
				lstMenuItem()\bSep	= Bool(mii\fType & $800)						;[ZC-MenuFont2] MFT_SEPARATOR
				lstMenuItem()\bSub	= Bool(mii\hSubMenu)							;[ZC-MenuFont2]
				lstMenuItem()\sText	= PeekS(@sBuf, mii\cch)
				lstMenuItem()\hBmp	= mii\hbmpItem

				If lstMenuItem()\hBmp = 0								;[ZC-MenuFont2] or a picture given as the check-mark bitmap
					lstMenuItem()\hBmp = mii\hbmpUnchecked
				EndIf

				If lstMenuItem()\hBmp = 0 And fnMenuIcon And lstMenuItem()\bSep = #False And lstMenuItem()\bSub = #False	;[ZC-MenuFont4] the program's picture for it
					lstMenuItem()\hBmp = fnMenuIcon(mii\wID)
				EndIf

				mii\fMask		= $100 | $20									;MIIM_FTYPE | MIIM_DATA
				mii\fType		| $100										;MFT_OWNERDRAW
				mii\dwItemData	= @lstMenuItem()
				SetMenuItemInfo_(hMenu, i, #True, @mii)
			Next

		EndProcedure

		;[ZC-MenuBarFont] added 01/12/2026 - #True when the menu bar title at iPos is one we draw (owner-drawn, ours)
		Procedure.i MenuBarItemOurs(hMenu.i, iPos.i)
			Protected mii.DM_MENUITEMINFO

			If hMenuFont = 0
				ProcedureReturn #False
			EndIf

			mii\cbSize	= SizeOf(DM_MENUITEMINFO)
			mii\fMask	= $100 | $20									;MIIM_FTYPE | MIIM_DATA

			If GetMenuItemInfo_(hMenu, iPos, #True, @mii) And mii\fType & $100
				ProcedureReturn MenuItemOurs(mii\dwItemData)
			EndIf

			ProcedureReturn #False
		EndProcedure

		;[ZC-MenuBarFont] added 01/12/2026 - DarkMode::MenuBarFont(): the menu bar's titles drawn here too, in SetMenuFont()'s
		;font, so the bar grows or shrinks with it (Windows sizes it from WM_MEASUREITEM). Call after the menu is made (again).
		;Owner-drawn titles have no text for Windows to find Alt+letter in: WM_MENUCHAR finds it (MenuCharFind()).
		Procedure MenuBarFont(hWnd.i)
			Protected hMenu.i, mii.DM_MENUITEMINFO, iCount.i, i.i, sBuf.s = Space(512), mi.DM_MENUINFO

			hMenu = GetMenu_(hWnd)

			If hMenu = 0 Or hMenuFont = 0 Or bEnabled = #False
				ProcedureReturn
			EndIf

			iCount = GetMenuItemCount_(hMenu)

			For i = 0 To iCount - 1
				mii\cbSize		= SizeOf(DM_MENUITEMINFO)
				mii\fMask		= $100 | $20 | $40							;MIIM_FTYPE | MIIM_DATA | MIIM_STRING
				mii\dwTypeData	= @sBuf
				mii\cch		= 511

				If GetMenuItemInfo_(hMenu, i, #True, @mii) = 0
					Continue
				EndIf

				If mii\fType & $100 And MenuItemOurs(mii\dwItemData)		;already ours
					Continue
				EndIf

				If mii\dwItemData										;someone keeps their own data in it: leave it
					Continue
				EndIf

				AddElement(lstMenuItem())
				mpMenuItem(Str(@lstMenuItem())) = 1
				lstMenuItem()\hMenu	= hMenu
				lstMenuItem()\bBar		= #True
				lstMenuItem()\sText	= PeekS(@sBuf, mii\cch)

				mii\fMask		= $100 | $20									;MIIM_FTYPE | MIIM_DATA
				mii\fType		| $100										;MFT_OWNERDRAW
				mii\dwItemData	= @lstMenuItem()
				SetMenuItemInfo_(hMenu, i, #True, @mii)
			Next

			mi\cbSize	= SizeOf(DM_MENUINFO)		;the bar's own background: dark, so Windows paints its empty part dark itself
			mi\fMask	= $2						;MIM_BACKGROUND	(it flashed light during Apply - a user's report)
			mi\hbrBack	= iBrushBack
			SetMenuInfo_(hMenu, @mi)

			DrawMenuBar_(hWnd)
			MenuBarLine(hWnd)		;the bar's empty part dark again (Windows painted it light while redrawing the bar)
		EndProcedure

		;[ZC-MenuBarFont] WM_MENUCHAR: Alt+letter / a letter in an open menu, for the items we draw (Windows can't see their
		;text): the item whose "&letter" it is - -1 when none of ours has it (Windows carries on as usual)
		Procedure.i MenuCharFind(hMenu.i, iChar.i)
			Protected mii.DM_MENUITEMINFO, iCount.i, i.i, *Item.DM_MenuItem, sKey.s = LCase(Chr(iChar)), iAmp.i, sText.s

			iCount = GetMenuItemCount_(hMenu)

			For i = 0 To iCount - 1
				mii\cbSize	= SizeOf(DM_MENUITEMINFO)
				mii\fMask	= $100 | $20

				If GetMenuItemInfo_(hMenu, i, #True, @mii) And mii\fType & $100 And MenuItemOurs(mii\dwItemData)
					*Item	= mii\dwItemData
					sText	= ReplaceString(*Item\sText, "&&", "")
					iAmp	= FindString(sText, "&")

					If iAmp And LCase(Mid(sText, iAmp + 1, 1)) = sKey
						ProcedureReturn i
					EndIf

				EndIf

			Next

			ProcedureReturn -1
		EndProcedure

		;[ZC-MenuFont] the size of a picture (0 for none or one of Windows' HBMMENU_ values -1 .. 11)
		Procedure MenuBmpSize(hBmp.i, *Size.POINT)
			Protected bm.BITMAP

			*Size\x = 0
			*Size\y = 0

			If (hBmp < -1 Or hBmp > 11) And GetObject_(hBmp, SizeOf(BITMAP), @bm)	;[ZC-MenuFont2] a handle can be a negative number (was hBmp > 11: no pictures)
				*Size\x = bm\bmWidth
				*Size\y = bm\bmHeight
			EndIf

		EndProcedure

		;[ZC-MenuFont] WM_MEASUREITEM: picture column + label + gap + shortcut + room for a submenu arrow
		Procedure MenuItemMeasure(*mis.MEASUREITEMSTRUCT)
			Protected *Item.DM_MenuItem = *mis\itemData, hDC.i, hOld.i, tm.TEXTMETRIC, szL.SIZE, szS.SIZE, pt.POINT
			Protected sLabel.s, sKey.s, iTab.i, iPad.i, iCol.i

			If *Item\bBar												;[ZC-MenuBarFont] a menu bar title: its text and a little room either side
				sLabel	= RemoveString(*Item\sText, "&")
				hDC		= GetDC_(0)
				hOld	= SelectObject_(hDC, hMenuFont)
				GetTextMetrics_(hDC, @tm)
				GetTextExtentPoint32_(hDC, sLabel, Len(sLabel), @szL)
				SelectObject_(hDC, hOld)
				ReleaseDC_(0, hDC)
				*mis\itemWidth		= szL\cx + tm\tmAveCharWidth * 2
				*mis\itemHeight	= tm\tmHeight + tm\tmHeight / 3
				ProcedureReturn
			EndIf

			If *Item\bSep												;[ZC-MenuFont2] a separator: a thin line with a little room
				hDC		= GetDC_(0)
				hOld	= SelectObject_(hDC, hMenuFont)
				GetTextMetrics_(hDC, @tm)
				SelectObject_(hDC, hOld)
				ReleaseDC_(0, hDC)
				*mis\itemWidth	= 1
				*mis\itemHeight	= iMenuMax(tm\tmHeight / 2, 5)
				ProcedureReturn
			EndIf

			sLabel	= RemoveString(*Item\sText, "&")
			iTab	= FindString(sLabel, Chr(9))

			If iTab
				sKey	= Mid(sLabel, iTab + 1)
				sLabel	= Left(sLabel, iTab - 1)
			EndIf

			hDC		= GetDC_(0)
			hOld	= SelectObject_(hDC, hMenuFont)
			GetTextMetrics_(hDC, @tm)
			GetTextExtentPoint32_(hDC, sLabel, Len(sLabel), @szL)

			If sKey <> ""
				GetTextExtentPoint32_(hDC, sKey, Len(sKey), @szS)
			EndIf

			SelectObject_(hDC, hOld)
			ReleaseDC_(0, hDC)

			MenuBmpSize(*Item\hBmp, @pt)
			iPad	= tm\tmHeight / 4 + 2
			iCol	= iPad * 2 + iMenuMax(pt\x, tm\tmHeight)

			*mis\itemWidth	= iCol + szL\cx + tm\tmHeight * 2
			*mis\itemHeight	= iMenuMax(tm\tmHeight + iPad * 2, pt\y + 6)

			If sKey <> ""
				*mis\itemWidth + szS\cx + tm\tmHeight
			EndIf

		EndProcedure

		;[ZC-MenuFont2] a small arrow pointing right, centred on iX, iY (iSize: half its height)
		Procedure MenuArrow(hDC.i, iX.i, iY.i, iSize.i, bGrey.i)
			Protected Dim arr_DMPt.POINT(2), hBrush.i, hPen.i, hOldBrush.i, hOldPen.i, lColour.l = #TextColor

			If bGrey
				lColour = #GrayText
			EndIf

			arr_DMPt(0)\x = iX - iSize / 2 : arr_DMPt(0)\y = iY - iSize
			arr_DMPt(1)\x = iX + iSize / 2 : arr_DMPt(1)\y = iY
			arr_DMPt(2)\x = iX - iSize / 2 : arr_DMPt(2)\y = iY + iSize
			hBrush		= CreateSolidBrush_(lColour)
			hPen		= CreatePen_(#PS_SOLID, 1, lColour)
			hOldBrush	= SelectObject_(hDC, hBrush)
			hOldPen		= SelectObject_(hDC, hPen)
			Polygon_(hDC, @arr_DMPt(0), 3)
			SelectObject_(hDC, hOldBrush)
			SelectObject_(hDC, hOldPen)
			DeleteObject_(hBrush)
			DeleteObject_(hPen)
			FreeArray(arr_DMPt())
		EndProcedure

		;[ZC-MenuFont] WM_DRAWITEM: background (lighter when the item is under the mouse), picture or tick, label, shortcut
		Procedure MenuItemDraw(*dis.DRAWITEMSTRUCT)
			Protected *Item.DM_MenuItem = *dis\itemData, hDC.i = *dis\hDC, rc.RECT, hBrush.i, hOldFont.i, tm.TEXTMETRIC
			Protected sLabel.s, sKey.s, iTab.i, iPad.i, iCol.i, pt.POINT, hMemDC.i, hOldBmp.i, hPen.i, hOldPen.i
			Protected bSel.i, bGrey.i, iX.i, iY.i, iFlags.i, iMark.i

			bSel	= Bool(*dis\itemState & #ODS_SELECTED)
			bGrey	= Bool(*dis\itemState & (#ODS_GRAYED | #ODS_DISABLED))
			CopyMemory(@*dis\rcItem, @rc, SizeOf(RECT))

			If hMenuBrushBack = 0									;[ZC-MenuFont2] the two brushes, made once
				hMenuBrushBack	= CreateSolidBrush_(#ControlColor)
				hMenuBrushSel	= CreateSolidBrush_(#SelectColor)
			EndIf

			If bSel And bGrey = #False
				hBrush = hMenuBrushSel
			Else
				hBrush = hMenuBrushBack
			EndIf

			If *Item\bBar												;[ZC-MenuBarFont] a menu bar title: lit when the mouse is on it or it's open
				bSel = Bool(*dis\itemState & (#ODS_SELECTED | #DM_ODS_HotLight))

				If bSel And bGrey = #False							;the bar's own colours (as MenuBarDrawItem()), not the drop-down menus'
					FillRect_(hDC, @rc, iBrushSelect)
				Else
					FillRect_(hDC, @rc, iBrushBack)
				EndIf

				If bGrey Or *dis\itemState & #DM_ODS_Inactive
					SetTextColor_(hDC, #GrayText)
				Else
					SetTextColor_(hDC, #TextColor)
				EndIf

				iFlags = #DT_CENTER | #DT_SINGLELINE | #DT_VCENTER

				If *dis\itemState & #DM_ODS_NoAccel
					iFlags | #DM_DT_HidePrefix
				EndIf

				hOldFont = SelectObject_(hDC, hMenuFont)
				SetBkMode_(hDC, #TRANSPARENT)
				DrawText_(hDC, @*Item\sText, -1, @rc, iFlags)
				SelectObject_(hDC, hOldFont)
				ProcedureReturn
			EndIf

			FillRect_(hDC, @rc, hBrush)

			If *Item\bSep												;[ZC-MenuFont2] a separator: a thin line across the middle
				rc\top		= (rc\top + rc\bottom) / 2
				rc\bottom	= rc\top + 1
				rc\left	+ 4
				rc\right	- 4
				hBrush		= CreateSolidBrush_($505050)
				FillRect_(hDC, @rc, hBrush)
				DeleteObject_(hBrush)
				ProcedureReturn
			EndIf

			hOldFont = SelectObject_(hDC, hMenuFont)
			GetTextMetrics_(hDC, @tm)
			MenuBmpSize(*Item\hBmp, @pt)
			iPad	= tm\tmHeight / 4 + 2
			iCol	= iPad * 2 + iMenuMax(pt\x, tm\tmHeight)

			If pt\x And fnAlphaBlend								;the picture, centred in its column (faint when greyed)
				iX	= rc\left + (iCol - pt\x) / 2
				iY	= rc\top + (rc\bottom - rc\top - pt\y) / 2
				MenuBlendIcon(hDC, iX, iY, *Item\hBmp, pt\x, pt\y, 255 - 165 * bGrey)	;[ZC-MenuFont6] was AlphaBlend straight from the picture

			ElseIf *dis\itemState & #ODS_CHECKED					;no picture: a tick
				iMark	= tm\tmHeight / 2
				iX		= rc\left + (iCol - iMark) / 2
				iY		= rc\top + (rc\bottom - rc\top) / 2
				hPen	= CreatePen_(#PS_SOLID, iMenuMax(2, tm\tmHeight / 10), #TextColor)
				hOldPen	= SelectObject_(hDC, hPen)
				MoveToEx_(hDC, iX, iY, 0)
				LineTo_(hDC, iX + iMark / 3, iY + iMark / 3)
				LineTo_(hDC, iX + iMark, iY - iMark / 2)
				SelectObject_(hDC, hOldPen)
				DeleteObject_(hPen)
			EndIf

			sLabel	= *Item\sText
			iTab	= FindString(sLabel, Chr(9))

			If iTab
				sKey	= Mid(sLabel, iTab + 1)
				sLabel	= Left(sLabel, iTab - 1)
			EndIf

			SetBkMode_(hDC, #TRANSPARENT)

			If bGrey
				SetTextColor_(hDC, #GrayText)
			Else
				SetTextColor_(hDC, #TextColor)
			EndIf

			iFlags = #DT_SINGLELINE | #DT_VCENTER

			If *dis\itemState & $100								;ODS_NOACCEL: no underlined letters until Alt is used
				iFlags | $100000									;DT_HIDEPREFIX
			EndIf

			rc\left + iCol
			rc\right - tm\tmHeight
			DrawText_(hDC, sLabel, -1, @rc, iFlags | #DT_LEFT)

			If sKey <> ""
				DrawText_(hDC, sKey, -1, @rc, #DT_SINGLELINE | #DT_VCENTER | #DT_RIGHT | #DT_NOPREFIX)
			EndIf

			If *Item\bSub												;[ZC-MenuFont2] the submenu arrow: ours, always shown (Windows' only showed under the mouse)
				MenuArrow(hDC, *dis\rcItem\right - tm\tmHeight / 2 - 2, (*dis\rcItem\top + *dis\rcItem\bottom) / 2, tm\tmHeight / 4 + 1, bGrey)
				ExcludeClipRect_(hDC, *dis\rcItem\left, *dis\rcItem\top, *dis\rcItem\right, *dis\rcItem\bottom)	;Windows draws nothing more on it
			EndIf

			SelectObject_(hDC, hOldFont)
		EndProcedure

		;[ZC-StatusColour] DarkMode::StatusTextColour(): the text of field iField of StatusBar iStatusBar in lColour (BGR, e.g.
		;RGB(255, 80, 80) for an error) until it is set again; -1 = the theme's text colour. Kept in a window property of
		;the bar ("DM_SBText" + field, as SelectionColour does), read by PaintStatusBar(). Only shows in dark mode: in
		;the light look Windows paints the bar itself.
		Procedure StatusTextColour(iStatusBar.i, iField.i, lColour.l = -1)
			Protected hWnd.i

			If IsStatusBar(iStatusBar) = 0 Or iField < 0 Or iField > 31
				ProcedureReturn
			EndIf

			hWnd = StatusBarID(iStatusBar)

			If lColour = -1
				RemoveProp_(hWnd, "DM_SBText" + Str(iField))
			Else
				SetProp_(hWnd, "DM_SBText" + Str(iField), $1000000 | (lColour & $FFFFFF))
			EndIf

			InvalidateRect_(hWnd, 0, #True)
		EndProcedure

		;[ZC-SelColour] DarkMode::SelectionColour(): iGadget -1 (#PB_All) = every ListIcon / Tree; lBack -1 = the
		;theme's selection again. lText -1 = the normal text colour.
		Procedure SelectionColour(iGadget.i, lBack.l = -1, lText.l = -1)
			Protected hWnd.i
			
			If iGadget < 0
				lSelBackAll = lBack
				lSelTextAll = lText
				ProcedureReturn
			EndIf
			
			If IsGadget(iGadget) = 0
				ProcedureReturn
			EndIf
			
			hWnd = GadgetID(iGadget)
			
			If lBack = -1
				SetProp_(hWnd, "DM_SelBack", $2000000)
			Else
				SetProp_(hWnd, "DM_SelBack", $1000000 | (lBack & $FFFFFF))
			EndIf
			
			If lText = -1
				SetProp_(hWnd, "DM_SelText", $2000000)
			Else
				SetProp_(hWnd, "DM_SelText", $1000000 | (lText & $FFFFFF))
			EndIf
			
			InvalidateRect_(hWnd, 0, #True)
		EndProcedure
		
		;[ZC-SelColour] a disabled selected ListIcon row: Windows / the theme ("DarkMode_ItemsView" grey, "Explorer"
		;light blue) paints it over whatever colour is set, and the text on it can't be read. So the row
		;is drawn again by us after Windows has drawn it: filled with lFill, then the icon and each
		;column's text in lText (font and alignment from the list). Replaces the pixel recolouring
		;of the first try, which couldn't get the text back from the grey fill.
		Procedure DrawSelectedRow(hList, hDC, iItem, lFill.l, lText.l)
			Protected rcRow.RECT, rcClient.RECT, rcIcon.RECT, rcCell.RECT, lvi.LV_ITEM, lvc.LV_COLUMN
			Protected hHeader.i, iColumns.i, iCol.i, iFormat.i, hImages.i, iImgWidth.i, iImgHeight.i
			Protected hFont.i, hOldFont.i, hBrush.i, iPad.i, sText.s
			
			rcRow\left = 0   ;LVIR_BOUNDS
			
			If SendMessage_(hList, #DM_LVM_GetItemRect, iItem, @rcRow) = 0
				ProcedureReturn
			EndIf
			
			GetClientRect_(hList, @rcClient)
			rcRow\right = rcClient\right
			
			;from the icon on (left of it may be a check box); without an icon from the text
			rcIcon\left = 1   ;LVIR_ICON
			
			If SendMessage_(hList, #DM_LVM_GetItemRect, iItem, @rcIcon) = 0
				rcIcon\left  = rcRow\left
				rcIcon\right = rcRow\left
			EndIf
			
			If (SendMessage_(hList, #DM_LVM_GetExStyle, 0, 0) & #DM_LVS_EX_CheckBoxes) = 0
				rcRow\left = rcClient\left
			Else
				rcRow\left = rcIcon\left
			EndIf
			
			hBrush = CreateSolidBrush_(lFill)
			FillRect_(hDC, @rcRow, hBrush)
			DeleteObject_(hBrush)
			
			;the icon
			hImages = SendMessage_(hList, #LVM_GETIMAGELIST, #LVSIL_SMALL, 0)
			
			If hImages And rcIcon\right > rcIcon\left
				lvi\mask		= #LVIF_IMAGE
				lvi\iItem		= iItem
				lvi\iSubItem	= 0
				
				If SendMessage_(hList, #LVM_GETITEM, 0, @lvi) And lvi\iImage >= 0
					ImageList_GetIconSize_(hImages, @iImgWidth, @iImgHeight)
					ImageList_Draw_(hImages, lvi\iImage, hDC, rcIcon\left + (rcIcon\right - rcIcon\left - iImgWidth) / 2, rcIcon\top + (rcIcon\bottom - rcIcon\top - iImgHeight) / 2, #ILD_TRANSPARENT)
				EndIf
				
			EndIf
			
			;the text of each column
			hFont		= SendMessage_(hList, #WM_GETFONT, 0, 0)
			hOldFont	= SelectObject_(hDC, hFont)
			SetBkMode_(hDC, #TRANSPARENT)
			SetTextColor_(hDC, lText)
			
			hHeader		= SendMessage_(hList, #DM_LVM_GetHeader, 0, 0)
			iColumns	= 1
			
			If hHeader
				iColumns = SendMessage_(hHeader, #HDM_GETITEMCOUNT, 0, 0)
			EndIf
			
			sText = Space(512)
			
			For iCol = 0 To iColumns - 1
				
				If iCol = 0
					rcCell\left	= 2		;LVIR_LABEL: the first column's text part
					iPad		= 2
				Else
					rcCell\left	= 0		;LVIR_BOUNDS
					iPad		= 6
				EndIf
				
				rcCell\top = iCol
				
				If SendMessage_(hList, #LVM_GETSUBITEMRECT, iItem, @rcCell) = 0
					Continue
				EndIf
				
				lvi\mask		= #LVIF_TEXT
				lvi\iItem		= iItem
				lvi\iSubItem	= iCol
				lvi\pszText		= @sText
				lvi\cchTextMax	= 512
				
				If SendMessage_(hList, #LVM_GETITEMTEXT, iItem, @lvi) <= 0
					Continue
				EndIf
				
				lvc\mask	= #LVCF_FMT
				iFormat		= #DT_LEFT
				
				If SendMessage_(hList, #LVM_GETCOLUMN, iCol, @lvc)
					
					Select lvc\fmt & 3
						Case 1 : iFormat = #DT_RIGHT		;LVCFMT_RIGHT
						Case 2 : iFormat = #DT_CENTER		;LVCFMT_CENTER
					EndSelect
					
				EndIf
				
				rcCell\left		+ iPad
				rcCell\right	- iPad
				DrawText_(hDC, lvi\pszText, -1, @rcCell, iFormat | #DT_SINGLELINE | #DT_VCENTER | #DT_END_ELLIPSIS | #DT_NOPREFIX)
			Next
			
			SelectObject_(hDC, hOldFont)
		EndProcedure
		
		;[ZC-DarkFix14] "always show selection" (ListIcon / Tree): when the gadget hasn't got the focus, or is
		;disabled, Windows draws the selected item almost white (or, with the "Explorer" theme, barely
		;visible); disabled, it wasn't shown at all. Those items get our own colours instead.
		Procedure bOwnSelection(hWnd, lShowAlways.l)
			
			If IsWindowEnabled_(hWnd) = 0
				ProcedureReturn #True
			EndIf
			
			If GetWindowLong_(hWnd, #GWL_STYLE) & lShowAlways And GetFocus_() <> hWnd
				ProcedureReturn #True
			EndIf
			
			ProcedureReturn #False
		EndProcedure
		
		;[ZC-SelColour2] a selected Tree item without focus / disabled: with the item's selection taken away
		;(so the theme doesn't draw its own), the theme draws no background behind the text at all.
		;So the text part is filled with lBack and the text drawn on it in lText, after the item is drawn.
		Procedure DrawSelectedTreeItem(hTree, hDC, hItem, lBack.l, lText.l)
			Protected rcText.RECT, tvi.TV_ITEM, hBrush.i, hOldFont.i, sText.s
			
			PokeI(@rcText, hItem)		;TVM_GETITEMRECT: the item goes in, its rectangle comes out
			
			If SendMessage_(hTree, #TVM_GETITEMRECT, #True, @rcText) = 0		;#True: only the text part
				ProcedureReturn
			EndIf
			
			sText			= Space(512)
			tvi\mask		= #TVIF_TEXT
			tvi\hItem		= hItem
			tvi\pszText		= @sText
			tvi\cchTextMax	= 512
			
			If SendMessage_(hTree, #TVM_GETITEM, 0, @tvi) = 0
				ProcedureReturn
			EndIf
			
			hBrush = CreateSolidBrush_(lBack)
			FillRect_(hDC, @rcText, hBrush)
			DeleteObject_(hBrush)
			
			hOldFont = SelectObject_(hDC, SendMessage_(hTree, #WM_GETFONT, 0, 0))
			SetBkMode_(hDC, #TRANSPARENT)
			SetTextColor_(hDC, lText)
			rcText\left + 2
			DrawText_(hDC, tvi\pszText, -1, @rcText, #DT_LEFT | #DT_SINGLELINE | #DT_VCENTER | #DT_NOPREFIX)
			SelectObject_(hDC, hOldFont)
		EndProcedure
		
		;[ZC-DarkFix14] a Tree item is being drawn: a selected one in our colours when the tree has no focus or is disabled
		Procedure TreeDraw(*cd.NMCUSTOMDRAW, iResult)
			Protected lBack.l, lText.l		;[ZC-SelColour]
			
			Select *cd\dwDrawStage
					
				Case #DM_CDDS_PrePaint
					
					If bOwnSelection(*cd\hdr\hwndFrom, $20) Or bAnySelColour(*cd\hdr\hwndFrom)		;TVS_SHOWSELALWAYS [ZC-SelColour] or the program's own colours
						iResult | #DM_CDRF_NotifyItemDraw
					EndIf
					
				Case #DM_CDDS_ItemPrePaint
					
					;[ZC-SelColour] colours from bSelectionColours() (was #TextColor / #SelectInactive, $A0A0A0 / #SelectColor here)
					;[ZC-SelColour] selected: CDIS_SELECTED, or TVM_GETITEMSTATE / TVIS_SELECTED (a disabled tree doesn't set CDIS_SELECTED)
					If (*cd\uItemState & 1 Or SendMessage_(*cd\hdr\hwndFrom, $1127, *cd\dwItemSpec, 2) & 2) And bSelectionColours(*cd\hdr\hwndFrom, $20, @lBack, @lText)
						*cd\uItemState & ~1		;Windows must not draw its own (light) selection
						PokeL(*cd + SizeOf(NMCUSTOMDRAW),		lText)		;NMTVCUSTOMDRAW\clrText
						PokeL(*cd + SizeOf(NMCUSTOMDRAW) + 4,	lBack)		;\clrTextBk
						iResult | $02		;CDRF_NEWFONT: use the colours we set
						iResult | $10		;[ZC-SelColour2] CDRF_NOTIFYPOSTPAINT: the theme leaves out the background, so it is drawn after
					EndIf
					
				Case $10002		;[ZC-SelColour2] CDDS_ITEMPOSTPAINT: the selected item's text drawn again on our background
					
					If (*cd\uItemState & 1 Or SendMessage_(*cd\hdr\hwndFrom, $1127, *cd\dwItemSpec, 2) & 2) And bSelectionColours(*cd\hdr\hwndFrom, $20, @lBack, @lText)
						DrawSelectedTreeItem(*cd\hdr\hwndFrom, *cd\hdc, *cd\dwItemSpec, lBack, lText)
					EndIf
					
			EndSelect
			
			ProcedureReturn iResult
		EndProcedure
		
		;ListIcon with #PB_ListIcon_GridLines: Windows draws the lines light grey, paint over them
		;[ZC-DarkFix11] a disabled ListIcon row: Windows fills the parts without text (an empty column, the
		;left edge) in its light disabled grey, whatever colour is set. Those light pixels become the
		;list's dark colour; the grey text is darker than that and stays.
		Procedure DarkenDisabledRow(hList, hDC, iItem, lFill.l = #ControlColor)		;[ZC-DarkFix14] lFill: a selected row gets #SelectColor
			Protected rcRow.RECT, rcClient.RECT, bmi.BITMAPINFO, hMemDC.i, hBitmap.i, hOldBitmap.i, *Bits, *Pixel.Long		;[ZC-DarkFix12] rcClient
			Protected iWidth.i, iHeight.i, x.i, y.i, lColour.l
			
			rcRow\left = 0   ;LVIR_BOUNDS
			
			If SendMessage_(hList, #DM_LVM_GetItemRect, iItem, @rcRow) = 0
				ProcedureReturn
			EndIf
			
			;[ZC-DarkFix12] the row's own rectangle ends with the last column; the empty part after it
			;is filled light as well, so the whole width of the list is done
			GetClientRect_(hList, @rcClient)
			rcRow\left  = rcClient\left
			rcRow\right = rcClient\right
			
			iWidth  = rcRow\right - rcRow\left
			iHeight = rcRow\bottom - rcRow\top
			
			If iWidth <= 0 Or iHeight <= 0
				ProcedureReturn
			EndIf
			
			bmi\bmiHeader\biSize     = SizeOf(BITMAPINFOHEADER)
			bmi\bmiHeader\biWidth    = iWidth
			bmi\bmiHeader\biHeight   = -iHeight
			bmi\bmiHeader\biPlanes   = 1
			bmi\bmiHeader\biBitCount = 32
			
			hMemDC  = CreateCompatibleDC_(hDC)
			hBitmap = CreateDIBSection_(hDC, @bmi, #DIB_RGB_COLORS, @*Bits, 0, 0)
			
			If hMemDC And hBitmap
				hOldBitmap = SelectObject_(hMemDC, hBitmap)
				BitBlt_(hMemDC, 0, 0, iWidth, iHeight, hDC, rcRow\left, rcRow\top, #SRCCOPY)
				GdiFlush_()
				*Pixel = *Bits
				
				For y = 0 To iHeight - 1
					
					For x = 0 To iWidth - 1
						lColour = *Pixel\l
						
						If (lColour & $FF) > 200 And ((lColour >> 8) & $FF) > 200 And ((lColour >> 16) & $FF) > 200
							*Pixel\l = (lFill & $FF) << 16 | (lFill & $FF00) | ((lFill >> 16) & $FF)   ;COLORREF (BGR) to DIB (RGB) [ZC-DarkFix14] was #ControlColor
						EndIf
						
						*Pixel + 4
					Next
					
				Next
				
				BitBlt_(hDC, rcRow\left, rcRow\top, iWidth, iHeight, hMemDC, 0, 0, #SRCCOPY)
				SelectObject_(hMemDC, hOldBitmap)
			EndIf
			
			If hBitmap : DeleteObject_(hBitmap) : EndIf
			If hMemDC  : DeleteDC_(hMemDC)      : EndIf
		EndProcedure
		
		;[ZC-DarkFix13] a disabled ListIcon: the empty part below the last row is filled light by Windows.
		;Filled with the list colour again (report view only - in the other views items sit side by side).
		Procedure DarkenDisabledEmpty(hList, hDC)
			Protected rc.RECT, rcLast.RECT, rcHeader.RECT
			Protected hHeader.i, iCount.i, iBottom.i, iBack.i, iBrush.i
			
			If GetWindowLong_(hList, #GWL_STYLE) & 3 <> 1		;LVS_TYPEMASK <> LVS_REPORT
				ProcedureReturn
			EndIf
			
			GetClientRect_(hList, @rc)
			hHeader = SendMessage_(hList, #DM_LVM_GetHeader, 0, 0)
			
			If hHeader And IsWindowVisible_(hHeader)
				GetWindowRect_(hHeader, @rcHeader)
				MapWindowPoints_(0, hList, @rcHeader, 2)
				rc\top = rcHeader\bottom
			EndIf
			
			iCount  = SendMessage_(hList, #DM_LVM_GetItemCount, 0, 0)
			iBottom = rc\top
			
			If iCount > 0
				rcLast\left = 0   ;LVIR_BOUNDS
				
				If SendMessage_(hList, #DM_LVM_GetItemRect, iCount - 1, @rcLast) And rcLast\bottom > iBottom
					iBottom = rcLast\bottom
				EndIf
				
			EndIf
			
			If iBottom >= rc\bottom
				ProcedureReturn
			EndIf
			
			SetRect_(@rcLast, rc\left, iBottom, rc\right, rc\bottom)
			iBack = SendMessage_(hList, #DM_LVM_GetBkColor, 0, 0)   ;the list's own colour, in case the program set one
			
			If (iBack & $FFFFFFFF) = $FFFFFFFF   ;CLR_NONE
				FillRect_(hDC, @rcLast, iBrushControl)
			Else
				iBrush = CreateSolidBrush_(iBack)
				FillRect_(hDC, @rcLast, iBrush)
				DeleteObject_(iBrush)
			EndIf
			
		EndProcedure
		
		;[ZC-DarkFix7] light grid lines drawn by someone else (PureBasic 6.50 draws #PB_ListIcon_GridLines itself)?
		;Looks at the line under the first visible row: much lighter than the row just above it = a grid line.
		Procedure LightGridLines(hList, hDC)
			Protected rcItem.RECT, lLine.l, lRow.l, iLine.i, iRow.i
			
			If SendMessage_(hList, #DM_LVM_GetItemCount, 0, 0) = 0
				ProcedureReturn #False
			EndIf
			
			rcItem\left = 0   ;LVIR_BOUNDS
			
			If SendMessage_(hList, #DM_LVM_GetItemRect, SendMessage_(hList, #DM_LVM_GetTopIndex, 0, 0), @rcItem) = 0
				ProcedureReturn #False
			EndIf
			
			If rcItem\bottom - rcItem\top < 6
				ProcedureReturn #False
			EndIf
			
			lLine = GetPixel_(hDC, rcItem\left + 2, rcItem\bottom - 1)
			lRow  = GetPixel_(hDC, rcItem\left + 2, rcItem\bottom - 3)
			
			If lLine = $FFFFFFFF Or lRow = $FFFFFFFF   ;CLR_INVALID: outside the DC
				ProcedureReturn #False
			EndIf
			
			iLine = (Red(lLine) * 299 + Green(lLine) * 587 + Blue(lLine) * 114) / 1000
			iRow  = (Red(lRow) * 299 + Green(lRow) * 587 + Blue(lRow) * 114) / 1000
			
			ProcedureReturn Bool(iLine > 150 And iLine - iRow > 60)
		EndProcedure
		
		Procedure ListGridLines(hList, hDC)
			Protected rc.RECT, rcItem.RECT, rcLast.RECT, rcHeader.RECT, rcColumn.RECT
			Protected hHeader.i, iTop.i, iCount.i, iHeight.i, iBottom.i, iColumns.i, iScroll.i, i.i, x.i, y.i, iPen.i, iOldPen.i, iBrush.i, iBack.i

			GetClientRect_(hList, @rc)
			hHeader = SendMessage_(hList, #DM_LVM_GetHeader, 0, 0)

			If hHeader And IsWindowVisible_(hHeader)
				GetWindowRect_(hHeader, @rcHeader)
				MapWindowPoints_(0, hList, @rcHeader, 2)
				rc\top = rcHeader\bottom
			EndIf

			;lines only where there are rows. Windows draws its light lines in the empty part below
			;the last row as well, so that part is filled with the list colour.
			iCount  = SendMessage_(hList, #DM_LVM_GetItemCount, 0, 0)
			iBottom = rc\top
			
			If iCount > 0
				rcLast\left = 0   ;LVIR_BOUNDS
				SendMessage_(hList, #DM_LVM_GetItemRect, iCount - 1, @rcLast)
				
				If rcLast\bottom > iBottom
					iBottom = rcLast\bottom
				EndIf
				
			EndIf
			
			If iBottom < rc\bottom
				SetRect_(@rcLast, rc\left, iBottom, rc\right, rc\bottom)
				iBack = SendMessage_(hList, #DM_LVM_GetBkColor, 0, 0)   ;the list's own colour, in case the program set one
				
				If (iBack & $FFFFFFFF) = $FFFFFFFF   ;CLR_NONE
					FillRect_(hDC, @rcLast, iBrushControl)
				Else
					iBrush = CreateSolidBrush_(iBack)
					FillRect_(hDC, @rcLast, iBrush)
					DeleteObject_(iBrush)
				EndIf
				
			Else
				iBottom = rc\bottom
			EndIf
			
			If iBottom <= rc\top
				ProcedureReturn
			EndIf

			iPen    = iPenBorder	;[ZC-SpeedPen] made once in Enable() (was CreatePen_ on every paint)
			iOldPen = SelectObject_(hDC, iPen)

			;rows: one line under each row
			iTop = SendMessage_(hList, #DM_LVM_GetTopIndex, 0, 0)
			rcItem\left = 0   ;LVIR_BOUNDS
			SendMessage_(hList, #DM_LVM_GetItemRect, iTop, @rcItem)
			iHeight = rcItem\bottom - rcItem\top

			If iHeight > 0
				y = rcItem\bottom - 1

				While y < iBottom
					MoveToEx_(hDC, rc\left, y, 0)
					LineTo_(hDC, rc\right, y)
					y + iHeight
				Wend

			EndIf

			;[ZC-HeaderLine2] the top edge, just under the header: the classic list left a light line there (any
			;gap down to the first row gets the list colour), so a dark line goes along it like the rows below
			If hHeader And IsWindowVisible_(hHeader)

				If iHeight > 0 And rcItem\top > rc\top
					SetRect_(@rcLast, rc\left, rc\top, rc\right, rcItem\top)
					FillRect_(hDC, @rcLast, iBrushControl)
				EndIf

				MoveToEx_(hDC, rc\left, rc\top, 0)
				LineTo_(hDC, rc\right, rc\top)
			EndIf

			;columns: a line at the right edge of each one, down to the last row
			If hHeader
				iColumns = SendMessage_(hHeader, #DM_HDM_GetItemCount, 0, 0)
				iScroll  = GetScrollPos_(hList, #SB_HORZ)
				
				For i = 0 To iColumns - 1
					SendMessage_(hHeader, #DM_HDM_GetItemRect, i, @rcColumn)
					x = rcColumn\right - 1 - iScroll
					MoveToEx_(hDC, x, rc\top, 0)
					LineTo_(hDC, x, iBottom)
				Next
				
			EndIf
			
			SelectObject_(hDC, iOldPen)
			;[ZC-SpeedPen] the shared pen is kept (was DeleteObject_(iPen))
		EndProcedure
		
		;the drop-down calendar of a DateGadget is made new every time it opens
		Procedure DateDropDown(hDate)
			Protected hCal.i
			
			hCal = SendMessage_(hDate, #DM_DTM_GetMonthCal, 0, 0)
			
			;it keeps its normal Windows look and is recoloured like the date field (see PaintRemap)
			If hCal
				Subclass(hCal)
				SetProp_(hCal, iAtomKind, #Kind_Remap)   ;[ZC-SpeedProp] atom (was the name)
				GreyFontNow(hCal)
				InvalidateRect_(hCal, 0, #True)
			EndIf
		EndProcedure
		
		;- ----- MessageRequester and other simple system dialogs -----
		
		Procedure SimpleDialogChild(hWnd, *Simple.Integer)
			
			Select ClassOf(hWnd)
				Case "Static", "Button", "Edit"		;[ZC-DarkFix2] Edit added: InputRequester is Static + Edit + Button
				Default
					*Simple\i = #False
			EndSelect
			
			ProcedureReturn #True
		EndProcedure
		
		;only dialogs made of Static and Button controls (MessageRequester) are themed,
		;not the Open/Save dialogs, which contain Explorer parts that stay light
		Procedure IsSimpleDialog(hWnd)
			Protected iSimple.i = #True
			
			;[ZC-ColorDlg] the Colour dialog (ColorRequester) is made of Static, Button and Edit controls too, but it
			;paints its colour boxes and the colour wheel on those Statics itself: themed, they came out blank.
			;So it stays light.
			If GetDlgItem_(hWnd, #DM_ColorBox1) And GetDlgItem_(hWnd, #DM_ColorCustom1)
				ProcedureReturn #False
			EndIf
			
			EnumChildWindows_(hWnd, @SimpleDialogChild(), @iSimple)
			ProcedureReturn iSimple
		EndProcedure
		
		;the Font dialog (FontRequester) is themed as well: Static, Button, ComboBox and Edit controls,
		;and a link ("Show more fonts")
		Procedure IsFontDialog(hWnd)
			Protected hFont.i = GetDlgItem_(hWnd, #DM_FontNameCombo)
			
			ProcedureReturn Bool(hFont And ClassOf(hFont) = "ComboBox" And GetDlgItem_(hWnd, #DM_FontSizeCombo))
		EndProcedure
		
		;its three lists are always open and the dialog draws their items itself, in light colours
		;(each font name in its own font). They are recoloured like the DateGadget, see PaintRemap()
		Procedure FontDialogLists(hWnd)
			Protected iId.i, hCombo.i, hList.i, cbi.DM_COMBOBOXINFO
			
			For iId = #DM_FontNameCombo To #DM_FontSizeCombo
				hCombo = GetDlgItem_(hWnd, iId)
				
				If hCombo
					hList = FindWindowEx_(hCombo, 0, "ComboLBox", 0)
					
					If hList And GetWindowLong_(hList, #GWL_STYLE) & (#LBS_OWNERDRAWFIXED | #LBS_OWNERDRAWVARIABLE)
						SetProp_(hList, iAtomKind, #Kind_Remap)   ;[ZC-SpeedProp] atom (was the name)
						InvalidateRect_(hList, 0, #True)
					EndIf
					
				EndIf
				
			Next
			
			;Colour and Script: their items are drawn dark in FontDialogDrawItem(). Their drop-down
			;lists are separate windows, not children of the dialog, so they are themed here
			;(dark scrollbar, dark background through WM_CTLCOLORLISTBOX)
			For iId = #DM_FontColourCombo To #DM_FontScriptCombo
				hCombo = GetDlgItem_(hWnd, iId)
				
				If hCombo
					cbi\lSize = SizeOf(DM_COMBOBOXINFO)
					
					If SendMessage_(hCombo, #DM_CB_GetComboBoxInfo, 0, @cbi) And cbi\hwndList
						Subclass(cbi\hwndList)
						ApplyTheme(cbi\hwndList)
					EndIf
					
				EndIf
				
			Next
		EndProcedure
		
		;the Colour and Script drop-downs: the dialog draws their items in light colours,
		;so they are drawn here instead (Colour: a swatch of the colour and its name)
		Procedure FontDialogDrawItem(*dis.DRAWITEMSTRUCT)
			Protected rc.RECT, rcSwatch.RECT, sText.s, iLen.i, iBrush.i, lBack.l, lText.l, iHeight.i
			
			CopyMemory(@*dis\rcItem, @rc, SizeOf(RECT))
			
			If *dis\itemState & #ODS_SELECTED
				lBack = GetSysColor_(#COLOR_HIGHLIGHT)
				lText = GetSysColor_(#COLOR_HIGHLIGHTTEXT)
			Else
				lBack = #ControlColor
				
				If *dis\itemState & #ODS_DISABLED
					lText = #GrayText
				Else
					lText = #TextColor
				EndIf
				
			EndIf
			
			iBrush = CreateSolidBrush_(lBack)
			FillRect_(*dis\hDC, @rc, iBrush)
			DeleteObject_(iBrush)
			
			If *dis\itemID = -1
				ProcedureReturn
			EndIf
			
			If *dis\CtlID = #DM_FontColourCombo
				iHeight          = rc\bottom - rc\top
				rcSwatch\left   = rc\left + 2
				rcSwatch\top    = rc\top + 2
				rcSwatch\right  = rcSwatch\left + (iHeight - 4) * 2
				rcSwatch\bottom = rc\bottom - 2
				
				iBrush = CreateSolidBrush_(*dis\itemData & $FFFFFF)
				FillRect_(*dis\hDC, @rcSwatch, iBrush)
				DeleteObject_(iBrush)
				FrameRect_(*dis\hDC, @rcSwatch, iBrushBorder)
				
				rc\left = rcSwatch\right + 4
			Else
				rc\left + 2
			EndIf
			
			iLen = SendMessage_(*dis\hwndItem, #CB_GETLBTEXTLEN, *dis\itemID, 0)
			
			If iLen > 0
				sText = Space(iLen + 1)
				SendMessage_(*dis\hwndItem, #CB_GETLBTEXT, *dis\itemID, @sText)
				sText = PeekS(@sText)
				SetBkMode_(*dis\hDC, #TRANSPARENT)
				SetTextColor_(*dis\hDC, lText)
				DrawText_(*dis\hDC, @sText, -1, @rc, #DT_SINGLELINE | #DT_VCENTER | #DT_NOPREFIX)
			EndIf
			
		EndProcedure
		
		;where the dialog draws its sample text
		Procedure FontSampleRect(hWnd, *rc.RECT)
			Protected hSample.i = GetDlgItem_(hWnd, #DM_FontSample)
			
			If hSample
				GetWindowRect_(hSample, *rc)
				MapWindowPoints_(0, hWnd, *rc, 2)
			EndIf
			
			ProcedureReturn hSample
		EndProcedure
		
		;the sample text. The dialog draws it in its own WM_PAINT, in black (or the chosen colour).
		;That WM_PAINT is replaced by a dark one, so the sample is drawn here: in the font chosen
		;so far, in the chosen colour, with black made #TextColor so it can be read.
		Procedure PaintFontSample(hWnd, hDC)
			Protected lf.LOGFONT, rc.RECT, sText.s, hSample.i, hColour.i, iFont.i, iOldFont.i, iItem.i, lColour.l
			
			hSample = FontSampleRect(hWnd, @rc)
			
			If hSample = 0
				ProcedureReturn
			EndIf
			
			sText = Space(GetWindowTextLength_(hSample) + 1)
			GetWindowText_(hSample, @sText, Len(sText))
			sText = PeekS(@sText)
			
			If sText = ""
				sText = "AaBbYyZz"
			EndIf
			
			lColour = #TextColor
			hColour = GetDlgItem_(hWnd, #DM_FontColourCombo)
			
			If hColour And IsWindowVisible_(hColour)
				iItem = SendMessage_(hColour, #CB_GETCURSEL, 0, 0)
				
				If iItem >= 0
					lColour = SendMessage_(hColour, #CB_GETITEMDATA, iItem, 0) & $FFFFFF
					
					If lColour = 0
						lColour = #TextColor
					EndIf
					
				EndIf
				
			EndIf
			
			SendMessage_(hWnd, #DM_ChooseFontGetLogFont, 0, @lf)
			iFont    = CreateFontIndirect_(@lf)
			iOldFont = SelectObject_(hDC, iFont)
			SetBkMode_(hDC, #TRANSPARENT)
			SetTextColor_(hDC, lColour)
			DrawText_(hDC, @sText, -1, @rc, #DT_CENTER | #DT_VCENTER | #DT_SINGLELINE | #DT_NOPREFIX)
			SelectObject_(hDC, iOldFont)
			DeleteObject_(iFont)
		EndProcedure
		
		;- ----- Panel pages -----
		
		Global hPageNotify.i		;[ZC-PageNotify2] the Panel page whose WM_NOTIFY PageProc() hands to SubclassProc() (-page: being handled)
		
		Procedure PageProc(hWnd, uMsg, wParam, lParam)
			Protected iOld.i, iResult.i, rc.RECT
			Protected *wp.WINDOWPOS		;[ZC-TabPaint2]
			
			iOld = GetProp_(hWnd, "DM_PageOld")
			
			If iLightCount And uMsg <> #WM_NCDESTROY And bLightHere(hWnd)	;[ZC-LiveSwitch] light: straight on
				ProcedureReturn CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
			EndIf
			
			Select uMsg
					
				Case #WM_CTLCOLORSTATIC, #WM_CTLCOLORBTN, #WM_CTLCOLOREDIT, #WM_CTLCOLORLISTBOX
					ProcedureReturn CtlColor(iOld, hWnd, uMsg, wParam, lParam, Bool(GetProp_(lParam, "DM_OwnColour") = 0))	;[ZC-LogSame] (was #True) a control marked "DM_OwnColour" keeps the colours its program gave it

				Case #WM_CTLCOLORSCROLLBAR		;[ZC-Classic3] ScrollBarGadget on a Panel page, XP theme off: a dark track

					If bClassic(lParam)
						ProcedureReturn iBrushControl
					EndIf

				Case #WM_HSCROLL, #WM_VSCROLL		;[ZC-Classic4e] a ScrollBarGadget on a Panel page: its parent is this page,
													;so paint the bar dark again here, as SubclassProc() does for a window

					If lParam And GetProp_(lParam, iAtomKind) = #Kind_Scroll And bClassic(lParam)
						iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
						PaintScrollClassic(lParam)
						PostMessage_(lParam, #DM_ScrollRepaint, 0, 0)
						ProcedureReturn iResult
					EndIf

				Case #WM_ERASEBKGND
					GetClientRect_(hWnd, @rc)
					FillRect_(wParam, @rc, iBrushBack)
					ProcedureReturn 1
					
				Case #WM_WINDOWPOSCHANGING		;[ZC-TabPaint3] about to be shown while hidden: remember it
					*wp = lParam
					
					If *wp\flags & #SWP_SHOWWINDOW And IsWindowVisible_(hWnd) = 0
						SetProp_(hWnd, "DM_Showing", 1)
					EndIf
					
				Case #WM_WINDOWPOSCHANGED		;[ZC-TabPaint2] the page has just been shown (tab switched): its gadgets
												;could stay blank until the mouse went over them, so all painted again
												;[ZC-TabPaint3] only when it really went from hidden to shown: PureBasic
												;also "shows" a page that is already visible while laying it out, and
												;painting it all again then started an endless repaint (flicker, hang)
					iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
					
					If GetProp_(hWnd, "DM_Showing")
						RemoveProp_(hWnd, "DM_Showing")
						RedrawWindow_(hWnd, 0, 0, #RDW_INVALIDATE | #RDW_ERASE | #RDW_ALLCHILDREN)
					EndIf
					
					ProcedureReturn iResult
					
				Case #WM_NOTIFY		;[ZC-PageNotify] gadgets on a Panel page send their WM_NOTIFY (custom draw of ListIcon, Tree,
									;toolbar, date drop-down...) to the page: handled as on a window. PureBasic's own page
									;procedure (under this one) answers custom draw itself and doesn't pass it down to the
									;SubclassProc() under it, so e.g. a disabled ListIcon on a Panel tab stayed light.
									;[ZC-PageNotify2] always handed to SubclassProc() now, which calls PureBasic's procedure
									;from there (was: only when the page had no SubclassProc())
					
					If hPageNotify = 0
						hPageNotify	= hWnd
						iResult		= SubclassProc(hWnd, uMsg, wParam, lParam)
						hPageNotify	= 0
						ProcedureReturn iResult
					EndIf
					
				Case #WM_NCDESTROY
					iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
					RemoveProp_(hWnd, "DM_PageOld")
					RemoveProp_(hWnd, "DM_Showing")		;[ZC-TabPaint3]
					ProcedureReturn iResult
					
			EndSelect
			
			ProcedureReturn CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
		EndProcedure
		
		Procedure SubclassPage(hWnd)
			
			If GetProp_(hWnd, "DM_PageOld") = 0
				SetProp_(hWnd, "DM_PageOld", SetWindowLongPtr_(hWnd, #GWLP_WNDPROC, @PageProc()))
				RedrawWindow_(hWnd, 0, 0, #RDW_ERASE | #RDW_INVALIDATE | #RDW_ALLCHILDREN)
			EndIf
		EndProcedure
		
		;- ----- ListIcon grid lines -----
		
		;PureBasic paints a ListIcon without passing WM_PAINT down, so this goes on top of PureBasic's subclass
		Procedure ListProc(hWnd, uMsg, wParam, lParam)
			Protected iOld.i, iResult.i, hDC.i
			
			iOld = GetProp_(hWnd, "DM_ListOld")
			
			If iLightCount And uMsg <> #WM_NCDESTROY And bLightHere(hWnd)	;[ZC-LiveSwitch] light: straight on
				ProcedureReturn CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
			EndIf
			
			Select uMsg
					
				Case #WM_PAINT
					
					;[ZC-DarkFix2] disabled: Windows paints it light, so it is recoloured like the DateGadget
					;[ZC-DarkFix9] a disabled list is no longer recoloured as a picture (something dark in it made the
					;text scaling fail): it keeps its dark background, the text colour is set at NM_CUSTOMDRAW
					iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
					
					If GetProp_(hWnd, "DM_Grid") Or SendMessage_(hWnd, #DM_LVM_GetExStyle, 0, 0) & #DM_LVS_EX_GridLines   ;[ZC-GridLines] DM_Grid
						hDC = GetDC_(hWnd)
						ListGridLines(hWnd, hDC)
						ReleaseDC_(hWnd, hDC)
					EndIf
					
					ProcedureReturn iResult
					
				Case #WM_NCDESTROY
					iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
					RemoveProp_(hWnd, "DM_ListOld")
					ProcedureReturn iResult
					
			EndSelect
			
			ProcedureReturn CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
		EndProcedure
		
		Procedure SubclassList(hWnd)
			
			;[ZC-GridLines] a list that already has Windows' light grid lines (made before Enable()):
			;take them away and draw our own instead (order matters: the message clears "DM_Grid")
			If IsWindow_(hWnd) And SendMessage_(hWnd, #DM_LVM_GetExStyle, 0, 0) & #DM_LVS_EX_GridLines
				SendMessage_(hWnd, #DM_LVM_SetExStyle, #DM_LVS_EX_GridLines, 0)
				SetProp_(hWnd, "DM_Grid", 1)
			EndIf
			;[ZC-GridLines] end
			
			If IsWindow_(hWnd) And GetProp_(hWnd, "DM_ListOld") = 0
				SetProp_(hWnd, "DM_ListOld", SetWindowLongPtr_(hWnd, #GWLP_WNDPROC, @ListProc()))
				InvalidateRect_(hWnd, 0, #True)
			EndIf
		EndProcedure
		
		;- ----- Sweeping up windows the hook missed -----
		
		;PureBasic makes some inner windows away from their final parent and moves them later
		;(Panel pages and the gadgets on them), so the hook can't tell they belong to a PureBasic window.
		;These are themed when the window is first shown and when a Panel tab changes.
		Procedure AdoptChild(hWnd, lParam)
			
			If GetProp_(hWnd, iAtomOld) = 0   ;[ZC-SpeedProp] atom (was the name)
				Subclass(hWnd)
				ApplyTheme(hWnd)
				InvalidateRect_(hWnd, 0, #True)
			EndIf
			
			ProcedureReturn #True
		EndProcedure
		
		Procedure AdoptTree(hWnd)
			EnumChildWindows_(hWnd, @AdoptChild(), 0)
		EndProcedure
		
		;a system dialog the program opened: themed if it is a simple one (MessageRequester) or the
		;Font dialog. Called at WM_INITDIALOG, and again at WM_SHOWWINDOW in case that was missed.
		Procedure ThemeDialog(hWnd)
			Protected bFont.i
			
			If GetProp_(hWnd, "DM_Dialog") = 0 Or GetProp_(hWnd, "DM_Root")
				ProcedureReturn
			EndIf
			
			bFont = IsFontDialog(hWnd)
			
			If bFont Or IsSimpleDialog(hWnd)
				SetProp_(hWnd, "DM_Root", 1)
				SetProp_(hWnd, iAtomKind, #Kind_Back)   ;[ZC-SpeedProp] atom (was the name)
				DarkTitle(hWnd)
				AdoptTree(hWnd)
				
				If bFont
					SetProp_(hWnd, "DM_FontDlg", 1)
					FontDialogLists(hWnd)
				EndIf
				
				RedrawWindow_(hWnd, 0, 0, #RDW_ERASE | #RDW_INVALIDATE | #RDW_FRAME | #RDW_ALLCHILDREN)
			EndIf
			
		EndProcedure
		
		;- ----- [ZC-SplitLine] splitters: drag a line, resize once -----
		;With SplitterLine(#True), dragging a SplitterGadget only moves a grey line, and the window is
		;locked meanwhile (nothing repaints). When the button is let go, the press, one move to the new
		;place and the release are handed to the splitter itself, so PureBasic resizes both sides once
		;and sends its usual event - the program doesn't notice a difference. Off (the default) or
		;#False: PureBasic resizes both sides on every mouse move, as before. A splitter the program
		;marked "DM_NoDragPaint" (it does its own drag, like the IDE's Tools panel) is left alone.

		Global bSplitLine.i					;switched on by SplitterLine()
		Global hSplitDrag.i					;the splitter being dragged (0 = none)
		Global bSplitVert.i					;#True: side by side (the line is vertical)
		Global iSplitStart.i				;separator position when the drag started (pixels, in the splitter)
		Global iSplitPos.i					;separator position now
		Global iSplitSize.i					;separator thickness
		Global iSplitGrab.i					;where on the separator it was taken
		Global iSplitDownX.i, iSplitDownY.i	;where the button went down (handed on at the end)
		Global hSplitLine.i					;the line window
		Global iSplitBrush.i				;its colour
		Global bSplitReplay.i				;#True while the drag is handed to the splitter
		Global sSplitClass.s = "DM_SplitLine"

		Procedure SplitLineProc(hWnd, uMsg, wParam, lParam)   ;a plain window, filled with its class brush
			ProcedureReturn DefWindowProc_(hWnd, uMsg, wParam, lParam)
		EndProcedure

		;where the separator is: the gap between the splitter's two gadgets
		Procedure SplitGap(hWnd)
			Protected hA.i, hB.i, rcA.RECT, rcB.RECT, rcT.RECT

			hA = GetWindow_(hWnd, #GW_CHILD)

			If hA
				hB = GetWindow_(hA, #GW_HWNDNEXT)
			EndIf

			If hA = 0 Or hB = 0
				ProcedureReturn #False
			EndIf

			GetWindowRect_(hA, @rcA) : MapWindowPoints_(0, hWnd, @rcA, 2)
			GetWindowRect_(hB, @rcB) : MapWindowPoints_(0, hWnd, @rcB, 2)

			If rcB\left >= rcA\right Or rcA\left >= rcB\right		;side by side

				If rcA\left > rcB\left		;A is the one on the left
					rcT = rcA : rcA = rcB : rcB = rcT
				EndIf

				bSplitVert  = #True
				iSplitStart = rcA\right
				iSplitSize  = rcB\left - rcA\right
			Else

				If rcA\top > rcB\top		;A is the one on top
					rcT = rcA : rcA = rcB : rcB = rcT
				EndIf

				bSplitVert  = #False
				iSplitStart = rcA\bottom
				iSplitSize  = rcB\top - rcA\bottom
			EndIf

			If iSplitSize < 2
				iSplitSize = 2
			EndIf

			ProcedureReturn #True
		EndProcedure

		;put the line where the separator would be now
		Procedure SplitLineShow()
			Protected rc.RECT

			GetWindowRect_(hSplitDrag, @rc)

			If bSplitVert
				SetWindowPos_(hSplitLine, #HWND_TOPMOST, rc\left + iSplitPos, rc\top, iSplitSize, rc\bottom - rc\top, #SWP_NOACTIVATE | #SWP_SHOWWINDOW)
			Else
				SetWindowPos_(hSplitLine, #HWND_TOPMOST, rc\left, rc\top + iSplitPos, rc\right - rc\left, iSplitSize, #SWP_NOACTIVATE | #SWP_SHOWWINDOW)
			EndIf

		EndProcedure

		;line away, window unlocked
		Procedure SplitLineEnd()

			If hSplitLine
				ShowWindow_(hSplitLine, #SW_HIDE)
			EndIf

			LockWindowUpdate_(0)
			hSplitDrag = 0
		EndProcedure

		;the mouse messages of a splitter with the line drag on. -1: not handled here
		Procedure SplitLineMessage(hWnd, iOld, uMsg, wParam, lParam)
			Protected wc.WNDCLASS, rc.RECT, iMouse.i, iPos.i, iMax.i, iX.i, iY.i, bWasPaused.i

			Select uMsg

				Case #WM_LBUTTONDOWN

					If SplitGap(hWnd) = #False
						ProcedureReturn -1
					EndIf

					If hSplitLine = 0		;made once, kept light of the theme (it is just a grey bar)
						iSplitBrush      = CreateSolidBrush_(RGB(128, 128, 128))
						wc\lpfnWndProc   = @SplitLineProc()
						wc\hInstance     = GetModuleHandle_(0)
						wc\hbrBackground = iSplitBrush
						wc\lpszClassName = @sSplitClass
						RegisterClass_(@wc)

						bWasPaused = bPaused
						bPaused    = #True
						hSplitLine = CreateWindowEx_(#WS_EX_TOOLWINDOW | #WS_EX_NOACTIVATE | #WS_EX_TOPMOST, sSplitClass, "", #WS_POPUP, 0, 0, 1, 1, GetAncestor_(hWnd, #GA_ROOT), 0, GetModuleHandle_(0), 0)
						bPaused    = bWasPaused
					EndIf

					hSplitDrag  = hWnd
					iSplitDownX = PeekW(@lParam)
					iSplitDownY = PeekW(@lParam + 2)
					iSplitPos   = iSplitStart

					If bSplitVert
						iSplitGrab = iSplitDownX - iSplitStart
					Else
						iSplitGrab = iSplitDownY - iSplitStart
					EndIf

					SetCapture_(hWnd)
					UpdateWindow_(GetAncestor_(hWnd, #GA_ROOT))		;finish any waiting paint first
					LockWindowUpdate_(GetAncestor_(hWnd, #GA_ROOT))	;no painting while dragging
					SplitLineShow()
					ProcedureReturn 0

				Case #WM_MOUSEMOVE

					If hSplitDrag = hWnd
						GetClientRect_(hWnd, @rc)

						If bSplitVert
							iMouse = PeekW(@lParam)
							iMax   = rc\right - iSplitSize
						Else
							iMouse = PeekW(@lParam + 2)
							iMax   = rc\bottom - iSplitSize
						EndIf

						iPos = iMouse - iSplitGrab

						If iPos > iMax : iPos = iMax : EndIf
						If iPos < 0    : iPos = 0    : EndIf

						If iPos <> iSplitPos
							iSplitPos = iPos
							SplitLineShow()
						EndIf

						ProcedureReturn 0
					EndIf

				Case #WM_LBUTTONUP

					If hSplitDrag = hWnd
						SplitLineEnd()		;first, so WM_CAPTURECHANGED is not a cancel
						ReleaseCapture_()

						;hand the drag to the splitter: press where it started, one move, release.
						;PureBasic keeps its own minimum sizes and sends its usual event.
						iX = iSplitDownX
						iY = iSplitDownY

						If bSplitVert
							iX + iSplitPos - iSplitStart
						Else
							iY + iSplitPos - iSplitStart
						EndIf

						bSplitReplay = #True
						CallWindowProc_(iOld, hWnd, #WM_LBUTTONDOWN, #MK_LBUTTON, (iSplitDownX & $FFFF) | ((iSplitDownY & $FFFF) << 16))
						CallWindowProc_(iOld, hWnd, #WM_MOUSEMOVE,   #MK_LBUTTON, (iX & $FFFF) | ((iY & $FFFF) << 16))
						CallWindowProc_(iOld, hWnd, #WM_LBUTTONUP,   0,           (iX & $FFFF) | ((iY & $FFFF) << 16))
						bSplitReplay = #False
						;[ZC-SplitPaint] both sides painted again: after the drag they could stay blank
						RedrawWindow_(hWnd, 0, 0, #RDW_INVALIDATE | #RDW_ERASE | #RDW_ALLCHILDREN | #RDW_FRAME)
						ProcedureReturn 0
					EndIf

				Case #WM_CAPTURECHANGED

					If hSplitDrag = hWnd		;cut off (Alt+Tab...): nothing changes
						SplitLineEnd()
					EndIf

			EndSelect

			ProcedureReturn -1
		EndProcedure

		Procedure SplitterLine(bOn.i = #True)
			bSplitLine = bOn
		EndProcedure
		;[ZC-SplitLine] end

		;- ----- The subclass every themed window gets -----

		Procedure SubclassProc(hWnd, uMsg, wParam, lParam)
			Protected iOld.i, iResult.i, iKind.i, rc.RECT, tme.TRACKMOUSEEVENT, *nm.NMHDR, ps.PAINTSTRUCT, *cf.CHARFORMAT
			Protected *dis.DRAWITEMSTRUCT   ;[ZC-ItemRemap] owner-drawn menu items and ComboBoxEx list items
			Protected *cd.NMCUSTOMDRAW   ;[ZC-GridLines] ListIcon custom draw, see #DM_NM_CustomDraw below
			Protected bSelected.i		;[ZC-DarkFix14] the list row being drawn is selected
			Protected lSelBack.l, lSelText.l		;[ZC-SelColour] its colours

			iOld  = GetProp_(hWnd, iAtomOld)   ;[ZC-SpeedProp] atom (was the name)
			iKind = GetProp_(hWnd, iAtomKind)   ;[ZC-SpeedProp] atom (was the name)

			;[ZC-LiveSwitch] a window SetDark() has made light: PureBasic / Windows do everything (not the clean-up)
			If iLightCount And uMsg <> #WM_NCDESTROY And bLightHere(hWnd)
				ProcedureReturn CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
			EndIf

			;[ZC-LiveSwitch] a light window closing: one less to look out for
			If iLightCount And uMsg = #WM_NCDESTROY And GetProp_(hWnd, iAtomLight)

				If GetProp_(hWnd, "DM_Root")
					iLightCount - 1
				EndIf

				RemoveProp_(hWnd, iAtomLight)
			EndIf

			;[ZC-ListBoxSel] a ListBox draws its selection on a paint and also straight away when it changes (a click, a key,
			;the focus): each time, the selected rows are drawn again over Windows' white ones
			If iClassId(hWnd) = #Cls_ListBox

				Select uMsg
					Case #WM_PAINT, #WM_LBUTTONDOWN, #WM_LBUTTONUP, #WM_LBUTTONDBLCLK, #WM_KEYDOWN, #WM_SETFOCUS, #WM_KILLFOCUS, #WM_ENABLE,
					     #WM_VSCROLL, #WM_MOUSEWHEEL, #LB_SETCURSEL, #LB_SETSEL, #LB_SELITEMRANGE, #LB_SELITEMRANGEEX
						iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
						ListBoxSelPaint(hWnd)
						ProcedureReturn iResult

					Case #WM_MOUSEMOVE		;dragging the selection along

						If wParam & #MK_LBUTTON
							iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
							ListBoxSelPaint(hWnd)
							ProcedureReturn iResult
						EndIf

				EndSelect

			EndIf
			
			;[ZC-ComboHead5] an image ComboBox whose window first painted while inactive (opened behind another
			;window, e.g. under the debugger) was left without frame, arrow or head until the window was activated -
			;without DarkMode it was fine. A themed combo paints through Windows' buffered animations; the one-off
			;timer set in ComboExList() stops any left on the inner combo and repaints the whole combo at once.
			If uMsg = #WM_TIMER And wParam = #DM_ComboTimer And iClassId(hWnd) = #Cls_ComboEx
				KillTimer_(hWnd, #DM_ComboTimer)
				iResult = SendMessage_(hWnd, #WM_USER + 6, 0, 0)		;CBEM_GETCOMBOCONTROL: the inner combo

				If iResult And fnStopAnimations
					fnStopAnimations(iResult)
				EndIf

				RedrawWindow_(hWnd, 0, 0, #RDW_INVALIDATE | #RDW_ERASE | #RDW_FRAME | #RDW_ALLCHILDREN | #RDW_UPDATENOW)
				ProcedureReturn 0
			EndIf

			;[ZC-Classic6] a classic TrackBar draws a dotted focus rectangle round the whole control, which comes out
			;as a white box on dark. It is told to hide it (and answers so when it asks); the thumb is drawn a little
			;lighter instead while the TrackBar has the focus, see TrackBarThumbClassic().
			If iClassId(hWnd) = #Cls_Trackbar

				If uMsg = #DM_WM_QueryUIState And bClassic(hWnd)
					ProcedureReturn CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam) | #DM_UISF_HideFocus
				EndIf

				If (uMsg = #WM_SETFOCUS Or uMsg = #WM_UPDATEUISTATE) And bClassic(hWnd)
					iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
					CallWindowProc_(iOld, hWnd, #WM_UPDATEUISTATE, $00010001, 0)		;UIS_SET, UISF_HIDEFOCUS
					InvalidateRect_(hWnd, 0, #True)
					ProcedureReturn iResult
				EndIf

			EndIf

			;[ZC-Classic4] a classic ScrollBarGadget draws its arrows and thumb straight onto the screen whenever it
			;changes (a click, a drag, a new position from the program): Windows first, then they are painted dark again
			If iKind = #Kind_Scroll

				;[ZC-Classic5] DarkMode's own thumb drag is under way: the mouse is ours until it is let go
				If GetProp_(hWnd, "DM_Drag")

					Select uMsg
						Case #WM_MOUSEMOVE
							ScrollDragTo(hWnd, iScrollAlong(hWnd, lParam))
							ProcedureReturn 0
						Case #WM_LBUTTONUP
							ReleaseCapture_()		;sends WM_CAPTURECHANGED, which ends the drag
							ScrollDragEnd(hWnd)
							ProcedureReturn 0
						Case #WM_CAPTURECHANGED
							ScrollDragEnd(hWnd)
							ProcedureReturn 0
					EndSelect

				EndIf

				;[ZC-Classic7] an arrow or the track is held down by DarkMode's own click handling
				If GetProp_(hWnd, "DM_Hold")

					Select uMsg
						Case #WM_MOUSEMOVE		;on or off the part: pressed look follows the mouse
							PaintScrollClassic(hWnd)
							ProcedureReturn 0
						Case #WM_TIMER

							If wParam = #DM_ScrollTimer
								ScrollHoldTick(hWnd)
								ProcedureReturn 0
							EndIf

						Case #WM_LBUTTONUP
							ReleaseCapture_()		;sends WM_CAPTURECHANGED, which ends it
							ScrollHoldEnd(hWnd)
							ProcedureReturn 0
						Case #WM_CAPTURECHANGED
							ScrollHoldEnd(hWnd)
							ProcedureReturn 0
					EndSelect

				EndIf

				;[ZC-Classic5] the mouse goes down on the thumb: the drag is done here, not by Windows
				;[ZC-Classic7] and on an arrow or the track as well: Windows' click loop is not used at all
				If (uMsg = #WM_LBUTTONDOWN Or uMsg = #WM_LBUTTONDBLCLK) And bClassic(hWnd) And IsWindowEnabled_(hWnd)		;[ZC-Classic7] + double click

					If GetWindowLong_(hWnd, #GWL_STYLE) & #WS_TABSTOP		;[ZC-Classic7] a click gives it the focus, as Windows would
						SetFocus_(hWnd)
					EndIf

					iResult = iScrollThumbHit(hWnd, iScrollAlong(hWnd, lParam))

					If iResult
						SetProp_(hWnd, "DM_Drag", iResult)
						SetCapture_(hWnd)
						PaintScrollClassic(hWnd)
						ProcedureReturn 0
					EndIf

					iResult = iScrollPart(hWnd, iScrollAlong(hWnd, lParam))		;[ZC-Classic7]

					If iResult >= 1 And iResult <= 4
						ScrollHoldStart(hWnd, iResult)
						ProcedureReturn 0
					EndIf

				EndIf

				Select uMsg
					Case #DM_ScrollRepaint		;[ZC-Classic4d] posted below, after the parent has set the new position

						If bClassic(hWnd)
							PaintScrollClassic(hWnd)
						EndIf

						ProcedureReturn 0

					;[ZC-Classic4f] while the mouse is held on the bar, Windows runs its own loop and PureBasic moves the
					;thumb with SetScrollInfo(), which draws it light without a message reaching us. A timer of our
					;own paints the bar dark again every 30 ms while the button is down, and once more after.
					Case #WM_TIMER

						If wParam = #DM_ScrollTimer

							If bClassic(hWnd)
								PaintScrollClassic(hWnd)
							EndIf

							If GetAsyncKeyState_(#VK_LBUTTON) & $8000 = 0
								KillTimer_(hWnd, #DM_ScrollTimer)
							EndIf

							ProcedureReturn 0
						EndIf

						iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)

						If bClassic(hWnd)
							PaintScrollClassic(hWnd)
						EndIf

						ProcedureReturn iResult

					Case #WM_LBUTTONDOWN, #WM_LBUTTONDBLCLK		;[ZC-Classic4f]

						If bClassic(hWnd)
							SetTimer_(hWnd, #DM_ScrollTimer, 10, 0)		;[ZC-Classic4h] 10 ms (the shortest Windows does), was 30
						EndIf

						iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)

						If bClassic(hWnd)
							PaintScrollClassic(hWnd)
						EndIf

						ProcedureReturn iResult

					;[ZC-Classic4h] a new position or range (SetGadgetState(), and PureBasic while the thumb is dragged):
					;Windows is told not to draw it at all, the bar is painted dark here instead - no light thumb in between
					Case $00E0, $00E9, $00E6		;SBM_SETPOS (redraw flag in lParam), SBM_SETSCROLLINFO (in wParam), SBM_SETRANGEREDRAW

						If bClassic(hWnd) And IsWindowVisible_(hWnd)

							Select uMsg
								Case $00E0
									iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, #False)
								Case $00E9
									iResult = CallWindowProc_(iOld, hWnd, uMsg, #False, lParam)
								Default
									iResult = CallWindowProc_(iOld, hWnd, $00E2, wParam, lParam)		;SBM_SETRANGE: the same without drawing
							EndSelect

							PaintScrollClassic(hWnd)
							ProcedureReturn iResult
						EndIf

					;[ZC-Classic4f] WM_LBUTTONDOWN and WM_TIMER are handled above now   [ZC-Classic4h] and the SBM_ ones that draw
					Case #WM_PAINT, #WM_LBUTTONUP, #WM_MOUSEMOVE, #WM_ENABLE, #WM_SETFOCUS, #WM_KILLFOCUS,
					     #WM_KEYDOWN, #WM_CAPTURECHANGED, $00E2		;SBM_SETRANGE
						iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)

						If bClassic(hWnd)
							PaintScrollClassic(hWnd)
						EndIf

						ProcedureReturn iResult
				EndSelect

			EndIf

			;[ZC-Classic4] while a scroll bar is dragged, Windows keeps the mouse inside the scroll bar and only its
			;parent hears about it (WM_HSCROLL / WM_VSCROLL): paint the bar dark again after each of those
			If (uMsg = #WM_HSCROLL Or uMsg = #WM_VSCROLL) And lParam And GetProp_(lParam, iAtomKind) = #Kind_Scroll
				iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)

				If bClassic(lParam)
					PaintScrollClassic(lParam)

					;[ZC-Classic4d] the program sets the new position with SetScrollInfo(), and for a scroll bar
					;gadget Windows then draws the thumb straight onto the screen without a message we see.
					;Paint it dark once more when everything waiting has been handled.
					PostMessage_(lParam, #DM_ScrollRepaint, 0, 0)
				EndIf

				ProcedureReturn iResult
			EndIf

			;[ZC-PageNotify2] a Panel page's WM_NOTIFY, sent here by PageProc(): handled here, and PureBasic's page
			;procedure (DM_PageOld) is the one called from here. When PureBasic's procedure passes it on down to
			;this subclass (under it), it goes straight through: it has been handled already.
			If uMsg = #WM_NOTIFY And hPageNotify
				
				If hPageNotify = hWnd
					hPageNotify	= -hWnd
					iOld		= GetProp_(hWnd, "DM_PageOld")
				ElseIf hPageNotify = -hWnd
					ProcedureReturn CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
				EndIf
				
			EndIf

			;[ZC-SplitLine] a splitter with the line drag on (not while the drag is handed to it at the end,
			;and not one the program drags itself)
			If iKind = #Kind_Split And bSplitLine And bSplitReplay = #False And GetProp_(hWnd, "DM_NoDragPaint") = 0
				iResult = SplitLineMessage(hWnd, iOld, uMsg, wParam, lParam)

				If iResult <> -1
					ProcedureReturn iResult
				EndIf

			EndIf

			Select uMsg

				Case #WM_CREATE
					iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
					ApplyTheme(hWnd)
					ProcedureReturn iResult

				Case #WM_CTLCOLORSCROLLBAR		;[ZC-Classic3] ScrollBarGadget, XP theme off: a dark track (arrows and thumb stay Windows')

					If bClassic(lParam)
						ProcedureReturn iBrushControl
					EndIf

				Case #WM_CTLCOLORSTATIC, #WM_CTLCOLORBTN, #WM_CTLCOLORDLG, #WM_CTLCOLOREDIT, #WM_CTLCOLORLISTBOX

					;a recoloured list (Font dialog) must be painted light first, it is turned dark afterwards
					If uMsg = #WM_CTLCOLORLISTBOX And GetProp_(lParam, iAtomKind) = #Kind_Remap   ;[ZC-SpeedProp] atom (was the name)
						ProcedureReturn CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
					EndIf
					
					;a system dialog that turned out not to be a simple one: leave it alone
					If GetProp_(hWnd, "DM_Dialog") And GetProp_(hWnd, "DM_Root") = 0
						ProcedureReturn CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
					EndIf
					
					ProcedureReturn CtlColor(iOld, hWnd, uMsg, wParam, lParam, Bool(GetProp_(hWnd, "DM_Dialog")))

				Case #WM_ERASEBKGND

					;[ZC-ComboHead4] an image ComboBox (ComboBoxEx) is covered all over by its inner combo: no background
					;of its own. Filling it went over the head again when part of the window was uncovered (another
					;window moved off it), until the window was activated.
					If iKind = #Kind_Back And iClassId(hWnd) = #Cls_ComboEx
						ProcedureReturn 1
					EndIf

					If iKind = #Kind_Back
						GetClientRect_(hWnd, @rc)
						FillRect_(wParam, @rc, iBrushBack)
						ProcedureReturn 1
					ElseIf iKind = #Kind_Tab Or iKind = #Kind_Status Or iKind = #Kind_Hotkey Or iKind = #Kind_IP Or iKind = #Kind_Split Or (iKind = #Kind_Push And bClassic(hWnd))		;[ZC-Classic] + #Kind_Push  [ZC-Classic2] classic only
						ProcedureReturn 1
					EndIf

				Case #WM_PAINT

					Select iKind
						Case #Kind_Check
							PaintCheck(hWnd, #False)
							ProcedureReturn 0
						Case #Kind_Radio
							PaintCheck(hWnd, #True)
							ProcedureReturn 0
						Case #Kind_Group
							PaintGroup(hWnd)
							ProcedureReturn 0
						Case #Kind_Tab
							PaintTabs(hWnd)
							ProcedureReturn 0
						Case #Kind_Status
							PaintStatusBar(hWnd)
							ProcedureReturn 0
						Case #Kind_Hotkey
							PaintHotkey(hWnd)
							ProcedureReturn 0
						Case #Kind_IP
							PaintIP(hWnd)
							ProcedureReturn 0
						Case #Kind_Split
							PaintSplitter(hWnd)
							ProcedureReturn 0
						Case #Kind_Push				;[ZC-Classic]

							If bClassic(hWnd)		;[ZC-Classic2] a themed button paints itself
								PaintPush(hWnd)
								ProcedureReturn 0
							EndIf

						Case #Kind_Combo			;[ZC-Classic] Windows paints, then edge and drop button go dark

							If bClassic(hWnd)		;[ZC-Classic2] a themed combo paints itself
								iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
								PaintComboClassic(hWnd)
								ProcedureReturn iResult
							EndIf

						Case #Kind_Rich
							
							;[ZC-DarkFix2] disabled: painted light by the control, recoloured instead
							If IsWindowEnabled_(hWnd) = 0 And wParam = 0
								PaintRemap(hWnd, iOld, 0, #True, #True)		;[ZC-DarkFix5] brighter text
								PaintFrame(hWnd, iKind)
								ProcedureReturn 0
							EndIf
							
							iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
							PaintFrame(hWnd, iKind)
							ProcedureReturn iResult

						Case #Kind_Remap
							;wParam <> 0: the control paints itself into a DC it was given (the calendar does
							;this when it changes month), so that is recoloured as well

							;[ZC-Classic3] XP theme off: up-down arrows (SpinGadget, Panel tab scroll) are painted here instead
							If wParam = 0 And ClassOf(hWnd) = "msctls_updown32" And bClassic(hWnd)
								PaintUpDown(hWnd)
								ProcedureReturn 0
							EndIf

							PaintRemap(hWnd, iOld, wParam)

							;[ZC-Classic3] XP theme off: the DateGadget's drop button, dark after the recolouring
							If iClassId(hWnd) = #Cls_Date And bClassic(hWnd)
								PaintDateButton(hWnd)
							EndIf

							ProcedureReturn 0
							
						Case #Kind_Back
							
							;MessageRequester: Windows paints a light strip behind the buttons
							If GetProp_(hWnd, "DM_Dialog")
								BeginPaint_(hWnd, @ps)
								GetClientRect_(hWnd, @rc)
								FillRect_(ps\hdc, @rc, iBrushBack)
								
								If GetProp_(hWnd, "DM_FontDlg")
									PaintFontSample(hWnd, ps\hdc)
								EndIf
								
								EndPaint_(hWnd, @ps)
								ProcedureReturn 0
							EndIf
							
					EndSelect
					
				Case #DM_WM_UahDrawMenu
					
					;the menu bar only: Windows also sends this for the items of drop-down menus that
					;a program draws itself (PureBasic's image menus with their icons), they are left alone
					If lParam And PeekI(lParam) = GetMenu_(hWnd)
						MenuBarDraw(hWnd, lParam)
						ProcedureReturn #True
					EndIf
					
				Case #DM_WM_UahDrawMenuItem
					
					If lParam And PeekI(lParam + OffsetOf(DM_UAHDRAWMENUITEM\hMenu)) = GetMenu_(hWnd) And MenuBarItemOurs(GetMenu_(hWnd), PeekL(lParam + OffsetOf(DM_UAHDRAWMENUITEM\lPosition))) = #False	;[ZC-MenuBarFont] + not one we draw
						MenuBarDrawItem(hWnd, lParam)
						ProcedureReturn #True
					EndIf
					
				Case #WM_NCPAINT, #WM_NCACTIVATE
					
					If GetProp_(hWnd, "DM_Root") = 0 And FlatFrame(hWnd)
						iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
						PaintFrame(hWnd, iKind)
						ProcedureReturn iResult
					EndIf
					
					If GetProp_(hWnd, "DM_Root")
						iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
						MenuBarLine(hWnd)
						ProcedureReturn iResult
					EndIf
					
				Case #WM_INITMENUPOPUP
					
					;[ZC-MenuFont] a drop-down menu about to open: its items drawn by us, in the chosen font
					If hMenuFont And bMenuFontPaused = #False And (lParam >> 16) & $FFFF = 0
						iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
						MenuOwnerDraw(wParam)
						ProcedureReturn iResult
					EndIf
					
				Case #WM_MENUCHAR
					
					;[ZC-MenuBarFont] Alt+letter on the menu bar / a letter in an open menu, for the items we draw
					If hMenuFont And lParam
						iResult = MenuCharFind(lParam, wParam & $FFFF)
						
						If iResult >= 0
							ProcedureReturn (2 << 16) | iResult			;MNC_EXECUTE: open / choose it
						EndIf
						
					EndIf
					
				Case #WM_MEASUREITEM
					
					;[ZC-MenuFont] one of our menu items: its size in the chosen font
					If lParam And PeekL(lParam) = #ODT_MENU And MenuItemOurs(PeekI(lParam + OffsetOf(MEASUREITEMSTRUCT\itemData)))
						MenuItemMeasure(lParam)
						ProcedureReturn #True
					EndIf
					
				Case #WM_DRAWITEM
					
					;Font dialog: the Colour and Script drop-downs
					If GetProp_(hWnd, "DM_FontDlg") And (wParam = #DM_FontColourCombo Or wParam = #DM_FontScriptCombo)
						FontDialogDrawItem(lParam)
						ProcedureReturn #True
					EndIf
					
					;[ZC-MenuFont] one of our menu items: drawn here, in the chosen font
					If lParam And PeekL(lParam) = #ODT_MENU And MenuItemOurs(PeekI(lParam + OffsetOf(DRAWITEMSTRUCT\itemData)))
						MenuItemDraw(lParam)
						ProcedureReturn #True
					EndIf
					
					;[ZC-ItemRemap] image menu items (PureBasic draws them, a submenu can come out light) and the list
					;of a ComboBox with images (ComboBoxEx32 draws its items in the system's light colours)
					*dis = lParam
					
					If *dis\CtlType = #ODT_MENU Or (*dis\CtlType = #ODT_COMBOBOX And iClassId(hWnd) = #Cls_ComboEx)   ;[ZC-SpeedClass] was ClassOf()
						
						If *dis\CtlType = #ODT_COMBOBOX		;[ZC-DarkFix2] in case the list was missed when it was made
							ComboExList(hWnd)
						EndIf
						
						ProcedureReturn RemapDrawItem(iOld, hWnd, uMsg, wParam, *dis, RemapIconZone(hWnd, *dis))		;[ZC-DarkFix2] icons keep their colours
					EndIf
					
				Case #WM_COMMAND
					
					;Font dialog: any change (font, style, size, effects, colour) - draw the sample again
					If GetProp_(hWnd, "DM_FontDlg")
						iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
						
						If FontSampleRect(hWnd, @rc)
							InvalidateRect_(hWnd, @rc, #True)
						EndIf
						
						ProcedureReturn iResult
					EndIf
					
				Case #WM_INITDIALOG
					iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
					
					ThemeDialog(hWnd)
					
					ProcedureReturn iResult

				Case #WM_MOUSEMOVE

					If (iKind = #Kind_Check Or iKind = #Kind_Radio Or iKind = #Kind_Push) And GetProp_(hWnd, "DM_Hot") = 0		;[ZC-Classic] + #Kind_Push
						SetProp_(hWnd, "DM_Hot", 1)
						tme\cbSize    = SizeOf(TRACKMOUSEEVENT)
						tme\dwFlags   = #TME_LEAVE
						tme\hwndTrack = hWnd
						TrackMouseEvent_(@tme)
						iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
						RedrawWindow_(hWnd, 0, 0, #RDW_INVALIDATE | #RDW_UPDATENOW)
						ProcedureReturn iResult
					EndIf

					;a recoloured list (Font dialog) with the mouse button held down: the list draws each
					;item the mouse passes over straight onto the screen, light. Paint it dark at once.
					If iKind = #Kind_Remap And wParam & #MK_LBUTTON And iClassId(hWnd) = #Cls_ComboLB   ;[ZC-SpeedClass] was ClassOf()
						iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
						RedrawWindow_(hWnd, 0, 0, #RDW_INVALIDATE | #RDW_UPDATENOW)
						ProcedureReturn iResult
					EndIf

					;[ZC-Classic8] CalendarGadget with a month arrow held down: sliding the mouse off it (or back on)
					;draws the arrow straight onto the screen, light. Handled as a click is (hidden while the calendar
					;deals with it, then painted dark in one go), so nothing light shows.
					If iKind = #Kind_Remap And wParam & #MK_LBUTTON And iClassId(hWnd) = #Cls_Calendar
						ProcedureReturn RemapInput(iOld, hWnd, uMsg, wParam, lParam)
					EndIf

					;dragging a splitter: Windows only sends WM_PAINT when no mouse moves are waiting,
					;so while the mouse keeps moving, the moved gadgets are not repainted at all.
					;Paint them now, after every move.
					;[ZC-SplitDrag4] not for a splitter marked "DM_NoDragPaint": the program draws its own drag
					;line and resizes once at the end (the IDE's Tools panel splitter), so repainting the editor
					;and the tools on every mouse move only made the line lag behind the mouse
					If iKind = #Kind_Split And wParam & #MK_LBUTTON And GetProp_(hWnd, "DM_NoDragPaint") = 0	;[ZC-SplitDrag4]
						iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
						RedrawWindow_(hWnd, 0, 0, #RDW_INVALIDATE | #RDW_UPDATENOW | #RDW_ALLCHILDREN)
						ProcedureReturn iResult
					EndIf

				Case #WM_MOUSELEAVE, #BM_SETCHECK, #BM_SETSTATE, #WM_LBUTTONDOWN, #WM_LBUTTONUP, #WM_KEYUP,
				     #WM_SETFOCUS, #WM_KILLFOCUS, #WM_ENABLE, #WM_SETTEXT, #WM_UPDATEUISTATE, #WM_CAPTURECHANGED

					;the system button paints some state changes straight away (light colours),
					;so paint over it again at once
					If iKind = #Kind_Remap And (uMsg = #WM_LBUTTONDOWN Or (uMsg = #WM_LBUTTONUP And (iClassId(hWnd) = #Cls_ComboLB Or iClassId(hWnd) = #Cls_Calendar)))   ;[ZC-SpeedClass] was ClassOf()   [ZC-Classic8] + the calendar's button up (its arrow drawn released)
						ProcedureReturn RemapInput(iOld, hWnd, uMsg, wParam, lParam)
					EndIf
					
					;[ZC-Classic] the classic combo draws its drop button straight onto the screen when it is
					;pressed or let go: Windows first, then edge and button dark again
					If iKind = #Kind_Combo And bClassic(hWnd)		;[ZC-Classic2] classic only
						iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
						PaintComboClassic(hWnd)
						ProcedureReturn iResult
					EndIf

					If iKind = #Kind_Check Or iKind = #Kind_Radio Or iKind = #Kind_Group Or iKind = #Kind_Push		;[ZC-Classic] + #Kind_Push

						If uMsg = #WM_MOUSELEAVE
							RemoveProp_(hWnd, "DM_Hot")
						EndIf

						iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
						RedrawWindow_(hWnd, 0, 0, #RDW_INVALIDATE | #RDW_UPDATENOW)
						ProcedureReturn iResult
					EndIf

				Case #LB_SETCURSEL, #LB_SETTOPINDEX, #LB_SELECTSTRING, #LB_SETCARETINDEX
					
					;a recoloured list (Font dialog): the dialog changes the selection while you type in
					;the box above it, and the list draws that straight onto the screen in light colours
					If iKind = #Kind_Remap
						iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
						RedrawWindow_(hWnd, 0, 0, #RDW_INVALIDATE | #RDW_UPDATENOW)
						ProcedureReturn iResult
					EndIf
					
				Case #WM_LBUTTONDBLCLK, #WM_KEYDOWN, #WM_MOUSEWHEEL, #WM_TIMER
					
					If uMsg = #WM_TIMER And wParam = #DM_RepaintTimer
						KillTimer_(hWnd, #DM_RepaintTimer)
						
						If hRepaintLater And IsWindow_(hRepaintLater)
							RedrawWindow_(hRepaintLater, 0, 0, #RDW_INVALIDATE | #RDW_UPDATENOW)
						EndIf
						
						hRepaintLater = 0
						ProcedureReturn 0
					EndIf
					
					If iKind = #Kind_Remap And (uMsg <> #WM_TIMER Or iClassId(hWnd) = #Cls_Calendar)   ;[ZC-SpeedClass] was ClassOf()
						ProcedureReturn RemapInput(iOld, hWnd, uMsg, wParam, lParam)
					EndIf
					
					;[ZC-ListScroll] a ListIcon scrolled with the wheel / keys: all of it painted again, the rows moved
					;in could stay unpainted (debugger's Variable list) until a cell was clicked
					If iClassId(hWnd) = #Cls_List And (uMsg = #WM_MOUSEWHEEL Or uMsg = #WM_KEYDOWN)
						iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
						InvalidateRect_(hWnd, 0, #True)		;[ZC-ListBuffer2] erase first (was #False), as for the scroll bars below
						ProcedureReturn iResult
					EndIf
					
				Case #WM_VSCROLL, #WM_HSCROLL		;[ZC-ListScroll] the same for the scroll bars of a ListIcon
					
					If iClassId(hWnd) = #Cls_List
						iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
						InvalidateRect_(hWnd, 0, #True)		;[ZC-ListBuffer2] erase first (was #False): the transparent text was drawn over the old, bold and red-fringed
						ProcedureReturn iResult
					EndIf
					
				Case #DM_LVM_SetExStyle
					
					;[ZC-GridLines] Windows' own ListIcon grid lines are light grey (240,240,240) and can't be
					;recoloured, and painting over them after WM_PAINT wasn't reliable (they showed through,
					;also below the last row). So Windows never gets the grid line style: the list is marked
					;"DM_Grid" instead and the lines are drawn in #BorderColor at NM_CUSTOMDRAW post-paint.
					If iClassId(hWnd) = #Cls_List And (wParam = 0 Or wParam & #DM_LVS_EX_GridLines)   ;[ZC-SpeedClass] was ClassOf()
						
						If lParam & #DM_LVS_EX_GridLines
							SetProp_(hWnd, "DM_Grid", 1)
							lParam & ~#DM_LVS_EX_GridLines
						Else
							RemoveProp_(hWnd, "DM_Grid")   ;the program switched them off
						EndIf
						
						InvalidateRect_(hWnd, 0, #True)
					EndIf
					;[ZC-GridLines] end

					;[ZC-ListBuffer] a ListIcon's text is drawn transparent (CLR_NONE, so the selection shows): redrawn
					;without its background cleared (after scrolling, mouse over) it went bold. Double buffering
					;(LVS_EX_DOUBLEBUFFER) draws each row whole in memory first - kept on whatever the program sets.
					If iClassId(hWnd) = #Cls_List

						If wParam
							wParam | $10000
						EndIf

						lParam | $10000
					EndIf

					iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
					
					If iClassId(hWnd) = #Cls_List And GetProp_(hWnd, iAtomKind) = #Kind_None And IsWindowVisible_(hWnd)   ;[ZC-SpeedProp] atom (was the name) [ZC-SpeedClass] was ClassOf()
						DarkCheckBoxes(hWnd)
					EndIf
					
					ProcedureReturn iResult
					
				Case #WM_PRINTCLIENT
					
					If iKind = #Kind_Remap
						PaintRemap(hWnd, iOld, wParam)
						ProcedureReturn 0
					EndIf
					
				Case #WM_SETFONT
					
					;recoloured controls: ClearType's coloured letter edges don't survive being turned round,
					;so they get a copy of the font with plain grey smoothing
					If iKind = #Kind_Remap And wParam
						ProcedureReturn CallWindowProc_(iOld, hWnd, uMsg, GreyFont(hWnd, wParam), lParam)
					EndIf
					
				Case #EM_SETCHARFORMAT
					
					;EditorGadget left at the default text colour: PureBasic sets black again later (font,
					;new text), which can't be read on the dark background, so #TextColor is used instead
					If iKind = #Kind_Rich And lParam And GetProp_(hWnd, "DM_AutoText")
						*cf = lParam
						
						If *cf\dwMask & #CFM_COLOR
							
							If *cf\dwEffects & #CFE_AUTOCOLOR Or *cf\crTextColor = 0 Or *cf\crTextColor = GetSysColor_(#COLOR_WINDOWTEXT)
								*cf\dwEffects & ~#CFE_AUTOCOLOR
								*cf\crTextColor = #TextColor
							EndIf
							
						EndIf
						
					EndIf
					
				Case #DM_ReTheme
					
					Select wParam
						Case 1 : SubclassPage(lParam)
						Case 3 : HyperLinkColour(lParam)
						Case 4 : SubclassList(lParam) : DarkCheckBoxes(lParam)
						Case 5 : DarkCheckBoxes(lParam)
						Case 6 : ComboExList(lParam)		;[ZC-DarkFix2]
						Default: EditorTextColour(hWnd)
					EndSelect
					
					ProcedureReturn 0
					
				Case #WM_SHOWWINDOW
					
					If wParam And GetProp_(hWnd, "DM_Dialog") And GetProp_(hWnd, "DM_Root") = 0
						ThemeDialog(hWnd)
					ElseIf wParam And GetProp_(hWnd, "DM_Root")
						AdoptTree(hWnd)
					EndIf
					
				Case #WM_NOTIFY
					*nm = lParam
					
					;a calendar or date field reporting a change: it has just drawn the change light
					If GetProp_(*nm\hwndFrom, iAtomKind) = #Kind_Remap   ;[ZC-SpeedProp] atom (was the name)
						iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
						RepaintLater(*nm\hwndFrom)
						
						If *nm\code = #DM_DTN_DropDown
							DateDropDown(*nm\hwndFrom)
						EndIf
						
						ProcedureReturn iResult
					EndIf
					
					Select *nm\code
							
						Case #TCN_SELCHANGE
							iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
							;[ZC-SpeedTabs] changed: only the panel's own window (the tab control holds its pages) and what
							;is next to it, not the whole program window (was AdoptTree(GetAncestor_(hWnd, #GA_ROOT)))
							AdoptTree(GetParent_(*nm\hwndFrom))		;[ZC-SpeedTabs]
							;[ZC-TabPaint] the page just shown could stay blank (its gadgets not painted until the mouse
							;went over them): the tab control and everything on it painted again
							RedrawWindow_(*nm\hwndFrom, 0, 0, #RDW_INVALIDATE | #RDW_ERASE | #RDW_ALLCHILDREN | #RDW_FRAME)
							ProcedureReturn iResult
							
						Case #DM_NM_CustomDraw
							
							Select iClassId(*nm\hwndFrom)		;[ZC-SpeedClass] was ClassOf(): two strings for every item drawn
								Case #Cls_Toolbar
									ProcedureReturn ToolbarDraw(lParam)
								Case #Cls_Header
									ProcedureReturn HeaderDraw(lParam)
								Case #Cls_Trackbar
									ProcedureReturn TrackBarDraw(lParam)
								Case #Cls_Tree		;[ZC-DarkFix14] its selection without focus / disabled
									ProcedureReturn TreeDraw(lParam, CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam))
									
								Case #Cls_List   ;[ZC-GridLines] our own grid lines, after the list has painted [ZC-SpeedClass] was the class name
									
									;[ZC-DarkFix7] every list now: PureBasic 6.50 draws #PB_ListIcon_GridLines itself, light, without
									;Windows' grid line style - so after the list has painted, look for a light line
									*cd     = lParam
									iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)   ;PureBasic's item colours first
									
									Select *cd\dwDrawStage
										Case #DM_CDDS_PrePaint
											iResult | #DM_CDRF_NotifyPostPaint
											
											If bOwnSelection(*nm\hwndFrom, $08) Or bAnySelColour(*nm\hwndFrom)		;[ZC-SelColour] or the program's own colours [ZC-DarkFix9] disabled: we want each row, to set its text colour [ZC-DarkFix14] or a selection without focus (LVS_SHOWSELALWAYS) - was IsWindowEnabled_() = 0
												iResult | $20		;CDRF_NOTIFYITEMDRAW
											EndIf
											
										Case $10001, $30001		;[ZC-DarkFix9] CDDS_ITEMPREPAINT, and the same for a column of it
											
											;[ZC-DarkFix14] a selected row without focus / disabled: our colours, and Windows (or the "Explorer"
											;theme) must not draw its own selection over them
											;[ZC-SelColour] the colours come from bSelectionColours() (the program's own, or ours)
											bSelected = #False
											
											If SendMessage_(*nm\hwndFrom, $102C, *cd\dwItemSpec, 2) And bSelectionColours(*nm\hwndFrom, $08, @lSelBack, @lSelText)		;LVM_GETITEMSTATE, LVIS_SELECTED
												bSelected = #True
												*cd\uItemState & ~$11		;CDIS_SELECTED | CDIS_FOCUS
												PokeL(lParam + SizeOf(NMCUSTOMDRAW),		lSelText)		;NMLVCUSTOMDRAW\clrText
												PokeL(lParam + SizeOf(NMCUSTOMDRAW) + 4,	lSelBack)		;\clrTextBk
											ElseIf IsWindowEnabled_(*nm\hwndFrom) = 0
												PokeL(lParam + SizeOf(NMCUSTOMDRAW), $A0A0A0)		;NMLVCUSTOMDRAW\clrText: readable grey
												PokeL(lParam + SizeOf(NMCUSTOMDRAW) + 4, #ControlColor)		;[ZC-DarkFix10] \clrTextBk: disabled rows are painted light otherwise
											EndIf
											
											If bSelected Or IsWindowEnabled_(*nm\hwndFrom) = 0
												
												If *cd\dwDrawStage = $10001
													iResult | $20		;CDRF_NOTIFYSUBITEMDRAW (same value): the other columns too
												EndIf
												
												iResult | $02		;CDRF_NEWFONT: use the colour we set
												
												If IsWindowEnabled_(*nm\hwndFrom) = 0
													iResult | $10		;[ZC-DarkFix11] CDRF_NOTIFYPOSTPAINT: the light parts are darkened after the row is drawn
												EndIf
												
											EndIf
											
										Case $10002		;[ZC-DarkFix11] CDDS_ITEMPOSTPAINT: a disabled row is drawn
											
											If IsWindowEnabled_(*nm\hwndFrom) = 0
												
												;[ZC-DarkFix14] selected: its light parts become the selection colour
												;[ZC-SelColour] DrawSelectedRow(): the row drawn again by us, the theme's grey / light blue fill hid the
												;text (was DarkenDisabledRow(..., #SelectColor))
												If SendMessage_(*nm\hwndFrom, $102C, *cd\dwItemSpec, 2) And bSelectionColours(*nm\hwndFrom, $08, @lSelBack, @lSelText)
													DrawSelectedRow(*nm\hwndFrom, *cd\hdc, *cd\dwItemSpec, lSelBack, lSelText)
												Else
													DarkenDisabledRow(*nm\hwndFrom, *cd\hdc, *cd\dwItemSpec)
												EndIf
												
											EndIf
											
										Case #DM_CDDS_PostPaint
											
											If IsWindowEnabled_(*nm\hwndFrom) = 0		;[ZC-DarkFix13] disabled: the empty part below the rows is light
												DarkenDisabledEmpty(*nm\hwndFrom, *cd\hdc)
											EndIf
											
											If GetProp_(*nm\hwndFrom, "DM_Grid") = 0 And LightGridLines(*nm\hwndFrom, *cd\hdc)		;[ZC-DarkFix7]
												SetProp_(*nm\hwndFrom, "DM_Grid", 1)
											EndIf
											
											If GetProp_(*nm\hwndFrom, "DM_Grid")
												ListGridLines(*nm\hwndFrom, *cd\hdc)
											EndIf
											
									EndSelect
									
									ProcedureReturn iResult
									;[ZC-GridLines] end
									

							EndSelect
							
						Case #DM_DTN_DropDown
							iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
							DateDropDown(*nm\hwndFrom)
							ProcedureReturn iResult
							
					EndSelect
					
				Case $0232		;[ZC-MoveRepaint] WM_EXITSIZEMOVE: a window has been moved / sized: everything in it painted again
											;(the debugger's Variable list didn't repaint after the window was moved)
					iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
					RedrawWindow_(hWnd, 0, 0, #RDW_INVALIDATE | #RDW_ERASE | #RDW_FRAME | #RDW_ALLCHILDREN)
					ProcedureReturn iResult
					
				Case #WM_ENABLE		;[ZC-DarkFix2] disabled / enabled again: paint it all again in the right colours
					iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
					
					If iKind = #Kind_Rich Or iKind = #Kind_Remap Or iClassId(hWnd) = #Cls_List Or iClassId(hWnd) = #Cls_Tree   ;[ZC-SpeedClass] was ClassOf() [ZC-SelColour] trees too [ZC-EnablePaint] Calendar / Date too: a Calendar stayed blank when enabled again
						InvalidateRect_(hWnd, 0, #True)
					EndIf
					
					ProcedureReturn iResult
					
				Case #WM_NCDESTROY
					iResult = CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
					RemoveProp_(hWnd, iAtomOld)   ;[ZC-SpeedProp] atom (was the name)
					RemoveProp_(hWnd, iAtomKind)   ;[ZC-SpeedProp] atom (was the name)
					RemoveProp_(hWnd, iAtomClass)   ;[ZC-SpeedClass]
					RemoveProp_(hWnd, "DM_Hot")
					RemoveProp_(hWnd, "DM_Root")
					RemoveProp_(hWnd, "DM_Dialog")
					RemoveProp_(hWnd, "DM_AutoText")
					RemoveProp_(hWnd, "DM_FontDlg")
					RemoveProp_(hWnd, "DM_Grid")   ;[ZC-GridLines]
					RemoveProp_(hWnd, "DM_SelBack")   ;[ZC-SelColour]
					RemoveProp_(hWnd, "DM_SelText")   ;[ZC-SelColour]
					RemoveProp_(hWnd, "DM_ExDark")   ;[ZC-DarkFix3]
					
					If GetProp_(hWnd, "DM_Font")
						DeleteObject_(RemoveProp_(hWnd, "DM_Font"))
					EndIf
					
					ProcedureReturn iResult

			EndSelect

			ProcedureReturn CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
		EndProcedure

		;- ----- Catching new windows -----

		Procedure BelongsToPB(hParent)

			If hParent
				ProcedureReturn GetProp_(GetAncestor_(hParent, #GA_ROOT), "DM_Root")
			EndIf

			ProcedureReturn #False
		EndProcedure

		Procedure CbtProc(iCode, wParam, lParam)
			Protected *cbt.DM_CBT_CREATEWND, sClass.s

			If iCode = #HCBT_CREATEWND And bPaused = #False
				*cbt   = lParam
				sClass = ClassOf(wParam)

				If IsPBWindowClass(sClass)
					SetProp_(wParam, "DM_Root", 1)
					Subclass(wParam)
				ElseIf sClass = "#32768" And hMenuFont And bMenuFontPaused = #False
					
					;[ZC-MenuFont5] a drop-down menu's window while we draw the items: its frame dark too (Windows
					;drew it light around owner-drawn items)
					SetProp_(wParam, "DM_MenuOld", SetWindowLongPtr_(wParam, #GWLP_WNDPROC, @MenuWndProc()))
					
				ElseIf sClass = "#32770"
					
					;a system dialog opened by the program (MessageRequester, but also Open/Save):
					;decided at WM_INITDIALOG, when its controls exist
					;The hook only sees windows of this thread, so a top-level dialog is always the
					;program's own, even when no PureBasic window is open (a FontRequester at the start).
					;Dialogs inside other dialogs (parts of Open/Save) are only taken when they belong to
					;a PureBasic window, as before.
					If BelongsToPB(*cbt\lpcs\hwndParent) Or BelongsToPB(GetActiveWindow_()) Or *cbt\lpcs\lStyle & #WS_CHILD = 0
						SetProp_(wParam, "DM_Dialog", 1)
						Subclass(wParam)
					EndIf
					
				ElseIf BelongsToPB(*cbt\lpcs\hwndParent)
					Subclass(wParam)
					
					;PureBasic makes some inner windows first and attaches them later (Panel pages),
					;so they were missed when they were created: theme them now
					If GetProp_(*cbt\lpcs\hwndParent, iAtomOld) = 0   ;[ZC-SpeedProp] atom (was the name)
						Subclass(*cbt\lpcs\hwndParent)
						ApplyTheme(*cbt\lpcs\hwndParent)
						InvalidateRect_(*cbt\lpcs\hwndParent, 0, #True)
					EndIf
					
				ElseIf sClass = "tooltips_class32"
					Subclass(wParam)   ;tooltips are top-level windows of their own
				EndIf

			EndIf

			ProcedureReturn CallNextHookEx_(iHook, iCode, wParam, lParam)
		EndProcedure

		;- ----- Windows that already exist when Enable() is called -----

		Procedure EnumChild(hWnd, lParam)
			Subclass(hWnd)
			ApplyTheme(hWnd)
			ProcedureReturn #True
		EndProcedure

		Procedure EnumTop(hWnd, lParam)

			If IsPBWindowClass(ClassOf(hWnd))
				SetProp_(hWnd, "DM_Root", 1)
				Subclass(hWnd)
				ApplyTheme(hWnd)
				EnumChildWindows_(hWnd, @EnumChild(), 0)
				SetWindowPos_(hWnd, 0, 0, 0, 0, 0, #SWP_NOMOVE | #SWP_NOSIZE | #SWP_NOZORDER | #SWP_FRAMECHANGED)
				RedrawWindow_(hWnd, 0, 0, #RDW_ERASE | #RDW_INVALIDATE | #RDW_FRAME | #RDW_ALLCHILDREN)
			EndIf

			ProcedureReturn #True
		EndProcedure


		;- ----- Requesters centred on their window ----- [ZC-Centre]

		;Windows puts a MessageBox (and most other system dialogs) in the middle of the screen and has
		;no flag to change that. So: when a system dialog (#32770) is activated for the first time,
		;it is moved to the centre of the window that owns it (or of the window that was active),
		;kept inside that monitor's work area.
		Procedure CentreDialog(hDialog)
			Protected hOwner.i, rcOwner.RECT, rcDialog.RECT, mi.MONITORINFO, iWidth.i, iHeight.i, iX.i, iY.i

			hOwner = GetWindow_(hDialog, #GW_OWNER)

			If hOwner = 0 Or hOwner = hDialog
				hOwner = GetActiveWindow_()   ;still the old window while the dialog is being activated
			EndIf

			If hOwner = 0 Or hOwner = hDialog Or IsWindowVisible_(hOwner) = 0 Or IsIconic_(hOwner)
				ProcedureReturn
			EndIf

			hOwner = GetAncestor_(hOwner, #GA_ROOT)

			If GetWindowRect_(hOwner, @rcOwner) And GetWindowRect_(hDialog, @rcDialog)
				iWidth  = rcDialog\right  - rcDialog\left
				iHeight = rcDialog\bottom - rcDialog\top
				iX      = rcOwner\left + (rcOwner\right  - rcOwner\left - iWidth)  / 2
				iY      = rcOwner\top  + (rcOwner\bottom - rcOwner\top  - iHeight) / 2

				;keep it on the owner's monitor
				mi\cbSize = SizeOf(MONITORINFO)

				If GetMonitorInfo_(MonitorFromWindow_(hOwner, #MONITOR_DEFAULTTONEAREST), @mi)

					If iX + iWidth > mi\rcWork\right
						iX = mi\rcWork\right - iWidth
					EndIf

					If iY + iHeight > mi\rcWork\bottom
						iY = mi\rcWork\bottom - iHeight
					EndIf

					If iX < mi\rcWork\left
						iX = mi\rcWork\left
					EndIf

					If iY < mi\rcWork\top
						iY = mi\rcWork\top
					EndIf

				EndIf

				SetWindowPos_(hDialog, 0, iX, iY, 0, 0, #SWP_NOSIZE | #SWP_NOZORDER | #SWP_NOACTIVATE)
			EndIf
		EndProcedure

		Procedure CentreCbtProc(iCode, wParam, lParam)

			If iCode = #HCBT_ACTIVATE And GetProp_(wParam, "DM_Centred") = 0

				If ClassOf(wParam) = "#32770" And GetWindowLongPtr_(wParam, #GWL_STYLE) & #WS_CHILD = 0
					SetProp_(wParam, "DM_Centred", 1)   ;only the first time: if the user moves it, it stays there
					CentreDialog(wParam)
				EndIf

			ElseIf iCode = #HCBT_DESTROYWND
				RemoveProp_(wParam, "DM_Centred")
			EndIf

			ProcedureReturn CallNextHookEx_(iCentreHook, iCode, wParam, lParam)
		EndProcedure
		;[ZC-Centre] end ----------------------------------------------------------------------

		;- ----- Public -----

		Procedure Enable()

			If bEnabled
				ProcedureReturn #True
			EndIf

			If OSVersion() < #PB_OS_Windows_10
				ProcedureReturn #False
			EndIf

			LoadApis()

			;[ZC-NoStyles] without the XP theme option most of the dark theme can't work: say so while debugging
			CompilerIf #PB_Compiler_Debugger
				If bStyles = #False
					Debug "DarkMode: modern themes are off - switch on the XP theme option (Compiler Options: 'Enable modern theme support') for the full dark theme."
				EndIf
			CompilerEndIf

			If fnSetPreferredAppMode
				fnSetPreferredAppMode(#AppMode_ForceDark)   ;dark popup menus and system parts
			EndIf

			If fnFlushMenuThemes
				fnFlushMenuThemes()
			EndIf

			iBrushBack    = CreateSolidBrush_(#BackColor)
			iBrushControl = CreateSolidBrush_(#ControlColor)
			iBrushSelect  = CreateSolidBrush_(#SelectColor)
			iBrushBorder  = CreateSolidBrush_(#BorderColor)
			iPenBorder    = CreatePen_(#PS_SOLID, 1, #BorderColor)   ;[ZC-SpeedPen]
			iHook         = SetWindowsHookEx_(#WH_CBT, @CbtProc(), 0, GetCurrentThreadId_())
			bEnabled      = Bool(iHook <> 0)

			EnumThreadWindows_(GetCurrentThreadId_(), @EnumTop(), 0)
			ProcedureReturn bEnabled
		EndProcedure

		Procedure IsEnabled()
			ProcedureReturn bEnabled
		EndProcedure

		;- ----- [ZC-DMFree] Everything Enable() made, freed again -----

		;one window: our window procedures taken off it again - only when ours is still the one on top.
		;A procedure another part of the program put on top of ours later can't be taken off safely:
		;that window is left as it is, and *iAll\i is set to #False.
		Procedure FreeOne(hWnd, *iAll.Integer)
			Protected iOld.i, iFont.i		;[ZC-DMFree2] + iFont

			iOld = GetProp_(hWnd, "DM_ListOld")

			If iOld

				If GetWindowLongPtr_(hWnd, #GWLP_WNDPROC) = @ListProc()
					SetWindowLongPtr_(hWnd, #GWLP_WNDPROC, iOld)
					RemoveProp_(hWnd, "DM_ListOld")
				Else
					*iAll\i = #False
				EndIf

			EndIf

			iOld = GetProp_(hWnd, "DM_PageOld")

			If iOld

				If GetWindowLongPtr_(hWnd, #GWLP_WNDPROC) = @PageProc()
					SetWindowLongPtr_(hWnd, #GWLP_WNDPROC, iOld)
					RemoveProp_(hWnd, "DM_PageOld")
				Else
					*iAll\i = #False
				EndIf

			EndIf

			iOld = GetProp_(hWnd, iAtomOld)

			If iOld

				If GetWindowLongPtr_(hWnd, #GWLP_WNDPROC) = @SubclassProc()
					SetWindowLongPtr_(hWnd, #GWLP_WNDPROC, iOld)

					;[ZC-DMFree2] the grey font made for this control: our WM_NCDESTROY won't delete it now
					iFont = GetProp_(hWnd, "DM_Font")

					If iFont
						RemoveProp_(hWnd, "DM_Font")
						DeleteObject_(iFont)
					EndIf

					RemoveProp_(hWnd, iAtomOld)
					RemoveProp_(hWnd, iAtomKind)
					RemoveProp_(hWnd, iAtomClass)
					RemoveProp_(hWnd, iAtomLight)
				Else
					*iAll\i = #False
				EndIf

			EndIf

		EndProcedure

		Procedure EnumFreeChild(hWnd, *iAll.Integer)
			FreeOne(hWnd, *iAll)
			ProcedureReturn #True
		EndProcedure

		Procedure EnumFreeTop(hWnd, *iAll.Integer)
			EnumChildWindows_(hWnd, @EnumFreeChild(), *iAll)
			FreeOne(hWnd, *iAll)
			ProcedureReturn #True
		EndProcedure

		;[ZC-DMFree] call it once, at the very end of the program (the windows may still be open, they just
		;lose the dark look). Frees the hook, brushes, pen, splitter line, both libraries, the colour table and
		;- when every window could be given back its own procedure - the property atoms. Enable() works again after it.
		Procedure FreeAll()
			Protected iAll.i = #True

			ClearList(lstMenuItem())			;[ZC-MenuFont] (the menus themselves are the program's)
			ClearMap(mpMenuItem())				;[ZC-MenuFont2]

			If hMenuBrushBack					;[ZC-MenuFont2]
				DeleteObject_(hMenuBrushBack)
				DeleteObject_(hMenuBrushSel)
				hMenuBrushBack	= 0
				hMenuBrushSel	= 0
			EndIf
			hMenuFont = 0

			If iMsImg32
				CloseLibrary(iMsImg32)
				iMsImg32		= 0
				fnAlphaBlend	= 0
			EndIf


			If iHook
				UnhookWindowsHookEx_(iHook)			;no new window gets the dark look now
				iHook = 0
			EndIf

			EnumThreadWindows_(GetCurrentThreadId_(), @EnumFreeTop(), @iAll)

			If hSplitLine And IsWindow_(hSplitLine)
				DestroyWindow_(hSplitLine)
			EndIf

			hSplitLine = 0

			If iSplitBrush							;its class was registered with this brush
				UnregisterClass_(sSplitClass, GetModuleHandle_(0))
				DeleteObject_(iSplitBrush)
				iSplitBrush = 0
			EndIf

			If iBrushBack		: DeleteObject_(iBrushBack)		: iBrushBack	= 0 : EndIf
			If iBrushControl	: DeleteObject_(iBrushControl)	: iBrushControl	= 0 : EndIf
			If iBrushSelect		: DeleteObject_(iBrushSelect)	: iBrushSelect	= 0 : EndIf
			If iBrushBorder		: DeleteObject_(iBrushBorder)	: iBrushBorder	= 0 : EndIf
			If iPenBorder		: DeleteObject_(iPenBorder)		: iPenBorder	= 0 : EndIf

			fnAllowDarkModeForWindow	= 0
			fnSetPreferredAppMode		= 0
			fnFlushMenuThemes			= 0
			fnStopAnimations			= 0
			fnGetWindowTheme			= 0
			fnDwmSetWindowAttribute		= 0

			If iUxThemeLib And IsLibrary(iUxThemeLib)
				CloseLibrary(iUxThemeLib)
			EndIf

			If iDwmLib And IsLibrary(iDwmLib)
				CloseLibrary(iDwmLib)
			EndIf

			iUxThemeLib	= 0
			iDwmLib		= 0

			;the atoms are kept by Windows for the whole session (not only this program) until they are deleted:
			;deleted when no window uses them any more
			If iAll And iAtomOld
				GlobalDeleteAtom_(iAtomOld)
				GlobalDeleteAtom_(iAtomKind)
				GlobalDeleteAtom_(iAtomClass)
				GlobalDeleteAtom_(iAtomLight)
				iAtomOld	= 0
				iAtomKind	= 0
				iAtomClass	= 0
				iAtomLight	= 0
			EndIf

			;the colour table: only when no window paints with it any more (a window left with our procedure would crash)
			If iAll
				FreeArray(aZCRemap())
			EndIf

			bEnabled = #False
		EndProcedure
		
		;While paused, new windows are not themed. A window opened then is not a themed root either,
		;so gadgets added to it later stay light as well.
		Procedure Pause(bPause.i = #True)
			bPaused = bPause
		EndProcedure

		;- ----- [ZC-LiveSwitch] An open window light and dark again -----

		;a ListIcon's check boxes: Windows' own (light) ones again. Taking the style off and on again makes them,
		;but clears every tick, so the ticks are kept and put back.
		Procedure LightListChecks(hWnd)
			Protected iCount.i, iItem.i, lvi.LV_ITEM
			Protected Dim aState.l(0)

			iCount = SendMessage_(hWnd, #LVM_GETITEMCOUNT, 0, 0)

			If iCount > 0
				ReDim aState(iCount - 1)
			EndIf

			For iItem = 0 To iCount - 1
				aState(iItem) = SendMessage_(hWnd, #LVM_GETITEMSTATE, iItem, #LVIS_STATEIMAGEMASK)
			Next

			SendMessage_(hWnd, #DM_LVM_SetExStyle, #DM_LVS_EX_CheckBoxes, 0)
			SendMessage_(hWnd, #DM_LVM_SetExStyle, #DM_LVS_EX_CheckBoxes, #DM_LVS_EX_CheckBoxes)

			For iItem = 0 To iCount - 1
				lvi\stateMask	= #LVIS_STATEIMAGEMASK
				lvi\state		= aState(iItem)
				SendMessage_(hWnd, #LVM_SETITEMSTATE, iItem, @lvi)
			Next

			FreeArray(aState())
		EndProcedure

		;[ZC-LiveSwitch] a Tree's ticks (every item, children too), so they survive its check boxes being made again
		Structure DM_TreeTick
			hItem.i
			lState.l
		EndStructure

		Procedure TreeTicksRead(hWnd, hItem.i, List lTicks.DM_TreeTick())

			While hItem
				AddElement(lTicks())
				lTicks()\hItem		= hItem
				lTicks()\lState	= SendMessage_(hWnd, #DM_TVM_GetItemState, hItem, #DM_TVIS_StateMask)
				TreeTicksRead(hWnd, SendMessage_(hWnd, #DM_TVM_GetNextItem, #DM_TVGN_Child, hItem), lTicks())
				hItem = SendMessage_(hWnd, #DM_TVM_GetNextItem, #DM_TVGN_Next, hItem)
			Wend

		EndProcedure

		;[ZC-LiveSwitch] a Tree's check boxes: Windows' own (light) ones again. Taking the style off and on again
		;makes them, but clears every tick (seen by Zeb), so the ticks are kept and put back, as for a ListIcon.
		Procedure LightTreeChecks(hWnd, lStyle.l)
			Protected NewList lTicks.DM_TreeTick(), tvi.TV_ITEM

			TreeTicksRead(hWnd, SendMessage_(hWnd, #DM_TVM_GetNextItem, #DM_TVGN_Root, 0), lTicks())
			SetWindowLong_(hWnd, #GWL_STYLE, lStyle & ~#DM_TVS_CheckBoxes)
			SetWindowLong_(hWnd, #GWL_STYLE, lStyle)

			ForEach lTicks()
				tvi\mask		= #DM_TVIF_State
				tvi\hItem		= lTicks()\hItem
				tvi\stateMask	= #DM_TVIS_StateMask
				tvi\state		= lTicks()\lState
				SendMessage_(hWnd, #DM_TVM_SetItemW, 0, @tvi)
			Next

			FreeList(lTicks())
		EndProcedure

		;one window or gadget back to Windows' own look (what ApplyTheme() did, taken back)
		Procedure LightOne(hWnd)
			Protected sClass.s = ClassOf(hWnd), lStyle.l, iGadget.i, cf.CHARFORMAT, cbi.DM_COMBOBOXINFO

			SetProp_(hWnd, iAtomLight, 1)		;first: from here on its own messages go straight through

			If fnAllowDarkModeForWindow
				fnAllowDarkModeForWindow(hWnd, #False)
			EndIf

			Select sClass

				Case "SysListView32"
					SendMessage_(hWnd, #LVM_SETBKCOLOR,     0, GetSysColor_(#COLOR_WINDOW))
					SendMessage_(hWnd, #LVM_SETTEXTBKCOLOR, 0, GetSysColor_(#COLOR_WINDOW))
					SendMessage_(hWnd, #LVM_SETTEXTCOLOR,   0, GetSysColor_(#COLOR_WINDOWTEXT))

					If GetProp_(hWnd, "DM_Grid")		;Windows' own grid lines again (DM_Grid stays, for the way back)
						SendMessage_(hWnd, #DM_LVM_SetExStyle, #DM_LVS_EX_GridLines, #DM_LVS_EX_GridLines)
					EndIf

					If SendMessage_(hWnd, #DM_LVM_GetExStyle, 0, 0) & #DM_LVS_EX_CheckBoxes
						LightListChecks(hWnd)
					EndIf

				Case "SysTreeView32"
					SendMessage_(hWnd, #TVM_SETBKCOLOR,       0, -1)
					SendMessage_(hWnd, #TVM_SETTEXTCOLOR,     0, -1)
					SendMessage_(hWnd, #DM_TVM_SetLineColor,  0, #DM_CLR_Default)
					lStyle = GetWindowLong_(hWnd, #GWL_STYLE)

					If lStyle & #DM_TVS_CheckBoxes		;off and on again: Windows makes its own check boxes
						LightTreeChecks(hWnd, lStyle)	;[ZC-LiveSwitch] the ticks kept (were lost)
					EndIf

				Case "RICHEDIT50W", "RichEdit50W", "RichEdit20W"
					SendMessage_(hWnd, #EM_SETBKGNDCOLOR, 1, 0)		;1 = the system colour

					If GetProp_(hWnd, "DM_AutoText")				;the text colour was ours: Windows' own again
						cf\cbSize		= SizeOf(CHARFORMAT)
						cf\dwMask		= #CFM_COLOR
						cf\dwEffects	= #CFE_AUTOCOLOR
						SendMessage_(hWnd, #EM_SETCHARFORMAT, #SCF_ALL, @cf)
						RemoveProp_(hWnd, "DM_AutoText")
					EndIf

				Case "msctls_progress32"
					SendMessage_(hWnd, #DM_PBM_SetBkColor,  0, #DM_CLR_Default)
					SendMessage_(hWnd, #DM_PBM_SetBarColor, 0, #DM_CLR_Default)

				Case "ComboBox"		;its drop-down list is a window of its own, not a child
					cbi\lSize = SizeOf(DM_COMBOBOXINFO)

					If SendMessage_(hWnd, #DM_CB_GetComboBoxInfo, 0, @cbi) And cbi\hwndList
						SetProp_(cbi\hwndList, iAtomLight, 1)
						RemoveProp_(cbi\hwndList, "DM_ListDark")

						If fnAllowDarkModeForWindow
							fnAllowDarkModeForWindow(cbi\hwndList, #False)
						EndIf

						SetWindowTheme_(cbi\hwndList, 0, 0)
					EndIf

				Case "ComboBoxEx32"
					RemoveProp_(hWnd, "DM_ExDark")		;so ComboExList() themes it again on the way back

				Case "Static"		;a HyperLinkGadget the module gave the dark text colour
					iGadget = GetProp_(hWnd, "PB_ID")

					If IsGadget(iGadget) And GadgetID(iGadget) = hWnd

						If GadgetType(iGadget) = #PB_GadgetType_HyperLink And GetGadgetColor(iGadget, #PB_Gadget_FrontColor) = #TextColor
							SetGadgetColor(iGadget, #PB_Gadget_FrontColor, #PB_Default)
						EndIf

					EndIf

			EndSelect

			SetWindowTheme_(hWnd, 0, 0)		;Windows' own theme for its class again
			SendMessage_(hWnd, #WM_THEMECHANGED, 0, 0)
		EndProcedure

		;one window or gadget dark again: as when it was made
		Procedure DarkOne(hWnd)
			Protected cbi.DM_COMBOBOXINFO

			RemoveProp_(hWnd, iAtomLight)
			Subclass(hWnd)			;nothing happens when it has one already
			ApplyTheme(hWnd)

			If ClassOf(hWnd) = "ComboBox"
				cbi\lSize = SizeOf(DM_COMBOBOXINFO)

				If SendMessage_(hWnd, #DM_CB_GetComboBoxInfo, 0, @cbi) And cbi\hwndList
					RemoveProp_(cbi\hwndList, iAtomLight)
					ApplyTheme(cbi\hwndList)
				EndIf

			EndIf

			SendMessage_(hWnd, #WM_THEMECHANGED, 0, 0)
		EndProcedure

		Procedure EnumLight(hWnd, lParam)
			LightOne(hWnd)
			ProcedureReturn #True
		EndProcedure

		Procedure EnumDark(hWnd, lParam)
			DarkOne(hWnd)
			ProcedureReturn #True
		EndProcedure

		;windows of the program that belong to the window but aren't on it: tooltips and the like
		Procedure EnumOwned(hWnd, lParam)
			Protected hOwner.i = GetWindow_(hWnd, #GW_OWNER)

			If hWnd <> hSwitchRoot And hOwner And GetAncestor_(hOwner, #GA_ROOT) = hSwitchRoot

				If bSwitchDark
					RemoveProp_(hWnd, iAtomLight)
					ApplyTheme(hWnd)
				Else
					SetProp_(hWnd, iAtomLight, 1)

					If fnAllowDarkModeForWindow
						fnAllowDarkModeForWindow(hWnd, #False)
					EndIf

					SetWindowTheme_(hWnd, 0, 0)
				EndIf

			EndIf

			ProcedureReturn #True
		EndProcedure

		;an open window, with all its gadgets, light (bDark = #False) or dark again (#True)
		Procedure SetDark(iWindow.i, bDark.i = #True)
			Protected hRoot.i

			If bEnabled = #False Or IsWindow(iWindow) = 0
				ProcedureReturn #False
			EndIf

			hRoot		= WindowID(iWindow)
			bDark		= Bool(bDark)

			If bDark = IsDark(iWindow)		;it looks like that already
				ProcedureReturn #True
			EndIf

			hSwitchRoot	= hRoot
			bSwitchDark	= bDark
			SendMessage_(hRoot, #WM_SETREDRAW, #False, 0)		;no half light / half dark repaints on the way

			If bDark

				If GetProp_(hRoot, iAtomLight)
					iLightCount - 1
				EndIf

				If GetProp_(hRoot, "DM_Root") = 0		;opened while paused: made a themed window now, as Enable() does
					SetProp_(hRoot, "DM_Root", 1)
				EndIf

				DarkOne(hRoot)							;ApplyTheme() gives it the dark title bar too
				EnumChildWindows_(hRoot, @EnumDark(), 0)
				EnumThreadWindows_(GetCurrentThreadId_(), @EnumOwned(), 0)

				If fnSetPreferredAppMode
					fnSetPreferredAppMode(#AppMode_ForceDark)
				EndIf

			Else
				iLightCount + 1
				LightOne(hRoot)
				DarkTitle(hRoot, 0)
				EnumChildWindows_(hRoot, @EnumLight(), 0)
				EnumThreadWindows_(GetCurrentThreadId_(), @EnumOwned(), 0)

				If fnSetPreferredAppMode
					fnSetPreferredAppMode(#AppMode_Default)	;popup menus are one setting for the whole program
				EndIf

			EndIf

			If fnFlushMenuThemes
				fnFlushMenuThemes()
			EndIf

			hSwitchRoot = 0
			SendMessage_(hRoot, #WM_SETREDRAW, #True, 0)
			SetWindowPos_(hRoot, 0, 0, 0, 0, 0, #SWP_NOMOVE | #SWP_NOSIZE | #SWP_NOZORDER | #SWP_NOACTIVATE | #SWP_FRAMECHANGED)
			DrawMenuBar_(hRoot)
			RedrawWindow_(hRoot, 0, 0, #RDW_ERASE | #RDW_INVALIDATE | #RDW_FRAME | #RDW_ALLCHILDREN | #RDW_UPDATENOW)
			ProcedureReturn #True
		EndProcedure

		;#True when the window has the dark look (themed, and not made light with SetDark())
		Procedure IsDark(iWindow.i)

			If bEnabled = #False Or IsWindow(iWindow) = 0
				ProcedureReturn #False
			EndIf

			ProcedureReturn Bool(GetProp_(WindowID(iWindow), "DM_Root") And GetProp_(WindowID(iWindow), iAtomLight) = 0)
		EndProcedure
		;[ZC-LiveSwitch] end
		
		;For colours a program sets itself (e.g. coloured tabs): with dark mode on, a light tint is
		;mixed into #ControlColor, iPercent of the tint is kept, so it still shows but is dark
		Procedure.l Shade(lColour.l, iPercent.i = 35)
			Protected iR.i, iG.i, iB.i
			
			If bEnabled = #False
				ProcedureReturn lColour
			EndIf
			
			iR = ((lColour & $FF)         * iPercent + (#ControlColor & $FF)         * (100 - iPercent)) / 100
			iG = (((lColour >> 8) & $FF)    * iPercent + ((#ControlColor >> 8) & $FF)    * (100 - iPercent)) / 100
			iB = (((lColour >> 16) & $FF)   * iPercent + ((#ControlColor >> 16) & $FF)   * (100 - iPercent)) / 100
			ProcedureReturn iR | (iG << 8) | (iB << 16)
		EndProcedure
		
		Procedure.l Text(lColour.l)
			
			If bEnabled
				ProcedureReturn #TextColor
			EndIf
			
			ProcedureReturn lColour
		EndProcedure
		
		;[ZC-Centre] its own hook, so it also works when dark mode is not switched on
		Procedure CentreRequesters(bOn.i = #True)

			If bOn And iCentreHook = 0
				iCentreHook = SetWindowsHookEx_(#WH_CBT, @CentreCbtProc(), 0, GetCurrentThreadId_())
			ElseIf bOn = #False And iCentreHook
				UnhookWindowsHookEx_(iCentreHook)
				iCentreHook = 0
			EndIf

			ProcedureReturn Bool(iCentreHook <> 0)
		EndProcedure
		;[ZC-Centre] end ----------------------------------------------------------------------
		
		DataSection
			DM_CalendarBlues:   ;R, G, B of the blues the Windows 10/11 calendar uses, -1 = end
			Data.i   0, 120, 215   ;today's frame / accent
			Data.i   0, 102, 204
			Data.i 204, 232, 255   ;selected day
			Data.i 153, 209, 255   ;selected day frame
			Data.i 229, 243, 255   ;hover
			Data.i -1
		EndDataSection
		
	CompilerEndIf

EndModule

; IDE Options = PureBasic 6.50 beta 6 (Windows - x64)
; CursorPosition = 59
; FirstLine = 55
; Folding = ----------------------------------
; EnableXP
; DPIAware
; Executable = C:\Users\Test\AppData\Roaming\PureBasic\PB_Tools\GarbageIdentifier\ZC_FreeCheck.exe