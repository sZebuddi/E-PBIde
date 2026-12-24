; --------------------------------------------------------------------------------------------
;  Copyright (c) Fantaisie Software. All rights reserved.
;  Dual licensed under the GPL and Fantaisie Software licenses.
;  See LICENSE and LICENSE-FANTAISIE in the project root for license information.
; --------------------------------------------------------------------------------------------
;  [ZC-Licence] MODIFIED FILE - changed by Zeb & Claude (unofficial dark-mode IDE fork, not by Fantaisie Software).
;  Based on fantaisie-software/purebasic, branch devel, commit edb9c0e of 2026-10-08. Last modified 2026-12-23 ([ZC-LintFolder] a file's date and size from its folder's listing, read once); 2026-12-09 ([ZC-ModernFlat] icon bar, filter box and Regex flat in the modern look); 2026-11-25 08:35 UK ([ZC-SBuild] Copy to clipboard builds the list with the StringBuilder); 2026-11-25 02:20 UK ([ZC-IncTrail] the include trail followed upwards too, with no project: files that
;  include the active one are searched as well); 2026-11-24 17:37 UK ([ZC-ProcFilter] the filter:
;  plain text, * ? wildcards or a regex - a Regex tick box beside it); 2026-10-26.
;  Every change is marked [ZC-...]; see CHANGES-DarkMode.txt. Changes released under the GPL v3.
;  [ZC-Credit] Extra term for these changes (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------

; The index of the columns for the ListIconView gadget.
Enumeration ProcedureBrowserColumn
  #ProcedureBrowserColumnName
EndEnumeration

; For the list with the names or texts and colors that are colored in the procedure browser.
Structure ProcedureBrowserItemColor
  Text$
  BackColor.i
  FrontColor.i
EndStructure

; The list with the texts and colors of the entries that are colored in the procedure browser.
; The content of the list is saved in the preferences and also filled from there.
Global NewList ProcedureBrowserItemColorList.ProcedureBrowserItemColor()

; Filter text for the procedure list.
Global ProcedureBrowserFilterText$
Global ProcedureBrowserFilter.i

; The status of the buttons. The status is saved in the preference and also loaded.
Global ProcedureBrowserHideModuleName
Global ProcedureBrowserHighlightProcedure
Global ProcedureBrowserScrollProcedure
Global ProcedureBrowserEnableFolding
Global ProcedureBrowserSwitchButtons

; The time interval in milliseconds for the timer. The intervall is saved in the preference and also loaded.
Global ProcedureBrowserHighlightTimer
Global ProcedureBrowserHighlightTimerForce

; The colors for the currently selected entry and comments in the procedure browser.
Global ProcedureBrowserHighlightFrontColor
Global ProcedureBrowserHighlightBackColor
Global ProcedureBrowserCommentFrontColor
Global ProcedureBrowserCommentBackColor

; Variables for managing the previous and currently selected entry in the procedure browser.
Global ProcedureBrowserPreviousBackColor
Global ProcedureBrowserPreviousFrontColor
Global ProcedureBrowserPreviousIndex
Global ProcedureBrowserPreviousType
Global ProcedureBrowserCurrentIndex

Global Backup_ProcedureMulticolor
Global Backup_ProcedureBrowserSort, Backup_DisplayProtoType

;- Functions for coloring, automatic selection and scrolling of entries in the Procezdur browser.

Procedure ProcedureBrowser_DisableColorButtons(Type.i)
  Protected State
  ; Only activate the buttons for coloring for procedures, macros and markers.
  
  State = Bool(Not (Type = 0 Or Type = 1 Or Type = 2))
  DisableGadget(#GADGET_ProcedureBrowser_FrontColor, State)
  DisableGadget(#GADGET_ProcedureBrowser_BackColor, State)
  DisableGadget(#GADGET_ProcedureBrowser_RestoreColor, State)	
  
EndProcedure


Procedure.i ProcedureBrowser_IsLineInside(Line.i, Type.i)
  Protected Index, Counter
  ; Determines whether the line number is within a procedure or macro.
  
  PushListPosition(ProcedureList())
  
  Index = -1
  
  ForEach ProcedureList() 
    With ProcedureList()
      If \Type = Type ; procedure 0 or macro 1
        If \Line <= Line And \LineEnd >= Line
          ; The line is within the procedure or macro.
          Index = Counter
          Break
        EndIf
      EndIf
    EndWith
    Counter + 1
  Next
  
  PopListPosition(ProcedureList())
  
  
  ProcedureReturn Index
EndProcedure


Procedure.i ProcedureBrowser_ItemColorSet(Index.i, Text$, Type.i)
  Protected Pos, ColorSet
  ; If there is an entry for coloring with the passed text in the list, this entry is displayed in color.
  
  If Not ProcedureBrowserHideModuleName
    Pos = FindString(Text$, "::")
    If Pos
      Text$ = Mid(Text$, Pos + 2)
    EndIf
  EndIf
  
  ForEach ProcedureBrowserItemColorList()
    With ProcedureBrowserItemColorList()
      If \Text$ = Left(Text$, Len(\Text$))
        If \BackColor <> -1
          SetGadgetItemColor(#GADGET_ProcedureBrowser, Index, #PB_Gadget_BackColor, \BackColor,
            #ProcedureBrowserColumnName)
        Else
          SetGadgetItemColor(#GADGET_ProcedureBrowser, Index, #PB_Gadget_BackColor, ToolsPanelBackColor,
            #ProcedureBrowserColumnName)
        EndIf
        If \FrontColor <> -1
          SetGadgetItemColor(#GADGET_ProcedureBrowser, Index, #PB_Gadget_FrontColor, \FrontColor,
            #ProcedureBrowserColumnName)
        ElseIf Type = 2 ; marker
           SetGadgetItemColor(#GADGET_ProcedureBrowser, Index, #PB_Gadget_FrontColor, ProcedureBrowserCommentFrontColor,
            #ProcedureBrowserColumnName)
       Else
          SetGadgetItemColor(#GADGET_ProcedureBrowser, Index, #PB_Gadget_FrontColor, ToolsPanelFrontColor,
            #ProcedureBrowserColumnName)
        EndIf
        ColorSet = #True
        Break
      EndIf
    EndWith
  Next
  
  ProcedureReturn ColorSet
EndProcedure


Procedure ProcedureBrowser_ItemColorGet(Index.i, Front.i)
  Protected Color, Name$
  ; Returns the foreground or background color for the entry.

  PushListPosition(ProcedureList())
  
  Color = -1
  
  If SelectElement(ProcedureList(), Index)
    Name$ = ProcedureList()\Name$
    ForEach ProcedureBrowserItemColorList()
      With ProcedureBrowserItemColorList()
        If \Text$ = Name$
          If Front
            Color = \FrontColor
          Else
            Color = \BackColor
          EndIf
          Break
        EndIf
      EndWith
    Next
  EndIf
  
  PopListPosition(ProcedureList())
  
  ProcedureReturn Color
EndProcedure


Procedure ProcedureBrowser_ItemMarker(Index.i, Type.i)
  Protected Marker
  ; Displays an marker entry in the procedure browser.

  If Index > -1 And Type = 2 ; marker
    SetGadgetItemColor(#GADGET_ProcedureBrowser, Index, #PB_Gadget_BackColor, ProcedureBrowserCommentBackColor,
      #ProcedureBrowserColumnName)
    SetGadgetItemColor(#GADGET_ProcedureBrowser, Index, #PB_Gadget_FrontColor, ProcedureBrowserCommentFrontColor,
      #ProcedureBrowserColumnName)
    Marker = #True
  EndIf
  
  ProcedureReturn Marker
EndProcedure


Procedure ProcedureBrowser_ItemHighlight(Index.i, Type.i)
  Protected Text$
  ; Displays an entry in the procedure browser in the selected state. A previously selected entry is displayed normally again.
  
  ; Display the previous entry normally again.
  If ProcedureBrowserPreviousIndex > -1 And ProcedureBrowserPreviousIndex < ListSize(ProcedureList())
    If (ProcedureBrowserPreviousIndex < CountGadgetItems(#GADGET_ProcedureBrowser))
      PushListPosition(ProcedureList())
      
      SelectElement(ProcedureList(), ProcedureBrowserPreviousIndex)
      Text$ = ProcedureList()\Name$
      ProcedureBrowser_ItemMarker(ProcedureBrowserPreviousIndex, ProcedureList()\Type)
      If Not ProcedureBrowser_ItemColorSet(ProcedureBrowserPreviousIndex, Text$, ProcedureList()\Type)
        If Not ProcedureBrowser_ItemMarker(ProcedureBrowserPreviousIndex, ProcedureList()\Type)
          SetGadgetItemColor(#GADGET_ProcedureBrowser, ProcedureBrowserPreviousIndex,
            #PB_Gadget_BackColor, ToolsPanelBackColor, #ProcedureBrowserColumnName)
          SetGadgetItemColor(#GADGET_ProcedureBrowser, ProcedureBrowserPreviousIndex,
            #PB_Gadget_FrontColor, ToolsPanelFrontColor, #ProcedureBrowserColumnName)
        EndIf
      EndIf
      ProcedureBrowserPreviousIndex = -1
  
      PopListPosition(ProcedureList())
    EndIf
  EndIf
  
  ; Highlight the currently selected procedure, marker. macro or issue outside the procedure.
  If Index > -1 And Index < ListSize(ProcedureList())
      ProcedureBrowserPreviousIndex = Index
      ProcedureBrowserPreviousType = Type
      SetGadgetItemColor(#GADGET_ProcedureBrowser, Index,
        #PB_Gadget_BackColor, ProcedureBrowserHighlightBackColor, #ProcedureBrowserColumnName)
      SetGadgetItemColor(#GADGET_ProcedureBrowser, Index,
        #PB_Gadget_FrontColor, ProcedureBrowserHighlightFrontColor, #ProcedureBrowserColumnName)
  EndIf
  
EndProcedure


Procedure ProcedureBrowser_ItemColorSave(Text$, FrontColor.i, BackColor.i)
  Protected Pos, Exists
  ; Saves the entry for coloring in a list. An existing module name and prototype is removed.
  
  Pos = FindString(Text$, "::")
  If Pos
    Text$ = Mid(Text$, Pos + 2)
  EndIf
  
  If Asc(Text$)
    ForEach ProcedureBrowserItemColorList()
      If ProcedureBrowserItemColorList()\Text$ = Text$
        Exists = #True
        Break
      EndIf
    Next
    
    With ProcedureBrowserItemColorList()
      If Not Exists
        AddElement(ProcedureBrowserItemColorList())
        \FrontColor = -1
        \BackColor = -1
      EndIf
    
      If Not Exists
        \Text$ = Text$
      EndIf
      If FrontColor <> -1
        \FrontColor = FrontColor
      EndIf
      If BackColor <> -1
        \BackColor = BackColor
      EndIf
    EndWith
  EndIf
  
EndProcedure


Procedure ProcedureBrowser_ItemColorDelete(Text$)
  Protected Pos
  ; Removes an entry for coloring from the list.
  
  Pos = FindString(Text$, "::")
  If Pos
    Text$ = Mid(Text$, Pos + 2)
  EndIf
  
  ForEach ProcedureBrowserItemColorList()
    If ProcedureBrowserItemColorList()\Text$ = Text$
      DeleteElement(ProcedureBrowserItemColorList())
      Break
    EndIf
  Next
  
EndProcedure


Procedure ProcedureBrowser_ItemColorUpdate()
  Protected Index
  ; Updates the entries in the procedure browser with the current colors.

  PushListPosition(ProcedureList())
  
  SetGadgetItemColor(#GADGET_ProcedureBrowser, #PB_All, #PB_Gadget_BackColor, ToolsPanelBackColor,
    #ProcedureBrowserColumnName)
  SetGadgetItemColor(#GADGET_ProcedureBrowser, #PB_All, #PB_Gadget_FrontColor, ToolsPanelFrontColor,
    #ProcedureBrowserColumnName)
  
  ForEach ProcedureList()
    ProcedureBrowser_ItemMarker(Index, ProcedureList()\Type)
    ProcedureBrowser_ItemColorSet(Index, ProcedureList()\Name$, ProcedureList()\Type)
    Index + 1
  Next

  ProcedureBrowser_ItemHighlight(ProcedureBrowserPreviousIndex, ProcedureBrowserPreviousType)

  PopListPosition(ProcedureList())
  
EndProcedure


Procedure ProcedureBrowser_ItemsCopyClipbord(State.i)
  Protected LF$, All, Arguments, Text$
  ; Copies the procedure names to the clipboard.  Options: Ctrl = All, Shift = Arguments.
  
  CompilerSelect #PB_Compiler_OS
    CompilerCase #PB_OS_Windows
      LF$ = #CRLF$
    CompilerCase #PB_OS_Linux
      LF$ = #LF$
    CompilerCase #PB_OS_MacOS
      LF$ = #CR$
    CompilerDefault
      CompilerError "Unknown OS."
  CompilerEndSelect
  
  CompilerIf #CompileWindows
    All = GetAsyncKeyState_(#VK_CONTROL) & $8000
    Arguments = GetAsyncKeyState_(#VK_SHIFT) & $8000
  CompilerElseIf #CompileLinuxGtk
    All = Bool(State & #GDK_CONTROL_MASK)
    Arguments = Bool(State & #GDK_SHIFT_MASK)
  CompilerElseIf #CompileMac
    All = ModifierKeyPressed(#PB_Shortcut_Control)
    Arguments = ModifierKeyPressed(#PB_Shortcut_Shift)
  CompilerEndIf
  
  PushListPosition(ProcedureList())

	; [ZC-SBuild] changed 25/11/2026 - the list built with PureBasic's StringBuilder (6.40 and later) instead of Text$ + for
	; every procedure (each + copied the whole text again); one line each as before
	Protected sZCItem.s, iZCSB.i

	CompilerIf #PB_Compiler_Version >= 640
		iZCSB = CreateStringBuilder(#PB_Any)
	CompilerEndIf

  ForEach ProcedureList()
    With ProcedureList()

		If All Or \Type = 0	; [ZC-SBuild] the two branches were the same: all, or only the procedures
			sZCItem = \Name$

			If Arguments
				sZCItem + \Prototype$
			EndIf

			CompilerIf #PB_Compiler_Version >= 640

				If iZCSB
					AppendStringBuilderString(iZCSB, sZCItem + LF$)
				Else
					Text$ + sZCItem + LF$
				EndIf

			CompilerElse
				Text$ + sZCItem + LF$
			CompilerEndIf

		EndIf

    EndWith
  Next

	CompilerIf #PB_Compiler_Version >= 640

		If iZCSB
			Text$ = GetStringBuilderString(iZCSB)
			FreeStringBuilder(iZCSB)	; cleanup
		EndIf

	CompilerEndIf

  PopListPosition(ProcedureList())
  
  If Len(Text$)
    SetClipboardText(Text$)
  EndIf
  
EndProcedure


Procedure ProcedureBrowser_Highlight(ListIndex.i, ListType.i, EditorLine.i)
  Protected CurrentLine, Index, AboveLine, InsideProcedure, InsideMacro, Counter, Type
  ; This procedure is called by the timer that was created in the 'ProcedureBrowser_CreateFunction()' procedure.
  ; Here, the corresponding procedure is selected in the procedure browser and colored depending on the position
  ; of the cursor in the editor.
  Static PreviousCurrentLine.i = 1

  If Not ListSize(ProcedureList())
    ProcedureReturn
  EndIf
  
  ; If the button or the status for highlighting the current procedure is activated, the flag is set in the
  ; 'ProcedureBrowser_EventHandler()' procedure. This forces the procedure to be highlighted.
  If ProcedureBrowserHighlightTimerForce
    ProcedureBrowserHighlightTimerForce = #False
    PreviousCurrentLine = 0
  EndIf
  
  ; Continue only if the cursor position in the editor has changed.
  If *ActiveSource\CurrentLine <> PreviousCurrentLine
    If ListIndex = -1
    
      PushListPosition(ProcedureList())
      
      ; Search the procedure list and find the last procedure, marker, macro or issue before or at the cursor position.
      If EditorLine = -1
        CurrentLine = *ActiveSource\CurrentLine
      Else
        CurrentLine = EditorLine
      EndIf
      PreviousCurrentLine = CurrentLine
      
      Index = -1
      AboveLine = -1
      
      InsideProcedure = Bool(ProcedureBrowser_IsLineInside(CurrentLine, 0) > -1) ; procedure
      InsideMacro = Bool(ProcedureBrowser_IsLineInside(CurrentLine, 1) > -1) ; macro
       
      ForEach ProcedureList()
        With ProcedureList()
           
            If \Line = CurrentLine
              Index = Counter
              Type = \Type
              Break
              
            ElseIf InsideProcedure Or InsideMacro
              
              If \Line < CurrentLine And \Line > AboveLine
                AboveLine = \Line
                Index = Counter
                Type = \Type
                
              ElseIf ProcedureBrowserSort = 0 ; unsorted list
                Break
              EndIf
              
            Else  ; Not (InsideProcedure And InsideMacro)
            
              ; Procedure.
              If \Type = 0 And \Line > AboveLine And \Line < CurrentLine And \LineEnd < CurrentLine
                AboveLine = \Line
                Index = Counter
                Type = \Type
             
              ; Macro.
              ElseIf \Type = 1 And \Line > AboveLine And \Line < CurrentLine And \LineEnd < CurrentLine And
                        ProcedureBrowser_IsLineInside(\Line, 0) = -1
                AboveLine = \Line
                Index = Counter
                Type = \Type
            
              ; Marker or issue.
              ElseIf (\Type = 2 Or \Type = 3) And \Line > AboveLine And \Line <= CurrentLine And
                        ProcedureBrowser_IsLineInside(\Line, 0) = -1 And ProcedureBrowser_IsLineInside(\Line, 1) = -1
                AboveLine = \Line
                Index = Counter
                Type = \Type
                
                If \Type = 3
                EndIf
              ElseIf \Line > CurrentLine And ProcedureBrowserSort = 0 ; unsorted list
                Break
              EndIf
            
            EndIf
  
        EndWith
        Counter + 1
      Next
      PopListPosition(ProcedureList())
    Else
      Index = ListIndex
      Type = ListType
      PreviousCurrentLine = EditorLine
    EndIf
        
    If Index > -1  And  ProcedureBrowserCurrentIndex <> Index
      ; Display the previously selected item again with user or standard colors and highlight the currently selected item.
      If ProcedureBrowserHighlightProcedure Or ListIndex > -1
        ProcedureBrowser_ItemHighlight(index, Type)
      
        ; If the button for automatic scrolling is active, bring the current item in the procedure browser into the visible area.
        If ProcedureBrowserScrollProcedure
          SetGadgetState(#GADGET_ProcedureBrowser, Index)
          SetGadgetState(#GADGET_ProcedureBrowser, -1)
        EndIf
    
        ProcedureBrowserCurrentIndex = Index
      EndIf
          
      ; Only activate the buttons for coloring for procedures, macros and markers.
      ProcedureBrowser_DisableColorButtons(Type)
    
    ElseIf Index = -1
      ProcedureBrowser_ItemHighlight(-1, -1)
      ProcedureBrowserCurrentIndex = -1
      ProcedureBrowser_DisableColorButtons(-1)
    EndIf
    
  EndIf
  
EndProcedure


Procedure ProcedureBrowser_HighlightTimer()
  ; This procedure is called by the timer that was created in the 'ProcedureBrowser_CreateFunction()' procedure.
  ; Here, the corresponding procedure is selected in the procedure browser and colored depending on the position
  ; of the cursor in the editor.

	If giZCBulkLoad		; [ZC-LoadHidden] added 19/12/2026 - not while a project loads: it coloured the shown list by the hidden file's cursor line (the panel flickered)
		ProcedureReturn
	EndIf

  ProcedureBrowser_Highlight(-1, -1, -1)
  
EndProcedure


; [ZC-ProcFilter] added 24/11/2026 - the filter box's tooltip, with its version
Procedure.s sZC_ProcFilter_Tip()

	If gbZCProcRegex
		ProcedureReturn Language("ToolsPanel", "ZCProcFilterTipRx") + "  (filter v" + #ZC_Ver_ProcFilter$ + ")"
	EndIf

	ProcedureReturn Language("ToolsPanel", "ZCProcFilterTip") + "  (filter v" + #ZC_Ver_ProcFilter$ + ")"
EndProcedure

; [ZC-ProcFilter] added 24/11/2026 - the filter's regular expression made from the text (as the Explorer search does it):
; a regex (Regex ticked), or plain text with * / ? wildcards (the whole name must match); plain text without them: none
; (FindString() as before). #False = not a valid regex: the text goes red and the list is not filtered
Procedure.b bZC_ProcFilter_Make(sText.s)
	Protected sPattern.s, sPart.s, sChar.s, iPos.i, bWild.b

	If giZCProcFilterRe
		FreeRegularExpression(giZCProcFilterRe)	; cleanup: the old one
		giZCProcFilterRe = 0
	EndIf

	If IsGadget(#GADGET_ProcedureBrowser_FilterInput)
		SetGadgetColor(#GADGET_ProcedureBrowser_FilterInput, #PB_Gadget_FrontColor, #PB_Default)
		GadgetToolTip(#GADGET_ProcedureBrowser_FilterInput, sZC_ProcFilter_Tip())
	EndIf

	If sText = ""
		ProcedureReturn #True
	EndIf

	If gbZCProcRegex
		sPattern = sText
	Else

		For iPos = 1 To Len(sText)	; the text between the wildcards taken literally
			sChar = Mid(sText, iPos, 1)

			If sChar = "*" Or sChar = "?"

				If sPart <> ""
					sPattern + "\Q" + ReplaceString(sPart, "\E", "\E\\E\Q") + "\E"
					sPart = ""
				EndIf

				If sChar = "*"
					sPattern + ".*"
				Else
					sPattern + "."
				EndIf

				bWild = #True
			Else
				sPart + sChar
			EndIf

		Next

		If bWild = #False
			ProcedureReturn #True	; plain text: FindString()
		EndIf

		If sPart <> ""
			sPattern + "\Q" + ReplaceString(sPart, "\E", "\E\\E\Q") + "\E"
		EndIf

		sPattern = "^" + sPattern + "$"	; a wildcard pattern is for the whole name
	EndIf

	giZCProcFilterRe = CreateRegularExpression(#PB_Any, sPattern, #PB_RegularExpression_NoCase)

	If giZCProcFilterRe = 0

		If IsGadget(#GADGET_ProcedureBrowser_FilterInput)
			SetGadgetColor(#GADGET_ProcedureBrowser_FilterInput, #PB_Gadget_FrontColor, iZC_TplSearch_Colour(#False))	; red: not a valid regex (yet)
			GadgetToolTip(#GADGET_ProcedureBrowser_FilterInput, Language("ToolsPanel", "ZCExpBadRegex") + " " + RegularExpressionError())
		EndIf

		ProcedureReturn #False
	EndIf

	If gbZCProcRegex And IsGadget(#GADGET_ProcedureBrowser_FilterInput)
		SetGadgetColor(#GADGET_ProcedureBrowser_FilterInput, #PB_Gadget_FrontColor, iZC_TplSearch_Colour(#True))	; green: a valid regex
	EndIf

	ProcedureReturn #True
EndProcedure

Procedure ProcedureBrowser_Filter(Text$)
  ; Filters the entries in the procedure list or removes the filter.
  Static PreviousHighlightProcedure.i
  
	If bZC_ProcFilter_Make(Text$) = #False	; [ZC-ProcFilter] not a valid regex (yet): not filtered
		Text$ = ""
	EndIf

  
  ; Deactivate highlighting for active filters.
  If Asc(Text$)
    ProcedureBrowserFilter = #True
    SetGadgetState(#GADGET_ProcedureBrowser_HighlightProcedure, 0)
    DisableGadget(#GADGET_ProcedureBrowser_HighlightProcedure, #True)
    If Asc(ProcedureBrowserFilterText$) = 0
      PreviousHighlightProcedure = ProcedureBrowserHighlightProcedure
    EndIf
    ProcedureBrowserHighlightProcedure = 0
  Else
    ProcedureBrowserFilter = #False
    DisableGadget(#GADGET_ProcedureBrowser_HighlightProcedure, #False)
    SetGadgetState(#GADGET_ProcedureBrowser_HighlightProcedure, PreviousHighlightProcedure)
    ProcedureBrowserHighlightProcedure = PreviousHighlightProcedure
  EndIf
  
  ProcedureBrowserFilterText$ = Text$
  UpdateProcedureList()
  
EndProcedure


CompilerIf #CompileLinuxGtk
  ProcedureC ProcedureBrowser_FilterKeyEvent(*Widget, *Event.GdkEventKey, user_data)
      
    PostEvent(#PB_Event_Gadget, #WINDOW_Main, #GADGET_ProcedureBrowser_FilterInput, #PB_EventType_Change)
  
  EndProcedure
  
  
  Procedure ProcedureBrowser_CopyClipboardButtonEvent(*Widget, *Event.GdkEventButton, user_data)

    ; Control and Shift: *Event\state & #GDK_CONTROL_MASK; #GDK_SHIFT_MASK
    ProcedureBrowser_ItemsCopyClipbord(*Event\state)
    SetActiveGadget(*ActiveSource\EditorGadget)
    
  EndProcedure
CompilerEndIf

;- 

CompilerIf #CompileLinuxGtk
  ProcedureC UpdateProcedureList_GtkScroll(ScrollPosition.i)
    ; As this callback is called async using g_idle_add() we need to ensures the gadget isn't freed yet.
    If IsGadget(#GADGET_ProcedureBrowser)
      SetListViewScroll(#GADGET_ProcedureBrowser, ScrollPosition)
    EndIf
  EndProcedure
CompilerEndIf


Procedure ZC_UpdateProcedureList_Inner(ScrollPosition.l = -1) ; scroll position -1 means keep current position	; [ZC-PanelTime] 20/12/2026 renamed: the timing wrapper UpdateProcedureList() follows
  Protected InsideMacro, ModulePrefix$, i, *Item.SourceItem, *ProcedureListProcedure.ProcedureInfo
  Protected *ProcedureListMacro.ProcedureInfo, Done, *Previous.ProcedureInfo, Change, OldIndex
  Protected NewIndex, OldText$, Text$
  
  ; The Issues tool usually needs an update two when the ProcedureBrowser does,
  ; so just do this always from here for simplicity
  UpdateIssueList()
  
  If *ActiveSource = *ProjectInfo Or *ActiveSource\IsCode = 0
    ClearList(ProcedureList())
    If ProcedureBrowserMode = 1
      ClearGadgetItems(#GADGET_ProcedureBrowser)
    EndIf
    ProcedureReturn
  EndIf
  
  If ProcedureBrowserMode = 1
    
    ; Create our procedurelist from the SourceItems of the current source
    ;
    ClearList(ProcedureList())
    InsideMacro = 0
    ModulePrefix$ = ""
    
    If *ActiveSource\Parser\SourceItemArray
      For i = 0 To *ActiveSource\Parser\SourceItemCount-1
        *Item.SourceItem = *ActiveSource\Parser\SourceItemArray\Line[i]\First
        While *Item
          If InsideMacro = 0
            Select *Item\Type
                
              Case #ITEM_Module, #ITEM_DeclareModule
                ; Depending on the status of the button for displaying the module name, add or omit the module name.
                If ProcedureMulticolor
                  If Not ProcedureBrowserHideModuleName
                    ModulePrefix$ = *Item\Name$ + "::"
                  EndIf
                Else
                  ModulePrefix$ = *Item\Name$ + "::"
                EndIf
                
              Case #ITEM_EndModule, #ITEM_EndDeclareModule
                ModulePrefix$ = ""
                
              Case #ITEM_Procedure
                ; Save the current element from the list; it is still required in case the procedure ends.
                ;AddElement(ProcedureList())
                *ProcedureListProcedure.ProcedureInfo = AddElement(ProcedureList())
                ProcedureList()\Name$ = ModulePrefix$ + *Item\Name$
                ProcedureList()\Line  = i+1
                ProcedureList()\Type  = 0
                Procedurelist()\Prototype$ = *Item\Prototype$
                
                ; Save the line number for the end of the procedure.
                ; It is required to display no markers, macros or issues within a procedure selected in the procedure browser.
              Case #ITEM_ProcedureEnd
                If *ProcedureListProcedure.ProcedureInfo
                  *ProcedureListProcedure\LineEnd = i + 1
                  *ProcedureListProcedure = #Null
                EndIf 
                
              Case #ITEM_Macro
                 ; Save the current element from the list; it is still required in case the macro ends.
                *ProcedureListMacro.ProcedureInfo = AddElement(ProcedureList())
                ProcedureList()\Name$ = ModulePrefix$ + *Item\Name$
                ProcedureList()\Line  = i+1
                ProcedureList()\Type  = 1
                Procedurelist()\Prototype$ = *Item\Prototype$
                
            EndSelect
          EndIf
          
          ; we recognize comment marks even inside macros, as they cannot screw anything,
          ; since they are comments
          If *Item\Type = #ITEM_CommentMark
            AddElement(ProcedureList())
            ProcedureList()\Name$ = *Item\Name$
            ProcedureList()\Line  = i+1
            ProcedureList()\Type  = 2
            
          ElseIf *Item\Type = #ITEM_Issue
            If SelectElement(Issues(), *Item\Issue)
              If Issues()\InBrowser
                AddElement(ProcedureList())
                ProcedureList()\Name$ = *Item\Name$
                ProcedureList()\Line  = i+1
                ProcedureList()\Type  = 3
              EndIf
            EndIf
            
          ElseIf *Item\Type = #ITEM_Macro
            InsideMacro = 1
          ElseIf *Item\Type = #ITEM_MacroEnd
            InsideMacro = 0
                
            ; Save the line number for the end of the macro.
            ; It is required to display no markers or issues within a macro selected in the procedure browser.
            If *ProcedureListMacro.ProcedureInfo
              *ProcedureListMacro\LineEnd = i + 1
              *ProcedureListMacro = #Null
            EndIf
          EndIf
          
          *Item = *Item\Next
        Wend
      Next i
    EndIf
    
    ; first sort the list
    ;
    If ListSize(ProcedureList()) > 1
      Repeat
        Done = 1
        FirstElement(ProcedureList())
        *Previous.ProcedureInfo = @ProcedureList()
        
        While NextElement(ProcedureList())
          Change = 0
          
          If ProcedureBrowserSort = 0
            If ProcedureList()\Line < *Previous\Line
              Change = 1
            EndIf
            
          ElseIf ProcedureBrowserSort = 1
            If ProcedureList()\Type = *Previous\Type
              If ProcedureList()\Line < *Previous\Line
                Change = 1
              EndIf
            ElseIf ProcedureList()\Type < *Previous\Type
              Change = 1
            EndIf
            
          ElseIf ProcedureBrowserSort = 2
            If CompareMemoryString(@ProcedureList()\Name$, @*Previous\Name$, #PB_String_NoCaseAscii) < 0
              Change = 1
            EndIf
            
          ElseIf ProcedureBrowserSort = 3
            If ProcedureList()\Type = *Previous\Type
              If CompareMemoryString(@ProcedureList()\Name$, @*Previous\Name$, #PB_String_NoCaseAscii) < 0
                Change = 1
              EndIf
            ElseIf ProcedureList()\Type < *Previous\Type
              Change = 1
            EndIf
            
          EndIf
          
          If Change
            SwapElements(ProcedureList(), *Previous, @ProcedureList())
            Done = 0
          EndIf
          
          *Previous = @ProcedureList()
        Wend
        
      Until Done
    EndIf
    
    ; Filter the procedure list.
    If ProcedureMulticolor And ProcedureBrowserFilter
        ForEach ProcedureList()
          If giZCProcFilterRe	; [ZC-ProcFilter] a regex, or wildcards

            If MatchRegularExpression(giZCProcFilterRe, ProcedureList()\Name$) = 0
              DeleteElement(ProcedureList(), 0)
            EndIf

          ElseIf Not FindString(ProcedureList()\Name$, ProcedureBrowserFilterText$, 1, #PB_String_NoCase)
            DeleteElement(ProcedureList(), 0)
          EndIf
        Next
    EndIf
    
    ; do not show jump when restoring scroll position on updates without source code switch
    StartGadgetFlickerFix(#GADGET_ProcedureBrowser)
    
    ; preserve the selection if possible
    OldIndex = GetGadgetState(#GADGET_ProcedureBrowser)
    NewIndex = -1
    If OldIndex <> -1
      OldText$ = GetGadgetItemText(#GADGET_ProcedureBrowser, OldIndex)
    EndIf
    
    If ScrollPosition = -1
      ScrollPosition = GetListViewScroll(#GADGET_ProcedureBrowser)
    EndIf
    
    ClearGadgetItems(#GADGET_ProcedureBrowser)
    ForEach ProcedureList()
      If ProcedureList()\Type = 0
        Text$ = ProcedureList()\Name$
        If DisplayPrototype
          Text$ + ProcedureList()\Prototype$
        EndIf
      ElseIf ProcedureList()\Type = 1
        Text$ = "+ " + ProcedureList()\Name$
        If DisplayPrototype
          Text$ + ProcedureList()\Prototype$
        EndIf
      ElseIf ProcedureList()\Type = 2
        Text$ = "> " + ProcedureList()\Name$
      Else
        Text$ = ProcedureList()\Name$
      EndIf
      
      AddGadgetItem(#GADGET_ProcedureBrowser, -1, Text$)
      
      ; check if this is our old selection
      If CompareMemoryString(@OldText$, @Text$, #PB_String_NoCaseAscii) = 0 And OldIndex <> -1
        NewIndex = CountGadgetItems(#GADGET_ProcedureBrowser)-1
      EndIf
    Next ProcedureList()
    
    CompilerIf #CompileLinuxGtk
      SetGadgetState(#GADGET_ProcedureBrowser, -1)
      
      ; Need to postpone the scroll update untill all events in the gadget were processed
      ; Note that PostEvent() is too early (not all gtk events will be done then)
      g_idle_add_(@UpdateProcedureList_GtkScroll(), ScrollPosition)
    CompilerElse
      ; restore old selection
      If NewIndex <> -1
        SetGadgetState(#GADGET_ProcedureBrowser, NewIndex)
      EndIf
      
      ; TODO-QT
      ; This is also to soon for QT (same as Gtk above) but I found no way to trigger it later.
      ; (PostEvent() is too soon, so is QApplication::postEvent() with a custom event)
      ; A timer works but is a visible delay (even a 0ms timer) so this is no solution.
      SetListViewScroll(#GADGET_ProcedureBrowser, ScrollPosition)
    CompilerEndIf
    
    If ProcedureMulticolor
      ProcedureBrowserCurrentIndex = NewIndex
     ; Color the entrys in the procedure browser.
      ProcedureBrowser_ItemColorUpdate()
      ProcedureBrowserHighlightTimerForce = #True
      ProcedureBrowser_Highlight(-1, -1, -1)
    EndIf
      
    StopGadgetFlickerFix(#GADGET_ProcedureBrowser)
    
  EndIf
  
EndProcedure

; [ZC-PanelTime] added 20/12/2026 - a timing wrapper round the real one above (only logs while a project loads and 10 s after)
Procedure UpdateProcedureList(ScrollPosition.l = -1)
	Protected qT.q = ElapsedMilliseconds()

	ZC_UpdateProcedureList_Inner(ScrollPosition)
	ZC_PanelTime("UpdateProcedureList", qT)
EndProcedure

Procedure FindProcedureFromSorted(*Parser.ParserData, *Name, Type, ModuleName$)
  ProcedureReturn RadixLookupValue(*Parser\Modules(UCase(ModuleName$))\Indexed[Type], PeekS(*Name))
EndProcedure

;- [ZC-JumpAnyFile] ---------------------------------------------------------------------------
; [ZC-JumpAnyFile] Ctrl + double-click "jump to procedure", rewritten by Zeb & Claude (2026-10-26)
;
;	Replaces the original JumpToProcedure(). What is new:
;	-	always searches the open project's files and all open source tabs. The original only did this
;		when the AutoComplete preferences "project items" / "all open files" were switched on
;	-	follows IncludeFile / XIncludeFile chains on disk, so procedures in files that are not open
;		(and not in a project) are found too. Understands IncludePath and #PB_Compiler_FilePath,
;		#PB_Compiler_File, #PB_Compiler_Home in the include expression
;	-	project files that are not scanned for AutoComplete are scanned on demand
;	-	open tabs whose sorted parser data is out of date are re-sorted instead of being skipped
;	-	if no Procedure is found, falls back to Macro, Import, Prototype and finally Declare
;	-	Ctrl + double-click on the name in a Declare line now jumps to its Procedure
;
;	Files scanned from disk are cached (re-scanned only when the file date or size changes).
;	The cache is freed by ZC_FreeFileCache() from ShutdownIDE().

#ZC_IncludeDepth	= 16	; [ZC-JumpAnyFile] max IncludeFile nesting followed

Enumeration
	#ZC_Jump_Active			; [ZC-JumpAnyFile] the active source tab
	#ZC_Jump_OpenSource		; [ZC-JumpAnyFile] another open source tab
	#ZC_Jump_ProjectFile	; [ZC-JumpAnyFile] project file that is not open
	#ZC_Jump_DiskFile		; [ZC-JumpAnyFile] include file on disk that is not open
EndEnumeration

; [ZC-JumpAnyFile] one place to search
Structure ZC_JumpTarget
	iKind.i
	*Source.SourceFile		; #ZC_Jump_Active / #ZC_Jump_OpenSource
	*Parser.ParserData		; #ZC_Jump_ProjectFile (the project's own parser data)
	sFileName.s				; #ZC_Jump_ProjectFile / #ZC_Jump_DiskFile
EndStructure

; [ZC-JumpAnyFile] a file scanned from disk
Structure ZC_CachedFile
	sFileName.s
	qDate.q
	qSize.q
	Parser.ParserData
EndStructure

Global NewMap ZC_FileCache.ZC_CachedFile()	; [ZC-JumpAnyFile] key = sZC_FileKey()


; [ZC-JumpAnyFile] file name to compare/store by (case-insensitive on Windows)
Procedure.s sZC_FileKey(sFile.s)
	Protected sKey.s = UniqueFilename(sFile)

	CompilerIf #CompileWindows
		sKey = LCase(sKey)
	CompilerEndIf

	ProcedureReturn sKey
EndProcedure


; [ZC-JumpAnyFile] only PureBasic source files are scanned
Procedure iZC_IsCodeFile(sFile.s)
	Select LCase(GetExtensionPart(sFile))
		Case "pb", "pbi", "pbf"
			ProcedureReturn #True
	EndSelect

	ProcedureReturn #False
EndProcedure


; [ZC-JumpAnyFile] parser data for a file on disk, scanned once and kept until the file changes
Procedure iZC_GetDiskParser(sFile.s)
	Protected sKey.s	= sZC_FileKey(sFile)
	Protected qSize.q	= FileSize(sFile)
	Protected qDate.q

	If qSize < 0 Or sKey = ""
		ProcedureReturn 0
	EndIf

	qDate = GetFileDate(sFile, #PB_Date_Modified)

	If FindMapElement(ZC_FileCache(), sKey) = 0
		AddMapElement(ZC_FileCache(), sKey)
		ZC_FileCache()\sFileName	= sFile
		ZC_FileCache()\qDate		= -1
	EndIf

	If ZC_FileCache()\qDate <> qDate Or ZC_FileCache()\qSize <> qSize Or ZC_FileCache()\Parser\SortedValid = #False

		ScanFile(sFile, @ZC_FileCache()\Parser)		; frees the old data itself, then scans and sorts
		ZC_FileCache()\qDate	= qDate
		ZC_FileCache()\qSize	= qSize

	EndIf

	If ZC_FileCache()\Parser\SortedValid
		ProcedureReturn @ZC_FileCache()\Parser
	EndIf

	ProcedureReturn 0
EndProcedure


; [ZC-JumpAnyFile] free all cached disk scans (call once, at IDE shutdown)
Procedure ZC_FreeFileCache()
	ForEach ZC_FileCache()
		FreeSourceItemArray(@ZC_FileCache()\Parser)
	Next

	ClearMap(ZC_FileCache())
	FreeMap(ZC_FileCache())
EndProcedure


; [ZC-JumpAnyFile] turn the text after IncludeFile / XIncludeFile / IncludePath into a file name.
; Handles "literal" + #PB_Compiler_FilePath / #PB_Compiler_File / #PB_Compiler_Home.
; Returns "" for anything else (other constants, macros...), as it can't be worked out here.
Procedure.s sZC_IncludeExpr(sExpr.s, sFile.s)
	Protected sResult.s, sChar.s, sToken.s
	Protected iPos.i	= 1
	Protected iEnd.i
	Protected iLen.i	= Len(sExpr)

	While iPos <= iLen
		sChar = Mid(sExpr, iPos, 1)

		Select sChar
			Case " ", "+"
				iPos + 1

			Case #DQUOTE$
				iEnd = FindString(sExpr, #DQUOTE$, iPos + 1)

				If iEnd = 0
					ProcedureReturn ""
				EndIf

				sResult + Mid(sExpr, iPos + 1, iEnd - iPos - 1)
				iPos = iEnd + 1

			Case ";", ":"			; comment or next statement
				Break

			Case "#"
				iEnd = iPos + 1

				While iEnd <= iLen And FindString(" +;:", Mid(sExpr, iEnd, 1)) = 0
					iEnd + 1
				Wend

				sToken = LCase(Mid(sExpr, iPos, iEnd - iPos))

				Select sToken
					Case "#pb_compiler_filepath"	: sResult + GetPathPart(sFile)
					Case "#pb_compiler_file"		: sResult + sFile
					Case "#pb_compiler_home"		: sResult + PureBasicPath$
					Default							: ProcedureReturn ""
				EndSelect

				iPos = iEnd

			Default
				ProcedureReturn ""
		EndSelect
	Wend

	ProcedureReturn sResult
EndProcedure


; [ZC-JumpAnyFile] find an include file: IncludePath first, then the including file's folder,
; then the main folder (project or active source)
Procedure.s sZC_FindInclude(sName.s, sIncludePath.s, sDir.s, sRootDir.s)
	Protected sTry.s

	If sIncludePath <> ""
		sTry = ResolveRelativePath(sIncludePath, sName)
		If FileSize(sTry) >= 0 : ProcedureReturn sTry : EndIf
	EndIf

	sTry = ResolveRelativePath(sDir, sName)
	If FileSize(sTry) >= 0 : ProcedureReturn sTry : EndIf

	If sRootDir <> ""
		sTry = ResolveRelativePath(sRootDir, sName)
		If FileSize(sTry) >= 0 : ProcedureReturn sTry : EndIf
	EndIf

	ProcedureReturn ""
EndProcedure


Structure ZC_IncCache				; [ZC-IncFast] added 21/12/2026: one file's include files, kept until the file changes
	qDate.q
	sChildren.s					; the include files it reaches, #LF$ between them
EndStructure
Global NewMap gmp_ZCIncCache.ZC_IncCache()	; key: the file key + "|" + the root folder

; [ZC-JumpAnyFile] read a file from disk and follow its IncludeFile / XIncludeFile lines.
; Every file reached (including sFile itself) is added to Visited(), key = sZC_FileKey()
Procedure ZC_CollectIncludes(sFile.s, sRootDir.s, Map Visited.s(), iDepth.i)
	Protected NewList sChildren.s()
	Protected sKey.s	= sZC_FileKey(sFile)
	Protected sDir.s	= GetPathPart(sFile)
	Protected sLine.s, sWord.s, sPath.s, sFound.s, sIncludePath.s
	Protected iFile.i, iFormat.i
	Protected qDate.q, sCacheKey.s, sKids.s, iKid.i, iKids.i	; [ZC-IncFast] added 21/12/2026

	If sKey = "" Or iDepth > #ZC_IncludeDepth Or FindMapElement(Visited(), sKey)
		ProcedureReturn
	EndIf

	Visited(sKey) = sFile

	If iZC_IsCodeFile(sFile) = #False
		ProcedureReturn
	EndIf

	; [ZC-IncFast] added 21/12/2026: unchanged since last time - its includes from the cache, no reading (the
	; list of files to search was built by reading all ~110 project files line by line: 2.5 s)
	qDate		= GetFileDate(sFile, #PB_Date_Modified)
	sCacheKey	= sKey + "|" + sRootDir

	If FindMapElement(gmp_ZCIncCache(), sCacheKey) And gmp_ZCIncCache()\qDate = qDate
		sKids = gmp_ZCIncCache()\sChildren

		If sKids <> ""
			iKids = CountString(sKids, #LF$) + 1

			For iKid = 1 To iKids
				AddElement(sChildren())
				sChildren() = StringField(sKids, iKid, #LF$)
			Next

		EndIf

	Else

		iFile = ReadFile(#PB_Any, sFile)

		If iFile

			iFormat = ReadStringFormat(iFile)

			While Eof(iFile) = 0
				sLine = ReadString(iFile, iFormat)

				If FindString(sLine, "nclude", 1, #PB_String_NoCase) = 0	; [ZC-IncFast] not an IncludeFile / XIncludeFile / IncludePath line: skipped cheaply
					Continue
				EndIf

				sLine = Trim(ReplaceString(sLine, #TAB$, " "))
				sWord = LCase(StringField(sLine, 1, " "))

				Select sWord
					Case "includepath"
						sPath = sZC_IncludeExpr(Mid(sLine, Len(sWord) + 1), sFile)

						If sPath <> ""
							sIncludePath = ResolveRelativePath(sDir, sPath)
						EndIf

					Case "includefile", "xincludefile"
						sPath = sZC_IncludeExpr(Mid(sLine, Len(sWord) + 1), sFile)

						If sPath <> ""
							sFound = sZC_FindInclude(sPath, sIncludePath, sDir, sRootDir)

							If sFound <> ""
								AddElement(sChildren())
								sChildren() = sFound
							EndIf

						EndIf

				EndSelect
			Wend

			CloseFile(iFile)

			sKids = ""							; [ZC-IncFast] kept for next time

			ForEach sChildren()
				If sKids <> ""
					sKids + #LF$
				EndIf

				sKids + sChildren()
			Next

			gmp_ZCIncCache(sCacheKey)\qDate		= qDate
			gmp_ZCIncCache(sCacheKey)\sChildren	= sKids

		EndIf

	EndIf

	ForEach sChildren()
		ZC_CollectIncludes(sChildren(), sRootDir, Visited(), iDepth + 1)
	Next

	FreeList(sChildren())
EndProcedure


; [ZC-IncTrail] added 25/11/2026 - the include trail followed upwards too, for a file not in a project: the files
; in its folder (and the folder above) whose includes reach it - directly or through other includes - are searched as
; well, with everything they include. So in Gadgets.pbi, Main.pb (which includes it) is found without being open,
; and through it the rest of the program. Each file's own Include lines are read once and kept until it changes.
Structure ZC_IncTrail
	qDate.q			; the file's date and size when its Include lines were read
	qSize.q
	sKids.s			; the files it includes, one per line (#LF$)
EndStructure

Global NewMap gstZCIncTrail.ZC_IncTrail()	; [ZC-IncTrail] key = sZC_FileKey()

#ZC_IncTrailMax	= 400	; [ZC-IncTrail] at most this many files looked at in each folder

; [ZC-LintFolder] added 23/12/2026 - a file's date and size from one listing of its folder: asking Windows for each file by
; itself took 6 ms a file on a shared drive (2.5 s for 400), the whole listing 8 ms. A listing is good for a few seconds.
Structure ZC_DirFile
	qDate.q
	qSize.q
	qWhen.q			; ElapsedMilliseconds() when it was listed
EndStructure

Global NewMap gstZCDirFile.ZC_DirFile()		; key = LCase(path)
Global *gZCRead, giZCReadLen.i, gsZCReadFile.s, gqZCReadDate.q, gqZCReadSize.q	; the file read last (its bytes): the Linter wants it twice

#ZC_DirFileKeep	= 3000		; ms a listing is trusted

; notes the date and size of the PureBasic files in sFolder (with its \ at the end)
Procedure ZC_DirFile_List(sFolder.s)
	Protected iDir.i = ExamineDirectory(#PB_Any, sFolder, "*.pb*"), qNow.q = ElapsedMilliseconds(), sKey.s

	If iDir

		While NextDirectoryEntry(iDir)

			If DirectoryEntryType(iDir) = #PB_DirectoryEntry_File
				sKey = LCase(sFolder + DirectoryEntryName(iDir))
				gstZCDirFile(sKey)\qDate	= DirectoryEntryDate(iDir, #PB_Date_Modified)
				gstZCDirFile()\qSize		= DirectoryEntrySize(iDir)
				gstZCDirFile()\qWhen		= qNow
			EndIf

		Wend

		FinishDirectory(iDir)		; cleanup
	EndIf

EndProcedure

; a file's date and size: from the listing if it is new enough, else asked for. #False = no such file
Procedure.b bZC_DirFile_Get(sFile.s, *Stamp.ZC_DirFile)
	Protected sKey.s = LCase(sFile)

	If FindMapElement(gstZCDirFile(), sKey) And ElapsedMilliseconds() - gstZCDirFile()\qWhen < #ZC_DirFileKeep
		*Stamp\qDate	= gstZCDirFile()\qDate
		*Stamp\qSize	= gstZCDirFile()\qSize
		ProcedureReturn #True
	EndIf

	*Stamp\qSize = FileSize(sFile)

	If *Stamp\qSize < 0
		ProcedureReturn #False
	EndIf

	*Stamp\qDate = GetFileDate(sFile, #PB_Date_Modified)
	ProcedureReturn #True
EndProcedure

Procedure ZC_FileRead_Free()

	If *gZCRead
		FreeMemory(*gZCRead)
		*gZCRead = 0
	EndIf

	gsZCReadFile = ""
EndProcedure

; a whole file as text ("" = it couldn't be read). iPlain: the format when it has no BOM. Its bytes are kept until
; another file is read, so the include lines and the Linter's text come from one read
Procedure.s sZC_FileRead(sFile.s, *Stamp.ZC_DirFile, iPlain.i)
	Protected iFile.i, iLen.i

	If *gZCRead = 0 Or gsZCReadFile <> sFile Or gqZCReadDate <> *Stamp\qDate Or gqZCReadSize <> *Stamp\qSize
		ZC_FileRead_Free()
		iFile = ReadFile(#PB_Any, sFile, #PB_File_SharedRead | #PB_File_SharedWrite)

		If iFile = 0
			ProcedureReturn ""
		EndIf

		iLen		= Lof(iFile)
		*gZCRead	= AllocateMemory(iLen + 4)

		If *gZCRead
			giZCReadLen		= ReadData(iFile, *gZCRead, iLen)
			gsZCReadFile	= sFile
			gqZCReadDate	= *Stamp\qDate
			gqZCReadSize	= *Stamp\qSize
		EndIf

		CloseFile(iFile)		; cleanup

		If *gZCRead = 0
			ProcedureReturn ""
		EndIf

	EndIf

	If giZCReadLen >= 3 And PeekA(*gZCRead) = $EF And PeekA(*gZCRead + 1) = $BB And PeekA(*gZCRead + 2) = $BF
		ProcedureReturn PeekS(*gZCRead + 3, giZCReadLen - 3, #PB_UTF8 | #PB_ByteLength)
	EndIf

	If giZCReadLen >= 2 And PeekA(*gZCRead) = $FF And PeekA(*gZCRead + 1) = $FE
		ProcedureReturn PeekS(*gZCRead + 2, (giZCReadLen - 2) / 2, #PB_Unicode)
	EndIf

	If giZCReadLen <= 0
		ProcedureReturn ""
	EndIf

	ProcedureReturn PeekS(*gZCRead, giZCReadLen, iPlain | #PB_ByteLength)
EndProcedure

; [ZC-IncTrail] the files one file includes (its IncludeFile / XIncludeFile lines; read again only when it changes)
; [ZC-LintFolder] changed 23/12/2026 - date and size from the folder's listing, the file read in one go
Procedure.s sZC_IncTrail_Kids(sFile.s, sRootDir.s)
	Protected sKey.s = sZC_FileKey(sFile), Stamp.ZC_DirFile, sText.s, *c.Character, *Line.Character
	Protected sLine.s, sWord.s, sPath.s, sFound.s, sIncludePath.s, sDir.s = GetPathPart(sFile), sKids.s

	If sKey = "" Or bZC_DirFile_Get(sFile, @Stamp) = #False
		ProcedureReturn ""
	EndIf

	If FindMapElement(gstZCIncTrail(), sKey) And gstZCIncTrail()\qDate = Stamp\qDate And gstZCIncTrail()\qSize = Stamp\qSize
		ProcedureReturn gstZCIncTrail()\sKids
	EndIf

	sText	= sZC_FileRead(sFile, @Stamp, #PB_Ascii)
	*c		= @sText

	While *c And *c\c

		While *c\c = ' ' Or *c\c = #TAB
			*c + SizeOf(Character)
		Wend

		*Line = *c

		While *c\c And *c\c <> #LF And *c\c <> #CR
			*c + SizeOf(Character)
		Wend

		Select *Line\c
			Case 'i', 'I', 'x', 'X'		; only these can be Include lines
				sLine = Trim(ReplaceString(PeekS(*Line, (*c - *Line) / SizeOf(Character)), #TAB$, " "))
				sWord = LCase(StringField(sLine, 1, " "))

				Select sWord
					Case "includepath"
						sPath = sZC_IncludeExpr(Mid(sLine, Len(sWord) + 1), sFile)

						If sPath <> ""
							sIncludePath = ResolveRelativePath(sDir, sPath)
						EndIf

					Case "includefile", "xincludefile"
						sPath = sZC_IncludeExpr(Mid(sLine, Len(sWord) + 1), sFile)

						If sPath <> ""
							sFound = sZC_FindInclude(sPath, sIncludePath, sDir, sRootDir)

							If sFound <> ""
								sKids + sFound + #LF$
							EndIf

						EndIf

				EndSelect

		EndSelect

		While *c\c = #LF Or *c\c = #CR
			*c + SizeOf(Character)
		Wend

	Wend

	gstZCIncTrail(sKey)\qDate	= Stamp\qDate
	gstZCIncTrail()\qSize		= Stamp\qSize
	gstZCIncTrail()\sKids		= sKids
	ProcedureReturn sKids
EndProcedure

; [ZC-IncTrail] does sFile include the file sTarget (key), directly or through its includes? (bReach: what is known
; already - 1 = yes, 2 = no, 3 = being looked at now)
Procedure.b bZC_IncTrail_Reaches(sFile.s, sTarget.s, sRootDir.s, Map iReach.i(), iDepth.i)
	Protected sKey.s = sZC_FileKey(sFile), sKids.s, iKid.i, sKid.s, bYes.b

	If sKey = "" Or iDepth > #ZC_IncludeDepth
		ProcedureReturn #False
	EndIf

	If FindMapElement(iReach(), sKey)
		ProcedureReturn Bool(iReach() = 1)
	EndIf

	iReach(sKey) = 3
	sKids = sZC_IncTrail_Kids(sFile, sRootDir)

	For iKid = 1 To CountString(sKids, #LF$)
		sKid = StringField(sKids, iKid, #LF$)

		If sZC_FileKey(sKid) = sTarget Or bZC_IncTrail_Reaches(sKid, sTarget, sRootDir, iReach(), iDepth + 1)
			bYes = #True
			Break
		EndIf

	Next

	If bYes
		iReach(sKey) = 1
	Else
		iReach(sKey) = 2
	EndIf

	ProcedureReturn bYes
EndProcedure

; [ZC-IncTrail] the files in sFile's folder and the one above that include it: added to sRoots() (their includes are
; then followed down as usual)
Procedure ZC_IncTrail_Up(sFile.s, sRootDir.s, List sRoots.s(), Map Covered.i())
	Protected NewMap iReach.i(), sTarget.s = sZC_FileKey(sFile), sDir.s, sFolder.s, iDir.i, iFolder.i, iSeen.i, sPath.s
	Protected sUp.s

	If sTarget = ""
		FreeMap(iReach())
		ProcedureReturn
	EndIf

	sDir	= GetPathPart(sFile)
	sUp		= GetPathPart(Left(sDir, Len(sDir) - 1))

	For iFolder = 1 To 2

		If iFolder = 1
			sFolder = sDir
		Else
			sFolder = sUp
		EndIf

		If sFolder = "" Or (iFolder = 2 And sZC_FileKey(sFolder) = sZC_FileKey(sDir))
			Continue
		EndIf

		ZC_DirFile_List(sFolder)		; [ZC-LintFolder] the files' dates in one go
		iDir	= ExamineDirectory(#PB_Any, sFolder, "*.*")
		iSeen	= 0

		If iDir

			While NextDirectoryEntry(iDir) And iSeen < #ZC_IncTrailMax

				If DirectoryEntryType(iDir) <> #PB_DirectoryEntry_File
					Continue
				EndIf

				sPath = sFolder + DirectoryEntryName(iDir)

				If iZC_IsCodeFile(sPath) = #False
					Continue
				EndIf

				iSeen + 1

				If sZC_FileKey(sPath) = sTarget Or FindMapElement(Covered(), sZC_FileKey(sPath))
					Continue		; itself, or searched already (open, or in the project)
				EndIf

				If bZC_IncTrail_Reaches(sPath, sTarget, sRootDir, iReach(), 0)
					AddElement(sRoots())
					sRoots() = sPath
				EndIf

			Wend

			FinishDirectory(iDir)
		EndIf

	Next

	FreeMap(iReach())	; cleanup
EndProcedure

; [ZC-IncTrail] at shutdown
Procedure ZC_IncTrail_Free()
	FreeMap(gstZCIncTrail())
	FreeMap(gstZCDirFile())	; [ZC-LintFolder] added 23/12/2026 - cleanup
	ZC_FileRead_Free()
	FreeMap(gmp_ZCIncCache())	; [ZC-IncFast] added 21/12/2026 - cleanup
EndProcedure

; [ZC-JumpAnyFile] build the list of places to search: active source, project files,
; other open sources, then every include file reachable from those
Procedure ZC_BuildTargets(List Targets.ZC_JumpTarget())
	Protected NewMap Covered.i()	; files already searched as a tab or project file
	Protected NewMap Visited.s()	; include files reached
	Protected NewList sRoots.s()	; files whose includes are followed
	Protected sRootDir.s

	; active source first, so a match in the current file wins
	If *ActiveSource <> *ProjectInfo

		AddElement(Targets())
		Targets()\iKind		= #ZC_Jump_Active
		Targets()\Source	= *ActiveSource

		If *ActiveSource\FileName$ <> ""
			Covered(sZC_FileKey(*ActiveSource\FileName$)) = 1
			AddElement(sRoots())
			sRoots() = *ActiveSource\FileName$
		EndIf

	EndIf

	If IsProject
		sRootDir = GetPathPart(ProjectFile$)
	Else
		sRootDir = GetPathPart(*ActiveSource\FileName$)
	EndIf

	; project files (open or not)
	If IsProject

		ForEach ProjectFiles()
			If ProjectFiles()\Source = *ActiveSource
				Continue
			EndIf

			If ProjectFiles()\Source

				If ProjectFiles()\Source\IsCode
					AddElement(Targets())
					Targets()\iKind		= #ZC_Jump_OpenSource
					Targets()\Source	= ProjectFiles()\Source
				EndIf

			ElseIf iZC_IsCodeFile(ProjectFiles()\FileName$)

				AddElement(Targets())
				Targets()\iKind		= #ZC_Jump_ProjectFile
				Targets()\Parser	= @ProjectFiles()\Parser
				Targets()\sFileName	= ProjectFiles()\FileName$

			EndIf

			Covered(sZC_FileKey(ProjectFiles()\FileName$)) = 1
			AddElement(sRoots())
			sRoots() = ProjectFiles()\FileName$
		Next

	EndIf

	; other open source tabs
	ForEach FileList()
		If @FileList() = *ProjectInfo Or @FileList() = *ActiveSource Or FileList()\IsCode = 0
			Continue
		EndIf

		If FileList()\FileName$ <> ""

			If FindMapElement(Covered(), sZC_FileKey(FileList()\FileName$))
				Continue	; already added as a project file
			EndIf

			Covered(sZC_FileKey(FileList()\FileName$)) = 1
			AddElement(sRoots())
			sRoots() = FileList()\FileName$

		EndIf

		AddElement(Targets())
		Targets()\iKind		= #ZC_Jump_OpenSource
		Targets()\Source	= @FileList()
	Next

	ChangeCurrentElement(FileList(), *ActiveSource) ; important! (as in the original)

	; [ZC-IncTrail] no project: the files that include this one (from its folder and the one above) are searched too
	If IsProject = 0 And *ActiveSource <> *ProjectInfo And *ActiveSource\FileName$ <> ""
		ZC_IncTrail_Up(*ActiveSource\FileName$, sRootDir, sRoots(), Covered())
	EndIf

	; include files on disk that are not open and not in the project
	ForEach sRoots()
		ZC_CollectIncludes(sRoots(), sRootDir, Visited(), 0)
	Next

	ForEach Visited()
		If FindMapElement(Covered(), MapKey(Visited())) = 0 And iZC_IsCodeFile(Visited())
			AddElement(Targets())
			Targets()\iKind		= #ZC_Jump_DiskFile
			Targets()\sFileName	= Visited()
		EndIf
	Next

	FreeMap(Covered())
	FreeMap(Visited())
	FreeList(sRoots())
EndProcedure


; [ZC-JumpAnyFile] sorted parser data for a target (0 if none)
Procedure iZC_TargetParser(*Target.ZC_JumpTarget)
	Select *Target\iKind
		Case #ZC_Jump_Active, #ZC_Jump_OpenSource
			SortParserData(@*Target\Source\Parser, *Target\Source)	; does nothing if already sorted

			If *Target\Source\Parser\SortedValid
				ProcedureReturn @*Target\Source\Parser
			EndIf

		Case #ZC_Jump_ProjectFile
			If *Target\Parser\SortedValid
				ProcedureReturn *Target\Parser				; scanned by the project for AutoComplete
			EndIf

			ProcedureReturn iZC_GetDiskParser(*Target\sFileName)	; not scanned, so do it here

		Case #ZC_Jump_DiskFile
			ProcedureReturn iZC_GetDiskParser(*Target\sFileName)
	EndSelect

	ProcedureReturn 0
EndProcedure


; [ZC-JumpAnyFile] look for sName of item type iType in any of Modules(), in all targets.
; Returns the 1-based line, and leaves Targets() on the file it was found in (0 = not found)
Procedure iZC_FindInTargets(List Targets.ZC_JumpTarget(), sName.s, iType.i, List Modules.s())
	Protected *Parser.ParserData, *Found.SourceItem

	ForEach Modules()
		ForEach Targets()
			*Parser = iZC_TargetParser(@Targets())

			If *Parser
				*Found = FindProcedureFromSorted(*Parser, @sName, iType, Modules())

				If *Found
					ProcedureReturn *Found\SortedLine + 1
				EndIf

			EndIf
		Next
	Next

	ProcedureReturn 0
EndProcedure


; [ZC-JumpAnyFile] switch to / open the target file and go to the line
Procedure iZC_JumpToTarget(*Target.ZC_JumpTarget, iLine.i)
	Select *Target\iKind
		Case #ZC_Jump_OpenSource
			ChangeCurrentElement(FileList(), *Target\Source)
			ChangeActiveSourcecode()		; changes *ActiveSource to the current FileList() element

		Case #ZC_Jump_ProjectFile, #ZC_Jump_DiskFile
			If LoadSourceFile(*Target\sFileName) = 0
				ProcedureReturn 0
			EndIf

	EndSelect

	ChangeActiveLine(iLine, -5)
	SendEditorMessage(#SCI_ENSUREVISIBLE, iLine)	; unfold the procedure block if it was folded (as original)

	ProcedureReturn 1
EndProcedure


Procedure JumpToProcedure() ; return 1 if a jump was done	[ZC-JumpAnyFile] rewritten
	Protected NewList Targets.ZC_JumpTarget()
	Protected NewList sOpenModules.s(), NewList sCandidateModules.s(), NewList sFallbackModules.s()
	Protected *StartItem.SourceItem, *ModuleStart.SourceItem, *Parser.ParserData
	Protected sName.s
	Protected iModuleStartLine.i, iLine.i, iType.i, iResult.i, iFromDeclare.i

	If *ActiveSource\IsCode = 0
		ProcedureReturn 0
	EndIf

	; update the information
	UpdateCursorPosition()
	SortParserData(@*ActiveSource\Parser, *ActiveSource)

	; get the current token
	*StartItem = LocateSourceItem(@*ActiveSource\Parser, *ActiveSource\CurrentLine-1, *ActiveSource\CurrentColumnBytes-1)

	If *StartItem = 0
		ProcedureReturn 0
	EndIf

	Select *StartItem\Type
		Case #ITEM_UnknownBraced				; a call: MyProc(...), Module::MyProc(...), MyMacro(...)
		Case #ITEM_Declare						; [ZC-JumpAnyFile] name in a Declare line: go to its Procedure
			iFromDeclare = #True
		Default
			ProcedureReturn 0					; not a procedure
	EndSelect

	sName = *StartItem\Name$

	; Note: We cannot just search all modules, because there could be private implementations
	;   matching our name, but not publicly visible. So we must first look at the public parts if
	;   the searched procedure is declared and then look in the implementation for the actual procedure
	;
	*ModuleStart		= *StartItem
	iModuleStartLine	= *ActiveSource\CurrentLine - 1

	If *StartItem\ModulePrefix$ <> ""
		AddElement(sOpenModules())
		sOpenModules() = *StartItem\ModulePrefix$

	ElseIf FindModuleStart(@*ActiveSource\Parser, @iModuleStartLine, @*ModuleStart, sOpenModules())
		; we are inside this module, so directly make it a candidate for implementation search
		AddElement(sCandidateModules())
		sCandidateModules() = "IMPL::" + *ModuleStart\Name$

	Else
		; directly make the main module a candidate
		AddElement(sCandidateModules())
		sCandidateModules() = ""

	EndIf

	; [ZC-JumpAnyFile] all files to search, in order
	ZC_BuildTargets(Targets())

	; Now check the open modules if they have a public declare that we look for
	; Here we look for #ITEM_Declare only!
	;
	ForEach sOpenModules()
		ForEach Targets()
			*Parser = iZC_TargetParser(@Targets())

			If *Parser And FindProcedureFromSorted(*Parser, @sName, #ITEM_Declare, sOpenModules())
				AddElement(sCandidateModules())
				sCandidateModules() = "IMPL::" + sOpenModules()
				Break ; no need to look more at this module
			EndIf

		Next
	Next

	; Now look at the implementations of the actual candidate modules
	; Here we look for the actual #ITEM_Procedure
	;
	iLine = iZC_FindInTargets(Targets(), sName, #ITEM_Procedure, sCandidateModules())

	; [ZC-JumpAnyFile] no Procedure body found: try Macro, Import, Prototype, then Declare,
	; in the candidate modules and the public part of the open modules
	If iLine = 0 And iFromDeclare = #False

		CopyList(sCandidateModules(), sFallbackModules())

		ForEach sOpenModules()
			AddElement(sFallbackModules())
			sFallbackModules() = sOpenModules()
		Next

		For iType = 0 To 3
			Select iType
				Case 0 : iLine = iZC_FindInTargets(Targets(), sName, #ITEM_Macro,		sFallbackModules())
				Case 1 : iLine = iZC_FindInTargets(Targets(), sName, #ITEM_Import,		sFallbackModules())
				Case 2 : iLine = iZC_FindInTargets(Targets(), sName, #ITEM_Prototype,	sFallbackModules())
				Case 3 : iLine = iZC_FindInTargets(Targets(), sName, #ITEM_Declare,		sFallbackModules())
			EndSelect

			If iLine
				Break
			EndIf
		Next

	EndIf

	If iLine

		; do not jump if the procedure header itself was double-clicked
		If Targets()\iKind = #ZC_Jump_Active And *ActiveSource\CurrentLine = iLine
			iResult = 0
		Else
			iResult = iZC_JumpToTarget(@Targets(), iLine)
		EndIf

	EndIf

	FreeList(Targets())
	FreeList(sOpenModules())
	FreeList(sCandidateModules())
	FreeList(sFallbackModules())

	ProcedureReturn iResult
EndProcedure
;- [ZC-JumpAnyFile] end -------------------------------------------------------------------------


;- ToolsPanel plugin functions


Procedure ProcedureBrowser_CreateFunction(*Entry.ToolsPanelEntry)
  
  If ProcedureMulticolor
    ProcedureBrowserPreviousIndex = -1
    ProcedureBrowserCurrentIndex = -1
    
    ProcedureBrowserHighlightFrontColor = Colors(#COLOR_SelectionFront)\UserValue
    ProcedureBrowserHighlightBackColor = Colors(#COLOR_Selection)\UserValue
    If Colors(#COLOR_Comment)\Enabled
      ProcedureBrowserCommentFrontColor = Colors(#COLOR_Comment)\UserValue
    Else
      ProcedureBrowserCommentFrontColor = ToolsPanelFrontColor
    EndIf
    ProcedureBrowserCommentBackColor = ToolsPanelBackColor
    
    ; Filter.
    StringGadget(#GADGET_ProcedureBrowser_FilterInput, 0, 0, 0, 0, "")
		CheckBoxGadget(#GADGET_ZCProcRegex, 0, 0, 0, 0, Language("ToolsPanel", "ZCExpRegex"))	; [ZC-ProcFilter] added 24/11/2026 - plain text / regex
		SetGadgetState(#GADGET_ZCProcRegex, gbZCProcRegex)
		GadgetToolTip(#GADGET_ZCProcRegex, Language("ToolsPanel", "ZCProcRegexTip"))
		GadgetToolTip(#GADGET_ProcedureBrowser_FilterInput, sZC_ProcFilter_Tip())
      
    ; Buttons for coloring, automatic selection and scrolling. 
    ButtonImageGadget(#GADGET_ProcedureBrowser_HideModuleNames, 0, 0, 0, 0, ImageID(#IMAGE_ProcedureBrowser_HideModuleNames), #PB_Button_Toggle)
    ButtonImageGadget(#GADGET_ProcedureBrowser_HighlightProcedure, 0, 0, 0, 0, ImageID(#IMAGE_ProcedureBrowser_HighlightProcedure), #PB_Button_Toggle)
    ButtonImageGadget(#GADGET_ProcedureBrowser_ScrollProcedure, 0, 0, 0, 0, ImageID(#IMAGE_ProcedureBrowser_ScrollProcedure), #PB_Button_Toggle)
    ButtonImageGadget(#GADGET_ProcedureBrowser_EnableFolding, 0, 0, 0, 0, ImageID(#IMAGE_ProcedureBrowser_EnableFolding), #PB_Button_Toggle)
    ButtonImageGadget(#GADGET_ProcedureBrowser_FrontColor, 0, 0, 0, 0, ImageID(#IMAGE_ProcedureBrowser_FrontColor))
    ButtonImageGadget(#GADGET_ProcedureBrowser_BackColor, 0, 0, 0, 0, ImageID(#IMAGE_ProcedureBrowser_BackColor))
    ButtonImageGadget(#GADGET_ProcedureBrowser_RestoreColor, 0, 0, 0, 0, ImageID(#IMAGE_ProcedureBrowser_RestoreColor))
    ButtonImageGadget(#GADGET_ProcedureBrowser_CopyClipboard, 0, 0, 0, 0, ImageID(#IMAGE_ProcedureBrowser_CopyClipboard))
    ButtonImageGadget(#GADGET_ProcedureBrowser_SwitchButtons, 0, 0, 0, 0, ImageID(#IMAGE_ProcedureBrowser_SwitchButtons))

		; [ZC-ModernFlat] added 09/12/2026 - flat in the modern look (the bottom icon bar, the filter box, Regex)
		ZC_FlatCtl_Add(#GADGET_ProcedureBrowser_FilterInput,		#ZC_FlatCtl_Edit)
		ZC_FlatCtl_Add(#GADGET_ZCProcRegex,						#ZC_FlatCtl_Check)
		ZC_FlatCtl_Add(#GADGET_ProcedureBrowser_HideModuleNames,	#ZC_FlatCtl_Button)
		ZC_FlatCtl_Add(#GADGET_ProcedureBrowser_HighlightProcedure,	#ZC_FlatCtl_Button)
		ZC_FlatCtl_Add(#GADGET_ProcedureBrowser_ScrollProcedure,	#ZC_FlatCtl_Button)
		ZC_FlatCtl_Add(#GADGET_ProcedureBrowser_EnableFolding,		#ZC_FlatCtl_Button)
		ZC_FlatCtl_Add(#GADGET_ProcedureBrowser_FrontColor,		#ZC_FlatCtl_Button)
		ZC_FlatCtl_Add(#GADGET_ProcedureBrowser_BackColor,			#ZC_FlatCtl_Button)
		ZC_FlatCtl_Add(#GADGET_ProcedureBrowser_RestoreColor,		#ZC_FlatCtl_Button)
		ZC_FlatCtl_Add(#GADGET_ProcedureBrowser_CopyClipboard,		#ZC_FlatCtl_Button)
		ZC_FlatCtl_Add(#GADGET_ProcedureBrowser_SwitchButtons,		#ZC_FlatCtl_Button)

    CompilerIf #CompileLinuxGtk
      GtkSignalConnect(GadgetID(#GADGET_ProcedureBrowser_CopyClipboard), "button-press-event", @ProcedureBrowser_CopyClipboardButtonEvent(), 0)
    CompilerEndIf

    GadgetToolTip(#GADGET_ProcedureBrowser_HideModuleNames, Language("ToolsPanel", "HideModuleNames"))
    GadgetToolTip(#GADGET_ProcedureBrowser_HighlightProcedure, Language("ToolsPanel", "HighlightProcedure"))
    GadgetToolTip(#GADGET_ProcedureBrowser_ScrollProcedure, Language("ToolsPanel", "ScrollProcedure"))
    GadgetToolTip(#GADGET_ProcedureBrowser_EnableFolding, Language("ToolsPanel", "EnableFolding"))
    GadgetToolTip(#GADGET_ProcedureBrowser_FrontColor, Language("ToolsPanel", "FrontColor"))
    GadgetToolTip(#GADGET_ProcedureBrowser_BackColor, Language("ToolsPanel", "BackColor"))
    GadgetToolTip(#GADGET_ProcedureBrowser_RestoreColor, Language("ToolsPanel", "RestoreColor"))
    GadgetToolTip(#GADGET_ProcedureBrowser_CopyClipboard, Language("ToolsPanel", "CopyClipboard"))
    GadgetToolTip(#GADGET_ProcedureBrowser_SwitchButtons, Language("ToolsPanel", "SwitchButtons"))
  
    If EnableAccessibility
      ; Sets a label on the buttons for screen reader users.
      ; This label is only ever seen by screen readers, and never visually shown.
      SetGadgetText(#GADGET_ProcedureBrowser_HideModuleNames, Language("ToolsPanel", "HideModuleNames"))
      SetGadgetText(#GADGET_ProcedureBrowser_HighlightProcedure, Language("ToolsPanel", "HighlightProcedure"))
      SetGadgetText(#GADGET_ProcedureBrowser_ScrollProcedure, Language("ToolsPanel", "ScrollProcedure"))
      SetGadgetText(#GADGET_ProcedureBrowser_EnableFolding, Language("ToolsPanel", "EnableFolding"))
      SetGadgetText(#GADGET_ProcedureBrowser_FrontColor, Language("ToolsPanel", "FrontColor"))
      SetGadgetText(#GADGET_ProcedureBrowser_BackColor, Language("ToolsPanel", "BackColor"))
      SetGadgetText(#GADGET_ProcedureBrowser_RestoreColor, Language("ToolsPanel", "RestoreColor"))
      SetGadgetText(#GADGET_ProcedureBrowser_CopyClipboard, Language("ToolsPanel", "CopyClipboard"))
      SetGadgetText(#GADGET_ProcedureBrowser_SwitchButtons, Language("ToolsPanel", "SwitchButtons"))
     EndIf

    SetGadgetState(#GADGET_ProcedureBrowser_HideModuleNames, ProcedureBrowserHideModuleName)
    SetGadgetState(#GADGET_ProcedureBrowser_HighlightProcedure, ProcedureBrowserHighlightProcedure)
    SetGadgetState(#GADGET_ProcedureBrowser_ScrollProcedure, ProcedureBrowserScrollProcedure)
    SetGadgetState(#GADGET_ProcedureBrowser_EnableFolding, ProcedureBrowserEnableFolding)
    
    DisableGadget(#GADGET_ProcedureBrowser_FrontColor, #True)
    DisableGadget(#GADGET_ProcedureBrowser_BackColor, #True)
    DisableGadget(#GADGET_ProcedureBrowser_RestoreColor, #True)

    ListIconGadget(#GADGET_ProcedureBrowser, 0, 0, 0, 0, "Procedures", 100, #PB_ListIcon_FullRowSelect)
    
    CompilerIf #CompileWindows
      SetWindowLongPtr_(GadgetID(#GADGET_ProcedureBrowser), #GWL_STYLE, GetWindowLongPtr_(GadgetID(#GADGET_ProcedureBrowser), #GWL_STYLE) | #LVS_NOCOLUMNHEADER)
      SendMessage_(GadgetID(#GADGET_ProcedureBrowser), #LVM_SETEXTENDEDLISTVIEWSTYLE, $10000, $10000)	; [ZC-ProcNoFlash] added 21/12/2026: LVS_EX_DOUBLEBUFFER - drawn off screen, no flash on resize
    CompilerElseIf #CompileLinuxGtk
      gtk_tree_view_set_headers_visible_(GadgetID(#GADGET_ProcedureBrowser), #False)
    CompilerElseIf #CompileMacCocoa
      CocoaMessage(0, GadgetID(#GADGET_ProcedureBrowser), "setHeaderView:", #False)
    CompilerEndIf
    
  Else
    ListViewGadget(#GADGET_ProcedureBrowser, 0, 0, 0, 0)
  EndIf

  
  If *Entry\IsSeparateWindow = 0 Or NoIndependentToolsColors = 0
    ToolsPanel_ApplyColors(#GADGET_ProcedureBrowser)
  EndIf
  
  ProcedureBrowserMode = 1 ; indicate that the procedurebrowser is present
  
  If *ActiveSource
    UpdateProcedureList()
  EndIf
  
  If ProcedureMulticolor
    ; Add a timer so that the procedure browser can be updated with the current cursor position in the editor.
    AddWindowTimer(#WINDOW_Main, #TIMER_ProcedureBrowser, ProcedureBrowserHighlightTimer)
    BindEvent(#PB_Event_Timer, @ProcedureBrowser_HighlightTimer(), #WINDOW_Main, #TIMER_ProcedureBrowser)
  EndIf
  
EndProcedure


Procedure ProcedureBrowser_DestroyFunction(*Entry.ToolsPanelEntry)
  
  ProcedureBrowserMode = 0 ; indicate that the procedurebrowser is not enabled

	If giZCProcFilterRe	; [ZC-ProcFilter] cleanup: the filter's regex
		FreeRegularExpression(giZCProcFilterRe)
		giZCProcFilterRe = 0
	EndIf
  
  ; It is not checked whether the timer is active at all. The ProcedureMulticolor variable is no longer valid for a query.
  ; Remove the timer.
  RemoveWindowTimer(#WINDOW_Main, #TIMER_ProcedureBrowser)
  UnbindEvent(#PB_Event_Timer, @ProcedureBrowser_HighlightTimer(), #WINDOW_Main, #TIMER_ProcedureBrowser)
  
  ; Two different gadgets, ListView and ListIconView, are created with the same number, but not at the same time.
  ; Maybe this is a problem, so release the gadget here.
  If IsGadget(#GADGET_ProcedureBrowser)
    FreeGadget(#GADGET_ProcedureBrowser)
  EndIf
  
EndProcedure


Procedure ProcedureBrowser_ResizeHandler(*Entry.ToolsPanelEntry, PanelWidth, PanelHeight)
  Protected Height.l, Width.l, Space, StayOnTopHeight.l, StayOnTopWidth.l, ScrollBar
  Protected lZCRxH.l, lZCRxW.l	; [ZC-Explicit] 18/12/2026 were undeclared (EnableExplicit)
  Protected iZCColW.i			; [ZC-ProcNoFlash] added 21/12/2026: the column's new width
  
  If ProcedureMulticolor
    GetRequiredSize(#GADGET_ProcedureBrowser_SwitchButtons, @Width.l, @Height.l)
    
    CompilerIf #CompileWindows
      Space = 3
    CompilerElse
      Space = 6 ; looks better on Linux/OSX with some more space
    CompilerEndIf

    If *Entry\IsSeparateWindow
      ; Small hack: If there is enough space, place the buttons next to the 'StayOnTop' checkbox
      If #DEFAULT_CanWindowStayOnTop
        GetRequiredSize(*Entry\ToolStayOnTop, @StayOnTopWidth.l, @StayOnTopHeight.l)
        If StayOnTopWidth < PanelWidth-10-5*Width-4*Space
          PanelHeight = WindowHeight(*Entry\ToolWindowID)
          ResizeGadget(*Entry\ToolStayOnTop, #PB_Ignore, PanelHeight-5-Height+(Height-StayOnTopHeight)/2, StayOnTopWidth, #PB_Ignore)
        EndIf
      EndIf
      
      ResizeGadget(#GADGET_ProcedureBrowser, 5, 10+Height, PanelWidth-10, PanelHeight-Height-25-Height)
    Else
      ResizeGadget(#GADGET_ProcedureBrowser, 0, 10+Height, PanelWidth, PanelHeight-Height-20-Height)
    EndIf

		GetRequiredSize(#GADGET_ZCProcRegex, @lZCRxW, @lZCRxH)															; [ZC-ProcFilter] the Regex tick box at its right [ZC-Explicit]
		ResizeGadget(#GADGET_ProcedureBrowser_FilterInput,	5,						5,	PanelWidth - 15 - lZCRxW,	Height)	; [ZC-ProcFilter] (was PanelWidth-10 wide)
		ResizeGadget(#GADGET_ZCProcRegex,					PanelWidth - 5 - lZCRxW,	5,	lZCRxW,						Height)
    
    ResizeGadget(#GADGET_ProcedureBrowser_HideModuleNames, PanelWidth-5-5*Width-4*Space, PanelHeight-Height-5, Width, Height)
    ResizeGadget(#GADGET_ProcedureBrowser_HighlightProcedure, PanelWidth-5-4*Width-3*Space, PanelHeight-Height-5, Width, Height)
    ResizeGadget(#GADGET_ProcedureBrowser_ScrollProcedure, PanelWidth-5-3*Width-2*Space, PanelHeight-Height-5, Width, Height)
    ResizeGadget(#GADGET_ProcedureBrowser_EnableFolding, PanelWidth-5-2*Width-Space, PanelHeight-Height-5, Width, Height)
    ResizeGadget(#GADGET_ProcedureBrowser_FrontColor, PanelWidth-5-5*Width-4*Space, PanelHeight-Height-5, Width, Height)
    ResizeGadget(#GADGET_ProcedureBrowser_BackColor, PanelWidth-5-4*Width-3*Space, PanelHeight-Height-5, Width, Height)
    ResizeGadget(#GADGET_ProcedureBrowser_RestoreColor, PanelWidth-5-3*Width-2*Space, PanelHeight-Height-5, Width, Height)
    ResizeGadget(#GADGET_ProcedureBrowser_CopyClipboard, PanelWidth-5-2*Width-Space, PanelHeight-Height-5, Width, Height)
    ResizeGadget(#GADGET_ProcedureBrowser_SwitchButtons, PanelWidth-5-Width, PanelHeight-Height-5, Width, Height)
    
    HideGadget(#GADGET_ProcedureBrowser_HideModuleNames, ProcedureBrowserSwitchButtons)
    HideGadget(#GADGET_ProcedureBrowser_HighlightProcedure, ProcedureBrowserSwitchButtons)
    HideGadget(#GADGET_ProcedureBrowser_ScrollProcedure, ProcedureBrowserSwitchButtons)
    HideGadget(#GADGET_ProcedureBrowser_EnableFolding, ProcedureBrowserSwitchButtons)
    HideGadget(#GADGET_ProcedureBrowser_FrontColor, Bool(Not ProcedureBrowserSwitchButtons))
    HideGadget(#GADGET_ProcedureBrowser_BackColor, Bool(Not ProcedureBrowserSwitchButtons))
    HideGadget(#GADGET_ProcedureBrowser_RestoreColor, Bool(Not ProcedureBrowserSwitchButtons))
    HideGadget(#GADGET_ProcedureBrowser_CopyClipboard, Bool(Not ProcedureBrowserSwitchButtons))
   
    CompilerSelect #PB_Compiler_OS
      CompilerCase #PB_OS_Windows
        ScrollBar = GetSystemMetrics_(#SM_CXVSCROLL) + 5
      CompilerCase #PB_OS_Linux
        ScrollBar = 25
      CompilerCase #PB_OS_MacOS
        ScrollBar = 25
      CompilerDefault
        CompilerError "Unknown OS."
    CompilerEndSelect

    iZCColW = GadgetWidth(#GADGET_ProcedureBrowser) - ScrollBar	; [ZC-ProcNoFlash] changed 21/12/2026: set only when the width changed (each set redrew the whole list)

    If GetGadgetItemAttribute(#GADGET_ProcedureBrowser, #PB_Ignore, #PB_ListIcon_ColumnWidth, #ProcedureBrowserColumnName) <> iZCColW
      SetGadgetItemAttribute(#GADGET_ProcedureBrowser, #PB_Ignore, #PB_ListIcon_ColumnWidth, iZCColW, #ProcedureBrowserColumnName)
    EndIf

  Else
    If *Entry\IsSeparateWindow
      ResizeGadget(#GADGET_ProcedureBrowser, 5, 5, PanelWidth-10, PanelHeight-10)
    Else
      ResizeGadget(#GADGET_ProcedureBrowser, 0, 0, PanelWidth, PanelHeight)
    EndIf
  EndIf
  
EndProcedure



Procedure ProcedureBrowser_EventHandler(*Entry.ToolsPanelEntry, EventGadgetID)
  Protected EventGadgetType, index, Color
  
  If *ActiveSource <> *ProjectInfo And (*ActiveSource\IsForm = 0 Or (*ActiveSource\IsForm = 1 And FormWindows()\current_view = 0))   
    ;
    ; On OSX, for some reason we get events when you type in the Scintilla, so only react when the browser is focused
    ; as else the Caret jumps around to the selected procedure all the time
    ;
    Protected EventValid = #False
    CompilerIf #CompileMac
      If EventGadgetID = #GADGET_ProcedureBrowser And GetActiveGadget() = #GADGET_ProcedureBrowser
        EventValid = #True
      EndIf
    CompilerElse
      If EventGadgetID = #GADGET_ProcedureBrowser
        EventValid = #True
      EndIf
    CompilerEndIf
    
    ; Ignore the events for left/right and double clicks, it should be enough for change.
    If ProcedureMulticolor
      EventGadgetType = EventType()
      If EventValid And Not (EventGadgetType = #PB_EventType_Change)
        EventValid = #False
        SetGadgetState(#GADGET_ProcedureBrowser, -1)
      EndIf
    EndIf
    
    If EventValid
      index = GetGadgetState(#GADGET_ProcedureBrowser)
      If index <> -1
        SelectElement(ProcedureList(), index)
        ChangeActiveLine(ProcedureList()\Line, 0)
        
        ; Unfold the procedure block if it was folded
        If ProcedureMulticolor
          If ProcedureBrowserEnableFolding
            SendEditorMessage(#SCI_ENSUREVISIBLE, ProcedureList()\Line)
          EndIf
        Else
          SendEditorMessage(#SCI_ENSUREVISIBLE, ProcedureList()\Line)
        EndIf
        
        CompilerIf #CompileMac Or #CompileLinuxGtk
          ; remove selection so the we won't get more jumps to the procedure start! (OSX/Linux specific problem)
          ; Don't do it on QT as it causes another event causing the cursor to jump back to the first procedure
          SetGadgetState(#GADGET_ProcedureBrowser, -1)
        CompilerEndIf
        
        If ProcedureMulticolor
          ; Save the current index for coloring.
          ; Display the previously selected item again with user or standard colors and highlight the currently selected item.
          ProcedureBrowserHighlightTimerForce = #True
          ProcedureBrowser_Highlight(index, ProcedureList()\Type, ProcedureList()\Line)
          ProcedureBrowserCurrentIndex = index ; The index does not have to match the highlighted entry.
        EndIf
        
      EndIf
    EndIf

    If ProcedureMulticolor
      ; Process the events for the buttons for coloring, automatic selection and scrolling.
      Select EventGadgetID
          
        Case #GADGET_ProcedureBrowser_FilterInput
          If EventGadgetType = #PB_EventType_Change
            ProcedureBrowser_Filter(GetGadgetText(#GADGET_ProcedureBrowser_FilterInput))
          EndIf

				Case #GADGET_ZCProcRegex	; [ZC-ProcFilter] added 24/11/2026 - plain text <-> regex: the same text filtered again
					gbZCProcRegex = Bool(GetGadgetState(#GADGET_ZCProcRegex) = #PB_Checkbox_Checked)
					ProcedureBrowser_Filter(GetGadgetText(#GADGET_ProcedureBrowser_FilterInput))
        
        Case #GADGET_ProcedureBrowser_HideModuleNames
          ProcedureBrowserHideModuleName = GetGadgetState(EventGadgetID)
          UpdateProcedureList()
          ; Display a previously selected procedure selected again.
          If ProcedureBrowserPreviousIndex > -1
            SetGadgetItemColor(#GADGET_ProcedureBrowser, ProcedureBrowserPreviousIndex,
              #PB_Gadget_BackColor, ProcedureBrowserHighlightBackColor, #ProcedureBrowserColumnName)
            SetGadgetItemColor(#GADGET_ProcedureBrowser, ProcedureBrowserPreviousIndex,
              #PB_Gadget_FrontColor, ProcedureBrowserHighlightFrontColor, #ProcedureBrowserColumnName)
          EndIf
          ProcedureBrowserHighlightTimerForce = #True
          If Not *Entry\IsSeparateWindow
            SetActiveGadget(*ActiveSource\EditorGadget)
          EndIf
          
        Case #GADGET_ProcedureBrowser_HighlightProcedure
          ProcedureBrowserHighlightProcedure = GetGadgetState(EventGadgetID)
          If ProcedureBrowserHighlightProcedure
            ProcedureBrowserHighlightTimerForce = #True
          Else
            If ProcedureBrowserPreviousIndex > -1
              SelectElement(ProcedureList(), ProcedureBrowserPreviousIndex)
            Else
              ProcedureBrowser_ItemHighlight(-1, -1)
            EndIf
          EndIf
          If Not *Entry\IsSeparateWindow
            SetActiveGadget(*ActiveSource\EditorGadget)
          EndIf
          
        Case #GADGET_ProcedureBrowser_ScrollProcedure
          ProcedureBrowserScrollProcedure = GetGadgetState(EventGadgetID)
          If Not *Entry\IsSeparateWindow
            SetActiveGadget(*ActiveSource\EditorGadget)
          EndIf
          
        Case #GADGET_ProcedureBrowser_EnableFolding
          ProcedureBrowserEnableFolding = GetGadgetState(EventGadgetID)
          If Not *Entry\IsSeparateWindow
            SetActiveGadget(*ActiveSource\EditorGadget)
          EndIf
          
        Case #GADGET_ProcedureBrowser_FrontColor
          If ProcedureBrowserCurrentIndex > -1
            Color = ColorRequester(ProcedureBrowser_ItemColorGet(ProcedureBrowserCurrentIndex, #True))
            If Color <> -1
              SelectElement(ProcedureList(), ProcedureBrowserCurrentIndex)
              ProcedureBrowser_ItemColorSave(ProcedureList()\Name$, Color, -1)
              ProcedureBrowser_ItemColorUpdate()
            EndIf
          EndIf
          If Not *Entry\IsSeparateWindow
            SetActiveGadget(*ActiveSource\EditorGadget)
          EndIf
          
        Case #GADGET_ProcedureBrowser_BackColor
          If ProcedureBrowserCurrentIndex > -1
            Color = ColorRequester(ProcedureBrowser_ItemColorGet(ProcedureBrowserCurrentIndex, #False))
            If Color <> -1
              SelectElement(ProcedureList(), ProcedureBrowserCurrentIndex)
              ProcedureBrowser_ItemColorSave(ProcedureList()\Name$, -1, Color)
              ProcedureBrowser_ItemColorUpdate()
            EndIf
          EndIf
          If Not *Entry\IsSeparateWindow
            SetActiveGadget(*ActiveSource\EditorGadget)
          EndIf
          
        Case #GADGET_ProcedureBrowser_RestoreColor
          If ProcedureBrowserCurrentIndex > -1
            SelectElement(ProcedureList(), ProcedureBrowserCurrentIndex)
            ProcedureBrowser_ItemColorDelete(ProcedureList()\Name$)
            ProcedureBrowser_ItemColorUpdate()
          EndIf
          If Not *Entry\IsSeparateWindow
            SetActiveGadget(*ActiveSource\EditorGadget)
          EndIf
          
        CompilerIf Not #CompileLinuxGtk ; Event is processed in ProcedureBrowser_CopyClipboardButtonEvent().
        Case #GADGET_ProcedureBrowser_CopyClipboard
          ProcedureBrowser_ItemsCopyClipbord(0)
          If Not *Entry\IsSeparateWindow
            SetActiveGadget(*ActiveSource\EditorGadget)
          EndIf
        CompilerEndIf
          
        Case #GADGET_ProcedureBrowser_SwitchButtons
          ProcedureBrowserSwitchButtons = Bool(Not ProcedureBrowserSwitchButtons)
          HideGadget(#GADGET_ProcedureBrowser_HideModuleNames, ProcedureBrowserSwitchButtons)
          HideGadget(#GADGET_ProcedureBrowser_HighlightProcedure, ProcedureBrowserSwitchButtons)
          HideGadget(#GADGET_ProcedureBrowser_ScrollProcedure, ProcedureBrowserSwitchButtons)
          HideGadget(#GADGET_ProcedureBrowser_EnableFolding, ProcedureBrowserSwitchButtons)
          HideGadget(#GADGET_ProcedureBrowser_FrontColor, Bool(Not ProcedureBrowserSwitchButtons))
          HideGadget(#GADGET_ProcedureBrowser_BackColor, Bool(Not ProcedureBrowserSwitchButtons))
          HideGadget(#GADGET_ProcedureBrowser_RestoreColor, Bool(Not ProcedureBrowserSwitchButtons))
          HideGadget(#GADGET_ProcedureBrowser_CopyClipboard, Bool(Not ProcedureBrowserSwitchButtons))
          If Not *Entry\IsSeparateWindow
            SetActiveGadget(*ActiveSource\EditorGadget)
          EndIf
       
      EndSelect
    EndIf
    
  EndIf
  
EndProcedure


Procedure ProcedureBrowser_PreferenceLoad(*Entry.ToolsPanelEntry)
  Protected Pos1, Pos2, Text$
  
  PreferenceGroup("ProcedureBrowser")
  ProcedureBrowserSort = ReadPreferenceLong  ("Sort", 0) ; 0=by line, nogroup, 1=by line, group, 2=byname, nogroup  3 = byname, group
  DisplayProtoType     = ReadPreferenceLong  ("Prototype", 0)
  ProcedureMulticolor  = ReadPreferenceLong  ("Multicolor", 1)
  
  ProcedureBrowserHideModuleName = ReadPreferenceLong("HideModuleName", 0)
  ProcedureBrowserHighlightProcedure = ReadPreferenceLong("HighlightProcedure", 1)
  ProcedureBrowserHighlightTimer = ReadPreferenceLong("HighlightTimer", 1000)
  ProcedureBrowserScrollProcedure = ReadPreferenceLong("ScrollProcedure", 1)
  ProcedureBrowserEnableFolding = ReadPreferenceLong("EnableFolding", 0)
  ProcedureBrowserSwitchButtons = ReadPreferenceLong("SwitchButtons", 0)
  
  PreferenceGroup("ProcedureBrowser_ItemColor")
  ClearList(ProcedureBrowserItemColorList())
  If ExaminePreferenceKeys()
    While NextPreferenceKey()
      With ProcedureBrowserItemColorList()
        Pos1 = FindString(PreferenceKeyValue(), ",")
        If Pos1
          Pos2 = FindString(PreferenceKeyValue(), ",", Pos1+1)
          If Pos2
            Text$ = Mid(PreferenceKeyValue(), Pos2+1)
            If Asc(Text$)
              AddElement(ProcedureBrowserItemColorList())
              \FrontColor = Val(Mid(PreferenceKeyValue(), 1, Pos1))
              \BackColor = Val(Mid(PreferenceKeyValue(), Pos1+1, Pos2-Pos1-1))
              \Text$ = Text$
            EndIf
          EndIf
        EndIf
      EndWith
    Wend
  EndIf
  
EndProcedure


Procedure ProcedureBrowser_PreferenceSave(*Entry.ToolsPanelEntry)
  Protected Counter
  
  PreferenceComment("")
  PreferenceGroup("ProcedureBrowser")
  WritePreferenceLong("Sort", ProcedureBrowserSort)
  WritePreferenceLong("Prototype", DisplayProtoType)
  WritePreferenceLong("Multicolor", ProcedureMulticolor)
  
  WritePreferenceLong("HideModuleName", ProcedureBrowserHideModuleName)
  WritePreferenceLong("HighlightProcedure", ProcedureBrowserHighlightProcedure)
  WritePreferenceLong("HighlightTimer", ProcedureBrowserHighlightTimer)
  WritePreferenceLong("ScrollProcedure", ProcedureBrowserScrollProcedure)
  WritePreferenceLong("EnableFolding", ProcedureBrowserEnableFolding)
  WritePreferenceLong("SwitchButtons", ProcedureBrowserSwitchButtons)
  
  PreferenceComment("")
  PreferenceGroup("ProcedureBrowser_ItemColor")
  With ProcedureBrowserItemColorList()
    Counter = 1
    ForEach ProcedureBrowserItemColorList()
      WritePreferenceString(Str(Counter),  "" + \FrontColor + "," + \BackColor + "," + \Text$)
      Counter + 1
    Next
  EndWith
  
EndProcedure


Procedure ProcedureBrowser_PreferenceStart(*Entry.ToolsPanelEntry)
  
  Backup_ProcedureBrowserSort = ProcedureBrowserSort
  Backup_DisplayProtoType = DisplayProtoType
  Backup_ProcedureMulticolor = ProcedureMulticolor
  
EndProcedure


Procedure ProcedureBrowser_PreferenceApply(*Entry.ToolsPanelEntry)
  
  ProcedureBrowserSort = Backup_ProcedureBrowserSort
  DisplayProtoType = Backup_DisplayProtoType
  ProcedureMulticolor = Backup_ProcedureMulticolor
  
EndProcedure


Procedure ProcedureBrowser_PreferenceCreate(*Entry.ToolsPanelEntry)
  Protected Height, Width
  
  CheckBoxGadget(#GADGET_Preferences_ProcedureBrowserSort, 10, 10, 300, 25, Language("Preferences","ProcedureSort"))
  CheckBoxGadget(#GADGET_Preferences_ProcedureBrowserGroup, 10, 40, 300, 25, Language("Preferences","ProcedureGroup"))
  CheckBoxGadget(#GADGET_Preferences_ProcedureProtoType, 10, 70, 300, 25, Language("Preferences", "ProcedurePrototype"))
  CheckBoxGadget(#GADGET_Preferences_ProcedureMulticolor, 10, 100, 300, 25, Language("Preferences", "ProcedureMulticolor"))
  
  GetRequiredSize(#GADGET_Preferences_ProcedureBrowserSort, @Width, @Height)
  Width = Max(Width, GetRequiredWidth(#GADGET_Preferences_ProcedureBrowserGroup))
  Width = Max(Width, GetRequiredWidth(#GADGET_Preferences_ProcedureProtoType))
  Width = Max(Width, GetRequiredWidth(#GADGET_Preferences_ProcedureMulticolor))
  
  ResizeGadget(#GADGET_Preferences_ProcedureBrowserSort,  10, 10, Width, Height)
  ResizeGadget(#GADGET_Preferences_ProcedureBrowserGroup, 10, 15+Height, Width, Height)
  ResizeGadget(#GADGET_Preferences_ProcedureProtoType,    10, 20+Height*2, Width, Height)
  ResizeGadget(#GADGET_Preferences_ProcedureMulticolor, 10, 25+Height*3, Width, Height)
  
  If Backup_ProcedureBrowserSort >= 2
    SetGadgetState(#GADGET_Preferences_ProcedureBrowserSort, 1)
  EndIf
  SetGadgetState(#GADGET_Preferences_ProcedureBrowserGroup, Backup_ProcedureBrowserSort % 2)
  
  SetGadgetState(#GADGET_Preferences_ProcedureProtoType, Backup_DisplayProtoType)
  SetGadgetState(#GADGET_Preferences_ProcedureMulticolor, Backup_ProcedureMulticolor)
  
EndProcedure


Procedure ProcedureBrowser_PreferenceDestroy(*Entry.ToolsPanelEntry)
  
  Backup_ProcedureBrowserSort  = 2*GetGadgetState(#GADGET_Preferences_ProcedureBrowserSort)
  Backup_ProcedureBrowserSort  + GetGadgetState(#GADGET_PReferences_ProcedureBrowserGroup)
  Backup_DisplayProtoType = GetGadgetState(#GADGET_Preferences_ProcedureProtoType)
  Backup_ProcedureMulticolor = GetGadgetState(#GADGET_Preferences_ProcedureMulticolor)
  
EndProcedure


Procedure ProcedureBrowser_PreferenceEvents(*Entry.ToolsPanelEntry, EventGadgetID)
  ;
  ; nothing here
  ;
EndProcedure

Procedure ProcedureBrowser_PreferenceChanged(*Entry.ToolsPanelEntry, IsConfigOpen)
  Protected Sort
  
  If IsConfigOpen
    Sort  = 2*GetGadgetState(#GADGET_Preferences_ProcedureBrowserSort)
    Sort  + GetGadgetState(#GADGET_PReferences_ProcedureBrowserGroup)
    If Sort <> ProcedureBrowserSort
      ProcedureReturn 1
    ElseIf GetGadgetState(#GADGET_Preferences_ProcedureProtoType) <> DisplayProtoType
      ProcedureReturn 1
    ElseIf GetGadgetState(#GADGET_Preferences_ProcedureMulticolor) <> ProcedureMulticolor
      ProcedureReturn 1
    EndIf
    
  Else
    If ProcedureBrowserSort <> Backup_ProcedureBrowserSort Or DisplayProtoType <> Backup_DisplayProtoType
      ProcedureReturn 1
    ElseIf ProcedureMulticolor <> Backup_ProcedureMulticolor
      ProcedureReturn 1
    EndIf
    
  EndIf
  
  ProcedureReturn 0
EndProcedure


;- Initialisation code
; This will make this Tool available to the editor
;
Define ProcedureBrowser_VT.ToolsPanelFunctions

ProcedureBrowser_VT\CreateFunction      = @ProcedureBrowser_CreateFunction()
ProcedureBrowser_VT\DestroyFunction     = @ProcedureBrowser_DestroyFunction()
ProcedureBrowser_VT\ResizeHandler       = @ProcedureBrowser_ResizeHandler()
ProcedureBrowser_VT\EventHandler        = @ProcedureBrowser_EventHandler()
ProcedureBrowser_VT\PreferenceLoad      = @ProcedureBrowser_PreferenceLoad()
ProcedureBrowser_VT\PreferenceSave      = @ProcedureBrowser_PreferenceSave()
ProcedureBrowser_VT\PreferenceStart     = @ProcedureBrowser_PreferenceStart()
ProcedureBrowser_VT\PreferenceApply     = @ProcedureBrowser_PreferenceApply()
ProcedureBrowser_VT\PreferenceCreate    = @ProcedureBrowser_PreferenceCreate()
ProcedureBrowser_VT\PreferenceDestroy   = @ProcedureBrowser_PreferenceDestroy()
ProcedureBrowser_VT\PreferenceEvents    = @ProcedureBrowser_PreferenceEvents()
ProcedureBrowser_VT\PreferenceChanged   = @ProcedureBrowser_PreferenceChanged()


AddElement(AvailablePanelTools())

AvailablePanelTools()\FunctionsVT          = @ProcedureBrowser_VT
AvailablePanelTools()\NeedPreferences      = 1
AvailablePanelTools()\NeedConfiguration    = 1
AvailablePanelTools()\PreferencesWidth     = 320
AvailablePanelTools()\PreferencesHeight    = 120
AvailablePanelTools()\NeedDestroyFunction  = 1
AvailablePanelTools()\ToolID$              = "ProcedureBrowser"
AvailablePanelTools()\PanelTitle$          = "ProcedureBrowserShort"
AvailablePanelTools()\ToolName$            = "ProcedureBrowserLong"
AvailablePanelTools()\PanelTabOrder        = 1

