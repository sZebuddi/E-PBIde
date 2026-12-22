; --------------------------------------------------------------------------------------------
;  Copyright (c) Fantaisie Software. All rights reserved.
;  Dual licensed under the GPL and Fantaisie Software licenses.
;  See LICENSE and LICENSE-FANTAISIE in the project root for license information.
; --------------------------------------------------------------------------------------------
;  [ZC-Licence] MODIFIED FILE - changed by Zeb & Claude (unofficial dark-mode IDE fork, not by Fantaisie Software).
;  Based on fantaisie-software/purebasic, branch devel, commit d6bf109 of 2026-11-18 ([ZC-Merge] merged 2026-11-20, first based on edb9c0e of 2026-10-08). Last modified 2026-12-09 ([ZC-ModernFlat] icon bar, search box, < > and Regex flat in the modern look); 2026-11-21 ([ZC-TplSearch] search row in the Templates panel, [ZC-TplResults] results list in a splitter, [ZC-TplThread] search in a thread, [ZC-TplFast] search after typing pauses + shared copy); 2026-11-11 ([ZC-ModTpl] v4).
;  Every change is marked [ZC-...]; see CHANGES-DarkMode.txt. Changes released under the GPL v3.
;  [ZC-Credit] Extra term for these changes (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------



;TODO: mac: edit menu in treegadget and edit window!

Structure Template
  Name$
  IsDirectory.l
  Sublevel.l
  IsExpanded.l ; for directories
  
  Comment$
  Code$
	bZCModule.b	; [ZC-ModTpl] added - made from your module files (ZC_ModuleTemplates.pb): shown, never saved
	iZCKind.b		; [ZC-ModTpl] v4 added - ZCModTpl::#Kind_... (folder, include, procedure ...)
	sZCModule.s		; [ZC-ModTpl] v4 added - the module's name
	sZCFile.s		; [ZC-ModTpl] v4 added - the file it is in
EndStructure

Global NewList Template.Template()

Global Template_Selection
Global Template_FirstVisible
Global Template_Splitter
Global Template_AskDelete, Backup_Template_AskDelete
Global Template_DragItem

Global TemplateWindowDialog.DialogWindow, TemplateWindowPosition.DialogPosition

Global *Templates.ToolsPanelEntry ; for global access to the data...

; [ZC-TplThread] removed: Global giZCTplRegex.i - each search thread now compiles (and frees) its own regex
Global gbZCTplUseRegex.b	; [ZC-TplSearch] the Regex tick box (remembered in the preferences)
Global gsZCTplSearch.s		; [ZC-TplSearch] the search text in use
Global giZCTplResultsH.i		; [ZC-TplResults] height of the results list (0 = half the space; remembered)
Global gbZCTplResultsOpen.b	; [ZC-TplResults] results list open (the search found something)

; [ZC-TplFast] Declare ZC_TplSearch_Start() moved to Declarations.pb (UserInterface.pb's timer calls it too)
#ZC_TplSearchDelay	= 250		; [ZC-TplFast] ms after the last key before the search starts
#ZC_TplMaxRows		= 2000		; [ZC-TplFast] at most this many rows in the results list (all of them still count, and < > reach them all)

Structure ZCTplSnap		; [ZC-TplFast] a copy of the templates for the search threads - made once, kept until the templates change
	iRefs.i				; who uses it: the panel (*gZCTplSnap) + each search job; freed when it gets to 0 (giZCTplSnapMutex)
	iCount.i			; number of templates (rows)
	Array sText.s(0)	; name + comment + code of each template (row = its list index)
	Array sName.s(0)	; its name, for the results list
	Array sFolder.s(0)	; the folders it is in, for the results list
EndStructure

Global *gZCTplSnap.ZCTplSnap				; [ZC-TplFast] the current copy (0 = make one when the next search starts)
Global giZCTplSnapMutex.i = CreateMutex()	; [ZC-TplFast] guards iRefs (main thread and search threads)
Declare ZC_TplSnap_Drop()					; [ZC-TplFast] Template_FillTree() calls it

Structure ZCTplJob		; [ZC-TplThread] one search, and what it found
	iGen.i				; giZCTplGen when it started (changed = a newer search: stop / throw away)
	bRegex.b			; regex or plain text
	bJump.b				; select the first match when done (typing), or not (the tree was refilled)
	sPattern.s			; the search text
	*Snap.ZCTplSnap		; [ZC-TplFast] the shared copy of the templates (was: its own copy in arrays here, made on every key)
	List iHit.i()		; rows that matched (tree order)
EndStructure

Global giZCTplGen.i			; [ZC-TplThread] + 1 for each new search / cancel
Global giZCTplThread.i		; [ZC-TplThread] the latest search thread
Global gbZCTplBound.b		; [ZC-TplThread] ZC_TplSearch_Done() bound to #ZC_Event_TplSearchDone (once)
Global NewList giZCTplHits.i()	; [ZC-TplThread] list indexes of the current matches (tree order) - < > and Enter use these
Declare Template_Insert()			; [ZC-TplResults] used by ZC_TplSearch_Pick() (double-click a result)

Procedure.s Template_Escape(String$)
  ProcedureReturn ReplaceString(ReplaceString(String$, "\", "\\"), #NewLine, "\n")
EndProcedure

Procedure.s Template_Unescape(String$, NewlineSequence$ = #NewLine)
  Protected Index, Length
  ;
  ; A simple ReplaceString() does not work, as "\n" is escaped to "\\n", so
  ; no matter how the replaces are done, a newline gets inserted.
  ;
  Index = 1
  Length = Len(String$)
  
  While Index < Length ; last character needs no checking, as escape sequences are 2 chars
    If Mid(String$, Index, 2) = "\\"
      String$ = Left(String$, index-1) + Right(String$, Length-index) ; cut one of the \
      Length  - 1
    ElseIf Mid(String$, Index, 2) = "\n"
      String$ = Left(String$, index-1) + NewlineSequence$ + Right(String$, Length-index-1) ; cut all the \n
      Length  - 2 + Len(NewlineSequence$)
    EndIf
    
    Index + 1
  Wend
  
  ProcedureReturn String$
EndProcedure


CompilerIf #CompileWindows
  
  Procedure TreeGadgetItemNumber(GadgetID, ItemHandle)
    Protected Count, k
    
    Count = CountGadgetItems(GadgetID)
    For k = 0 To Count-1
      If GadgetItemID(GadgetID, k) = ItemHandle
        ProcedureReturn k
      EndIf
    Next
    
    ProcedureReturn -1
  EndProcedure
  
CompilerEndIf


Procedure Template_Save()
  Protected sublevel
  
  If CreateFile(#FILE_Template, TemplatesFile$, #PB_File_Atomic)
    WriteStringN(#FILE_Template, "TEMPLATES:1.0")
    WriteStringN(#FILE_Template, "")
    
    sublevel = 0
    ForEach Template()
		
		If Template()\bZCModule	; [ZC-ModTpl] added - module entries are rebuilt from the files each time, so never written
			Continue
		EndIf
		
      
      While Template()\Sublevel < sublevel
        sublevel - 1
        WriteStringN(#FILE_Template, Space(sublevel*2)+"CloseDirectory")
      Wend
      
      If Template()\IsDirectory
        WriteStringN(#FILE_Template, Space(sublevel*2)+"Directory: "+Template()\Name$)
        If Template()\IsExpanded
          WriteStringN(#FILE_Template, Space(sublevel*2)+"Expanded")
        EndIf
        sublevel + 1
      Else
        WriteStringN(#FILE_Template, Space(sublevel*2)+"Template: "+Template()\Name$)
        If Template()\Comment$ <> ""
          WriteStringN(#FILE_Template, Space(sublevel*2+2)+"Comment: "+Template()\Comment$)
        EndIf
        WriteStringN(#FILE_Template, Space(sublevel*2+2)+"Code: "+Template()\Code$)
      EndIf
      
    Next Template()
    
    While sublevel > 0
      sublevel - 1
      WriteStringN(#FILE_Template, Space(sublevel*2)+"CloseDirectory")
    Wend
    
    CloseFile(#FILE_Template)
  EndIf
  
EndProcedure


Procedure Template_UpdateGadgetStates()
  Protected i, index, Sublevel, disable
  
  If IsWindow(#WINDOW_Template)
    ; disable template window
    For i = #GADGET_Template_Add To #GADGET_Template_Tree
      DisableGadget(i, 1)
    Next i
    
  Else
    
    index = GetGadgetState(#GADGET_Template_Tree)
    If index = -1
      
      DisableGadget(#GADGET_Template_Edit, 1)
      DisableGadget(#GADGET_Template_Remove, 1)
      DisableGadget(#GADGET_Template_RemoveDir, 1)
      DisableGadget(#GADGET_Template_Up, 1)
      DisableGadget(#GADGET_Template_Down, 1)
      
      DisableMenuItem(#POPUPMENU_Template, #MENU_Template_Use, 1)
      DisableMenuItem(#POPUPMENU_Template, #MENU_Template_Edit, 1)
      DisableMenuItem(#POPUPMENU_Template, #MENU_Template_Remove, 1)
      DisableMenuItem(#POPUPMENU_Template, #MENU_Template_RemoveDir, 1)
      DisableMenuItem(#POPUPMENU_Template, #MENU_Template_Rename, 1)
      DisableMenuItem(#POPUPMENU_Template, #MENU_Template_Up, 1)
      DisableMenuItem(#POPUPMENU_Template, #MENU_Template_Down, 1)
      
      SetGadgetText(#GADGET_Template_Comment, "")
      
    Else
      
      SelectElement(Template(), index)
      
      If Template()\IsDirectory
        DisableGadget(#GADGET_Template_Edit, 1)
        DisableGadget(#GADGET_Template_Remove, 1)
        DisableGadget(#GADGET_Template_RemoveDir, 0)
        
        DisableMenuItem(#POPUPMENU_Template, #MENU_Template_Use, 1)
        DisableMenuItem(#POPUPMENU_Template, #MENU_Template_Edit, 1)
        DisableMenuItem(#POPUPMENU_Template, #MENU_Template_Remove, 1)
        DisableMenuItem(#POPUPMENU_Template, #MENU_Template_RemoveDir, 0)
        
        SetGadgetText(#GADGET_Template_Comment, "")
        
      Else
        DisableGadget(#GADGET_Template_Edit, 0)
        DisableGadget(#GADGET_Template_Remove, 0)
        DisableGadget(#GADGET_Template_RemoveDir, 1)
        
        DisableMenuItem(#POPUPMENU_Template, #MENU_Template_Use, 0)
        DisableMenuItem(#POPUPMENU_Template, #MENU_Template_Edit, 0)
        DisableMenuItem(#POPUPMENU_Template, #MENU_Template_Remove, 0)
        DisableMenuItem(#POPUPMENU_Template, #MENU_Template_RemoveDir, 1)
        
        SetGadgetText(#GADGET_Template_Comment, Template_Unescape(Template()\Comment$))
        
      EndIf
      
      DisableMenuItem(#POPUPMENU_Template, #MENU_Template_Rename, 0)
      
      Sublevel = Template()\Sublevel
      If PreviousElement(Template()) = 0 Or Template()\Sublevel < Sublevel
        DisableGadget(#GADGET_Template_Up, 1)
        DisableMenuItem(#POPUPMENU_Template, #MENU_Template_Up, 1)
      Else
        DisableGadget(#GADGET_Template_Up, 0)
        DisableMenuItem(#POPUPMENU_Template, #MENU_Template_Up, 0)
      EndIf
      
      SelectElement(Template(), index)
      disable = 1
      While NextElement(Template())
        If Template()\Sublevel = Sublevel
          disable = 0
          Break
        ElseIf Template()\Sublevel < Sublevel
          Break
        EndIf
      Wend
      DisableGadget(#GADGET_Template_Down, disable)
      DisableMenuItem(#POPUPMENU_Template, #MENU_Template_Down, disable)
      
    EndIf
    
  EndIf
  
EndProcedure

Procedure TemplateWindowEvents(EventID)
  Protected i, Length, Text$
  
  If EventID = #PB_Event_CloseWindow
    If MemorizeWindow
      TemplateWindowDialog\Close(@TemplateWindowPosition)
    Else
      TemplateWindowDialog\Close()
    EndIf
    
    If *Templates ; if its a separate window, it may be closed!
      For i = #GADGET_Template_Add To #GADGET_Template_Tree
        DisableGadget(i, 0) ; re-enable all gadgets
      Next i
      Template_UpdateGadgetStates()           ; update the disabled state
      
      ; put focus back on templates window if it is separate
      If *Templates\IsSeparateWindow
        SetActiveWindow(*Templates\ToolWindowID)
      EndIf
      
      SetActiveGadget(#GADGET_Template_Tree)
    EndIf
    
    
  ElseIf EventID = #PB_Event_Gadget
    If EventGadget() = #GADGET_Template_Save
      
      Length = ScintillaSendMessage(#GADGET_Template_Editor, #SCI_GETTEXTLENGTH, 0, 0)
      Text$ = Space(Length)
      ScintillaSendMessage(#GADGET_Template_Editor, #SCI_GETTEXT, Length+1, @Text$)
      Template()\Code$ = Template_Escape(PeekS(@Text$, -1, #PB_UTF8))
      
      Length = ScintillaSendMessage(#GADGET_Template_SetComment, #SCI_GETTEXTLENGTH, 0, 0)
      Text$ = Space(Length)
      ScintillaSendMessage(#GADGET_Template_SetComment, #SCI_GETTEXT, Length+1, @Text$)
      Template()\Comment$ = Template_Escape(PeekS(@Text$, -1, #PB_UTF8))
      
      SetGadgetText(#GADGET_Template_Comment, GetGadgetText(#GADGET_Template_SetComment))
      TemplateWindowEvents(#PB_Event_CloseWindow) ; close the window
      
      ; Write the templates immediately to disk, so if the IDE crash or force closed, it won't be lost
      Template_Save()
      
    ElseIf EventGadget() = #GADGET_Template_Cancel
      TemplateWindowEvents(#PB_Event_CloseWindow)
      
    EndIf
    
  ElseIf EventID = #PB_Event_SizeWindow
    TemplateWindowDialog\SizeUpdate()
    
  EndIf
  
EndProcedure

Procedure OpenTemplateWindow()
  Protected Text$, i
  
  TemplateWindowDialog = OpenDialog(?Dialog_Templates, WindowID(#WINDOW_Main), @TemplateWindowPosition)
  If TemplateWindowDialog
    EnsureWindowOnDesktop(#WINDOW_Template)
    
    ScintillaSendMessage(#GADGET_Template_Editor, #SCI_USEPOPUP, 1, 0) ; use the scintilla popup
    ScintillaSendMessage(#GADGET_Template_Editor, #SCI_SETMARGINWIDTHN, 0, 0)
    ScintillaSendMessage(#GADGET_Template_Editor, #SCI_SETMARGINWIDTHN, 1, 0)
    ScintillaSendMessage(#GADGET_Template_Editor, #SCI_STYLESETFONT,  #STYLE_DEFAULT, ToAscii(EditorFontName$))
    ScintillaSendMessage(#GADGET_Template_Editor, #SCI_STYLESETSIZE, #STYLE_DEFAULT,  EditorFontSize)
    ScintillaSendMessage(#GADGET_Template_Editor, #SCI_STYLECLEARALL, 0, 0)
    
    Text$ = Template_Unescape(Template()\Code$)
    ScintillaSendMessage(#GADGET_Template_Editor, #SCI_SETTEXT, 0, ToUTF8(Text$))
    
    ScintillaSendMessage(#GADGET_Template_SetComment, #SCI_USEPOPUP, 1, 0) ; use the scintilla popup
    ScintillaSendMessage(#GADGET_Template_SetComment, #SCI_SETMARGINWIDTHN, 0, 0)
    ScintillaSendMessage(#GADGET_Template_SetComment, #SCI_SETMARGINWIDTHN, 1, 0)
    ScintillaSendMessage(#GADGET_Template_SetComment, #SCI_SETWRAPMODE, 1, 0) ; wrap at word boundaries
    ScintillaSendMessage(#GADGET_Template_SetComment, #SCI_STYLESETFONT,  #STYLE_DEFAULT, ToAscii(EditorFontName$))
    ScintillaSendMessage(#GADGET_Template_SetComment, #SCI_STYLESETSIZE, #STYLE_DEFAULT,  EditorFontSize)
    ScintillaSendMessage(#GADGET_Template_SetComment, #SCI_STYLECLEARALL, 0, 0)
    
    Text$ = Template_Unescape(Template()\Comment$)
    ScintillaSendMessage(#GADGET_Template_SetComment, #SCI_SETTEXT, 0, ToUTF8(Text$))
    
    CompilerIf #CompileWindows
      ; Use system defaults for selected text for screenreader access
      ;
      ScintillaSendMessage(#GADGET_Template_Editor, #SCI_SETSELBACK, 1, GetSysColor_(#COLOR_HIGHLIGHT))
      ScintillaSendMessage(#GADGET_Template_Editor, #SCI_SETSELFORE, 1, GetSysColor_(#COLOR_HIGHLIGHTTEXT))
      ScintillaSendMessage(#GADGET_Template_SetComment, #SCI_SETSELBACK, 1, GetSysColor_(#COLOR_HIGHLIGHT))
      ScintillaSendMessage(#GADGET_Template_SetComment, #SCI_SETSELFORE, 1, GetSysColor_(#COLOR_HIGHLIGHTTEXT))
    CompilerEndIf
    
    ; disable template window
    For i = #GADGET_Template_Add To #GADGET_Template_Tree
      DisableGadget(i, 1)
    Next i
    
    HideWindow(#WINDOW_Template, 0)
  EndIf
  
EndProcedure

Procedure UpdateTemplateWindow()
  ; since the toolpanel is recreated on a prefs update, we should make sure
  ; this window gets closed, not updated.. to prevent any invalid input to happen
  ;
  TemplateWindowEvents(#PB_Event_CloseWindow)
EndProcedure


Procedure Template_SaveState()
  Protected currentindex
  
  currentindex = ListIndex(Template())
  
  Template_Selection = GetGadgetState(#GADGET_Template_Tree)
  
  ForEach Template()
    If Template()\IsDirectory
      Template()\IsExpanded = GetGadgetItemState(#GADGET_Template_Tree, ListIndex(Template())) & #PB_Tree_Expanded
    EndIf
  Next Template()
  
  CompilerIf #CompileWindows
    Template_FirstVisible = TreeGadgetItemNumber(#GADGET_Template_Tree,  SendMessage_(GadgetID(#GADGET_Template_Tree), #TVM_GETNEXTITEM, #TVGN_FIRSTVISIBLE, 0))
  CompilerEndIf
  
  If currentindex = -1
    ResetList(Template())
  Else
    SelectElement(Template(), currentindex)
  EndIf
  
EndProcedure

Procedure Template_FillTree()
  Protected sublevel
  
  StartGadgetFlickerFix(#GADGET_Template_Tree)
  
  ClearGadgetItems(#GADGET_Template_Tree)
  
  sublevel = 0
  ForEach Template()
    
    ; close necessary nodes..
    While Template()\sublevel < sublevel
      sublevel - 1
    Wend
    
    If Template()\IsDirectory
      AddGadgetItem(#GADGET_Template_Tree, -1, Template()\Name$, ImageID(#IMAGE_Template_Dir), sublevel)
      sublevel + 1
    Else
      AddGadgetItem(#GADGET_Template_Tree, -1, Template()\Name$, ImageID(#IMAGE_Template_Template), sublevel)
    EndIf
		CompilerIf #ZC_ModTemplates	; [ZC-ModTpl] v4 added - folder / procedure colours
			ZC_ModTpl_ItemColour(ListIndex(Template()))		; the row just added = this entry
		CompilerEndIf
    
  Next Template()
  
  ;
  ; Apply the recently saved items state
  ;
  
  SetGadgetState(#GADGET_Template_Tree, Template_Selection)
  
  ForEach Template()
    If Template()\IsDirectory And Template()\IsExpanded
      SetGadgetItemState(#GADGET_Template_Tree, ListIndex(Template()), #PB_Tree_Expanded)
    EndIf
  Next Template()
  
  CompilerIf #CompileWindows
    
    SendMessage_(GadgetID(#GADGET_Template_Tree), #TVM_ENSUREVISIBLE, 0, GadgetItemID(#GADGET_Template_Tree, Template_FirstVisible))
		CompilerIf #ZC_ModTemplates	; [ZC-ModTpl] v4 added - EnsureVisible also scrolls sideways to show a long label (e.g. "Name  (3)  - folder\file.pbi"),
			SendMessage_(GadgetID(#GADGET_Template_Tree), #WM_HSCROLL, #SB_LEFT, 0)	; hiding the arrows and icons: back to the left edge
		CompilerEndIf
    
  CompilerEndIf
  
  Template_UpdateGadgetStates()
	
	If gsZCTplSearch <> ""			; [ZC-TplResults] entries added / moved / removed: list the matches again
		ZC_TplSnap_Drop()			; [ZC-TplFast] the templates changed: copy them again
		ZC_TplSearch_Start(#False)	; [ZC-TplResults] [ZC-TplThread] was ZC_TplSearch_FillResults()
	EndIf							; [ZC-TplResults]
  
  StopGadgetFlickerFix(#GADGET_Template_Tree)
  
EndProcedure


;- [ZC-TplSearch] search row: looks in the names, comments and code, as plain text or a regex (PCRE),
;  case ignored; jumps to the matches (the tree stays whole, so editing / moving / drag and drop still work)

; [ZC-TplThread] bZC_TplSearch_IsMatch() removed: the matching is done in ZC_TplSearch_Thread()

Procedure.i iZC_TplSearch_Colour(bOk.b)	; [ZC-TplFast] green / red that stay readable in light and dark mode (as the Find window's)
	Protected iColour.i
	
	If bOk
		iColour = RGB(0, 140, 0)
	Else
		iColour = RGB(210, 0, 0)
	EndIf
	
	CompilerIf #CompileWindows
		
		If DarkMode::IsEnabled()
			
			If bOk
				iColour = RGB(110, 215, 110)
			Else
				iColour = RGB(255, 110, 110)
			EndIf
			
		EndIf
		
	CompilerEndIf
	
	ProcedureReturn iColour
EndProcedure

Procedure ZC_TplSearch_ShowInfo(iNow.i, iTotal.i)	; [ZC-TplSearch] iTotal: -1 = bad regex; green text = found, red = not
	
	If gsZCTplSearch = ""
		SetGadgetText(#GADGET_Template_ZCInfo,	"")
		SetGadgetColor(#GADGET_Template_ZCSearch,	#PB_Gadget_FrontColor, #PB_Default)
	ElseIf iTotal < 0
		SetGadgetText(#GADGET_Template_ZCInfo,	Language("Templates", "ZCBadRegex"))
		SetGadgetColor(#GADGET_Template_ZCSearch,	#PB_Gadget_FrontColor, iZC_TplSearch_Colour(#False))	; [ZC-TplFast] was RGB(255, 90, 90)
	ElseIf iTotal = 0
		SetGadgetText(#GADGET_Template_ZCInfo,	Language("Templates", "ZCNoMatch"))
		SetGadgetColor(#GADGET_Template_ZCSearch,	#PB_Gadget_FrontColor, iZC_TplSearch_Colour(#False))	; [ZC-TplFast] was RGB(255, 90, 90)
	Else
		SetGadgetText(#GADGET_Template_ZCInfo,	Str(iNow) + "/" + Str(iTotal))
		SetGadgetColor(#GADGET_Template_ZCSearch,	#PB_Gadget_FrontColor, iZC_TplSearch_Colour(#True))	; [ZC-TplFast] was RGB(90, 200, 120)
	EndIf
	
EndProcedure

Procedure ZC_TplSearch_Select(iIndex.i)	; [ZC-TplSearch] open the folders above entry iIndex, then select it
	Protected iLevel.i
	
	SelectElement(Template(), iIndex)
	iLevel = Template()\Sublevel
	
	While iLevel > 0 And PreviousElement(Template())
		
		If Template()\IsDirectory And Template()\Sublevel < iLevel
			iLevel                 = Template()\Sublevel
			Template()\IsExpanded  = #True
			SetGadgetItemState(#GADGET_Template_Tree, ListIndex(Template()), #PB_Tree_Expanded)
		EndIf
		
	Wend
	
	SetGadgetState(#GADGET_Template_Tree, iIndex)
	Template_Selection = iIndex
	Template_UpdateGadgetStates()	; buttons, menu and the comment box follow the new selection
	
EndProcedure

Procedure ZC_TplSearch_Step(iDir.i)	; [ZC-TplSearch] iDir: 1 = next match, -1 = previous, 0 = the first one
	; [ZC-TplThread] changed: walks the matches the thread found (giZCTplHits()) - no matching here any more
	Protected iSel.i, iFound.i = -1, iNow.i, iPos.i
	
	If IsGadget(#GADGET_Template_Tree) = 0 Or ListSize(giZCTplHits()) = 0
		ProcedureReturn
	EndIf
	
	If IsWindow(#WINDOW_Template)	; a template is being edited: leave its selection alone
		ProcedureReturn
	EndIf
	
	iSel = GetGadgetState(#GADGET_Template_Tree)	; -1 = nothing selected
	
	If iDir > 0
		
		ForEach giZCTplHits()
			iPos + 1
			
			If giZCTplHits() > iSel
				iFound = giZCTplHits()
				iNow   = iPos
				Break
			EndIf
			
		Next giZCTplHits()
		
	ElseIf iDir < 0
		
		ForEach giZCTplHits()
			iPos + 1
			
			If giZCTplHits() < iSel	; the last one before the selection
				iFound = giZCTplHits()
				iNow   = iPos
			EndIf
			
		Next giZCTplHits()
		
	EndIf
	
	If iFound = -1	; iDir = 0, or past the end: wrap round
		
		If iDir < 0
			LastElement(giZCTplHits())
			iNow = ListSize(giZCTplHits())
		Else
			FirstElement(giZCTplHits())
			iNow = 1
		EndIf
		
		iFound = giZCTplHits()
	EndIf
	
	ZC_TplSearch_Select(iFound)
	
	If IsGadget(#GADGET_Template_ZCResults)	; [ZC-TplResults] the same row in the results list (rows are in tree order)
		SetGadgetState(#GADGET_Template_ZCResults, iNow - 1)
	EndIf
	
	ZC_TplSearch_ShowInfo(iNow, ListSize(giZCTplHits()))
	
EndProcedure

Procedure ZC_TplSearch_ShowResults(bShow.b)	; [ZC-TplResults] open / close the bottom half of the splitter
	Protected iSplitH.i, iWant.i
	
	If IsGadget(#GADGET_Template_ZCSplit) = 0
		ProcedureReturn
	EndIf
	
	iSplitH = GadgetHeight(#GADGET_Template_ZCSplit)
	
	If bShow
		iWant = giZCTplResultsH
		
		If iWant <= 0 Or iWant > iSplitH - 30	; never dragged, or no room for it: half
			iWant = iSplitH / 2
		EndIf
		
		gbZCTplResultsOpen = #True	; before SetGadgetState(): its event reads it
		SetGadgetState(#GADGET_Template_ZCSplit, iSplitH - iWant)
	Else
		gbZCTplResultsOpen = #False
		SetGadgetState(#GADGET_Template_ZCSplit, iSplitH)	; results closed: the tree gets all of it
	EndIf
	
EndProcedure

; [ZC-TplThread] ZC_TplSearch_FillResults() replaced by ZC_TplSearch_Start() / _Thread() / _Done() (below)

Procedure ZC_TplSearch_Pick(iRow.i, bInsert.b)	; [ZC-TplResults] a result clicked: select it in the tree (double-click: insert it too)
	
	If IsWindow(#WINDOW_Template) Or iRow < 0	; a template is being edited: leave its selection alone
		ProcedureReturn
	EndIf
	
	ZC_TplSearch_Select(GetGadgetItemData(#GADGET_Template_ZCResults, iRow))
	ZC_TplSearch_ShowInfo(iRow + 1, CountGadgetItems(#GADGET_Template_ZCResults))
	
	If bInsert
		Template_Insert()
	EndIf
	
EndProcedure

Procedure ZC_TplSearch_Clear()	; [ZC-TplThread] no search (empty box / bad regex): stop any thread, empty and close the results
	
	giZCTplGen + 1	; a thread still running stops at its next template
	ClearList(giZCTplHits())
	
	If IsGadget(#GADGET_Template_ZCResults)
		ClearGadgetItems(#GADGET_Template_ZCResults)
		ZC_TplSearch_ShowResults(#False)
	EndIf
	
EndProcedure

Procedure ZC_TplSnap_Release(*Snap.ZCTplSnap)	; [ZC-TplFast] one user less; the last one frees it (main thread or a search thread)
	Protected bFree.b
	
	If *Snap = 0
		ProcedureReturn
	EndIf
	
	LockMutex(giZCTplSnapMutex)
	*Snap\iRefs - 1
	bFree = Bool(*Snap\iRefs <= 0)
	UnlockMutex(giZCTplSnapMutex)
	
	If bFree
		FreeStructure(*Snap)	; cleanup (its arrays too)
	EndIf
	
EndProcedure

Procedure ZC_TplSnap_Drop()	; [ZC-TplFast] the templates changed (or the panel closed): the next search makes a new copy
	
	If *gZCTplSnap
		ZC_TplSnap_Release(*gZCTplSnap)	; a search still using it keeps it until it is done
		*gZCTplSnap = 0
	EndIf
	
EndProcedure

Procedure.i iZC_TplSnap_Get()	; [ZC-TplFast] the copy of the templates (made now if there is none), counted as one more user
	Protected *Snap.ZCTplSnap, iRow.i, iLevel.i, iFolder.i, iCurrent.i, sFolder.s
	
	If *gZCTplSnap = 0
		*Snap = AllocateStructure(ZCTplSnap)
		
		If *Snap = 0
			ProcedureReturn 0
		EndIf
		
		*Snap\iRefs  = 1	; the panel's own hold (*gZCTplSnap)
		*Snap\iCount = ListSize(Template())
		Dim *Snap\sText(*Snap\iCount)
		Dim *Snap\sName(*Snap\iCount)
		Dim *Snap\sFolder(*Snap\iCount)
		
		Protected Dim sZCFolders.s(16)
		iCurrent = ListIndex(Template())	; put back at the end, for whoever called Template_FillTree()
		
		ForEach Template()
			iRow   = ListIndex(Template())
			iLevel = Template()\Sublevel
			
			If iLevel > ArraySize(sZCFolders())
				ReDim sZCFolders(iLevel + 16)
			EndIf
			
			sFolder = ""
			
			For iFolder = 0 To iLevel - 1
				
				If sFolder <> ""
					sFolder + "\"
				EndIf
				
				sFolder + sZCFolders(iFolder)
			Next iFolder
			
			*Snap\sText(iRow)   = Template()\Name$ + #LF$ + Template()\Comment$ + #LF$ + Template()\Code$
			*Snap\sName(iRow)   = Template()\Name$
			*Snap\sFolder(iRow) = sFolder
			
			If Template()\IsDirectory	; after its own path: a folder's path doesn't include itself
				sZCFolders(iLevel) = Template()\Name$
			EndIf
			
		Next Template()
		
		FreeArray(sZCFolders())	; cleanup
		
		If iCurrent = -1
			ResetList(Template())
		Else
			SelectElement(Template(), iCurrent)
		EndIf
		
		*gZCTplSnap = *Snap
	EndIf
	
	LockMutex(giZCTplSnapMutex)
	*gZCTplSnap\iRefs + 1	; the caller's hold - given back with ZC_TplSnap_Release()
	UnlockMutex(giZCTplSnapMutex)
	
	ProcedureReturn *gZCTplSnap
EndProcedure

Procedure ZC_TplSearch_Thread(*Job.ZCTplJob)	; [ZC-TplThread] the slow part, in its own thread: test every template
	Protected iRegex.i, iRow.i, bHit.b
	
	If *Job\bRegex	; its own copy of the regex: never shared with the main thread
		iRegex = CreateRegularExpression(#PB_Any, *Job\sPattern, #PB_RegularExpression_NoCase | #PB_RegularExpression_MultiLine)
	EndIf
	
	If *Job\bRegex = #False Or iRegex
		
		For iRow = 0 To *Job\Snap\iCount - 1	; [ZC-TplFast] the shared copy (was *Job\iCount)
			
			If *Job\iGen <> giZCTplGen	; a newer search, or the panel closed: stop
				Break
			EndIf
			
			If iRegex
				bHit = Bool(MatchRegularExpression(iRegex, *Job\Snap\sText(iRow)))
			Else
				bHit = Bool(FindString(*Job\Snap\sText(iRow), *Job\sPattern, 1, #PB_String_NoCase))
			EndIf
			
			If bHit
				AddElement(*Job\iHit())
				*Job\iHit() = iRow
			EndIf
			
		Next iRow
		
	EndIf
	
	If iRegex
		FreeRegularExpression(iRegex)	; cleanup
	EndIf
	
	PostEvent(#ZC_Event_TplSearchDone, #WINDOW_Main, 0, 0, *Job)	; the main thread takes over (ZC_TplSearch_Done), and frees the job
	
EndProcedure

Procedure ZC_TplSearch_Done()	; [ZC-TplThread] #ZC_Event_TplSearchDone: a search thread finished - show what it found
	Protected *Job.ZCTplJob = EventData()
	Protected iTotal.i, iSel.i, iNow.i, bJump.b
	
	If *Job = 0
		ProcedureReturn
	EndIf
	
	If *Job\iGen = giZCTplGen And IsGadget(#GADGET_Template_ZCResults)	; still the search in the box (else: thrown away)
		
		If *Job\Snap\iCount <> ListSize(Template())	; [ZC-TplFast] the templates changed without a refill: copy them again, search again
			bJump = *Job\bJump
			ZC_TplSnap_Release(*Job\Snap)
			FreeStructure(*Job)
			ZC_TplSnap_Drop()
			ZC_TplSearch_Start(bJump)
			ProcedureReturn
		EndIf
		
		ClearList(giZCTplHits())
		StartGadgetFlickerFix(#GADGET_Template_ZCResults)	; [ZC-TplFast] one redraw for all the rows
		ClearGadgetItems(#GADGET_Template_ZCResults)
		
		ForEach *Job\iHit()
			AddElement(giZCTplHits())
			giZCTplHits() = *Job\iHit()
			
			If iTotal < #ZC_TplMaxRows	; [ZC-TplFast] a huge list would take long to fill: the rest only count
				AddGadgetItem(#GADGET_Template_ZCResults, -1, *Job\Snap\sName(*Job\iHit()) + #LF$ + *Job\Snap\sFolder(*Job\iHit()))
				SetGadgetItemData(#GADGET_Template_ZCResults, iTotal, *Job\iHit())
			EndIf
			
			iTotal + 1
		Next *Job\iHit()
		
		StopGadgetFlickerFix(#GADGET_Template_ZCResults)	; [ZC-TplFast]
		ZC_TplSearch_ShowResults(Bool(iTotal > 0))
		
		If *Job\bJump And iTotal > 0
			ZC_TplSearch_Step(0)	; typing: select the first match
		Else
			iSel = GetGadgetState(#GADGET_Template_Tree)	; the tree was refilled: keep its selection, just count
			
			ForEach giZCTplHits()
				
				If giZCTplHits() = iSel
					iNow = ListIndex(giZCTplHits()) + 1
					Break
				EndIf
				
			Next giZCTplHits()
			
			ZC_TplSearch_ShowInfo(iNow, iTotal)
		EndIf
		
	EndIf
	
	ZC_TplSnap_Release(*Job\Snap)	; [ZC-TplFast] this search's hold on the copy
	FreeStructure(*Job)				; cleanup (its list too)
	
EndProcedure

Procedure ZC_TplSearch_Start(bJump.b)	; [ZC-TplThread] hand the search to a thread [ZC-TplFast] using the shared copy of the templates
	Protected *Job.ZCTplJob
	
	giZCTplGen + 1	; [ZC-TplFast] the last search stops (its results stay shown until the new ones are in)
	
	If gsZCTplSearch = "" Or IsGadget(#GADGET_Template_ZCResults) = 0
		ZC_TplSearch_Clear()
		ProcedureReturn
	EndIf
	
	If gbZCTplBound = #False	; once: the main window lives as long as the IDE
		BindEvent(#ZC_Event_TplSearchDone, @ZC_TplSearch_Done(), #WINDOW_Main)
		gbZCTplBound = #True
	EndIf
	
	*Job = AllocateStructure(ZCTplJob)
	
	If *Job = 0
		ProcedureReturn
	EndIf
	
	*Job\Snap = iZC_TplSnap_Get()	; [ZC-TplFast] made once, then kept until the templates change (was: copied on every key)
	
	If *Job\Snap = 0
		FreeStructure(*Job)
		ProcedureReturn
	EndIf
	
	*Job\iGen     = giZCTplGen
	*Job\bRegex   = gbZCTplUseRegex
	*Job\bJump    = bJump
	*Job\sPattern = gsZCTplSearch
	
	SetGadgetText(#GADGET_Template_ZCInfo, Language("Templates", "ZCSearching"))
	giZCTplThread = CreateThread(@ZC_TplSearch_Thread(), *Job)
	
	If giZCTplThread = 0	; no thread: nothing will free them
		ZC_TplSnap_Release(*Job\Snap)
		FreeStructure(*Job)
	EndIf
	
EndProcedure

Procedure ZC_TplSearch_Changed(bNow.b)	; [ZC-TplSearch] the search text or the Regex tick box changed
	; [ZC-TplFast] changed, as the Find window does it: the regex is checked (and the text coloured) on every key,
	; but the search itself starts #ZC_TplSearchDelay ms after the last key (bNow: straight away, e.g. the tick box)
	Protected iRegex.i, sError.s
	
	gsZCTplSearch   = GetGadgetText(#GADGET_Template_ZCSearch)
	gbZCTplUseRegex = Bool(GetGadgetState(#GADGET_Template_ZCRegex) = #PB_Checkbox_Checked)
	RemoveWindowTimer(#WINDOW_Main, #TIMER_ZCTplSearch)
	GadgetToolTip(#GADGET_Template_ZCInfo, "")
	giZCTplGen + 1	; a search still running for the old text stops
	
	If gsZCTplSearch = ""
		ZC_TplSearch_Clear()
		ZC_TplSearch_ShowInfo(0, 0)
		ProcedureReturn
	EndIf
	
	If gbZCTplUseRegex	; only checked here (quick); the thread makes its own copy
		iRegex = CreateRegularExpression(#PB_Any, gsZCTplSearch, #PB_RegularExpression_NoCase | #PB_RegularExpression_MultiLine)
		
		If iRegex = 0
			sError = RegularExpressionError()	; [ZC-TplFast] why, as the Find window shows it
			ZC_TplSearch_Clear()
			ZC_TplSearch_ShowInfo(0, -1)		; red: not a valid regex (yet)
			GadgetToolTip(#GADGET_Template_ZCInfo, sError)
			ProcedureReturn
		EndIf
		
		FreeRegularExpression(iRegex)	; cleanup
	EndIf
	
	SetGadgetColor(#GADGET_Template_ZCSearch, #PB_Gadget_FrontColor, iZC_TplSearch_Colour(#True))	; [ZC-TplFast] valid: green now, the count comes with the results
	SetGadgetText(#GADGET_Template_ZCInfo, "...")
	
	If bNow
		ZC_TplSearch_Start(#True)
	Else
		AddWindowTimer(#WINDOW_Main, #TIMER_ZCTplSearch, #ZC_TplSearchDelay)	; UserInterface.pb starts it when it fires
	EndIf
	
EndProcedure

Procedure Template_Insert()
  Protected index, Prefix$, Line$, Template$, Code$
  
  If *ActiveSource <> *ProjectInfo
    index = GetGadgetState(#GADGET_Template_Tree)
    If index <> -1
      SelectElement(Template(), index)
      If Template()\IsDirectory = 0
        
        ; build the string to put before each line (except the first)
        ;
        Prefix$ = ""
        GetCursorPosition() ; update cursor position values
        Line$ = Left(GetLine(*ActiveSource\CurrentLine-1), *ActiveSource\CurrentColumnChars-1)
        
        While Asc(Line$) = ' ' Or Asc(Line$) = 9 ; process all the space/tab combinations
          Prefix$ + Left(Line$, 1)
          Line$ = Right(Line$, Len(Line$)-1)
        Wend
        Prefix$ + Space(Len(Line$)) ; replace remaining characters by spaces
        
        Template$ = Template_Unescape(Template()\Code$)
        Code$ = ReplaceString(Template$, #NewLine, #NewLine+Prefix$)
        InsertCodeString(Code$, #True)
				CompilerIf #ZC_ModTemplates	; [ZC-ModTpl] v4 added - a module procedure: add its XIncludeFile / UseModule if the source lacks them
					ZC_ModTpl_EnsureIncludes()
				CompilerEndIf
        SetActiveGadget(*ActiveSource\EditorGadget)
      EndIf
    EndIf
  EndIf
  
EndProcedure

Procedure Template_MoveElement(*Element.Template, *Target.Template, Type)
  Protected *GetPoint.Template, *New.Template, Sublevel, *AddPoint.Template, *NewGetPoint.Template
  
  Template_SaveState()
  
  ; save the position of the item after the *Element!
  ;
  ChangeCurrentElement(Template(), *Element)
  If NextElement(Template())
    *GetPoint.Template = @Template()
  Else
    *GetPoint = 0
  EndIf
  
  
  ; first we just move the element itself
  ;
  ChangeCurrentElement(Template(), *Target)
  
  If Type = 1 ; move up
    InsertElement(Template())
  ElseIf Type = 2 ; move down
    If *Target\IsDirectory = 0 ; we must skip the directory of the target first
      AddElement(Template())
    Else
      Repeat
        If NextElement(Template()) = 0
          AddElement(Template())
          Break
        EndIf
        If Template()\Sublevel <= *Target\Sublevel
          InsertElement(Template())
          Break
        EndIf
      ForEver
    EndIf
  ElseIf Type = 3 ; drag & drop
    If *Target\IsDirectory = 0
      InsertElement(Template())
    Else
      AddElement(Template())
    EndIf
  EndIf
  
  *New.Template = @Template()
  SwapElements(Template(), *Element, *New)
  ChangeCurrentElement(Template(), *New) ; remove the dummy element again
  DeleteElement(Template())
  
  Sublevel = *Element\Sublevel
  
  If Type = 3 And *Target\IsDirectory
    *Element\Sublevel = *Target\Sublevel + 1
  Else
    *Element\Sublevel = *Target\Sublevel
  EndIf
  
  If *Element\IsDirectory = 1 ; we must move the rest of the directory
    *AddPoint.Template = *Element ; we add all the children after the element
    
    While *GetPoint And *GetPoint\Sublevel > Sublevel
      ChangeCurrentElement(Template(), *GetPoint)  ; save the next item position first!
      If NextElement(Template())
        *NewGetPoint.Template = @Template()
      Else
        *NewGetPoint = 0
      EndIf
      
      ChangeCurrentElement(Template(), *AddPoint)
      AddElement(Template())
      *New.Template = @Template()
      
      SwapElements(Template(), *New, *GetPoint)
      ChangeCurrentElement(Template(), *New)
      DeleteElement(Template())
      
      If Type = 3 And *Target\IsDirectory
        *GetPoint\Sublevel - (Sublevel - *Target\Sublevel) + 1
      Else
        *GetPoint\Sublevel - (Sublevel - *Target\Sublevel)
      EndIf
      
      *AddPoint = *GetPoint
      *GetPoint = *NewGetPoint ; move to the next item
    Wend
  EndIf
  
  ChangeCurrentElement(Template(), *Element)
  Template_Selection = ListIndex(Template()) ; mark the moved element as selected one
  
  Template_FillTree()
  
EndProcedure

; Called on a #PB_Event_GadgetDrop on the Tree. As this is a separate event
; from #PB_Event_Gadget, the EventHandler() will not get it itself.
Procedure Template_DropEvent()
  Protected Target, *Element.Template, *Target.Template
  
  Target = GetGadgetState(#GADGET_Template_Tree)
  If Target = -1
    Target = CountGadgetItems(#GADGET_Template_Tree)-1
  EndIf
  
  ; verify and do the move
  ;
  If Template_DragItem <> Target
    SelectElement(Template(), Template_DragItem)
    *Element.Template = @Template()
    SelectElement(Template(), Target)
    *Target.Template = @Template()
    
    
    If Target < Template_DragItem ; moving up is always valid
      Template_MoveElement(*Element, *Target, 3)
      
    ElseIf *Element\IsDirectory ; cannot move a directory into itself.. check that
      While PreviousElement(Template()) And @Template() <> *Element  ; move from target to source
        If Template()\Sublevel <= *Element\Sublevel                  ; target is not inside the source
          Template_MoveElement(*Element, *Target, 3)
          Break
        EndIf
      Wend
      
    Else ; a template can be moved everywhere
      Template_MoveElement(*Element, *Target, 3)
      
    EndIf
  EndIf
  
EndProcedure

Define Templae_FirstResize

Procedure Template_CreateFunction(*Entry.ToolsPanelEntry)
  Protected *Popup
  Shared Templae_FirstResize
  
  ButtonImageGadget(#GADGET_Template_Add,       0, 0, 0, 0, ImageID(#IMAGE_Template_Add))
  ButtonImageGadget(#GADGET_Template_Edit,      0, 0, 0, 0, ImageID(#IMAGE_Template_Edit))
  ButtonImageGadget(#GADGET_Template_Remove,    0, 0, 0, 0, ImageID(#IMAGE_Template_Remove))
  ButtonImageGadget(#GADGET_Template_AddDir,    0, 0, 0, 0, ImageID(#IMAGE_Template_AddDir))
  ButtonImageGadget(#GADGET_Template_RemoveDir, 0, 0, 0, 0, ImageID(#IMAGE_Template_RemoveDir))
  ButtonImageGadget(#GADGET_Template_Up,        0, 0, 0, 0, ImageID(#IMAGE_Template_Up))
  ButtonImageGadget(#GADGET_Template_Down,      0, 0, 0, 0, ImageID(#IMAGE_Template_Down))
  
  GadgetToolTip(#GADGET_Template_Add,       Language("Templates","New"))
  GadgetToolTip(#GADGET_Template_Edit,      Language("Templates","Edit"))
  GadgetToolTip(#GADGET_Template_Remove,    Language("Templates","Delete"))
  GadgetToolTip(#GADGET_Template_AddDir,    Language("Templates","NewDir"))
  GadgetToolTip(#GADGET_Template_RemoveDir, Language("Templates","DeleteDir"))
  GadgetToolTip(#GADGET_Template_Up,        Language("Templates","Up"))
  GadgetToolTip(#GADGET_Template_Down,      Language("Templates","Down"))
	
	; [ZC-TplSearch] the search row under the buttons
	StringGadget(#GADGET_Template_ZCSearch,		0, 0, 0, 0, gsZCTplSearch)
	TextGadget(#GADGET_Template_ZCInfo,			0, 0, 0, 0, "", #PB_Text_Center)
	ButtonGadget(#GADGET_Template_ZCPrev,		0, 0, 0, 0, "<")
	ButtonGadget(#GADGET_Template_ZCNext,		0, 0, 0, 0, ">")
	CheckBoxGadget(#GADGET_Template_ZCRegex,	0, 0, 0, 0, Language("Templates", "ZCRegex"))
	SetGadgetState(#GADGET_Template_ZCRegex,	gbZCTplUseRegex)
	GadgetToolTip(#GADGET_Template_ZCSearch,	Language("Templates", "ZCSearchTip"))
	GadgetToolTip(#GADGET_Template_ZCPrev,		Language("Templates", "ZCPrev"))
	GadgetToolTip(#GADGET_Template_ZCNext,		Language("Templates", "ZCNext"))
	GadgetToolTip(#GADGET_Template_ZCRegex,		Language("Templates", "ZCRegexTip"))

	; [ZC-ModernFlat] added 09/12/2026 - flat in the modern look (the icon bar, the search box, < >, Regex)
	ZC_FlatCtl_Add(#GADGET_Template_Add,		#ZC_FlatCtl_Button)
	ZC_FlatCtl_Add(#GADGET_Template_Edit,		#ZC_FlatCtl_Button)
	ZC_FlatCtl_Add(#GADGET_Template_Remove,		#ZC_FlatCtl_Button)
	ZC_FlatCtl_Add(#GADGET_Template_AddDir,		#ZC_FlatCtl_Button)
	ZC_FlatCtl_Add(#GADGET_Template_RemoveDir,	#ZC_FlatCtl_Button)
	ZC_FlatCtl_Add(#GADGET_Template_Up,			#ZC_FlatCtl_Button)
	ZC_FlatCtl_Add(#GADGET_Template_Down,		#ZC_FlatCtl_Button)
	ZC_FlatCtl_Add(#GADGET_Template_ZCPrev,		#ZC_FlatCtl_Button)
	ZC_FlatCtl_Add(#GADGET_Template_ZCNext,		#ZC_FlatCtl_Button)
	ZC_FlatCtl_Add(#GADGET_Template_ZCSearch,	#ZC_FlatCtl_Edit)
	ZC_FlatCtl_Add(#GADGET_Template_ZCRegex,	#ZC_FlatCtl_Check)
  
  TreeGadget(#GADGET_Template_Tree, 0, 0, 0, 0, #PB_Tree_AlwaysShowSelection)
  TextGadget(#GADGET_Template_Comment, 0, 0, 0, 0, "", #PB_Text_Border)
  ;SplitterGadget(#GADGET_Template_Splitter, 0, 0, 0, 0, #GADGET_Template_Tree, #GADGET_Template_Comment, #PB_Splitter_SecondFixed)
	
	; [ZC-TplResults] the search's matches in the bottom half of a splitter (closed until a search finds something)
	ListIconGadget(#GADGET_Template_ZCResults, 0, 0, 0, 0, Language("Templates", "ZCResName"), 150, #PB_ListIcon_FullRowSelect | #PB_ListIcon_AlwaysShowSelection)
	AddGadgetColumn(#GADGET_Template_ZCResults, 1, Language("Templates", "ZCResFolder"), 150)
	SplitterGadget(#GADGET_Template_ZCSplit, 0, 0, 0, 0, #GADGET_Template_Tree, #GADGET_Template_ZCResults, #PB_Splitter_Separator)
	SetGadgetAttribute(#GADGET_Template_ZCSplit, #PB_Splitter_FirstMinimumSize,	30)
	SetGadgetAttribute(#GADGET_Template_ZCSplit, #PB_Splitter_SecondMinimumSize,	0)	; so the results can close right up
	gbZCTplResultsOpen = #False
  Templae_FirstResize = 1 ; to set the splitter pos after! the resize
  
  If EnableMenuIcons
    *Popup = CreatePopupImageMenu(#POPUPMENU_Template)
  Else
    *Popup = CreatePopupMenu(#POPUPMENU_Template)
  EndIf
  
  If *Popup
    MenuItem(#MENU_Template_Use, Language("Templates","MenuUse"))
    MenuBar()
    MenuItem(#MENU_Template_New, Language("Templates","MenuNew"), ImageID(#IMAGE_Template_Add))
    MenuItem(#MENU_Template_Edit, Language("Templates","MenuEdit"), ImageID(#IMAGE_Template_Edit))
    MenuItem(#MENU_Template_Remove, Language("Templates","MenuDelete"), ImageID(#IMAGE_Template_Remove))
    MenuBar()
    MenuItem(#MENU_Template_NewDir, Language("Templates","MenuNewDir"), ImageID(#IMAGE_Template_AddDir))
    MenuItem(#MENU_Template_RemoveDir, Language("Templates","MenuDeleteDir"), ImageID(#IMAGE_Template_RemoveDir))
    MenuBar()
    MenuItem(#MENU_Template_Rename, Language("Templates","MenuRename"))
    MenuBar()
    MenuItem(#MENU_Template_Up, Language("Templates","MenuUp"), ImageID(#IMAGE_Template_Up))
    MenuItem(#MENU_Template_Down, Language("Templates","MenuDown"), ImageID(#IMAGE_Template_Down))
  EndIf
  
  Template_FillTree()
	
	If gsZCTplSearch <> ""		; [ZC-TplSearch] the panel was made again (e.g. Preferences): search again
		ZC_TplSearch_Changed(#True)	; [ZC-TplSearch] [ZC-TplFast] #True: now
	EndIf						; [ZC-TplSearch]
  
  If *Entry\IsSeparateWindow = 0 Or NoIndependentToolsColors = 0
    ToolsPanel_ApplyColors(#GADGET_Template_Tree)
		ToolsPanel_ApplyColors(#GADGET_Template_ZCResults)	; [ZC-TplResults] same colours as the tree
  EndIf
  
  EnableGadgetDrop(#GADGET_Template_Tree, #PB_Drop_Private, #PB_Drag_Move, #DRAG_Templates)
  
  CompilerIf #CompileLinuxGtk
    ; the gtk label is by default not wrapping lines
    gtk_label_set_line_wrap_(GadgetID(#GADGET_Template_Comment), #True)
  CompilerEndIf
  
  *Templates = *Entry
  
EndProcedure


Procedure Template_DestroyFunction(*Entry.ToolsPanelEntry)
  
  Template_SaveState()
	
	giZCTplGen + 1							; [ZC-TplThread] a search thread still running stops
	ClearList(giZCTplHits())					; [ZC-TplThread]
	
	If IsThread(giZCTplThread)				; [ZC-TplThread] let it finish (it stops at its next template); its job is freed by ZC_TplSearch_Done()
		WaitThread(giZCTplThread, 3000)		; [ZC-TplThread]
	EndIf										; [ZC-TplThread]
	
	RemoveWindowTimer(#WINDOW_Main, #TIMER_ZCTplSearch)	; [ZC-TplFast] no search start after the panel has gone
	ZC_TplSnap_Drop()									; [ZC-TplFast] free the copy of the templates (a running search keeps it until done)
  
  *Templates = 0
  
EndProcedure


Procedure Template_ResizeHandler(*Entry.ToolsPanelEntry, PanelWidth, PanelHeight)
  Protected Height.l, Width.l, Space, x
  Shared Templae_FirstResize
  
  ;TODO: templates - splitterproblem (should be fixed and enabled again)
  ;   ResizeGadget(#GADGET_Template_Splitter, 0, 32, PanelWidth, PanelHeight-32)
  ;   If Templae_FirstResize
  ;     SetGadgetState(#GADGET_Template_Splitter, PanelHeight-32-Template_Splitter)
  ;     Templae_FirstResize = 0
  ;   Else
  ;     Template_Splitter = PanelHeight-32-GetGadgetState(#GADGET_Template_Splitter)
  ;   EndIf
  
  
  ; All the buttons should have the same size, so only call it once
  ;
  GetRequiredSize(#GADGET_Template_Add, @Width.l, @Height.l)
  
  CompilerIf #CompileWindows
    Space = 5
  CompilerElse
    Space = 8 ; looks better on Linux/OSX with some more space
  CompilerEndIf
  
  x = 5
  ResizeGadget(#GADGET_Template_Add,       x, 5, Width, Height): x + Width + Space
  ResizeGadget(#GADGET_Template_Edit,      x, 5, Width, Height): x + Width + Space
  ResizeGadget(#GADGET_Template_Remove,    x, 5, Width, Height): x + Width + Space
  ResizeGadget(#GADGET_Template_AddDir,    x, 5, Width, Height): x + Width + Space
  ResizeGadget(#GADGET_Template_RemoveDir, x, 5, Width, Height): x + Width + Space
  ResizeGadget(#GADGET_Template_Up,        x, 5, Width, Height): x + Width + Space
  ResizeGadget(#GADGET_Template_Down,      x, 5, Width, Height)
	
	; [ZC-TplSearch] the search row: [search box] 3/12 [<] [>] [x] Regex
	Protected lRegexW.l, lRegexH.l, iRowY.i, iRight.i, iSearchW.i
	GetRequiredSize(#GADGET_Template_ZCRegex, @lRegexW, @lRegexH)
	iRowY  = 10 + Height
	iRight = PanelWidth - 5 - lRegexW
	ResizeGadget(#GADGET_Template_ZCRegex,	iRight,	iRowY,		lRegexW,	Height)	: iRight - Space - Height
	ResizeGadget(#GADGET_Template_ZCNext,	iRight,	iRowY,		Height,		Height)	: iRight - Space - Height
	ResizeGadget(#GADGET_Template_ZCPrev,	iRight,	iRowY,		Height,		Height)	: iRight - Space - 60
	ResizeGadget(#GADGET_Template_ZCInfo,	iRight,	iRowY + 4,	60,			Height - 4)
	iSearchW = iRight - Space - 5
	
	If iSearchW < 30
		iSearchW = 30
	EndIf
	
	ResizeGadget(#GADGET_Template_ZCSearch,	5,		iRowY,		iSearchW,	Height)
  
  If *Entry\IsSeparateWindow
    ResizeGadget(#GADGET_Template_ZCSplit, 5, 15+Height*2, PanelWidth-10, PanelHeight-Height*2-85)	; [ZC-TplResults] the splitter (tree + results) [ZC-TplSearch] was the tree at 10+Height, PanelHeight-Height-80
    ResizeGadget(#GADGET_Template_Comment, 5, PanelHeight-65, PanelWidth-10, 60)
  Else
    ResizeGadget(#GADGET_Template_ZCSplit, 0, 15+Height*2, PanelWidth, PanelHeight-Height*2-85)	; [ZC-TplResults] the splitter [ZC-TplSearch] was the tree at 10+Height, PanelHeight-Height-80
    ResizeGadget(#GADGET_Template_Comment, 0, PanelHeight-65, PanelWidth, 65)
  EndIf
  
	
	ZC_TplSearch_ShowResults(gbZCTplResultsOpen)													; [ZC-TplResults] keep the results' height (or keep them closed)
	SetGadgetItemAttribute(#GADGET_Template_ZCResults, 0, #PB_ListIcon_ColumnWidth, GadgetWidth(#GADGET_Template_ZCSplit) * 55 / 100, 0)	; [ZC-TplResults]
	SetGadgetItemAttribute(#GADGET_Template_ZCResults, 0, #PB_ListIcon_ColumnWidth, GadgetWidth(#GADGET_Template_ZCSplit) * 40 / 100, 1)	; [ZC-TplResults]
  
  CompilerIf #CompileLinuxGtk
    ; required for the TextGadget() to correctly wrap the lines
    ; sets the gtklabel's size request to the size of the gtkeventbox
    ; (see gtk_label_set_line_wrap_() documentation for an explanation)
    gtk_widget_set_size_request_(GadgetID(#GADGET_Template_Comment), GadgetWidth(#GADGET_Template_Comment)-4, -1)
  CompilerEndIf
  
EndProcedure

Procedure Template_EventHandler(*Entry.ToolsPanelEntry, EventGadgetID)
  Protected Name$, index, Sublevel, IsExpanded, IsEmpty, delete, Title$, *Current.Template
  Static DragItem
  
  Select EventGadgetID
      
    Case #GADGET_Template_Add
      Name$ = InputRequester(Language("Templates","Title"), Language("Templates","EnterName")+":", "")
      If Name$ <> ""
        Template_SaveState()
        
        index = GetGadgetState(#GADGET_Template_Tree)
        If index = -1
          LastElement(Template())
          AddElement(Template())
          Sublevel = 0
        Else
          SelectElement(Template(), index)
          Sublevel = Template()\Sublevel
          If Template()\IsDirectory
            IsExpanded = Template()\IsExpanded
            IsEmpty    = 1
            Repeat
              If NextElement(Template()) = 0
                AddElement(Template())
                Break
              EndIf
              If Template()\Sublevel <= Sublevel
                InsertElement(Template())
                Break
              EndIf
              IsEmpty = 0 ; at least one item was found
            ForEver
            
            If IsExpanded Or IsEmpty ; only add as child to opened dirs, or if it was new
              Sublevel + 1
            EndIf
          Else
            AddElement(Template())
          EndIf
        EndIf
        Template()\Name$ = Name$
        Template()\IsDirectory = 0
        Template()\Sublevel = Sublevel
        index = ListIndex(Template())
        Template_FillTree()
        
        SetGadgetState(#GADGET_Template_Tree, index)
        SelectElement(Template(), index)
        OpenTemplateWindow() ; start editing this template
      EndIf
      
    Case #GADGET_Template_Edit
      index = GetGadgetState(#GADGET_Template_Tree)
      If index <> -1
        SelectElement(Template(), index)
        If Template()\IsDirectory = 0
          OpenTemplateWindow() ; start editing this item
        EndIf
      EndIf
      
    Case #GADGET_Template_Remove
      index = GetGadgetState(#GADGET_Template_Tree)
      If index <> -1
        SelectElement(Template(), index)
        If Template()\IsDirectory = 0
          
          If Template_AskDelete
            If MessageRequester(#ProductName$, Language("Templates", "DeleteQuestion"), #FLAG_QUESTION|#PB_MessageRequester_YesNo) = #PB_MessageRequester_Yes
              Template_SaveState()
              DeleteElement(Template())
              Template_FillTree()
            EndIf
          Else
            Template_SaveState()
            DeleteElement(Template())
            Template_FillTree()
          EndIf
          
        EndIf
      EndIf
      
    Case #GADGET_Template_AddDir
      Name$ = InputRequester(Language("Templates","Title"), Language("Templates","EnterDirName")+":", "")
      If Name$ <> ""
        Template_SaveState()
        
        index = GetGadgetState(#GADGET_Template_Tree)
        If index = -1
          LastElement(Template())
          AddElement(Template())
          Sublevel = 0
        Else
          SelectElement(Template(), index)
          Sublevel = Template()\Sublevel
          If Template()\IsDirectory
            IsExpanded = Template()\IsExpanded
            IsEmpty    = 1
            
            Repeat
              If NextElement(Template()) = 0
                AddElement(Template())
                Break
              EndIf
              If Template()\Sublevel <= Sublevel
                InsertElement(Template())
                Break
              EndIf
              IsEmpty = 0 ; at least one item was found
            ForEver
            
            If IsExpanded Or IsEmpty ; only add as child to opened dirs, or if it was new
              Sublevel + 1
            EndIf
          Else
            AddElement(Template())
          EndIf
        EndIf
        
        index = ListIndex(Template())
        
        Template()\Name$ = Name$
        Template()\IsDirectory = 1
        Template()\Sublevel = Sublevel
        Template_FillTree()
        
        SetGadgetState(#GADGET_Template_Tree, index)
      EndIf
      
    Case #GADGET_Template_RemoveDir
      index = GetGadgetState(#GADGET_Template_Tree)
      If index <> -1
        SelectElement(Template(), index)
        If Template()\IsDirectory
          Sublevel = Template()\Sublevel
          If NextElement(Template())
            If Template()\Sublevel > Sublevel ; this is a subitem of the dir
              delete = 0
            Else
              delete = 1 ; directory is empty
            EndIf
            PreviousElement(Template()) ; go back to the current!
          Else
            delete = 1 ; it is the last one in the gadget, so it is empty.
          EndIf
          
          If delete = 0
            If MessageRequester(#ProductName$, Language("Templates","DeleteNonEmpty"), #FLAG_QUESTION|#PB_MessageRequester_YesNo) = #PB_MessageRequester_Yes
              delete = 1
            EndIf
          EndIf
          
          If delete
            Template_SaveState()
            Repeat
              DeleteElement(Template())
            Until NextElement(Template()) = 0 Or Template()\Sublevel <= Sublevel
            Template_FillTree()
          EndIf
        EndIf
      EndIf
      
    Case #GADGET_Template_Rename ; not real gadgets, but used for wrappers of the menu
      index = GetGadgetState(#GADGET_Template_Tree)
      If index <> -1
        
        ;         CompilerIf #CompileWindows
        ;           SendMessage_(GadgetID(#GADGET_Template_Tree), #TVM_EDITLABEL, 0, GadgetItemID(#GADGET_Template_Tree, index))
        ;
        ;         CompilerElse
        
        SelectElement(Template(), index)
        If Template()\IsDirectory
          Title$ = Language("Templates","EnterDirName")
        Else
          Title$ = Language("Templates","EnterName")
        EndIf
        Name$ = InputRequester(Language("Templates","Title"), Title$, Template()\Name$)
        If Name$ <> ""
          Template()\Name$ = Name$
          SetGadgetItemText(#GADGET_Template_Tree, index, Name$, 0)
        EndIf
        ;
        ;         CompilerEndIf
        ;
      EndIf
      
      
    Case #GADGET_Template_Use
      Template_Insert()
      
		Case #GADGET_Template_ZCSearch	; [ZC-TplSearch] typing: jump to the first match
			
			If EventType() = #PB_EventType_Change
				ZC_TplSearch_Changed(#False)	; [ZC-TplFast] #False: when typing pauses
			EndIf
			
		Case #GADGET_Template_ZCRegex	; [ZC-TplSearch]
			ZC_TplSearch_Changed(#True)	; [ZC-TplFast] #True: now
			
		Case #GADGET_Template_ZCNext	; [ZC-TplSearch]
			ZC_TplSearch_Step(1)
			
		Case #GADGET_Template_ZCPrev	; [ZC-TplSearch]
			ZC_TplSearch_Step(-1)
			
		Case #GADGET_Template_ZCResults	; [ZC-TplResults] click a result: select it in the tree, double-click: insert it
			
			Select EventType()
				
				Case #PB_EventType_LeftClick, #PB_EventType_Change
					ZC_TplSearch_Pick(GetGadgetState(#GADGET_Template_ZCResults), #False)
					
				Case #PB_EventType_LeftDoubleClick
					ZC_TplSearch_Pick(GetGadgetState(#GADGET_Template_ZCResults), #True)
					
			EndSelect
			
		Case #GADGET_Template_ZCSplit	; [ZC-TplResults] dragged: remember the results' height
			
			If gbZCTplResultsOpen
				giZCTplResultsH = GadgetHeight(#GADGET_Template_ZCSplit) - GetGadgetState(#GADGET_Template_ZCSplit)
			EndIf
			
    Case #GADGET_Template_Tree
      If EventType() = #PB_EventType_DragStart
        Template_DragItem = GetGadgetState(#GADGET_Template_Tree)
        If Template_DragItem <> -1
          DragPrivate(#DRAG_Templates, #PB_Drag_Move)
        EndIf
        
      ElseIf EventType() = #PB_EventType_LeftDoubleClick
        Template_Insert()
        
      ElseIf EventType() = #PB_EventType_RightClick
        Template_UpdateGadgetStates()
        If *Entry\IsSeparateWindow
          DisplayPopupMenu(#POPUPMENU_Template, WindowID(*Entry\ToolWindowID))
        Else
          DisplayPopupMenu(#POPUPMENU_Template, WindowID(#WINDOW_Main))
        EndIf
        
      Else
        Template_UpdateGadgetStates()
        
      EndIf
      
    Case #GADGET_Template_Up
      index = GetGadgetState(#GADGET_Template_Tree)
      If index > 0
        SelectElement(Template(), index)
        *Current.Template = @Template()
        
        While PreviousElement(Template())
          If Template()\Sublevel = *Current\Sublevel
            Template_MoveElement(*Current, @Template(), 1)
            Break
          ElseIf Template()\Sublevel < *Current\Sublevel
            Break
          EndIf
        Wend
      EndIf
      
    Case #GADGET_Template_Down
      index = GetGadgetState(#GADGET_Template_Tree)
      If index <> -1
        SelectElement(Template(), index)
        *Current.Template = @Template()
        
        While NextElement(Template())
          If Template()\Sublevel = *Current\Sublevel
            Template_MoveElement(*Current, @Template(), 2)
            Break
          ElseIf Template()\Sublevel < *Current\Sublevel
            Break
          EndIf
        Wend
      EndIf
      
  EndSelect
  
EndProcedure


Procedure Template_PreferenceLoad(*Entry.ToolsPanelEntry)
  Protected sublevel, Line$, separator, Command$, Value$
  
  PreferenceGroup("Templates")
  TemplateWindowPosition\x      = ReadPreferenceLong("WindowX", 100)
  TemplateWindowPosition\y      = ReadPreferenceLong("WindowY", 200)
  TemplateWindowPosition\Width  = ReadPreferenceLong("WindowWidth", 500)
  TemplateWindowPosition\Height = ReadPreferenceLong("WindowHeight", 400)
  Template_Splitter     = ReadPreferenceLong("Splitter", 80)
  Template_Selection    = ReadPreferenceLong("Selection", -1)
  Template_FirstVisible = ReadPreferenceLong("FirstVisible", 0)
  Template_AskDelete    = ReadPreferenceLong("AskDelete", 1)
	gbZCTplUseRegex       = Bool(ReadPreferenceLong("ZCSearchRegex", 0))	; [ZC-TplSearch] the search's Regex tick box
	giZCTplResultsH       = ReadPreferenceLong("ZCResultsHeight", 0)		; [ZC-TplResults] 0 = half
  
  ; now also read the templates file
  ;
  If ReadFile(#FILE_Template, TemplatesFile$)
    
    If ReadString(#FILE_Template) = "TEMPLATES:1.0"
      
      ClearList(Template())
      AddElement(Template()) ; dummy element at start to avoid crash when file content is inconsistent (removed later)
      sublevel = 0
      
      While Eof(#FILE_Template) = 0
        Line$ = ReadString(#FILE_Template)
        separator = FindString(Line$, ":", 1)
        If separator = 0
          Command$ = UCase(Trim(Line$))
          Value$ = ""
        Else
          Command$ = UCase(Trim(Left(Line$, separator-1)))
          Value$ = Trim(Right(Line$, Len(Line$)-separator))
        EndIf
        
        Select Command$
            
          Case "DIRECTORY"
            AddElement(Template())
            Template()\sublevel = sublevel
            Template()\Name$ = Value$
            Template()\IsDirectory = 1
            sublevel + 1
            
          Case "TEMPLATE"
            AddElement(Template())
            Template()\sublevel = sublevel
            Template()\Name$ = Value$
            
          Case "EXPANDED"
            Template()\IsExpanded = 1
            
          Case "COMMENT"
            Template()\Comment$ = Value$
            
          Case "CODE"
            Template()\Code$ = Value$
            
          Case "CLOSEDIRECTORY"
            sublevel - 1
            If sublevel < 0
              sublevel = 0
            EndIf
            
        EndSelect
        
      Wend
      
      FirstElement(Template())
      DeleteElement(Template()) ; remove the dummy element
      
    EndIf
    
    CloseFile(#FILE_Template)
  EndIf
  
	CompilerIf #ZC_ModTemplates	; [ZC-ModTpl] added - your modules go after your own templates (also when there's no Templates.prefs yet)
		ZC_ModTpl_Refresh()
	CompilerEndIf
	
EndProcedure


Procedure Template_PreferenceSave(*Entry.ToolsPanelEntry)
  
  PreferenceComment("")
  PreferenceGroup("Templates")
  WritePreferenceLong("WindowX", TemplateWindowPosition\x)
  WritePreferenceLong("WindowY", TemplateWindowPosition\y)
  WritePreferenceLong("WindowWidth", TemplateWindowPosition\Width)
  WritePreferenceLong("WindowHeight", TemplateWindowPosition\Height)
  WritePreferenceLong("Splitter", Template_Splitter)
  WritePreferenceLong("Selection", Template_Selection)
  WritePreferenceLong("FirstVisible", Template_FirstVisible)
  WritePreferenceLong("AskDelete", Template_AskDelete)
	WritePreferenceLong("ZCSearchRegex", gbZCTplUseRegex)	; [ZC-TplSearch]
	WritePreferenceLong("ZCResultsHeight", giZCTplResultsH)	; [ZC-TplResults]
  
  
  ; now also save the templates file as it can have folding states modification
  ;
  Template_Save()
  
EndProcedure


Procedure Template_PreferenceStart(*Entry.ToolsPanelEntry)
  
  Backup_Template_AskDelete = Template_AskDelete
  
EndProcedure


Procedure Template_PreferenceApply(*Entry.ToolsPanelEntry)
  
  Template_AskDelete = Backup_Template_AskDelete
  
EndProcedure


Procedure Template_PreferenceCreate(*Entry.ToolsPanelEntry)
  Protected Height, Width
  
  CheckBoxGadget(#GADGET_Preferences_TemplatesAskDelete, 10, 10, 300, 25, Language("Templates","DeletePreference"))
  SetGadgetState(#GADGET_Preferences_TemplatesAskDelete, Backup_Template_AskDelete)
  
  GetRequiredSize(#GADGET_Preferences_TemplatesAskDelete, @Width, @Height)
  ResizeGadget(#GADGET_Preferences_TemplatesAskDelete, 10, 10, Width, Height)
  
EndProcedure


Procedure Template_PreferenceDestroy(*Entry.ToolsPanelEntry)
  
  Backup_Template_AskDelete = GetGadgetState(#GADGET_Preferences_TemplatesAskDelete)
  
EndProcedure


Procedure Template_PreferenceEvents(*Entry.ToolsPanelEntry, EventGadgetID)
  ;
  ; nothing here
  ;
EndProcedure

Procedure Template_PreferenceChanged(*Entry.ToolsPanelEntry, IsConfigOpen)
  
  If IsConfigOpen
    If Template_AskDelete <> GetGadgetState(#GADGET_Preferences_TemplatesAskDelete)
      ProcedureReturn 1
    EndIf
    
  Else
    If Template_AskDelete <> Backup_Template_AskDelete
      ProcedureReturn 1
    EndIf
    
  EndIf
  
  ProcedureReturn 0
EndProcedure



;- Initialisation code
; This will make this Tool available to the editor
;
Define Template_VT.ToolsPanelFunctions

Template_VT\CreateFunction      = @Template_CreateFunction()
Template_VT\DestroyFunction     = @Template_DestroyFunction()
Template_VT\ResizeHandler       = @Template_ResizeHandler()
Template_VT\EventHandler        = @Template_EventHandler()
Template_VT\PreferenceLoad      = @Template_PreferenceLoad()
Template_VT\PreferenceSave      = @Template_PreferenceSave()
Template_VT\PreferenceStart     = @Template_PreferenceStart()
Template_VT\PreferenceApply     = @Template_PreferenceApply()
Template_VT\PreferenceCreate    = @Template_PreferenceCreate()
Template_VT\PreferenceDestroy   = @Template_PreferenceDestroy()
Template_VT\PreferenceEvents    = @Template_PreferenceEvents()
Template_VT\PreferenceChanged   = @Template_PreferenceChanged()


AddElement(AvailablePanelTools())

AvailablePanelTools()\FunctionsVT          = @Template_VT
AvailablePanelTools()\NeedPreferences      = 1
AvailablePanelTools()\NeedConfiguration    = 1
AvailablePanelTools()\NeedDestroyFunction  = 1 ; to save the file!
AvailablePanelTools()\PreferencesWidth     = 320
AvailablePanelTools()\PreferencesHeight    = 80
AvailablePanelTools()\ToolID$              = "Templates"
AvailablePanelTools()\PanelTitle$          = "TemplatesShort"
AvailablePanelTools()\ToolName$            = "TemplatesLong"
AvailablePanelTools()\ToolMinWindowWidth   = 220
AvailablePanelTools()\ToolMinWindowHeight  = 200

TemplatePlugin = @AvailablePanelTools()


DataSection
  DialogXml_Templates:
  IncludeBinary "dialogs/Templates.xml"
  DialogXml_Templates_End:
EndDataSection
