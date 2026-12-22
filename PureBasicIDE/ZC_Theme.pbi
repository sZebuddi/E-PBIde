; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-ModernTheme] New file - added by Zeb & Claude, 09/12/2026
;  Last updated : 10/12/2026 UK   ([ZC-ModernAll] every window's controls flat (ZC_FlatCtl.pb); also used by the separate debugger);  09/12/2026 UK   ([ZC-ModernLight] Phase 4.13: the light colour set + gstZCTheme table;  Phase 3.11: every other IDE window gets the frame + row heights (CBT hook); [ZC-ModernTheme] Phase 0: the theme table + ZC_ThemeApply();
;                                  [ZC-ModernFrame] Phase 1.1: Windows 11 rounded frame + Mica;
;                                  [ZC-ModernFont] Phase 1.2: UI font, code font + line spacing, installed-font lookup;
;                                  [ZC-ModernSpace] Phase 1.3: list rows 24 px, Tools panel tabs 32 px;
;                                  [ZC-ModernPolish] Phase 1.4: iZC_ThemeMix() / iZC_ThemeSoftLine() for the editor polish;
;                                  [ZC-ModernTabs] Phase 2.5: file-type icons for the file tabs, ZC_ThemeFree();
;                                  now included before TabBarGadget.pbi)
;
;  E-PBIde Modern (see E-PBIde-Modern-Plan.md): every colour, font, size and spacing of the modern
;  look in one place. Nothing else hard-codes a colour of the modern look - take it from here.
;  Colours are PureBasic / Windows COLORREF order ($BBGGRR); the web colour is in each comment.
;
;  Switch: giZCModern (Preferences > General > "Modern look"), 0 = today's look, nothing changed.
;  Included by PureBasic.pb after Common.pb and before TabBarGadget.pbi (needs #WINDOW_Main from Common.pb;
;  must not call TabBarGadget / DarkMode procedures - the callers set the tab icons).
; --------------------------------------------------------------------------------------------

;- ----- the switch

Global giZCModern.i		= 0		; [ZC-ModernTheme] 1 = the modern look (Preferences > General), 0 = today's look

;- ----- colours ($BBGGRR)

#ZC_Theme_EditorBack	= $221F1E	; #1E1F22 editor background
#ZC_Theme_Panel			= $302D2B	; #2B2D30 panels / tool windows / title bar
#ZC_Theme_Raised		= $403B39	; #393B40 tabs, inputs, hover
#ZC_Theme_Border		= $4A4543	; #43454A lines / borders (1 px, sparingly)
#ZC_Theme_Text			= $E5E1DF	; #DFE1E5 text
#ZC_Theme_TextDim		= $948F8C	; #8C8F94 dim text
#ZC_Theme_Accent		= $A5B72F	; #2FB7A5 teal - active tab, focus, selected row edge, Run
#ZC_Theme_Warning		= $4BA8E5	; #E5A84B amber - warnings / leaks
#ZC_Theme_Error			= $6454F7	; #F75464 red (the Linter keeps its own colours)
#ZC_Theme_Run			= $43A02E	; #2EA043 green - [ZC-ModernBar] the Compile / Run pill on the toolbar
#ZC_Theme_FileInclude	= $D69C56	; #569CD6 blue - [ZC-ModernTabs] the .pbi file icon (.pb = accent, .pbf = amber, other = dim)
#ZC_Theme_OnAccent		= $221F1E	; [ZC-ModernLight] text on an accent fill (the message box's chosen button)

