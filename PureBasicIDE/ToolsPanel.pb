; --------------------------------------------------------------------------------------------
;  Copyright (c) Fantaisie Software. All rights reserved.
;  Dual licensed under the GPL and Fantaisie Software licenses.
;  See LICENSE and LICENSE-FANTAISIE in the project root for license information.
; --------------------------------------------------------------------------------------------
;  [ZC-Licence] MODIFIED FILE - changed by Zeb & Claude (unofficial dark-mode IDE fork, not by Fantaisie Software).
;  Based on fantaisie-software/purebasic, branch devel, commit d6bf109 of 2026-11-18 ([ZC-Merge] merged 2026-11-20, first based on edb9c0e of 2026-10-08). Last modified 2026-12-09 ([ZC-ModernSpace] the Tools panel tabs 32 px in the modern look); 2026-12-01 ([ZC-PanelFont] a new panel font without making the panels again; [ZC-PrefTime] timing lines - temporary, taken out 02/12); before: 2026-11-30 ([ZC-PanelKeep] keep the tool panels on Apply; [ZC-ApplyTime] timing marks for the slow Apply - [ZC-LogsOut] removed again 2026-11-30); before: 2026-10-13.
;  Every change is marked [ZC-...]; see CHANGES-DarkMode.txt. Changes released under the GPL v3.
;  [ZC-Credit] Extra term for these changes (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------


; Current width of the tools panel (same formula as ToolsPanel_Hide)
;
Procedure GetToolsPanelWidth()
  If ToolsPanelSide = 0
    ProcedureReturn GadgetWidth(#GADGET_ToolsSplitter) - GetGadgetState(#GADGET_ToolsSplitter)
  Else
    ProcedureReturn GetGadgetState(#GADGET_ToolsSplitter)
  EndIf
EndProcedure

; Set the width of the tools panel (same formula as ToolsPanel_Show)
; Returns #True if the splitter moved: the current tool and the source container are then resized
; by the splitter event (or here on OS X, where SetGadgetState() sends no splitter event)
;
Procedure SetToolsPanelWidth(Width)
  Protected OldState = GetGadgetState(#GADGET_ToolsSplitter)
  
  If ToolsPanelSide = 0
    SetGadgetState(#GADGET_ToolsSplitter, GadgetWidth(#GADGET_ToolsSplitter) - Width)
  Else
    SetGadgetState(#GADGET_ToolsSplitter, Width)
  EndIf
  
  If GetGadgetState(#GADGET_ToolsSplitter) = OldState
    ProcedureReturn #False ; no change (same width, or clamped by the splitter)
  EndIf
  
  CompilerIf #CompileMac
    If ToolsPanelVisible And CurrentTool
      CurrentTool\ResizeHandler(GetPanelWidth(#GADGET_ToolsPanel), GetPanelHeight(#GADGET_ToolsPanel))
    EndIf
    If ErrorLogVisible = 0
      UpdateSourceContainer()
    EndIf
  CompilerEndIf
  
  ProcedureReturn #True
EndProcedure

; Store the current panel width in the displayed tool (call BEFORE CurrentTool changes)
;
Procedure RememberToolWidth()
  Protected *Tool.ToolsPanelEntry = CurrentTool
  Protected Width
  If *Tool And ToolsPanelWidthsReady And ToolsPanelMode And ToolsPanelVisible
    Width = GetToolsPanelWidth()
    If Width >= #ToolsPanel_MinStoredWidth
      *Tool\PanelWidth = Width
    EndIf
  EndIf
EndProcedure

; Apply the stored width of the displayed tool (CurrentTool).
; No stored width: use the panel width from the preferences (ToolsPanelWidth).
; Returns #True if the panel width changed (see SetToolsPanelWidth()): the tool is then already resized.
;
Procedure ApplyToolWidth()
  Protected *Tool.ToolsPanelEntry = CurrentTool
  If *Tool And ToolsPanelWidthsReady And ToolsPanelMode And ToolsPanelVisible
    If *Tool\PanelWidth > 0
      ProcedureReturn SetToolsPanelWidth(*Tool\PanelWidth)
    Else
      ProcedureReturn SetToolsPanelWidth(ToolsPanelWidth)
    EndIf
  EndIf
  ProcedureReturn #False
EndProcedure

; PanelOnly: only select the tool if it is in the tools panel (no separate window, and an auto-hidden panel stays hidden)
;
Procedure ActivateTool(Name$, PanelOnly = #False)
  Protected Opened, *PanelToolData.ToolsPanelEntry, Flags, Title$, WindowWidth, WindowHeight, Window
  Protected Tool.ToolsPanelInterface, Height
  
  Opened = 0
  
  If ToolsPanelMode
    ; try the tools in the panel first
    ;
    ForEach UsedPanelTools()
      *PanelToolData.ToolsPanelEntry = UsedPanelTools()
      If *PanelToolData\ToolID$ = Name$
        ; Only switch if it's not already the displayed tool, as the resize can force a full redraw of the tool
        If CurrentTool <> UsedPanelTools() Or GetGadgetState(#GADGET_ToolsPanel) <> ListIndex(UsedPanelTools())
          RememberToolWidth() ; width of the tool we leave (CurrentTool is still the old one)
          SetGadgetState(#GADGET_ToolsPanel, ListIndex(UsedPanelTools()))
          CurrentTool = UsedPanelTools()
          If ApplyToolWidth() = #False ; else the tool is resized by the splitter event
            CurrentTool\ResizeHandler(GetPanelWidth(#GADGET_ToolsPanel), GetPanelHeight(#GADGET_ToolsPanel))
          EndIf
        EndIf
        Opened = 1
        Break
      EndIf
    Next UsedPanelTools()
    
    If Opened And PanelOnly = #False And ToolsPanelAutoHide And ToolsPanelVisible = 0
      If ToolsPanelHideDelay < 2500
        ToolsPanelHideTime.q = ElapsedMilliseconds() + 2500 ; stay open for at least 2.5 seconds!
      Else
        ToolsPanelHideTime.q = ElapsedMilliseconds() + ToolsPanelHideDelay
      EndIf
      ToolsPanel_Show()
    EndIf
  EndIf
  
  If Opened = 0 And PanelOnly = #False
    
    ; now try the rest and open in external window
    ;
    ForEach AvailablePanelTools()
      If AvailablePanelTools()\ToolID$ = Name$
        If AvailablePanelTools()\IsSeparateWindow
          HideWindow(AvailablePanelTools()\ToolWindowID, #False) ; the window is only hidden when closed
          SetWindowForeground(AvailablePanelTools()\ToolWindowID) ; also activates it (not possible on Wayland, see LinuxExtensions.pb)
        Else
          
          ; Created invisible, and shown once the tool is created and resized, to avoid displaying it while being built
          Flags = #PB_Window_SystemMenu|#PB_Window_SizeGadget|#PB_Window_MinimizeGadget|#PB_Window_MaximizeGadget|#PB_Window_Invisible
          If AvailablePanelTools()\ToolWindowX = 0
            Flags | #PB_Window_ScreenCentered
          EndIf
          
          If AvailablePanelTools()\ExternalPlugin
            Title$ = AvailablePanelTools()\PanelTitle$
          Else
            Title$ = Language("ToolsPanel", AvailablePanelTools()\PanelTitle$)
          EndIf
          
          WindowWidth = AvailablePanelTools()\ToolWindowWidth
          If WindowWidth < AvailablePanelTools()\ToolMinWindowWidth
            WindowWidth = AvailablePanelTools()\ToolMinWindowWidth
          EndIf
          
          WindowHeight = AvailablePanelTools()\ToolWindowHeight
          If WindowHeight < AvailablePanelTools()\ToolMinWindowHeight
            WindowHeight = AvailablePanelTools()\ToolMinWindowHeight
          EndIf
          
          Window = OpenWindow(#PB_Any, AvailablePanelTools()\ToolWindowX, AvailablePanelTools()\ToolWindowY, WindowWidth, WindowHeight, Title$, Flags)
          If Window
            EnsureWindowOnDesktop(Window)
            WindowBounds(Window, AvailablePanelTools()\ToolMinWindowWidth, AvailablePanelTools()\ToolMinWindowHeight, #PB_Ignore, #PB_Ignore)
            
            AvailablePanelTools()\IsSeparateWindow = 1
            AvailablePanelTools()\ToolWindowID = Window
            Tool.ToolsPanelInterface = @AvailablePanelTools()
            Tool\CreateFunction()
            
            If #DEFAULT_CanWindowStayOnTop
              ;               CompilerIf #CompileWindows
              ;                 AvailablePanelTools()\ToolStayOnTop = CheckBoxGadget(#PB_Any, 5, WindowHeight(Window)-23, WindowWidth(Window)-10, 23, Language("Misc","StayOnTop"))
              ;               CompilerElse
              ;                 AvailablePanelTools()\ToolStayOnTop = CheckBoxGadget(#PB_Any, 5, WindowHeight(Window)-25, WindowWidth(Window)-10, 25, Language("Misc","StayOnTop"))
              ;               CompilerEndIf
              AvailablePanelTools()\ToolStayOnTop = CheckBoxGadget(#PB_Any, 5, WindowHeight(Window)-25, WindowWidth(Window)-10, 25, Language("Misc","StayOnTop"))
              Height = GetRequiredHeight(AvailablePanelTools()\ToolStayOnTop)
              ResizeGadget(AvailablePanelTools()\ToolStayOnTop, 5, WindowHeight(Window)-Height-5, WindowWidth(Window)-10, Height)
              SetGadgetState(AvailablePanelTools()\ToolStayOnTop, AvailablePanelTools()\IsToolStayOnTop)
              SetWindowStayOnTop(Window, AvailablePanelTools()\IsToolStayOnTop)
              Tool\ResizeHandler(WindowWidth(Window), WindowHeight(Window)-Height-5)
            Else
              Tool\ResizeHandler(WindowWidth(Window), WindowHeight(Window))
            EndIf

            HideWindow(Window, #False)
          EndIf
        EndIf
        
        Break
      EndIf
    Next AvailablePanelTools()
    
  EndIf
  
EndProcedure

; Creates the "hidden panel" image. This procedure is used on OSX, and as fallback for the other os
;
Procedure ToolsPanel_CreateFake_Default()
  
  CatchImage(#IMAGE_ToolsPanelRight, ?Image_ToolsPanelRight)
  CatchImage(#IMAGE_ToolsPanelLeft, ?Image_ToolsPanelLeft)
  
  If ToolsPanelSide = 0
    ImageGadget(#GADGET_ToolsPanelFake, 0, 0, 0, 0, ImageID(#IMAGE_ToolsPanelRight))
  Else
    ImageGadget(#GADGET_ToolsPanelFake, 0, 0, 0, 0, ImageID(#IMAGE_ToolsPanelLeft))
  EndIf
  ToolsPanelHiddenWidth = 16
  
EndProcedure


; Special Windows procedure for the vertical.
; Does not work on XP, so windows still needs the default fallback
;
CompilerIf #CompileWindows
  Procedure ToolsPanel_CreateFake_Windows()
    Protected style, FontID, *ToolData.ToolsPanelEntry, Text$, panelitem.TC_ITEM
    
    #TCS_VERTICAL = $80
    #TCS_RIGHT = $2
    
    ; on windows we have a special replacement for the hidden panel (= vertical tab)
    ; which does not work on XP.
    ; Intrestingly, this works ok on vista (though the gadget is displayed without skins there)
    If OSVersion() <> #PB_OS_Windows_XP
      
      ; this frees the old fake panel created below as well, as it is its child.
      ;
      ContainerGadget(#GADGET_ToolsPanelFake, 0, 0, 0, 0)
      CloseGadgetList()
      
      If ToolsPanelSide = 0
        style = #TCS_RIGHT
      Else
        style = 0
      EndIf
      
      
      FakeToolsPanelID = CreateWindowEx_(0, "SysTabControl32", "", #WS_VISIBLE|#WS_OVERLAPPED|#WS_CHILD|#WS_CLIPSIBLINGS|#TCS_MULTILINE|#TCS_VERTICAL|style, 0, 0, 0, 0, GadgetID(#GADGET_ToolsPanelFake), 0, GetModuleHandle_(#Null$) , 0)
      If FakeToolsPanelID
        
        ; we use MS Sans serif for the vertical panel, as any other try to modify the
        ; system default font looks ugly.
        ; all this will not be done on XP anyway (were there is another default font)
        ;
		Static iZCPanelFont.i		; [ZC-PBLeaks] loaded once (was a new font each time the panel was made, never freed)

		If iZCPanelFont = 0
			iZCPanelFont = LoadFont(#PB_Any, "MS Sans Serif", 10, #PB_Font_HighQuality)
		EndIf

		If iZCPanelFont
			FontID = FontID(iZCPanelFont)
		Else
			FontID = GetStockObject_(#DEFAULT_GUI_FONT)
		EndIf

        SendMessage_(FakeToolsPanelID, #WM_SETFONT, FontID, 0)
        
        ForEach UsedPanelTools()
          *ToolData.ToolsPanelEntry = UsedPanelTools()
          If *ToolData\ExternalPlugin
            Text$ = *ToolData\PanelTitle$
          Else
            Text$ = Language("ToolsPanel", *ToolData\PanelTitle$)
          EndIf
          
          panelitem.TC_ITEM\mask = #TCIF_TEXT
          panelitem\pszText = @Text$
          SendMessage_(FakeToolsPanelID, #TCM_INSERTITEM, ListIndex(UsedPanelTools()), @panelitem)
          
        Next UsedPanelTools()
        
      EndIf
      
      ToolsPanelHiddenWidth = 25 ; width of the vertical panel
    Else
      ; use the fallback procedure on XP
      ToolsPanel_CreateFake_Default()
      
    EndIf
    
  EndProcedure
CompilerEndIf

; Special linux procedure for the vertical panel
;
CompilerIf #CompileLinuxGtk
  
  ImportC ""
    gtk_label_set_angle_(*Label.GtkWidget, angle.d) As "gtk_label_set_angle" ; Gtk 2.6+
  EndImport
  
  Procedure ToolsPanel_CreateFake_Linux(IsUpdate)
    Protected *ToolData.ToolsPanelEntry, *LabelContainer.GtkWidget, *Children, *Label.GtkWidget
    
    PanelGadget(#GADGET_ToolsPanelFake, 0, 0, 0, 0)
    
    ; If the gadget is visible (toolspanel update), then we get the same warning as mentioned below
    ; So just hide it (this is done after creation anyway, so it does not hurt)
    If IsUpdate
      HideGadget(#GADGET_ToolsPanelFake, 1)
    EndIf
    
    ForEach UsedPanelTools()
      *ToolData.ToolsPanelEntry = UsedPanelTools()
      If *ToolData\ExternalPlugin
        AddGadgetItem(#GADGET_ToolsPanelFake, -1, *ToolData\PanelTitle$)
      Else
        AddGadgetItem(#GADGET_ToolsPanelFake, -1, Language("ToolsPanel", *ToolData\PanelTitle$))
      EndIf
      
      ; set the needed orientation for the tab label
      ; Note that the actual label is now inside a container (because of image support)
      ;
      *LabelContainer.GtkWidget = gtk_notebook_get_tab_label_(GadgetID(#GADGET_ToolsPanelFake), gtk_notebook_get_nth_page_(GadgetID(#GADGET_ToolsPanelFake), ListIndex(UsedPanelTools())))
      *Children = gtk_container_get_children_(*LabelContainer)
      *Label.GtkWidget = g_list_nth_data_(*Children, 1) ; label is the second child (image slot is always present)
      g_list_free_(*Children)                           ; free this list
      
      If ToolsPanelSide = 0
        gtk_label_set_angle_(*Label, 270)
      Else
        gtk_label_set_angle_(*Label, 90)
      EndIf
    Next UsedPanelTools()
    
    CloseGadgetList()
    
    ; make it vertical
    ;
    If ToolsPanelSide = 0
      gtk_notebook_set_tab_pos_(GadgetID(#GADGET_ToolsPanelFake), #GTK_POS_RIGHT)
    Else
      gtk_notebook_set_tab_pos_(GadgetID(#GADGET_ToolsPanelFake), #GTK_POS_LEFT)
    EndIf
    
    ; Note: ToolsPanelHiddenWidth cannot be set here, as the window is not shown
    ;  yet, and there is no way to calculate the tab height. This variable is set
    ;  in the main source when the PanelTabHeight is calculated as well.
    ;
    ; Note: We have to set this to a high enough value for the startup, else we get
    ;  a gtk warning by some theme engine (CRITICAL **: clearlooks_style_draw_box_gap: assertion `width >= -1' failed)
    ;  The real value is set later in PureBasic.pb
    ;
    If IsUpdate = #False
      ToolsPanelHiddenWidth = 50
    EndIf
        
  EndProcedure
CompilerEndIf


Procedure ToolsPanel_Create(IsUpdate)
  Protected *ToolData.ToolsPanelEntry, PanelTool.ToolsPanelInterface
  
  UseGadgetList(WindowID(#WINDOW_Main))
  
  ; create the gadget that represents the "hidden" panel
  ;
  CompilerSelect #PB_Compiler_OS
    CompilerCase #PB_OS_Windows: ToolsPanel_CreateFake_Windows()
    CompilerCase #PB_OS_Linux
      CompilerIf #CompileLinuxGtk
        ToolsPanel_CreateFake_Linux(IsUpdate)
      CompilerElse
        ToolsPanel_CreateFake_Default()
      CompilerEndIf
    CompilerCase #PB_OS_MacOS:   ToolsPanel_CreateFake_Default() ; use same as windows fallback
  CompilerEndSelect
  
  HideGadget(#GADGET_ToolsPanelFake, 1)
  
  If ToolsPanelMode
    
    If IsGadget(#GADGET_ToolsPanel) ; we do not destroy the gadget anymore
      OpenGadgetList(#GADGET_ToolsPanel)
    Else
      PanelGadget(#GADGET_ToolsPanel, 0, 0, 0, 0)
    EndIf
    
    ForEach UsedPanelTools()
      *ToolData.ToolsPanelEntry = UsedPanelTools()
      
      If *ToolData\ExternalPlugin
        AddGadgetItem(#GADGET_ToolsPanel, -1, *ToolData\PanelTitle$)
      Else
        AddGadgetItem(#GADGET_ToolsPanel, -1, Language("ToolsPanel", *ToolData\PanelTitle$))
      EndIf
      PanelTool.ToolsPanelInterface = UsedPanelTools()
      PanelTool\CreateFunction()
    Next UsedPanelTools()
    
    FirstElement(UsedPanelTools())  ; set the current tool.. very important!
    CurrentTool = UsedPanelTools()
    
    CloseGadgetList()
    
    CompilerIf #CompileWindows
      SetWindowLongPtr_(GadgetID(#GADGET_ToolsPanel), #GWL_STYLE, GetWindowLongPtr_(GadgetID(#GADGET_ToolsPanel), #GWL_STYLE) | #TCS_MULTILINE)
    CompilerEndIf
		ZC_ThemeTabs(#GADGET_ToolsPanel)	; [ZC-ModernSpace] the tabs 32 px tall in the modern look
    
  Else
    If IsGadget(#GADGET_ToolsPanel) = 0
      PanelGadget(#GADGET_ToolsPanel, 0, 0, 0, 0) ; still create the gadget if we do not need a panel
      CloseGadgetList()
    EndIf
    HideGadget(#GADGET_ToolsPanel, 1)
    CurrentTool = 0 ; no tool is displayed anymore
    
  EndIf

	gsZCPanelBuilt = sZC_PanelSig(#False)	; [ZC-PanelKeep] what these panels were made with
	gsZCPanelBuiltNoFont = sZC_PanelSig(#False, #True)	; [ZC-PanelFont]
  
EndProcedure

Procedure ToolsPanel_Update()
  Protected *ToolData.ToolsPanelEntry, PanelTool.ToolsPanelInterface, Tool.ToolsPanelInterface
  Protected Window, OldSide, DummyGadget, FirstGadget, SecondGadget
  Protected PanelKeepWidth	; [ZC-Explicit] 18/12/2026 were undeclared (EnableExplicit)

	; [ZC-PanelKeep] added 30/11/2026 - Preferences applied but nothing the panels show changed (ApplyPreferences() decided):
	; keep them - rebuilding meant destroying and refilling the Templates tree, 12 s with the module templates
	If gbZCPanelsKeep And IsGadget(#GADGET_ToolsPanel)
		gbZCPanelsKeep = #False

		If ToolsPanelVisible And CurrentTool
			CurrentTool\ResizeHandler(GetPanelWidth(#GADGET_ToolsPanel), GetPanelHeight(#GADGET_ToolsPanel))
		EndIf

		ProcedureReturn
	EndIf

	gbZCPanelsKeep = #False

	CompilerIf #CompileWindows
		; [ZC-PanelFont] added 01/12/2026 - only the panels' font changed: put it on the gadgets they already have
		If gbZCPanelsFontOnly And IsGadget(#GADGET_ToolsPanel)
			gbZCPanelsFontOnly = #False
			ZC_PanelFont_Reapply()
			gsZCPanelBuilt = sZC_PanelSig(#False)

			If ToolsPanelVisible And CurrentTool
				CurrentTool\ResizeHandler(GetPanelWidth(#GADGET_ToolsPanel), GetPanelHeight(#GADGET_ToolsPanel))
			EndIf

			ProcedureReturn
		EndIf
	CompilerEndIf

	gbZCPanelsFontOnly = #False
	ClearMap(gmp_ZCPanelGadgets())	; [ZC-PanelFont] the panels are made again: their gadgets are noted again
	ClearMap(gmp_ZCPanelFontLater())	; [ZC-PanelFontLater] (and made with the font)
  
  ; because you can also change the order of items in the ToolsPanel completely,
  ; we destroy the whole ToolsPanel and recreate it.
  ;
  RememberToolWidth() ; keep the width of the tool shown before the update
  
  ForEach UsedPanelTools()
    *ToolData.ToolsPanelEntry = UsedPanelTools()
    If *ToolData\NeedDestroyFunction
      PanelTool.ToolsPanelInterface = UsedPanelTools()
      PanelTool\DestroyFunction()
    EndIf
  Next UsedPanelTools()
  
  ClearList(UsedPanelTools())
  
  If IsGadget(#GADGET_ToolsPanel)
    ClearGadgetItems(#GADGET_ToolsPanel) ; no more freegadget
  EndIf
  
  If ListSize(NewUsedPanelTools()) > 0
    ToolsPanelMode = 1
  Else
    ToolsPanelMode = 0
  EndIf
  
  ; Close any tools in external tool windows to avoid any conflicts
  ;
  ForEach AvailablePanelTools()
    If AvailablePanelTools()\IsSeparateWindow
      If AvailablePanelTools()\NeedDestroyFunction
        Tool.ToolsPanelInterface = @AvailablePanelTools()
        Tool\DestroyFunction()
      EndIf
      
      If MemorizeWindow And IsWindowMinimized(AvailablePanelTools()\ToolWindowID) = 0 And IsWindowMaximized(AvailablePanelTools()\ToolWindowID) = 0
        Window = AvailablePanelTools()\ToolWindowID
        AvailablePanelTools()\ToolWindowX     = WindowX(Window)
        AvailablePanelTools()\ToolWindowY      = WindowY(Window)
        AvailablePanelTools()\ToolWindowWidth  = WindowWidth(Window)
        AvailablePanelTools()\ToolWindowHeight = WindowHeight(Window)
      EndIf
      CloseWindow(AvailablePanelTools()\ToolWindowID)
      AvailablePanelTools()\ToolWindowID = -1
      AvailablePanelTools()\IsSeparateWindow = 0
    EndIf
  Next AvailablePanelTools()
  
  ; copy the NewUsedPanelTools() to the UsedPanelTools()
  ;
  ForEach NewUsedPanelTools()
    AddElement(UsedPanelTools())
    UsedPanelTools() = NewUsedPanelTools()
  Next NewUsedPanelTools()
  
  ; now re-create the whole thing
  ;
  ToolsPanel_Create(#True)
  
  ; Swap the gadgets in the splitter if the Toolspanelside changed.
  ; we need to check which is the toolspanel, as ToolsPanelSide is already updated,
  ; we cannot use that one to know where the panel is now :)
  ;
  If GadgetType(GetGadgetAttribute(#GADGET_ToolsSplitter, #PB_Splitter_FirstGadget)) = #PB_GadgetType_Panel
    OldSide = 1
  Else
    OldSide = 0
  EndIf
  
  If OldSide <> ToolsPanelSide
    PanelKeepWidth = GadgetWidth(#GADGET_ToolsPanel) ; [ZC-PanelSide] real width before the swap
    
    ; create a dummy gadget for the swap
    DummyGadget = ContainerGadget(#PB_Any, 0, 0, 0, 0)
    CloseGadgetList()
    
    FirstGadget  = GetGadgetAttribute(#GADGET_ToolsSplitter, #PB_Splitter_FirstGadget)
    SecondGadget = GetGadgetAttribute(#GADGET_ToolsSplitter, #PB_Splitter_SecondGadget)
    
    SetGadgetAttribute(#GADGET_ToolsSplitter, #PB_Splitter_FirstGadget, DummyGadget)
    SetGadgetAttribute(#GADGET_ToolsSplitter, #PB_Splitter_SecondGadget, FirstGadget)
    SetGadgetAttribute(#GADGET_ToolsSplitter, #PB_Splitter_FirstGadget, SecondGadget)
    
    ; reverse the sizes as well
    ; [ZC-PanelSide] was: SetGadgetState(splitter, GadgetWidth(splitter) - GetGadgetState(splitter)) (mixed units)
    If ToolsPanelVisible
      ToolsPanel_ApplyWidth(PanelKeepWidth)
    EndIf
    
    FreeGadget(DummyGadget)
  EndIf
  
  ApplyToolWidth() ; CurrentTool is the first tool of the new list: its own width, else the preferences one
  
  If ToolsPanelVisible = 0
    HideGadget(#GADGET_ToolsPanelFake, 0)
  EndIf
  
  If ToolsPanelAutoHide Or  ToolsPanelMode = 0 ; hide the panel if we do not need it
    ToolsPanel_Hide()
  ElseIf ToolsPanelMode
    ToolsPanel_Show()
  EndIf
  
  ; Resize the currently displayed tool
  ;
  If ToolsPanelVisible And CurrentTool
    CurrentTool\ResizeHandler(GetPanelWidth(#GADGET_ToolsPanel), GetPanelHeight(#GADGET_ToolsPanel))
  EndIf
EndProcedure

; checks the autohide state of the ToolsPanel.
; If ToolsPanelAutoHide is set, the OS specific Event code must ensure that
; this is called either on any mouse movement or in a timer interval
; to ensure correct updates of this
;
Procedure ToolsPanel_CheckAutoHide()
  Protected MouseX, Offset, PanelWidth
  
  If ToolsPanelAutoHide And ToolsPanelMode
    MouseX = WindowMouseX(#WINDOW_Main)
    
    If MouseX <> -1 And WindowMouseY(#WINDOW_Main) <> -1 ; do nothing if mouse is outside of the window
      
      ; Convert cursor X position from physical to logical pixels to ensure that scale is
      ; consistent with editor and tool-panel widths.
      ; This must be done only after it's determined to be in-frame; unscaling prior will
      ; result in failure at high scale factors (where -1 becomes 0).
      ;
      CompilerIf #CompileWindows
        MouseX = DesktopUnscaledX(MouseX)
      CompilerEndIf

      If ToolsPanelSide = 0 ; right side
        Offset = EditorWindowWidth - MouseX
      Else
        Offset = MouseX
      ; [ZC-Merge2] [ZC-PanelWidth] measured ToolsPanelWidth here; upstream #548 keeps ToolsPanelWidth as the preferences width now (GetToolsPanelWidth() below)
      EndIf
      PanelWidth = GetToolsPanelWidth() ; not ToolsPanelWidth, which keeps the preferences width
      
      ;Debug "Width: " + Str(PanelWidth) + ", X: "+Str(Offset)
      
      If ToolsPanelVisible And Offset > PanelWidth + 40
        If ToolsPanelHideTime = 0 ; first time the panel was left
          ToolsPanelHideTime.q = ElapsedMilliseconds() + ToolsPanelHideDelay
        ElseIf ToolsPanelHideTime < ElapsedMilliseconds() ; the hide timeout has passed
          ToolsPanel_Hide()
          ToolsPanelHideTime = 0
        EndIf
        
      ElseIf ToolsPanelVisible = 0 And Offset < ToolsPanelHiddenWidth
        ToolsPanel_Show()
        ToolsPanelHideTime = 0
        
      EndIf
      
    EndIf
    
  EndIf
EndProcedure

; [ZC-PanelWidth] Set the tools panel to a wanted width (in logical pixels).
;   The old code mixed GadgetWidth() of the splitter with Get/SetGadgetState() of
;   the splitter. If those two are not in the same units (DPI scaling) or the
;   splitter was not at its final size yet, the saved width drifted each session.
;   Here we set the splitter, then MEASURE the panel gadget itself and nudge the
;   splitter until the panel really is the wanted width, so the units don't matter.
;
Procedure ToolsPanel_ApplyWidth(Width)
  Protected OldState, Try, Diff	; [ZC-Explicit] 18/12/2026 were undeclared (EnableExplicit) (Diff added 19/12/2026)
  
  If Width < 30 ; same as the splitter minimum size
    Width = 30
  EndIf
  
  If ToolsPanelSide = 0 ; right side
    SetGadgetState(#GADGET_ToolsSplitter, GadgetWidth(#GADGET_ToolsSplitter) - Width)
  Else
    SetGadgetState(#GADGET_ToolsSplitter, Width)
  EndIf
  
  For Try = 1 To 5
    
    Diff = GadgetWidth(#GADGET_ToolsPanel) - Width
    If Diff = 0
      Break
    EndIf
    
    OldState = GetGadgetState(#GADGET_ToolsSplitter)
    If ToolsPanelSide = 0
      SetGadgetState(#GADGET_ToolsSplitter, OldState + Diff)
    Else
      SetGadgetState(#GADGET_ToolsSplitter, OldState - Diff)
    EndIf
    
    If GetGadgetState(#GADGET_ToolsSplitter) = OldState ; hit a minimum/maximum, can't get closer
      Break
    EndIf
    
  Next Try
  
EndProcedure

Procedure ToolsPanel_Hide()
  Protected State
  
  CompilerIf #CompileWindows
    If FakeToolsPanelID
      SendMessage_(FakeToolsPanelID, #TCM_SETCURSEL, GetGadgetState(#GADGET_ToolsPanel), 0)
    EndIf
  CompilerEndIf
  
  CompilerIf #CompileLinuxGtk
    If GadgetType(#GADGET_ToolsPanelFake) = #PB_GadgetType_Panel ; check if we used the vertical panel
      SetGadgetState(#GADGET_ToolsPanelFake, GetGadgetState(#GADGET_ToolsPanel))
    EndIf
  CompilerEndIf
  
  If ToolsPanelVisible ; no check for ToolsPanelMode here, as we call this to hide the panel when ToolsPanelMode = 0
    RememberToolWidth()
    If ErrorLogVisible
      State = GetGadgetState(#GADGET_LogSplitter) ; somehow the reparenting makes the slider jump in the second splitter on linux, so only reset it after ResizeWindow()
    EndIf
    
    CompilerIf #CompileWindows
      ; Temporarily disable painting to avoid flickering while reparenting.
      SendMessage_(WindowID(#WINDOW_Main), #WM_SETREDRAW, #False, 0)
    CompilerEndIf
    
    ToolsPanelWidth_Hidden = GadgetWidth(#GADGET_ToolsPanel) ; [ZC-PanelWidth] remember the real panel width
    
    If ToolsPanelSide = 0
      SetGadgetAttribute(#GADGET_ToolsSplitter, #PB_Splitter_FirstGadget, #GADGET_ToolsDummy)
    Else
      SetGadgetAttribute(#GADGET_ToolsSplitter, #PB_Splitter_SecondGadget, #GADGET_ToolsDummy)
    EndIf
    
    ToolsPanelVisible = 0
    HideGadget(#GADGET_ToolsPanelFake, 0)
    ResizeMainWindow()
    CompilerIf #CompileWindows
      ; Restore painting to have updated visuals reflected.
      SendMessage_(WindowID(#WINDOW_Main), #WM_SETREDRAW, #True, 0)
    CompilerEndIf
    HideGadget(#GADGET_ToolsSplitter, 1)
    
    If ErrorLogVisible
      SetGadgetState(#GADGET_LogSplitter, State)
    EndIf
  EndIf
  
EndProcedure

Procedure ToolsPanel_Show()
  Protected State, OldGadget
  
  If ToolsPanelVisible = 0 And ToolsPanelMode
    If ErrorLogVisible
      State = GetGadgetState(#GADGET_LogSplitter) ; somehow the reparenting makes the slider jump in the second splitter on linux, so only reset it after ResizeWindow()
      OldGadget = #GADGET_LogSplitter
    Else
      OldGadget = #GADGET_SourceContainer
    EndIf
    
    HideGadget(#GADGET_ToolsSplitter, 0)
    
    If ToolsPanelSide = 0
      SetGadgetAttribute(#GADGET_ToolsSplitter, #PB_Splitter_FirstGadget, OldGadget)
    Else
      SetGadgetAttribute(#GADGET_ToolsSplitter, #PB_Splitter_SecondGadget, OldGadget)
    EndIf
    
    ToolsPanelVisible = 1
    HideGadget(#GADGET_ToolsPanelFake, 1)
    ResizeMainWindow()
    
    ; apply the old state again.
    ToolsPanel_ApplyWidth(ToolsPanelWidth_Hidden) ; [ZC-PanelWidth]
      ApplyToolWidth() ; width of the displayed tool, if it has one  [ZC-Merge2] upstream #548, after our [ZC-PanelWidth] setter
    
    If ErrorLogVisible
      SetGadgetState(#GADGET_LogSplitter, State)
    EndIf
  EndIf
  
EndProcedure

DataSection
  
  Image_ToolsPanelRight:
    IncludeBinary "data/ToolsPanelRight.png"
  
  Image_ToolsPanelLeft:
    IncludeBinary "data/ToolsPanelLeft.png"
  
EndDataSection