; [ZC-ModernLight] added 09/12/2026 - the light set (when Dark mode is off), same roles as above
#ZC_ThemeLight_EditorBack	= $FFFFFF	; #FFFFFF
#ZC_ThemeLight_Panel		= $F3F3F3	; #F3F3F3
#ZC_ThemeLight_Raised		= $E5E5E5	; #E5E5E5
#ZC_ThemeLight_Border		= $D1D1D1	; #D1D1D1
#ZC_ThemeLight_Text			= $1F1F1F	; #1F1F1F
#ZC_ThemeLight_TextDim		= $616161	; #616161
#ZC_ThemeLight_Accent		= $7C8A1F	; #1F8A7C deeper teal, reads on white
#ZC_ThemeLight_Warning		= $006BB2	; #B26B00 amber
#ZC_ThemeLight_Error		= $3834D1	; #D13438 red
#ZC_ThemeLight_Run			= $377F1A	; #1A7F37 green
#ZC_ThemeLight_FileInclude	= $B56F2F	; #2F6FB5 blue
#ZC_ThemeLight_OnAccent		= $FFFFFF	; white on the teal

; [ZC-ModernLight] the colours in use: everything takes them from here (dark set until ZC_ThemeColours() says otherwise)
Structure ZC_ThemeColours
	lEditorBack.l
	lPanel.l
	lRaised.l
	lBorder.l
	lText.l
	lTextDim.l
	lAccent.l
	lWarning.l
	lError.l
	lRun.l
	lFileInclude.l
	lOnAccent.l
EndStructure

Global gstZCTheme.ZC_ThemeColours

; [ZC-ModernLight] the dark or the light set; PureBasic.pb calls it once Dark mode is decided (it changes only at a restart)
Procedure ZC_ThemeColours(bDark.i)

	If bDark
		gstZCTheme\lEditorBack	= #ZC_Theme_EditorBack
		gstZCTheme\lPanel		= #ZC_Theme_Panel
		gstZCTheme\lRaised		= #ZC_Theme_Raised
		gstZCTheme\lBorder		= #ZC_Theme_Border
		gstZCTheme\lText		= #ZC_Theme_Text
		gstZCTheme\lTextDim		= #ZC_Theme_TextDim
		gstZCTheme\lAccent		= #ZC_Theme_Accent
		gstZCTheme\lWarning		= #ZC_Theme_Warning
		gstZCTheme\lError		= #ZC_Theme_Error
		gstZCTheme\lRun			= #ZC_Theme_Run
		gstZCTheme\lFileInclude	= #ZC_Theme_FileInclude
		gstZCTheme\lOnAccent	= #ZC_Theme_OnAccent
	Else
		gstZCTheme\lEditorBack	= #ZC_ThemeLight_EditorBack
		gstZCTheme\lPanel		= #ZC_ThemeLight_Panel
		gstZCTheme\lRaised		= #ZC_ThemeLight_Raised
		gstZCTheme\lBorder		= #ZC_ThemeLight_Border
		gstZCTheme\lText		= #ZC_ThemeLight_Text
		gstZCTheme\lTextDim		= #ZC_ThemeLight_TextDim
		gstZCTheme\lAccent		= #ZC_ThemeLight_Accent
		gstZCTheme\lWarning		= #ZC_ThemeLight_Warning
		gstZCTheme\lError		= #ZC_ThemeLight_Error
		gstZCTheme\lRun			= #ZC_ThemeLight_Run
		gstZCTheme\lFileInclude	= #ZC_ThemeLight_FileInclude
		gstZCTheme\lOnAccent	= #ZC_ThemeLight_OnAccent
	EndIf

EndProcedure

ZC_ThemeColours(#True)	; the dark set until told otherwise

;- ----- fonts

CompilerIf #PB_Compiler_OS = #PB_OS_Windows
	#ZC_Theme_UIFont$	= "Segoe UI Variable"	; UI font (Linux: the system UI font)
CompilerElse
	#ZC_Theme_UIFont$	= ""					; "" = the system UI font
CompilerEndIf

#ZC_Theme_UIFontFallback$	= "Segoe UI"				; [ZC-ModernFont] Windows 10 has no Segoe UI Variable
#ZC_Theme_UIFontSize		= 9.5						; pt
#ZC_Theme_CodeFont$			= "JetBrains Mono"			; code font ...
#ZC_Theme_CodeFontFallback$	= "Cascadia Code|Consolas"	; ... tried in this order when it is missing
#ZC_Theme_CodeFontSize		= 11						; pt
#ZC_Theme_CodeLineExtra		= 2							; px extra line spacing (SCI_SETEXTRAASCENT / DESCENT)

;- ----- [ZC-ModernPolish] colour mixing

; iColourA moved iPercentB % of the way to iColourB ($BBGGRR)
Procedure.i iZC_ThemeMix(iColourA.i, iColourB.i, iPercentB.i)
	Protected iR.i = (Red(iColourA)		* (100 - iPercentB) + Red(iColourB)		* iPercentB) / 100
	Protected iG.i = (Green(iColourA)	* (100 - iPercentB) + Green(iColourB)	* iPercentB) / 100
	Protected iB.i = (Blue(iColourA)	* (100 - iPercentB) + Blue(iColourB)	* iPercentB) / 100

	ProcedureReturn RGB(iR, iG, iB)
EndProcedure

; the modern current-line band: the colour chosen, halfway to the editor's background
Procedure.i iZC_ThemeSoftLine(iLine.i, iBack.i)
	ProcedureReturn iZC_ThemeMix(iLine, iBack, 50)
EndProcedure

;- ----- sizes and spacing (px)

#ZC_Theme_Gap1			= 4		; 4 / 8 / 12 grid
#ZC_Theme_Gap2			= 8
#ZC_Theme_Gap3			= 12
#ZC_Theme_RowHeight		= 24	; list rows
#ZC_Theme_HeaderHeight	= 32	; panel header bars
#ZC_Theme_Corner		= 6		; popups, dialogs, inputs, buttons
#ZC_Theme_StripWidth	= 24	; [ZC-ModernStrips] the tool-window strips down the sides (window units)

;- ----- [ZC-ModernFrame] window frame (Windows 11: rounded corners + Mica)

CompilerIf #PB_Compiler_OS = #PB_OS_Windows

	#ZC_DWMWA_WindowCornerPreference	= 33		; DWMWA_WINDOW_CORNER_PREFERENCE (Windows 11)
	#ZC_DWMWA_BorderColour				= 34		; DWMWA_BORDER_COLOR
	#ZC_DWMWA_CaptionColour				= 35		; DWMWA_CAPTION_COLOR
	#ZC_DWMWA_SystemBackdropType		= 38		; DWMWA_SYSTEMBACKDROP_TYPE (Windows 11 22H2)
	#ZC_DWMWA_MicaEffect				= 1029		; the same on Windows 11 21H2 (undocumented)
	#ZC_DWMWCP_Default					= 0
	#ZC_DWMWCP_Round					= 2
	#ZC_DWMSBT_Auto						= 0
	#ZC_DWMSBT_MainWindow				= 2			; Mica
	#ZC_DWM_ColourDefault				= $FFFFFFFF	; DWMWA_COLOR_DEFAULT: Windows' own colour again

	Prototype.l ProtoZCThemeDwmSet(hWnd.i, lAttribute.l, *pValue, lSize.l)

	; one DWM attribute set; #True when Windows took it (Windows 10 refuses the Windows 11 ones - no harm)
	Procedure.i iZC_ThemeDwmSet(hWnd.i, lAttribute.l, lValue.l)
		Protected iLib.i, fnSet.ProtoZCThemeDwmSet, iDone.i

		iLib = OpenLibrary(#PB_Any, "dwmapi.dll")

		If iLib

			fnSet = GetFunction(iLib, "DwmSetWindowAttribute")

			If fnSet
				iDone = Bool(fnSet(hWnd, lAttribute, @lValue, SizeOf(Long)) = 0)	; S_OK
			EndIf

			CloseLibrary(iLib)
		EndIf

		ProcedureReturn iDone
	EndProcedure

CompilerEndIf

; the frame of one window in the modern look (or back to Windows' own when giZCModern = 0)
; [ZC-ModernTools] the same by its handle (any top-level window: ZC_ThemeWindows() themes the tool windows with it)
Procedure ZC_ThemeFrameHwnd(hWnd.i)
	CompilerIf #PB_Compiler_OS = #PB_OS_Windows

		If hWnd = 0
			ProcedureReturn
		EndIf

		If giZCModern

			iZC_ThemeDwmSet(hWnd, #ZC_DWMWA_WindowCornerPreference,	#ZC_DWMWCP_Round)
			iZC_ThemeDwmSet(hWnd, #ZC_DWMWA_BorderColour,			gstZCTheme\lBorder)

			; Mica behind the title bar; a fixed caption colour would cover it, so that only where there is no Mica
			If iZC_ThemeDwmSet(hWnd, #ZC_DWMWA_SystemBackdropType, #ZC_DWMSBT_MainWindow) = 0

				If iZC_ThemeDwmSet(hWnd, #ZC_DWMWA_MicaEffect, 1) = 0
					iZC_ThemeDwmSet(hWnd, #ZC_DWMWA_CaptionColour, gstZCTheme\lPanel)
				EndIf

			EndIf

		Else

			iZC_ThemeDwmSet(hWnd, #ZC_DWMWA_WindowCornerPreference,	#ZC_DWMWCP_Default)
			iZC_ThemeDwmSet(hWnd, #ZC_DWMWA_BorderColour,			#ZC_DWM_ColourDefault)
			iZC_ThemeDwmSet(hWnd, #ZC_DWMWA_CaptionColour,			#ZC_DWM_ColourDefault)
			iZC_ThemeDwmSet(hWnd, #ZC_DWMWA_SystemBackdropType,		#ZC_DWMSBT_Auto)
			iZC_ThemeDwmSet(hWnd, #ZC_DWMWA_MicaEffect,				0)

		EndIf

	CompilerElse
		; Linux: the window manager draws the frame - nothing to do
	CompilerEndIf
EndProcedure

Procedure ZC_ThemeFrame(iWindow.i)

	If IsWindow(iWindow)
		ZC_ThemeFrameHwnd(WindowID(iWindow))
	EndIf

EndProcedure

;- ----- [ZC-ModernFont] fonts: the first one of a list that is installed (looked up once, then cached)

Global gsZCThemeUIFont.s		; "" = not looked up yet
Global gsZCThemeCodeFont.s

CompilerIf #PB_Compiler_OS = #PB_OS_Windows

	Global giZCThemeFontFound.i	; set by the callback below

	Procedure.l lZC_ThemeFontCB(*pLogFont, *pMetric, lFontType.l, lParam.i)
		giZCThemeFontFound = #True
		ProcedureReturn 0			; found: stop
	EndProcedure

	Procedure.i iZC_ThemeFontInstalled(sName.s)
		Protected lf.LOGFONT, hDC.i

		If sName = "" Or Len(sName) > 31
			ProcedureReturn #False
		EndIf

		lf\lfCharSet		= #DEFAULT_CHARSET
		PokeS(@lf\lfFaceName, sName, 31)
		giZCThemeFontFound	= #False
		hDC					= GetDC_(0)

		If hDC
			EnumFontFamiliesEx_(hDC, @lf, @lZC_ThemeFontCB(), 0, 0)
			ReleaseDC_(0, hDC)
		EndIf

		ProcedureReturn giZCThemeFontFound
	EndProcedure

CompilerEndIf

; the first installed font of "Name1|Name2|..." (Linux: the first one - fontconfig finds a match itself)
Procedure.s sZC_ThemeFirstFont(sList.s)
	Protected iIdx.i, iCount.i = CountString(sList, "|") + 1, sName.s

	For iIdx = 1 To iCount
		sName = Trim(StringField(sList, iIdx, "|"))

		CompilerIf #PB_Compiler_OS = #PB_OS_Windows

			If iZC_ThemeFontInstalled(sName)
				ProcedureReturn sName
			EndIf

		CompilerElse
			ProcedureReturn sName
		CompilerEndIf

	Next

	ProcedureReturn StringField(sList, iCount, "|")	; none found: the last (Windows finds something like it)
EndProcedure

; the modern UI font's name ("" on Linux = the system UI font)
Procedure.s sZC_ThemeUIFont()
	CompilerIf #PB_Compiler_OS = #PB_OS_Windows

		If gsZCThemeUIFont = ""
			gsZCThemeUIFont = sZC_ThemeFirstFont(#ZC_Theme_UIFont$ + "|" + #ZC_Theme_UIFontFallback$)
		EndIf

	CompilerEndIf
	ProcedureReturn gsZCThemeUIFont
EndProcedure

; the code font for the editor: the modern one when the modern look is on, else the one given (the user's)
Procedure.s sZC_ThemeCodeFont(sUser.s)

	If giZCModern = 0
		ProcedureReturn sUser
	EndIf

	If gsZCThemeCodeFont = ""
		gsZCThemeCodeFont = sZC_ThemeFirstFont(#ZC_Theme_CodeFont$ + "|" + #ZC_Theme_CodeFontFallback$)
	EndIf

	ProcedureReturn gsZCThemeCodeFont
EndProcedure

; the code font size: the modern one when the modern look is on, else the one given
Procedure.i iZC_ThemeCodeSize(iUser.i)

	If giZCModern
		ProcedureReturn #ZC_Theme_CodeFontSize
	EndIf

	ProcedureReturn iUser
EndProcedure

;- ----- [ZC-ModernSpace] spacing: list rows 24 px, panel tabs 32 px (Windows; Linux keeps GTK's own)

; the rows of one list / tree in the modern height, or back to their own (giZCModern = 0).
; ListIcon: a 1 x 24 image list gives every row 24 px (and a little room on the left); one with icons of its
; own (the Explorer file list) is left alone. The list view frees our image list itself when it is destroyed.
; [ZC-ModernTools] by its handle and kind (1 = list icon, 2 = tree, 3 = list box), for the controls of any window
Procedure ZC_ThemeRowsHwnd(hGadget.i, iKind.i)
	CompilerIf #PB_Compiler_OS = #PB_OS_Windows
		Protected hList.i, iHeight.i, iOld.i

		If hGadget = 0
			ProcedureReturn
		EndIf

		iHeight = DesktopScaledY(#ZC_Theme_RowHeight)

		Select iKind

			Case 1

				hList = GetProp_(hGadget, "ZCRowIL")

				If giZCModern

					If hList = 0 And SendMessage_(hGadget, #LVM_GETIMAGELIST, #LVSIL_SMALL, 0) = 0 And (GetWindowLongPtr_(hGadget, #GWL_STYLE) & #LVS_SHAREIMAGELISTS) = 0
						hList = ImageList_Create_(1, iHeight, #ILC_COLOR32, 1, 0)

						If hList
							SendMessage_(hGadget, #LVM_SETIMAGELIST, #LVSIL_SMALL, hList)
							SetProp_(hGadget, "ZCRowIL", hList)
						EndIf

					EndIf

				ElseIf hList

					If SendMessage_(hGadget, #LVM_GETIMAGELIST, #LVSIL_SMALL, 0) = hList	; [ZC-ModernTools] not when the list has its own icons since
						SendMessage_(hGadget, #LVM_SETIMAGELIST, #LVSIL_SMALL, 0)
					EndIf

					ImageList_Destroy_(hList)
					RemoveProp_(hGadget, "ZCRowIL")
					SendMessage_(hGadget, #WM_SETFONT, SendMessage_(hGadget, #WM_GETFONT, 0, 0), #True)	; rows measured again

				EndIf

			Case 2

				If giZCModern
					SendMessage_(hGadget, #TVM_SETITEMHEIGHT, iHeight, 0)
				Else
					SendMessage_(hGadget, #TVM_SETITEMHEIGHT, -1, 0)	; -1 = its own height again
				EndIf

			Case 3

				iOld = GetProp_(hGadget, "ZCRowLB")						; its own height, kept while modern

				If giZCModern

					If iOld = 0
						SetProp_(hGadget, "ZCRowLB", SendMessage_(hGadget, #LB_GETITEMHEIGHT, 0, 0))
					EndIf

					SendMessage_(hGadget, #LB_SETITEMHEIGHT, 0, iHeight)

				ElseIf iOld

					SendMessage_(hGadget, #LB_SETITEMHEIGHT, 0, iOld)
					RemoveProp_(hGadget, "ZCRowLB")

				EndIf

				InvalidateRect_(hGadget, #Null, #True)

		EndSelect

	CompilerEndIf
EndProcedure

Procedure ZC_ThemeRows(iGadget.i)

	If IsGadget(iGadget)

		Select GadgetType(iGadget)
			Case #PB_GadgetType_ListIcon							:	ZC_ThemeRowsHwnd(GadgetID(iGadget), 1)
			Case #PB_GadgetType_Tree, #PB_GadgetType_ExplorerTree	:	ZC_ThemeRowsHwnd(GadgetID(iGadget), 2)
			Case #PB_GadgetType_ListView							:	ZC_ThemeRowsHwnd(GadgetID(iGadget), 3)
		EndSelect

	EndIf

EndProcedure

;- ----- [ZC-ModernTools] every other IDE window (ZC tool windows, Find, Compiler Options ...): frame + row heights
;  A CBT hook (main thread) themes each PureBasic top-level window the first time it is activated; ZC_ThemeApply()
;  also does the ones open at that moment, or puts them back when the look is switched off. Fonts and sizes inside
;  the windows are left alone, so no layout gets tight.

CompilerIf #PB_Compiler_OS = #PB_OS_Windows

	#ZC_HCBT_DestroyWnd	= 4
	#ZC_HCBT_Activate	= 5

	#ZC_HCBT_CreateWnd	= 3	; [ZC-ModernAll]

	Declare ZC_FlatCtl_Window(hWnd.i)	; [ZC-ModernAll] ZC_FlatCtl.pb
	Declare ZC_FlatCtl_Wake()		; [ZC-ModernAll] ZC_FlatCtl.pb

	Global giZCThemeHook.i	; the CBT hook, 0 while the modern look is off

	; the kind of list a control is (see ZC_ThemeRowsHwnd()), 0 = none
	Procedure.i iZC_ThemeListKind(hWnd.i)
		Protected sClass.s = Space(64)

		GetClassName_(hWnd, @sClass, 63)

		Select LCase(PeekS(@sClass))
			Case "syslistview32"	:	ProcedureReturn 1
			Case "systreeview32"	:	ProcedureReturn 2
			Case "listbox"			:	ProcedureReturn 3
		EndSelect

		ProcedureReturn 0
	EndProcedure

	Procedure.i iZC_ThemeChildProc(hWnd.i, lParam.i)
		Protected iKind.i = iZC_ThemeListKind(hWnd), hList.i

		If lParam = 1																	; the window is going: our row image list freed if the list
			hList = GetProp_(hWnd, "ZCRowIL")											; took icons of its own over it (it frees its own list itself)

			If hList
				RemoveProp_(hWnd, "ZCRowIL")

				If SendMessage_(hWnd, #LVM_GETIMAGELIST, #LVSIL_SMALL, 0) <> hList
					ImageList_Destroy_(hList)
				EndIf

			EndIf

			RemoveProp_(hWnd, "ZCRowLB")
		ElseIf iKind
			ZC_ThemeRowsHwnd(hWnd, iKind)
		EndIf

		ProcedureReturn #True
	EndProcedure

	; a PureBasic top-level window other than the main one
	Procedure.i iZC_ThemeIsToolWindow(hWnd.i)
		Protected sClass.s = Space(64)

		If GetWindowLongPtr_(hWnd, #GWL_STYLE) & #WS_CHILD
			ProcedureReturn #False
		EndIf

		CompilerIf Defined(ZC_StandaloneDebugger, #PB_Constant) = #False	; [ZC-ModernAll] (the debugger's main window is an ordinary one)

			If IsWindow(#WINDOW_Main) And hWnd = WindowID(#WINDOW_Main)
				ProcedureReturn #False
			EndIf

		CompilerEndIf

		GetClassName_(hWnd, @sClass, 63)
		ProcedureReturn Bool(Left(PeekS(@sClass), 12) = "WindowClass_" Or PeekS(@sClass) = "InputRequester")	; [ZC-ModernAll] + InputRequester()
	EndProcedure

	; one window in the look now on / off (once each way)
	Procedure ZC_ThemeWindowHwnd(hWnd.i)

		If giZCModern

			If GetProp_(hWnd, "ZCThemed")
				ProcedureReturn
			EndIf

			SetProp_(hWnd, "ZCThemed", 1)

		Else

			If GetProp_(hWnd, "ZCThemed") = 0
				ProcedureReturn
			EndIf

			RemoveProp_(hWnd, "ZCThemed")

		EndIf

		ZC_ThemeFrameHwnd(hWnd)
		EnumChildWindows_(hWnd, @iZC_ThemeChildProc(), 0)
		ZC_FlatCtl_Window(hWnd)	; [ZC-ModernAll]
	EndProcedure

	Procedure.i iZC_ThemeCbtProc(iCode.i, wParam.i, lParam.i)

		If giZCModern And (iCode = #ZC_HCBT_Activate Or iCode = #ZC_HCBT_CreateWnd)	; [ZC-ModernAll] its controls may only be made after this
			ZC_FlatCtl_Wake()
		EndIf

		If iCode = #ZC_HCBT_Activate And giZCModern And GetProp_(wParam, "ZCThemed") = 0

			If iZC_ThemeIsToolWindow(wParam)
				ZC_ThemeWindowHwnd(wParam)
			EndIf

		ElseIf iCode = #ZC_HCBT_DestroyWnd And GetProp_(wParam, "ZCThemed")
			RemoveProp_(wParam, "ZCThemed")
			EnumChildWindows_(wParam, @iZC_ThemeChildProc(), 1)
		EndIf

		ProcedureReturn CallNextHookEx_(giZCThemeHook, iCode, wParam, lParam)
	EndProcedure

	Procedure.i iZC_ThemeThreadWinProc(hWnd.i, lParam.i)

		If iZC_ThemeIsToolWindow(hWnd)
			ZC_ThemeWindowHwnd(hWnd)
		EndIf

		ProcedureReturn #True
	EndProcedure

CompilerEndIf

; the hook on / off with the look, and the windows open now themed / put back (main thread)
Procedure ZC_ThemeWindows()
	CompilerIf #PB_Compiler_OS = #PB_OS_Windows

		If giZCModern And giZCThemeHook = 0
			giZCThemeHook = SetWindowsHookEx_(#WH_CBT, @iZC_ThemeCbtProc(), 0, GetCurrentThreadId_())
		ElseIf giZCModern = 0 And giZCThemeHook
			UnhookWindowsHookEx_(giZCThemeHook)
			giZCThemeHook = 0
		EndIf

		EnumThreadWindows_(GetCurrentThreadId_(), @iZC_ThemeThreadWinProc(), 0)

	CompilerEndIf
EndProcedure

; the tabs of a PanelGadget 32 px tall, or back to their own height (kept while modern)
Procedure ZC_ThemeTabs(iGadget.i)
	CompilerIf #PB_Compiler_OS = #PB_OS_Windows
		Protected hGadget.i, iOld.i, rcTab.RECT

		If IsGadget(iGadget) = 0 Or CountGadgetItems(iGadget) = 0
			ProcedureReturn
		EndIf

		hGadget	= GadgetID(iGadget)
		iOld	= GetProp_(hGadget, "ZCTabH")

		If giZCModern

			If iOld = 0 And SendMessage_(hGadget, #TCM_GETITEMRECT, 0, @rcTab)
				SetProp_(hGadget, "ZCTabH", rcTab\bottom - rcTab\top)
			EndIf

			SendMessage_(hGadget, #TCM_SETITEMSIZE, 0, DesktopScaledY(#ZC_Theme_HeaderHeight) << 16)	; MAKELPARAM(0, height)

		ElseIf iOld

			SendMessage_(hGadget, #TCM_SETITEMSIZE, 0, iOld << 16)
			RemoveProp_(hGadget, "ZCTabH")

		EndIf

	CompilerEndIf
EndProcedure

;- ----- [ZC-ModernTabs] file-type icons for the file tabs (a small square in the type's colour)

Global Dim arr_ZCThemeTabIcon.i(3)	; 0 .pb, 1 .pbi, 2 .pbf, 3 other - made when first needed, freed by ZC_ThemeFree()

; the ImageID of the file-type icon for a file tab, 0 when the modern look is off (= no icon)
Procedure.i iZC_ThemeTabIconID(sFileName.s)
	Protected iKind.i, iSize.i, iColour.i, iImage.i

	If giZCModern = 0
		ProcedureReturn 0
	EndIf

	Select LCase(GetExtensionPart(sFileName))
		Case "pb"	: iKind = 0 : iColour = gstZCTheme\lAccent
		Case "pbi"	: iKind = 1 : iColour = gstZCTheme\lFileInclude
		Case "pbf"	: iKind = 2 : iColour = gstZCTheme\lWarning
		Default		: iKind = 3 : iColour = gstZCTheme\lTextDim
	EndSelect

	iImage = arr_ZCThemeTabIcon(iKind)

	If iImage = 0
		iSize	= DesktopScaledX(16)
		iImage	= CreateImage(#PB_Any, iSize, iSize, 32, #PB_Image_Transparent)

		If iImage

			If StartDrawing(ImageOutput(iImage))
				DrawingMode(#PB_2DDrawing_AllChannels)
				RoundBox(iSize / 4, iSize / 4, iSize / 2, iSize / 2, DesktopScaledX(2), DesktopScaledY(2), iColour | $FF000000)
				StopDrawing()
			EndIf

			arr_ZCThemeTabIcon(iKind) = iImage
		EndIf

	EndIf

	If iImage
		ProcedureReturn ImageID(iImage)
	EndIf

	ProcedureReturn 0
EndProcedure

; frees what the theme made (called when the IDE closes)
Procedure ZC_ThemeFree()
	Protected iIdx.i

	CompilerIf #PB_Compiler_OS = #PB_OS_Windows	; [ZC-ModernTools] the window hook taken off

		If giZCThemeHook
			UnhookWindowsHookEx_(giZCThemeHook)
			giZCThemeHook = 0
		EndIf

	CompilerEndIf

	For iIdx = 0 To 3

		If arr_ZCThemeTabIcon(iIdx) And IsImage(arr_ZCThemeTabIcon(iIdx))
			FreeImage(arr_ZCThemeTabIcon(iIdx))
		EndIf

		arr_ZCThemeTabIcon(iIdx) = 0
	Next

EndProcedure

;- ----- apply

; puts the modern look on (giZCModern = 1) or takes it off (0) everywhere it is used so far.
; Called once the main window is open and again when Preferences change the switch. Main thread only.
; (The Tools panel lists follow through ToolsPanel_ApplyColors() / ZC_PanelFont_Put() when the panels are updated.)
CompilerIf Defined(ZC_StandaloneDebugger, #PB_Constant) = #False	; [ZC-ModernAll] (the IDE's gadgets)

Procedure ZC_ThemeApply()
	ZC_ThemeFrame(#WINDOW_Main)		; [ZC-ModernFrame] Phase 1.1
	ZC_ThemeRows(#GADGET_ZCLintList)	; [ZC-ModernSpace] Phase 1.3
	ZC_ThemeRows(#GADGET_ZCRefsList)	; [ZC-ModernSpace]
	ZC_ThemeTabs(#GADGET_ToolsPanel)	; [ZC-ModernSpace]
	ZC_ThemeWindows()					; [ZC-ModernTools] Phase 3.11: every other IDE window
EndProcedure

CompilerEndIf
