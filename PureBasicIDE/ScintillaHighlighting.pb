; --------------------------------------------------------------------------------------------
;  Copyright (c) Fantaisie Software. All rights reserved.
;  Dual licensed under the GPL and Fantaisie Software licenses.
;  See LICENSE and LICENSE-FANTAISIE in the project root for license information.
; --------------------------------------------------------------------------------------------
;  [ZC-Licence] MODIFIED FILE - changed by Zeb & Claude (unofficial dark-mode IDE fork, not by Fantaisie Software).
;  Based on fantaisie-software/purebasic, branch devel, commit d6bf109 of 2026-11-18 ([ZC-Merge] merged 2026-11-20, first based on edb9c0e of 2026-10-08). Last modified 2026-12-10 ([ZC-JumpTop] going to a line counts the Linter's note lines, folds and wrapped lines above it: was too low in the window); 2026-12-10 ([ZC-ModernStatus6] Quick Help's status text noted); 2026-12-09 ([ZC-LintStale] each edit tells the Linter (notes grey, the line's own go); [ZC-ModernLight] the caret accentfrom the colour table; [ZC-ModernFont] the modern code font + 2 px line spacing; [ZC-ModernPolish] softer current line, fainter indent guides, rounded repeat boxes, margin without slab, accent caret; classic 1 px descent kept); 2026-12-04 ([ZC-LinkSafe] Ctrl+click on a link to a program / archive / GitHub's API asks first: the page it is on, the file, or nothing; [ZC-LintPause] a text change starts the Linter's pause timer); 2026-12-03 ([ZC-ShowAll] the line ends shown with Show All Characters); 2026-11-28 ([ZC-BulbMargin] the light bulbs in their own margin (2), a click there opens the light bulb menu; [ZC-BulbSize] the symbol margin as wide as the light bulbs; [ZC-QuickFix] a Linter arrow clicked: the light bulb menu; the status bar light bulb on SCN_UPDATEUI); 2026-11-22 (2026-11-24 23:49 UK [ZC-NavMenu] Peek Definition tip: kept while the mouse moves, clicked = go there; [ZC-LiveAssist] live check / parameter hints / change bars); 2026-11-17 06:10 UK ([ZC-Switches]); 2026-11-16 22:40 UK ([ZC-Sticky]); 2026-11-15 22:44 UK ([ZC-Swatch], [ZC-MultiCursor]); 2026-11-04 20:50 UK ([ZC-LinksPref]).
;  Every change is marked [ZC-...]; see CHANGES-DarkMode.txt. Changes released under the GPL v3.
;  [ZC-Credit] Extra term for these changes (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------

CompilerIf #CompileWindows | #CompileLinux | #CompileMac
  
  #SCI_NORM   = 0
  #SCI_SHIFT  = #SCMOD_SHIFT
  #SCI_CTRL   = #SCMOD_CTRL
  #SCI_ALT    = #SCMOD_ALT
  #SCI_CSHIFT = (#SCI_CTRL | #SCI_SHIFT)
  #SCI_ASHIFT = (#SCI_ALT | #SCI_SHIFT)
  
  ; remaining from a time when the Scintilla.res was incomplete
  Structure SCI_CharacterRange Extends SCCharacterRange
  EndStructure
  
  Structure SCI_TextToFind Extends SCTextToFind
  EndStructure
  
  ; Fix for the #SCI_COUNTCHARACTERS message. Don't use that message directly because of the below newline trouble
  ; (Fix no longer needed in newer Scintilla versions)
  ;
  Procedure CountCharacters(Gadget, startPos, endPos)
    ProcedureReturn ScintillaSendMessage(Gadget, #SCI_COUNTCHARACTERS, startPos, endPos)
  EndProcedure
  
  Procedure SendEditorFontMessage(Style, FontName$, FontSize)
    
    ; Gtk2 'Pango' need an "!" before the font name (else it will use GDK font)
    ;
    CompilerIf #CompileLinuxGtk
      FontName$ = "!"+FontName$
    CompilerEndIf
    
    SendEditorMessage(#SCI_STYLESETFONT, Style, ToAscii(FontName$))
    SendEditorMessage(#SCI_STYLESETSIZE, Style, FontSize)
  EndProcedure
  
  ; calculate really used colors (using replacements for disabled colors
  ;
  Procedure CalculateHighlightingColors()
    Protected i
    
    ; first set all colors to the user set value
    ;
    For i = 0 To #COLOR_Last
      Colors(i)\DisplayValue = Colors(i)\UserValue
    Next i
    
    ; for these basic colors, there is no choice (checkbox is hidden)
    ; so nothing to check for them
    ;   #COLOR_GlobalBackground
    ;   #COLOR_NormalText
    ;   #COLOR_Cursor
    ;   #COLOR_Selection
    ;   #COLOR_SelectionText
    ;   #COLOR_PlainBackground
    
    ; All other colors have another one they can fallback on, so do the fallback
    ; for them (in the right order, as sometimes even the fallback has another
    ; fallback)
    ;
    If Colors(#COLOR_CurrentLine)\Enabled = 0
      Colors(#COLOR_CurrentLine)\DisplayValue = Colors(#COLOR_GlobalBackground)\DisplayValue
    EndIf
    
    If Colors(#COLOR_LineNumberBack)\Enabled = 0
      Colors(#COLOR_LineNumberBack)\DisplayValue = Colors(#COLOR_GlobalBackground)\DisplayValue
    EndIf
    
    If Colors(#COLOR_LineNumber)\Enabled = 0
      Colors(#COLOR_LineNumber)\DisplayValue = Colors(#COLOR_NormalText)\DisplayValue
    EndIf
    
    If Colors(#COLOR_Marker)\Enabled = 0
      Colors(#COLOR_Marker)\DisplayValue = Colors(#COLOR_LineNumber)\DisplayValue
    EndIf
    
    ; Syntax coloring all falls back on NormalText
    ;
    If Colors(#COLOR_ASMKeyword)\Enabled = 0
      Colors(#COLOR_ASMKeyword)\DisplayValue = Colors(#COLOR_NormalText)\DisplayValue
    EndIf
    
    If Colors(#COLOR_BasicKeyword)\Enabled = 0
      Colors(#COLOR_BasicKeyword)\DisplayValue = Colors(#COLOR_NormalText)\DisplayValue
    EndIf
    
    If Colors(#COLOR_CustomKeyword)\Enabled = 0
      Colors(#COLOR_CustomKeyword)\DisplayValue = Colors(#COLOR_BasicKeyword)\DisplayValue
    EndIf
    
    If Colors(#COLOR_Comment)\Enabled = 0
      Colors(#COLOR_Comment)\DisplayValue = Colors(#COLOR_NormalText)\DisplayValue
    EndIf
    
    If Colors(#COLOR_Constant)\Enabled = 0
      Colors(#COLOR_Constant)\DisplayValue = Colors(#COLOR_NormalText)\DisplayValue
    EndIf
    
    If Colors(#COLOR_Label)\Enabled = 0
      Colors(#COLOR_Label)\DisplayValue = Colors(#COLOR_NormalText)\DisplayValue
    EndIf
    
    If Colors(#COLOR_Number)\Enabled = 0
      Colors(#COLOR_Number)\DisplayValue = Colors(#COLOR_NormalText)\DisplayValue
    EndIf
    
    If Colors(#COLOR_Operator)\Enabled = 0
      Colors(#COLOR_Operator)\DisplayValue = Colors(#COLOR_NormalText)\DisplayValue
    EndIf
    
    If Colors(#COLOR_Pointer)\Enabled = 0
      Colors(#COLOR_Pointer)\DisplayValue = Colors(#COLOR_NormalText)\DisplayValue
    EndIf
    
    If Colors(#COLOR_PureKeyword)\Enabled = 0
      Colors(#COLOR_PureKeyword)\DisplayValue = Colors(#COLOR_NormalText)\DisplayValue
    EndIf
    
    If Colors(#COLOR_Separator)\Enabled = 0
      Colors(#COLOR_Separator)\DisplayValue = Colors(#COLOR_NormalText)\DisplayValue
    EndIf
    
    If Colors(#COLOR_String)\Enabled = 0
      Colors(#COLOR_String)\DisplayValue = Colors(#COLOR_NormalText)\DisplayValue
    EndIf
    
    If Colors(#COLOR_Structure)\Enabled = 0
      Colors(#COLOR_Structure)\DisplayValue = Colors(#COLOR_NormalText)\DisplayValue
    EndIf
    
    If Colors(#COLOR_Module)\Enabled = 0
      Colors(#COLOR_Module)\DisplayValue = Colors(#COLOR_NormalText)\DisplayValue
    EndIf
    
    ; Debugger stuff
    ;
    If Colors(#COLOR_DebuggerLineSymbol)\Enabled = 0
      Colors(#COLOR_DebuggerLineSymbol)\DisplayValue = Colors(#COLOR_LineNumber)\DisplayValue
    EndIf
    
    If Colors(#COLOR_DebuggerErrorSymbol)\Enabled = 0
      Colors(#COLOR_DebuggerErrorSymbol)\DisplayValue = Colors(#COLOR_LineNumber)\DisplayValue
    EndIf
    
    If Colors(#COLOR_DebuggerWarningSymbol)\Enabled = 0
      Colors(#COLOR_DebuggerWarningSymbol)\DisplayValue = Colors(#COLOR_LineNumber)\DisplayValue
    EndIf
    
    If Colors(#COLOR_DebuggerBreakpointSymbol)\Enabled = 0
      Colors(#COLOR_DebuggerBreakpointSymbol)\DisplayValue = Colors(#COLOR_LineNumber)\DisplayValue
    EndIf
    
    If Colors(#COLOR_DebuggerLine)\Enabled = 0
      Colors(#COLOR_DebuggerLine)\DisplayValue = Colors(#COLOR_GlobalBackground)\DisplayValue
    EndIf
    
    If Colors(#COLOR_DebuggerError)\Enabled = 0
      Colors(#COLOR_DebuggerError)\DisplayValue = Colors(#COLOR_GlobalBackground)\DisplayValue
    EndIf
    
    If Colors(#COLOR_DebuggerWarning)\Enabled = 0
      Colors(#COLOR_DebuggerWarning)\DisplayValue = Colors(#COLOR_GlobalBackground)\DisplayValue
    EndIf
    
    If Colors(#COLOR_DebuggerBreakPoint)\Enabled = 0
      Colors(#COLOR_DebuggerBreakPoint)\DisplayValue = Colors(#COLOR_GlobalBackground)\DisplayValue
    EndIf
    
    ; Other
    ;
    If Colors(#COLOR_GoodBrace)\Enabled = 0
      Colors(#COLOR_GoodBrace)\DisplayValue = Colors(#COLOR_Separator)\DisplayValue
    EndIf
    
    If Colors(#COLOR_BadBrace)\Enabled = 0
      Colors(#COLOR_BadBrace)\DisplayValue = Colors(#COLOR_Separator)\DisplayValue
    EndIf
    
    If Colors(#COLOR_DisabledBack)\Enabled = 0
      Colors(#COLOR_DisabledBack)\DisplayValue = Colors(#COLOR_GlobalBackground)\DisplayValue
    EndIf
    
    If Colors(#COLOR_Whitespace)\Enabled = 0
      Colors(#COLOR_Whitespace)\DisplayValue = Colors(#COLOR_Comment)\DisplayValue
    EndIf
    
    If Colors(#COLOR_ProcedureBack)\Enabled = 0
      Colors(#COLOR_ProcedureBack)\DisplayValue = Colors(#COLOR_GlobalBackground)\DisplayValue
      MarkProcedureBackground = 0
    Else
      If Colors(#COLOR_ProcedureBack)\DisplayValue = Colors(#COLOR_GlobalBackground)\DisplayValue
        MarkProcedureBackground = 0
      Else
        MarkProcedureBackground = 1
      EndIf
    EndIf
    
    If Colors(#COLOR_SelectionRepeat)\Enabled = 0
      Colors(#COLOR_SelectionRepeat)\DisplayValue = Colors(#COLOR_Selection)\DisplayValue
    EndIf
    
  EndProcedure
  
  ; translate the highlighting colors into the os specific format for a faster highlighting
  ;
  Procedure SetUpHighlightingColors()
    Protected lines, i
    ; NOTE: When inventing new code styles, update the SetBackgroundColor() procedure to fit!
    *NormalTextColor    = 1
    *BasicKeywordColor  = 2
    *CommentColor       = 3
    *ConstantColor      = 4
    *StringColor        = 5
    *PureKeywordColor   = 6
    *ASMKeywordColor    = 7
    *OperatorColor      = 8
    *StructureColor     = 9
    *NumberColor        = 10
    *PointerColor       = 11
    *SeparatorColor     = 12
    *LabelColor         = 13
    *CustomKeywordColor = 14
    *ModuleColor        = 15
    *BadEscapeColor     = 16
    
    ; Setup the coloring (do it here, so it affects highlighting changes)
    ;
    If *ActiveSource ; only if a source is loaded
      SendEditorFontMessage(#STYLE_DEFAULT, sZC_ThemeCodeFont(EditorFontName$), iZC_ThemeCodeSize(EditorFontSize))	; [ZC-ModernFont] was EditorFontName$, EditorFontSize

		; [ZC-ModernFont] the modern look: a little more room between the lines (half above, half below)
		; [ZC-ModernPolish] fixed: the classic look keeps CreateEditorGadget()'s 1 px descent (the keyword-match underline
		; is not clipped) - was 0; the modern look adds its 2 px on top of it

		If giZCModern
			SendEditorMessage(2525, #ZC_Theme_CodeLineExtra / 2)							; SCI_SETEXTRAASCENT
			SendEditorMessage(2527, 1 + #ZC_Theme_CodeLineExtra - #ZC_Theme_CodeLineExtra / 2)	; SCI_SETEXTRADESCENT [ZC-ModernPolish] + 1
			SendEditorMessage(#SCI_SETCARETWIDTH, 2)										; [ZC-ModernPolish] a 2 px caret
			SendEditorMessage(#SCI_INDICSETSTYLE, #INDICATOR_SelectionRepeat, 7)			; [ZC-ModernPolish] 7 = INDIC_ROUNDBOX
		Else
			SendEditorMessage(2525, 0)
			SendEditorMessage(2527, 1)													; [ZC-ModernPolish] was 0
			SendEditorMessage(#SCI_SETCARETWIDTH, 1)										; [ZC-ModernPolish]
			SendEditorMessage(#SCI_INDICSETSTYLE, #INDICATOR_SelectionRepeat, #INDIC_STRAIGHTBOX)	; [ZC-ModernPolish] as CreateEditorGadget()
		EndIf

      If EditorFontStyle & #PB_Font_Bold
        SendEditorMessage(#SCI_STYLESETBOLD, #STYLE_DEFAULT, 1)
      Else
        SendEditorMessage(#SCI_STYLESETBOLD, #STYLE_DEFAULT, 0)
      EndIf
      If EditorFontStyle & #PB_Font_Italic
        SendEditorMessage(#SCI_STYLESETITALIC, #STYLE_DEFAULT, 1)
      Else
        SendEditorMessage(#SCI_STYLESETITALIC, #STYLE_DEFAULT, 0)
      EndIf
      
      If EnableColoring
        SendEditorMessage(#SCI_STYLESETBACK, #STYLE_DEFAULT, Colors(#COLOR_GlobalBackground)\DisplayValue)
        SendEditorMessage(#SCI_STYLECLEARALL, 0, 0) ; to make the background & font change effective!

		; [ZC-CallTipColour] added - the hover tips (call tips) in the editor's colours, like our preview windows,
		; instead of Scintilla's white box with grey text: the background a shade lighter than the editor's, the
		; text in the normal text colour, a lit part in the keyword colour
		SendEditorMessage(#SCI_CALLTIPSETBACK,		RGB((Red(Colors(#COLOR_GlobalBackground)\DisplayValue) * 90 + Red(Colors(#COLOR_NormalText)\DisplayValue) * 10) / 100, (Green(Colors(#COLOR_GlobalBackground)\DisplayValue) * 90 + Green(Colors(#COLOR_NormalText)\DisplayValue) * 10) / 100, (Blue(Colors(#COLOR_GlobalBackground)\DisplayValue) * 90 + Blue(Colors(#COLOR_NormalText)\DisplayValue) * 10) / 100))
		SendEditorMessage(#SCI_CALLTIPSETFORE,		Colors(#COLOR_NormalText)\DisplayValue)
		SendEditorMessage(#SCI_CALLTIPSETFOREHLT,	Colors(#COLOR_BasicKeyword)\DisplayValue)
        
        SendEditorMessage(#SCI_STYLESETFORE,  1, Colors(#COLOR_NormalText)\DisplayValue)
        SendEditorMessage(#SCI_STYLESETFORE,  2, Colors(#COLOR_BasicKeyword)\DisplayValue)
        
        If EnableKeywordBolding
          SendEditorFontMessage(2, EditorBoldFontName$, EditorFontSize)
          SendEditorFontMessage(14, EditorBoldFontName$, EditorFontSize)
          SendEditorMessage(#SCI_STYLESETBOLD,  2, 1)             ; Bold (no effect on linux, but maybe on windows later)
          SendEditorMessage(#SCI_STYLESETBOLD,  14, 1)
          If EditorFontStyle & #PB_Font_Italic
            SendEditorMessage(#SCI_STYLESETITALIC, 2, 1)
            SendEditorMessage(#SCI_STYLESETITALIC, 14, 1)
          EndIf
        EndIf
        
        SendEditorMessage(#SCI_STYLESETFORE,  3, Colors(#COLOR_Comment)\DisplayValue)
        SendEditorMessage(#SCI_STYLESETFORE,  4, Colors(#COLOR_Constant)\DisplayValue)
        SendEditorMessage(#SCI_STYLESETFORE,  5, Colors(#COLOR_String)\DisplayValue)
        SendEditorMessage(#SCI_STYLESETFORE,  6, Colors(#COLOR_PureKeyword)\DisplayValue)
        SendEditorMessage(#SCI_STYLESETFORE,  7, Colors(#COLOR_ASMKeyword)\DisplayValue)
        SendEditorMessage(#SCI_STYLESETFORE,  8, Colors(#COLOR_Operator)\DisplayValue)
        SendEditorMessage(#SCI_STYLESETFORE,  9, Colors(#COLOR_Structure)\DisplayValue)
        SendEditorMessage(#SCI_STYLESETFORE, 10, Colors(#COLOR_Number)\DisplayValue)
        SendEditorMessage(#SCI_STYLESETFORE, 11, Colors(#COLOR_Pointer)\DisplayValue)
        SendEditorMessage(#SCI_STYLESETFORE, 12, Colors(#COLOR_Separator)\DisplayValue)
        SendEditorMessage(#SCI_STYLESETFORE, 13, Colors(#COLOR_Label)\DisplayValue)
        SendEditorMessage(#SCI_STYLESETFORE, 14, Colors(#COLOR_CustomKeyword)\DisplayValue)
        SendEditorMessage(#SCI_STYLESETFORE, 15, Colors(#COLOR_Module)\DisplayValue)
        SendEditorMessage(#SCI_STYLESETFORE, 16, Colors(#COLOR_BadBrace)\DisplayValue)
        
        SendEditorMessage(#SCI_STYLESETBACK, #STYLE_BRACELIGHT, Colors(#COLOR_CurrentLine)\DisplayValue)
        SendEditorMessage(#SCI_STYLESETBACK, #STYLE_BRACEBAD  , Colors(#COLOR_CurrentLine)\DisplayValue)
        SendEditorMessage(#SCI_STYLESETFORE, #STYLE_BRACELIGHT, Colors(#COLOR_GoodBrace)\DisplayValue)
        SendEditorMessage(#SCI_STYLESETFORE, #STYLE_BRACEBAD,   Colors(#COLOR_BadBrace)\DisplayValue)
        SendEditorMessage(#SCI_STYLESETBOLD, #STYLE_BRACELIGHT, 1)
        SendEditorMessage(#SCI_STYLESETBOLD, #STYLE_BRACEBAD, 1)
        
        SendEditorMessage(#SCI_SETCARETLINEBACK, Colors(#COLOR_CurrentLine)\DisplayValue, 0)
        SendEditorMessage(#SCI_SETCARETFORE,     Colors(#COLOR_Cursor)\DisplayValue, 0)
        
        SendEditorMessage(#SCI_STYLESETFORE, #STYLE_INDENTGUIDE, Colors(#COLOR_Whitespace)\DisplayValue)
        SendEditorMessage(#SCI_SETWHITESPACEFORE, #True, Colors(#COLOR_Whitespace)\DisplayValue)
        
        CompilerIf #CompileWindows
          If Colors(#COLOR_Selection)\DisplayValue = -1 Or EnableAccessibility ; special accessibility scheme
            SendEditorMessage(#SCI_SETSELBACK,    1, GetSysColor_(#COLOR_HIGHLIGHT))
            SendEditorMessage(#SCI_SETELEMENTCOLOUR, #SC_ELEMENT_SELECTION_INACTIVE_BACK, GetSysColor_(#COLOR_HIGHLIGHT) | $FF000000) ; RGBA value, see below
          Else
            SendEditorMessage(#SCI_SETSELBACK,    1, Colors(#COLOR_Selection)\DisplayValue)
            SendEditorMessage(#SCI_SETELEMENTCOLOUR, #SC_ELEMENT_SELECTION_INACTIVE_BACK, Colors(#COLOR_Selection)\DisplayValue | $FF000000) ; RGBA value, see below
          EndIf
          
          If Colors(#COLOR_SelectionFront)\DisplayValue = -1 Or EnableAccessibility
            SendEditorMessage(#SCI_SETSELFORE,    1, GetSysColor_(#COLOR_HIGHLIGHTTEXT))
            SendEditorMessage(#SCI_SETELEMENTCOLOUR, #SC_ELEMENT_SELECTION_INACTIVE_TEXT, GetSysColor_(#COLOR_HIGHLIGHTTEXT) | $FF000000) ; Warning, this value requiers an RGBA value, so force the alpha value to be fully visible (https://www.purebasic.fr/english/viewtopic.php?t=84160)
          Else
            SendEditorMessage(#SCI_SETSELFORE,    1, Colors(#COLOR_SelectionFront)\DisplayValue)
            SendEditorMessage(#SCI_SETELEMENTCOLOUR, #SC_ELEMENT_SELECTION_INACTIVE_TEXT, Colors(#COLOR_SelectionFront)\DisplayValue | $FF000000) ; Warning, this value requiers an RGBA value, so force the alpha value to be fully visible (https://www.purebasic.fr/english/viewtopic.php?t=84160)
          EndIf
        CompilerElse
          SendEditorMessage(#SCI_SETSELBACK,    1, Colors(#COLOR_Selection)\DisplayValue)
          SendEditorMessage(#SCI_SETELEMENTCOLOUR, #SC_ELEMENT_SELECTION_INACTIVE_BACK, Colors(#COLOR_Selection)\DisplayValue | $FF000000) ; RGBA value, see below
          
          SendEditorMessage(#SCI_SETSELFORE,    1, Colors(#COLOR_SelectionFront)\DisplayValue)
          SendEditorMessage(#SCI_SETELEMENTCOLOUR, #SC_ELEMENT_SELECTION_INACTIVE_TEXT, Colors(#COLOR_SelectionFront)\DisplayValue | $FF000000) ; Warning, this value requiers an RGBA value, so force the alpha value to be fully visible (https://www.purebasic.fr/english/viewtopic.php?t=84160)
        CompilerEndIf
        
        ; Draw the selection on the 'under text' layer instead of the background, so it is drawn over the
        ; issue indicator (see HighlightCallback()). On this layer, the alpha of the selection colors is used,
        ; so the inactive selection color above needs to be fully opaque, as on the background layer.
        SendEditorMessage(#SCI_SETSELECTIONLAYER, #SC_LAYER_UNDER_TEXT)
        
        SendEditorMessage(#SCI_INDICSETFORE, #INDICATOR_KeywordMatch,    Colors(#COLOR_GoodBrace)\DisplayValue)
        SendEditorMessage(#SCI_INDICSETFORE, #INDICATOR_KeywordMismatch, Colors(#COLOR_BadBrace)\DisplayValue)
        SendEditorMessage(#SCI_INDICSETFORE, #INDICATOR_SelectionRepeat, Colors(#COLOR_SelectionRepeat)\DisplayValue)
        
        ; Set the line margin and symbol margin style
        ;
        SendEditorMessage(#SCI_STYLESETBACK, #STYLE_LINENUMBER, Colors(#COLOR_LineNumberBack)\DisplayValue)
        SendEditorMessage(#SCI_STYLESETFORE, #STYLE_LINENUMBER, Colors(#COLOR_LineNumber)\DisplayValue)
        
        SendEditorMessage(#SCI_SETFOLDMARGINCOLOUR, 1, Colors(#COLOR_LineNumberBack)\DisplayValue)
        SendEditorMessage(#SCI_SETFOLDMARGINHICOLOUR, 1, Colors(#COLOR_LineNumberBack)\DisplayValue)
        
        SendEditorMessage(#SCI_MARKERSETFORE, #MARKER_Marker,            $000000)
        SendEditorMessage(#SCI_MARKERSETFORE, #MARKER_CurrentLineSymbol, $000000)
        SendEditorMessage(#SCI_MARKERSETFORE, #MARKER_WarningSymbol,     $000000)
        SendEditorMessage(#SCI_MARKERSETFORE, #MARKER_ErrorSymbol,       $000000)
        SendEditorMessage(#SCI_MARKERSETFORE, #MARKER_BreakpointSymbol,  $000000)
        
        SendEditorMessage(#SCI_MARKERSETBACK, #MARKER_Marker,            Colors(#COLOR_Marker)\DisplayValue)
        SendEditorMessage(#SCI_MARKERSETBACK, #MARKER_CurrentLine,       Colors(#COLOR_DebuggerLine)\DisplayValue)
        SendEditorMessage(#SCI_MARKERSETBACK, #MARKER_CurrentLineSymbol, Colors(#COLOR_DebuggerLineSymbol)\DisplayValue)
        SendEditorMessage(#SCI_MARKERSETBACK, #MARKER_Warning,           Colors(#COLOR_DebuggerWarning)\DisplayValue)
        SendEditorMessage(#SCI_MARKERSETBACK, #MARKER_WarningSymbol,     Colors(#COLOR_DebuggerWarningSymbol)\DisplayValue)
        SendEditorMessage(#SCI_MARKERSETBACK, #MARKER_Error,             Colors(#COLOR_DebuggerError)\DisplayValue)
        SendEditorMessage(#SCI_MARKERSETBACK, #MARKER_ErrorSymbol,       Colors(#COLOR_DebuggerErrorSymbol)\DisplayValue)
        SendEditorMessage(#SCI_MARKERSETBACK, #MARKER_Breakpoint,        Colors(#COLOR_DebuggerBreakpoint)\DisplayValue)
        SendEditorMessage(#SCI_MARKERSETBACK, #MARKER_BreakpointSymbol,  Colors(#COLOR_DebuggerBreakpointSymbol)\DisplayValue)
        SendEditorMessage(#SCI_MARKERSETBACK, #MARKER_ProcedureBack,     Colors(#COLOR_ProcedureBack)\DisplayValue)
        
        SendEditorMessage(#SCI_MARKERSETFORE, #SC_MARKNUM_FOLDEROPEN,    Colors(#COLOR_LineNumberBack)\DisplayValue)
        SendEditorMessage(#SCI_MARKERSETFORE, #SC_MARKNUM_FOLDER,        Colors(#COLOR_LineNumberBack)\DisplayValue)
        SendEditorMessage(#SCI_MARKERSETFORE, #SC_MARKNUM_FOLDEREND,     Colors(#COLOR_LineNumberBack)\DisplayValue)
        SendEditorMessage(#SCI_MARKERSETFORE, #SC_MARKNUM_FOLDEROPENMID, Colors(#COLOR_LineNumberBack)\DisplayValue)
        
        SendEditorMessage(#SCI_MARKERSETFORE, #MARKER_FoldVLine,         Colors(#COLOR_LineNumberBack)\DisplayValue)
        SendEditorMessage(#SCI_MARKERSETFORE, #MARKER_FoldVCorner,       Colors(#COLOR_LineNumberBack)\DisplayValue)
        SendEditorMessage(#SCI_MARKERSETFORE, #MARKER_FoldTCorner,       Colors(#COLOR_LineNumberBack)\DisplayValue)
        
        SendEditorMessage(#SCI_MARKERSETBACK, #SC_MARKNUM_FOLDEROPEN,    Colors(#COLOR_LineNumber)\DisplayValue)
        SendEditorMessage(#SCI_MARKERSETBACK, #SC_MARKNUM_FOLDER,        Colors(#COLOR_LineNumber)\DisplayValue)
        SendEditorMessage(#SCI_MARKERSETBACK, #SC_MARKNUM_FOLDEREND,     Colors(#COLOR_LineNumber)\DisplayValue)
        SendEditorMessage(#SCI_MARKERSETBACK, #SC_MARKNUM_FOLDEROPENMID, Colors(#COLOR_LineNumber)\DisplayValue)
        
        SendEditorMessage(#SCI_MARKERSETBACK, #MARKER_FoldVLine,         Colors(#COLOR_LineNumber)\DisplayValue)
        SendEditorMessage(#SCI_MARKERSETBACK, #MARKER_FoldVCorner,       Colors(#COLOR_LineNumber)\DisplayValue)
        SendEditorMessage(#SCI_MARKERSETBACK, #MARKER_FoldTCorner,       Colors(#COLOR_LineNumber)\DisplayValue)
        
        If Colors(#COLOR_ProcedureBack)\Enabled = 0 Or Colors(#COLOR_ProcedureBack)\DisplayValue = Colors(#COLOR_GlobalBackground)\DisplayValue
          SendEditorMessage(#SCI_MARKERDEFINE, #MARKER_ProcedureBack, #SC_MARK_EMPTY)
        Else
          SendEditorMessage(#SCI_MARKERDEFINE, #MARKER_ProcedureBack, #SC_MARK_BACKGROUND)
        EndIf
        
        If Colors(#COLOR_CurrentLine)\Enabled = 0 Or Colors(#COLOR_CurrentLine)\DisplayValue = Colors(#COLOR_GlobalBackground)\DisplayValue
          SendEditorMessage(#SCI_SETCARETLINEVISIBLE, 0, 0) ; disable the different color for the current line
        Else
          SendEditorMessage(#SCI_SETCARETLINEVISIBLE, 1, 0) ; enable the different color for the current line
        EndIf

		; [ZC-ModernPolish] the modern look: a softer current-line band and fainter indent guides (each halfway to the
		; background), the line-number / fold margin without its own slab (the editor's background), the caret in the accent

		If giZCModern
			SendEditorMessage(#SCI_SETCARETLINEBACK,	iZC_ThemeSoftLine(Colors(#COLOR_CurrentLine)\DisplayValue, Colors(#COLOR_GlobalBackground)\DisplayValue), 0)
			SendEditorMessage(#SCI_STYLESETFORE,		#STYLE_INDENTGUIDE, iZC_ThemeMix(Colors(#COLOR_Whitespace)\DisplayValue, Colors(#COLOR_GlobalBackground)\DisplayValue, 50))
			SendEditorMessage(#SCI_SETCARETFORE,		gstZCTheme\lAccent, 0)
			SendEditorMessage(#SCI_STYLESETBACK,		#STYLE_LINENUMBER, Colors(#COLOR_GlobalBackground)\DisplayValue)
			SendEditorMessage(#SCI_SETFOLDMARGINCOLOUR,	1, Colors(#COLOR_GlobalBackground)\DisplayValue)
			SendEditorMessage(#SCI_SETFOLDMARGINHICOLOUR,	1, Colors(#COLOR_GlobalBackground)\DisplayValue)
			SendEditorMessage(#SCI_MARKERSETFORE,		#SC_MARKNUM_FOLDEROPEN,		Colors(#COLOR_GlobalBackground)\DisplayValue)
			SendEditorMessage(#SCI_MARKERSETFORE,		#SC_MARKNUM_FOLDER,			Colors(#COLOR_GlobalBackground)\DisplayValue)
			SendEditorMessage(#SCI_MARKERSETFORE,		#SC_MARKNUM_FOLDEREND,		Colors(#COLOR_GlobalBackground)\DisplayValue)
			SendEditorMessage(#SCI_MARKERSETFORE,		#SC_MARKNUM_FOLDEROPENMID,	Colors(#COLOR_GlobalBackground)\DisplayValue)
			SendEditorMessage(#SCI_MARKERSETFORE,		#MARKER_FoldVLine,			Colors(#COLOR_GlobalBackground)\DisplayValue)
			SendEditorMessage(#SCI_MARKERSETFORE,		#MARKER_FoldVCorner,		Colors(#COLOR_GlobalBackground)\DisplayValue)
			SendEditorMessage(#SCI_MARKERSETFORE,		#MARKER_FoldTCorner,		Colors(#COLOR_GlobalBackground)\DisplayValue)
		EndIf


        ; these are defined to "empty" when not used...
        If Colors(#COLOR_DebuggerLine)\Enabled = 0 Or Colors(#COLOR_DebuggerLine)\DisplayValue = Colors(#COLOR_GlobalBackground)\DisplayValue
          SendEditorMessage(#SCI_MARKERDEFINE, #MARKER_CurrentLine, #SC_MARK_EMPTY)
        Else
          SendEditorMessage(#SCI_MARKERDEFINE, #MARKER_CurrentLine, #SC_MARK_BACKGROUND)
        EndIf
        
        If Colors(#COLOR_DebuggerWarning)\Enabled = 0 Or Colors(#COLOR_DebuggerWarning)\DisplayValue = Colors(#COLOR_GlobalBackground)\DisplayValue
          SendEditorMessage(#SCI_MARKERDEFINE, #MARKER_Warning, #SC_MARK_EMPTY)
        Else
          SendEditorMessage(#SCI_MARKERDEFINE, #MARKER_Warning, #SC_MARK_BACKGROUND)
        EndIf
        
        If Colors(#COLOR_DebuggerError)\Enabled = 0 Or Colors(#COLOR_DebuggerError)\DisplayValue = Colors(#COLOR_GlobalBackground)\DisplayValue
          SendEditorMessage(#SCI_MARKERDEFINE, #MARKER_Error, #SC_MARK_EMPTY)
        Else
          SendEditorMessage(#SCI_MARKERDEFINE, #MARKER_Error, #SC_MARK_BACKGROUND)
        EndIf
        
        If Colors(#COLOR_DebuggerBreakpoint)\Enabled = 0 Or Colors(#COLOR_DebuggerBreakpoint)\DisplayValue = Colors(#COLOR_GlobalBackground)\DisplayValue
          SendEditorMessage(#SCI_MARKERDEFINE, #MARKER_Breakpoint, #SC_MARK_EMPTY)
        Else
          SendEditorMessage(#SCI_MARKERDEFINE, #MARKER_Breakpoint, #SC_MARK_BACKGROUND)
        EndIf
        
        ; setup markers and styles for issues
        ReDim IssueStyleColor(ListSize(Issues()))
        ForEach Issues()
          If Issues()\Style <> -1
            SendEditorMessage(#SCI_STYLESETFORE, Issues()\Style , Colors(#COLOR_Comment)\DisplayValue)
            SendEditorMessage(#SCI_STYLESETBACK, Issues()\Style , Issues()\Color)
            IssueStyleColor(Issues()\Style - #STYLE_FirstIssue) = Issues()\Color
          EndIf
          
          If Issues()\Marker <> -1
            SendEditorMessage(#SCI_MARKERDEFINE, Issues()\Marker, #SC_MARK_BACKGROUND)
            SendEditorMessage(#SCI_MARKERSETBACK, Issues()\Marker, Issues()\Color)
          EndIf
        Next Issues()
        
        
      Else  ; Coloring Disabled
        SendEditorMessage(#SCI_STYLERESETDEFAULT, 0, 0)
        SendEditorMessage(#SCI_STYLESETBACK, #STYLE_DEFAULT, $FFFFFF)
        SendEditorMessage(#SCI_STYLESETFORE, #STYLE_DEFAULT, $000000)
        
        SendEditorMessage(#SCI_STYLESETBACK, #STYLE_LINENUMBER, $FFFFFF)
        SendEditorMessage(#SCI_STYLESETFORE, #STYLE_LINENUMBER, $000000)
        
        SendEditorMessage(#SCI_SETWHITESPACEFORE, #True, $000000)
        
        SendEditorMessage(#SCI_SETFOLDMARGINCOLOUR, 1, $FFFFFF)
        SendEditorMessage(#SCI_SETFOLDMARGINHICOLOUR, 1, $FFFFFF)
        
        SendEditorMessage(#SCI_INDICSETFORE, #INDICATOR_KeywordMatch,    $000000)
        SendEditorMessage(#SCI_INDICSETFORE, #INDICATOR_KeywordMismatch, $FFFFFF)
        SendEditorMessage(#SCI_INDICSETFORE, #INDICATOR_SelectionRepeat, $FFFFFF)
        
        SendEditorMessage(#SCI_MARKERSETFORE, #MARKER_Marker,            $000000)
        SendEditorMessage(#SCI_MARKERSETFORE, #MARKER_CurrentLineSymbol, $000000)
        SendEditorMessage(#SCI_MARKERSETFORE, #MARKER_WarningSymbol,     $000000)
        SendEditorMessage(#SCI_MARKERSETFORE, #MARKER_ErrorSymbol,       $000000)
        SendEditorMessage(#SCI_MARKERSETFORE, #MARKER_BreakpointSymbol,  $000000)
        
        SendEditorMessage(#SCI_MARKERSETBACK, #MARKER_Marker,            $FFFFFF)
        SendEditorMessage(#SCI_MARKERSETBACK, #MARKER_CurrentLine,       $FFFFFF)
        SendEditorMessage(#SCI_MARKERSETBACK, #MARKER_CurrentLineSymbol, $FFFFFF)
        SendEditorMessage(#SCI_MARKERSETBACK, #MARKER_Error,             $FFFFFF)
        SendEditorMessage(#SCI_MARKERSETBACK, #MARKER_ErrorSymbol,       $FFFFFF)
        SendEditorMessage(#SCI_MARKERSETBACK, #MARKER_Warning,           $FFFFFF)
        SendEditorMessage(#SCI_MARKERSETBACK, #MARKER_WarningSymbol,     $FFFFFF)
        SendEditorMessage(#SCI_MARKERSETBACK, #MARKER_Breakpoint,        $FFFFFF)
        SendEditorMessage(#SCI_MARKERSETBACK, #MARKER_BreakpointSymbol,  $FFFFFF)
        
        SendEditorMessage(#SCI_MARKERSETFORE, #SC_MARKNUM_FOLDEROPEN,    $FFFFFF)
        SendEditorMessage(#SCI_MARKERSETFORE, #SC_MARKNUM_FOLDER,        $FFFFFF)
        SendEditorMessage(#SCI_MARKERSETFORE, #SC_MARKNUM_FOLDEREND,     $FFFFFF)
        SendEditorMessage(#SCI_MARKERSETFORE, #SC_MARKNUM_FOLDEROPENMID, $FFFFFF)
        
        SendEditorMessage(#SCI_MARKERSETFORE, #MARKER_FoldVLine,           $FFFFFF)
        SendEditorMessage(#SCI_MARKERSETFORE, #MARKER_FoldVCorner,         $FFFFFF)
        SendEditorMessage(#SCI_MARKERSETFORE, #MARKER_FoldTCorner,         $FFFFFF)
        
        SendEditorMessage(#SCI_MARKERSETBACK, #SC_MARKNUM_FOLDEROPEN,    $000000)
        SendEditorMessage(#SCI_MARKERSETBACK, #SC_MARKNUM_FOLDER,        $000000)
        SendEditorMessage(#SCI_MARKERSETBACK, #SC_MARKNUM_FOLDEREND,     $000000)
        SendEditorMessage(#SCI_MARKERSETBACK, #SC_MARKNUM_FOLDEROPENMID, $000000)
        
        SendEditorMessage(#SCI_MARKERSETBACK, #MARKER_FoldVLine,         $000000)
        SendEditorMessage(#SCI_MARKERSETBACK, #MARKER_FoldVCorner,       $000000)
        SendEditorMessage(#SCI_MARKERSETBACK, #MARKER_FoldTCorner,       $000000)
        
        SendEditorMessage(#SCI_MARKERSETBACK, #MARKER_ProcedureBack,     $FFFFFF)
        
        ; these are defined to "empty" when not used...
        SendEditorMessage(#SCI_MARKERDEFINE, #MARKER_CurrentLine, #SC_MARK_EMPTY)
        SendEditorMessage(#SCI_MARKERDEFINE, #MARKER_Error      , #SC_MARK_EMPTY)
        SendEditorMessage(#SCI_MARKERDEFINE, #MARKER_Warning    , #SC_MARK_EMPTY)
        SendEditorMessage(#SCI_MARKERDEFINE, #MARKER_Breakpoint , #SC_MARK_EMPTY)
        SendEditorMessage(#SCI_MARKERDEFINE, #MARKER_ProcedureBack, #SC_MARK_EMPTY)
        
        SendEditorMessage(#SCI_SETCARETLINEBACK, $FFFFFF, 0)
        SendEditorMessage(#SCI_SETCARETFORE,     $000000, 0)
        
        CompilerIf #CompileWindows
          SendEditorMessage(#SCI_SETSELBACK,    1, GetSysColor_(#COLOR_HIGHLIGHT))
          SendEditorMessage(#SCI_SETSELFORE,    1, GetSysColor_(#COLOR_HIGHLIGHTTEXT))
        CompilerElse
          SendEditorMessage(#SCI_SETSELBACK,    1, $C0C0C0)
          SendEditorMessage(#SCI_SETSELFORE,    1, $000000)
        CompilerEndIf
        
        ; no issue indicator without coloring, so the selection can be the background again
        SendEditorMessage(#SCI_SETSELECTIONLAYER, #SC_LAYER_BASE)
        SendEditorMessage(#SCI_SETINDICATORCURRENT, #INDICATOR_Issue)
        SendEditorMessage(#SCI_INDICATORCLEARRANGE, 0, SendEditorMessage(#SCI_GETTEXTLENGTH))
        
        SendEditorMessage(#SCI_SETCARETLINEVISIBLE, 0, 0) ; disable the different color for the current line
        
        ; disable issue markers
        ; no need to do anything for the issue styles, as they will have the default colors
        ForEach Issues()
          If Issues()\Marker <> -1
            SendEditorMessage(#SCI_MARKERDEFINE, Issues()\Marker, #SC_MARK_EMPTY)
          EndIf
        Next Issues()
      EndIf
      
      SendEditorMessage(#SCI_MARKERDEFINE, #MARKER_InlineASM, #SC_MARK_EMPTY)
      
      If EnableLineNumbers
        HideLineNumbers(*ActiveSource, 0)
      Else
        HideLineNumbers(*ActiveSource, 1)
      EndIf
      
      ; Do not hide the margin as it is used for breakpoint, error etc symbols too
      ; Instead just clear any old Markers/Folding marks if they were turned off
      ;
      SendEditorMessage(#SCI_SETMARGINWIDTHN, 1, 15)
      CompilerIf #ZC_Rules	; [ZC-BulbMargin] changed 28/11/2026 - the Linter's light bulbs in their own margin (was margin 1 widened: [ZC-BulbSize])
		ZC_Rules_SetupMargin()
      CompilerEndIf
      
      If EnableFolding = 0
        lines = SendEditorMessage(#SCI_GETLINECOUNT)
        For i = 0 To lines-1
          SendEditorMessage(#SCI_SETFOLDLEVEL, i, #SC_FOLDLEVELBASE)
        Next i
        SendEditorMessage(#SCI_SHOWLINES, 0, lines-1)
        
        SendEditorMessage(#SCI_MARKERDELETEALL, #SC_MARKNUM_FOLDEROPEN)
        SendEditorMessage(#SCI_MARKERDELETEALL, #SC_MARKNUM_FOLDER)
        SendEditorMessage(#SCI_MARKERDELETEALL, #SC_MARKNUM_FOLDEREND)
        SendEditorMessage(#SCI_MARKERDELETEALL, #SC_MARKNUM_FOLDEROPENMID)
        SendEditorMessage(#SCI_MARKERDELETEALL, #SC_MARKNUM_FOLDERSUB)
        SendEditorMessage(#SCI_MARKERDELETEALL, #SC_MARKNUM_FOLDERTAIL)
        SendEditorMessage(#SCI_MARKERDELETEALL, #SC_MARKNUM_FOLDERMIDTAIL)
        SendEditorMessage(#SCI_MARKERDELETEALL, #MARKER_FoldVLine)
        SendEditorMessage(#SCI_MARKERDELETEALL, #MARKER_FoldVCorner)
        SendEditorMessage(#SCI_MARKERDELETEALL, #MARKER_FoldTCorner)
      EndIf
      
      If EnableMarkers = 0
        SendEditorMessage(#SCI_MARKERDELETEALL, #MARKER_Marker)
      EndIf
      
      SendEditorMessage(#SCI_SETTABWIDTH, TabLength, 0)
      SendEditorMessage(#SCI_SETUSETABS, RealTab, 0)
      
      If ShowWhiteSpace
        SendEditorMessage(#SCI_SETVIEWWS, #SCWS_VISIBLEALWAYS)
      Else
        SendEditorMessage(#SCI_SETVIEWWS, #SCWS_INVISIBLE)
      EndIf
			SendEditorMessage(#SCI_SETVIEWEOL, Bool(ShowWhiteSpace And gbZCShowEOL))	; [ZC-ShowAll] added 03/12/2026 - the line ends too (Edit > Show All Characters)
      
      If ShowIndentGuides
        SendEditorMessage(#SCI_SETINDENTATIONGUIDES, #SC_IV_LOOKBOTH)
      Else
        SendEditorMessage(#SCI_SETINDENTATIONGUIDES, #SC_IV_NONE)
      EndIf
      
    EndIf
  EndProcedure
  
  
  Procedure IsInsideASMBlock(Line)
    Protected Markers
    
    Markers = SendEditorMessage(#SCI_MARKERGET, Line, 0)
    If Markers & (1 << #MARKER_InlineASM)
      ProcedureReturn #True
    EndIf
    
    ProcedureReturn #False
  EndProcedure
  
  
  ; Need to share the start of the buffer to get the position correctly
  ;
  Global *HighlightBuffer, HighlightOffset, HighlightGadget, NoUserChange

	; [ZC-SpeedColour] added 23/11/2026 ---------------------------------------------------------------------------
	; The colouring sent Scintilla 5-6 messages for EVERY word (~0.7 ms a line, 3.4 s for forge.pb at start-up).
	; Now: the line facts (ASM block marker, where the line ends) are worked out once per line, the issue
	; indicator is cleared once per line, and on Windows the messages go straight to Scintilla's direct function
	; instead of through the window message queue (Linux already calls Scintilla directly).
	; ZC_HLPassStart() must be called before each HighlightingEngine(..., @HighlightCallback(), ...) pass.

	; [ZC-Speed32] added 23/11/2026 - the direct-function call only in 64-bit Windows builds (x64 has one calling
	; convention). A 32-bit (x86) build sends normal window messages instead, so a wrong convention can't crash it.
	CompilerIf #CompileWindows And #PB_Compiler_Processor <> #PB_Processor_x86
		#ZC_HLDirect = #True
	CompilerElse
		#ZC_HLDirect = #False
	CompilerEndIf

	CompilerIf #ZC_HLDirect	; [ZC-Speed32] changed: was #CompileWindows
		Prototype.i ZC_ProtoSciDirect(iSciPtr.i, lMessage.l, iWParam.i, iLParam.i)	; ScintillaWin's DirectFunction is __stdcall (= Prototype)
		Global giZCHLDirect.ZC_ProtoSciDirect
		Global giZCHLDirectPtr.i
	CompilerEndIf

	Global giZCHLLineStart.i	= -1	; the cached line runs from here ...
	Global giZCHLLineEnd.i		= -1	; ... to just before here (the start of the next line)
	Global giZCHLPassEnd.i				; end position of the text being coloured in this pass
	Global gbZCHLAsm.b					; the cached line is inside an EnableASM / EnableC / EnableJS block

	; [ZC-SpeedColour] changed 23/11/2026 - one macro per OS (a CompilerIf inside the macro can't be used in an expression)
	CompilerIf #ZC_HLDirect	; [ZC-Speed32] changed: was #CompileWindows

		Macro ZC_HLSend(lMessage, iWParam, iLParam)
			giZCHLDirect(giZCHLDirectPtr, lMessage, iWParam, iLParam)
		EndMacro

	CompilerElse

		Macro ZC_HLSend(lMessage, iWParam, iLParam)
			ScintillaSendMessage(HighlightGadget, lMessage, iWParam, iLParam)
		EndMacro

	CompilerEndIf

	Procedure ZC_HLPassStart(iLength.i)
		giZCHLLineStart	= -1
		giZCHLLineEnd	= -1
		giZCHLPassEnd	= HighlightOffset + iLength

		CompilerIf #ZC_HLDirect	; [ZC-Speed32] changed: was #CompileWindows
			giZCHLDirect	= ScintillaSendMessage(HighlightGadget, #SCI_GETDIRECTFUNCTION,	0, 0)
			giZCHLDirectPtr	= ScintillaSendMessage(HighlightGadget, #SCI_GETDIRECTPOINTER,	0, 0)
		CompilerEndIf

	EndProcedure

	Procedure ZC_HLNewLine(iPos.i)
		Protected iLine.i, iClearEnd.i

		iLine			= ZC_HLSend(#SCI_LINEFROMPOSITION,	iPos,		0)
		giZCHLLineStart	= iPos
		giZCHLLineEnd	= ZC_HLSend(#SCI_POSITIONFROMLINE,	iLine + 1,	0)

		If giZCHLLineEnd <= iPos	; the last line (-1 past the end)
			giZCHLLineEnd = ZC_HLSend(#SCI_GETLENGTH, 0, 0)
		EndIf

		gbZCHLAsm = Bool(ZC_HLSend(#SCI_MARKERGET, iLine, 0) & (1 << #MARKER_InlineASM))

		; the issue backgrounds of this line cleared in one go (was: one clear per word)
		iClearEnd = giZCHLLineEnd

		If iClearEnd > giZCHLPassEnd
			iClearEnd = giZCHLPassEnd
		EndIf

		ZC_HLSend(#SCI_SETINDICATORCURRENT, #INDICATOR_Issue, 0)

		If iClearEnd > iPos
			ZC_HLSend(#SCI_INDICATORCLEARRANGE, iPos, iClearEnd - iPos)
		EndIf

	EndProcedure
	; [ZC-SpeedColour] end ------------------------------------------------------------------------------------------

  Procedure HighlightCallback(*StringStart.Ascii, Length, *Color, IsBold, TextChanged)
    Protected ChangeLength
    Protected iZCPos.i	; [ZC-Explicit] 18/12/2026 were undeclared (EnableExplicit)
    
    ; replace the text only if it was changed by the highlighting engine (case correction)
    ;
    If TextChanged
      ; Very strange: If the last line es empty and the previous has a keyword (case correction) at the end
      ; usually, the newline will be replaced with the word. This however makes scintilla act like crazy when
      ; scrolling to the last line. So we actually only replace the word itself, not any spaces/newline behind it
      ; this appearently fixes this :|
      ;
      ChangeLength = Length
      While ChangeLength > 1 And ValidCharacters(PeekA(*StringStart+ChangeLength-1)) = 0
        ChangeLength-1
      Wend
      ;
      ; note that this change appears in the undo buffer, but this can't be changed, because if you
      ; disable the undo buffer, you also clear it !
      ;
      ScintillaSendMessage(HighlightGadget, #SCI_SETTARGETSTART, *StringStart-*HighlightBuffer+HighlightOffset, 0)
      ScintillaSendMessage(HighlightGadget, #SCI_SETTARGETEND, *StringStart-*HighlightBuffer+HighlightOffset+ChangeLength, 0)
      ScintillaSendMessage(HighlightGadget, #SCI_REPLACETARGET, ChangeLength, *StringStart)

      ; The styling position is not reliable after the replacement (the following tokens were styled
      ; one char off, leaving the last char of a corrected constant unstyled), so restart it at this token
      ; https://www.purebasic.fr/english/viewtopic.php?t=30448
      ;
      If EnableColoring
        ScintillaSendMessage(HighlightGadget, #SCI_STARTSTYLING, *StringStart-*HighlightBuffer+HighlightOffset, 0)
      EndIf
    EndIf
    
    
    ; Only the good color style is used (faster according to the docs)
    ;
    If EnableColoring
		; [ZC-SpeedColour] changed 23/11/2026 - the ASM check and the issue clear once per line (ZC_HLNewLine()),
		; messages through the direct function (ZC_HLSend). Was, per word: IsInsideASMBlock(LINEFROMPOSITION),
		; SETSTYLING, SETINDICATORCURRENT, INDICATORCLEARRANGE (or FILLRANGE) - all as window messages
		iZCPos = *StringStart - *HighlightBuffer + HighlightOffset	; [ZC-Explicit] type moved to the declaration

		If iZCPos < giZCHLLineStart Or iZCPos >= giZCHLLineEnd
			ZC_HLNewLine(iZCPos)
		EndIf

		If gbZCHLAsm
			*Color = *ASMKeywordColor
		EndIf

		ZC_HLSend(#SCI_SETSTYLING, Length, *Color)

		; Issue background (see #INDICATOR_Issue) - only issue words need a message now (the line was cleared)
		If *Color >= #STYLE_FirstIssue And *Color - #STYLE_FirstIssue < ArraySize(IssueStyleColor())
			ZC_HLSend(#SCI_SETINDICATORCURRENT,	#INDICATOR_Issue,												0)
			ZC_HLSend(#SCI_SETINDICATORVALUE,	IssueStyleColor(*Color - #STYLE_FirstIssue) | #SC_INDICVALUEBIT,	0)
			ZC_HLSend(#SCI_INDICATORFILLRANGE,	iZCPos,															Length)
		EndIf

    EndIf
  EndProcedure
  
  ; Returns true if the given line starts inside a Structure or Interface block, so the fields and methods
  ; are not taken as keywords or functions (the highlighting engine tracks the block keywords from there)
  ;
  Procedure IsInsideStructureBlock(Line)
    Protected *Parser.ParserData, *Item.SourceItem
    
    *Parser.ParserData = @*ActiveSource\Parser
    If *Parser\SourceItemArray = 0 Or Line > *Parser\SourceItemCount
      ProcedureReturn #False
    EndIf
    
    *Item.SourceItem = 0
    While *Item = 0 And Line > 0
      Line - 1
      *Item = *Parser\SourceItemArray\Line[Line]\Last
    Wend
    
    ; Fields can be parsed as keywords (like 'Data.i'), so look for the block start or end
    While *Item
      Select *Item\Type
        Case #ITEM_Structure, #ITEM_Interface
          ProcedureReturn #True
          
        Case #ITEM_Procedure, #ITEM_ProcedureEnd, #ITEM_Macro, #ITEM_MacroEnd
          ProcedureReturn #False
          
        Case #ITEM_Keyword
          If *Item\Keyword = #KEYWORD_EndStructure Or *Item\Keyword = #KEYWORD_EndInterface
            ProcedureReturn #False
          EndIf
      EndSelect
      
      Parser_PreviousItem(*Parser, *Item, Line)
    Wend
    
    ProcedureReturn #False
  EndProcedure
  
  ; Called by the highlighting engine for 'Variable\Method(' when the method has the name of a function:
  ; correct its case to the one of the interface declaration (if found)
  ;
  Procedure HighlightInterfaceMethodCase(*WordStart, WordLength)
    Protected Position, Line, Line$, Column, BaseItemLine, *BaseItem.SourceItem, OutType, Type$
    Protected Word$, Method$
    Protected NewList Stack.s(), NewList Fields.s()
    
    If *ActiveSource = 0 Or HighlightGadget <> *ActiveSource\EditorGadget
      ProcedureReturn #False
    EndIf
    
    Position = *WordStart - *HighlightBuffer + HighlightOffset
    Line     = ScintillaSendMessage(HighlightGadget, #SCI_LINEFROMPOSITION, Position)
    
    ; the line must be up to date to find the variable
    If ScanLine(*ActiveSource, Line)
      UpdateFolding(*ActiveSource, Line, Line+2)
      *ActiveSource\ParserDataChanged = #True ; defere any updating to when the current line changes
    EndIf
    SortParserData(@*ActiveSource\Parser, *ActiveSource)
    
    Line$  = GetLine(Line)
    Column = BytesToChars(Line$, 0, *ActiveSource\Parser\Encoding, Position - ScintillaSendMessage(HighlightGadget, #SCI_POSITIONFROMLINE, Line))
    
    BaseItemLine = Line
    If LocateStructureBaseItem(Line$, Column-1, @*BaseItem.SourceItem, @BaseItemLine, Stack()) = #False
      ProcedureReturn #False
    EndIf
    
    Type$ = ResolveItemType(*BaseItem, BaseItemLine, @OutType)
    If Type$ = "" Or (OutType <> #ITEM_Variable And OutType <> #ITEM_Array And OutType <> #ITEM_LinkedList And OutType <> #ITEM_Map)
      ProcedureReturn #False
    EndIf
    
    ; resolve any sub-structures up to the interface
    ForEach Stack()
      If FindStructure(Type$, Fields()) = #False
        ProcedureReturn #False
      EndIf
      
      Type$ = ""
      ForEach Fields()
        If LCase(StructureFieldName(Fields())) = LCase(Stack())
          Type$ = StructureFieldType(Fields())
          Break
        EndIf
      Next Fields()
      
      If Type$ = ""
        ProcedureReturn #False
      EndIf
    Next Stack()
    
    If FindInterface(Type$, Fields())
      Word$ = LCase(PeekS(*WordStart, WordLength, #PB_Ascii))
      ForEach Fields()
        Method$ = InterfaceFieldName(Fields())
        If Len(Method$) = WordLength And LCase(Method$) = Word$
          ProcedureReturn CopyMemoryCheck(ToAscii(Method$), *WordStart, WordLength)
        EndIf
      Next Fields()
    EndIf
    
    ProcedureReturn #False
  EndProcedure
  
  InterfaceMethodCase = @HighlightInterfaceMethodCase()
  
  Procedure HighlightArea(*StartPos, *EndPos)
    ;
    ; highlighting is done only on demand (see ScintillaCallback)
    ;
  EndProcedure
  
  Procedure UpdateIsCodeStatus()
    Protected highestline, i
    
    If *ActiveSource\IsCode
      
      ; re-scan everything
      FullSourceScan(*ActiveSource)                     ; re-scan autocomplete + procedurebrowser
      SortParserData(*ActiveSource\Parser, *ActiveSource) ; update sorted data in case its not the active source
      UpdateFolding(*ActiveSource, 0, -1)                 ; redo all folding
      
    Else
      ; free any parser data
      FreeSourceItemArray(@*ActiveSource\Parser)
      
      ; reset any folding
      highestline = SendEditorMessage(#SCI_GETLINECOUNT) - 1
      For i = 0 To highestline
        SendEditorMessage(#SCI_ENSUREVISIBLE, i)
      Next i
      For i = 0 To highestline
        SendEditorMessage(#SCI_SETFOLDLEVEL, i, #SC_FOLDLEVELBASE)
      Next i
      
      ; clear code-related markers
      SendEditorMessage(#SCI_MARKERDELETEALL, #MARKER_CurrentLine)
      SendEditorMessage(#SCI_MARKERDELETEALL, #MARKER_CurrentLineSymbol)
      SendEditorMessage(#SCI_MARKERDELETEALL, #MARKER_Error)
      SendEditorMessage(#SCI_MARKERDELETEALL, #MARKER_ErrorSymbol)
      SendEditorMessage(#SCI_MARKERDELETEALL, #MARKER_Warning)
      SendEditorMessage(#SCI_MARKERDELETEALL, #MARKER_WarningSymbol)
      SendEditorMessage(#SCI_MARKERDELETEALL, #MARKER_Breakpoint)
      SendEditorMessage(#SCI_MARKERDELETEALL, #MARKER_BreakpointSymbol)
      SendEditorMessage(#SCI_MARKERDELETEALL, #SC_MARKNUM_FOLDEROPEN)
      SendEditorMessage(#SCI_MARKERDELETEALL, #SC_MARKNUM_FOLDER)
      SendEditorMessage(#SCI_MARKERDELETEALL, #SC_MARKNUM_FOLDEREND)
      SendEditorMessage(#SCI_MARKERDELETEALL, #SC_MARKNUM_FOLDEROPENMID)
      SendEditorMessage(#SCI_MARKERDELETEALL, #SC_MARKNUM_FOLDERSUB)
      SendEditorMessage(#SCI_MARKERDELETEALL, #SC_MARKNUM_FOLDERTAIL)
      SendEditorMessage(#SCI_MARKERDELETEALL, #SC_MARKNUM_FOLDERMIDTAIL)
      SendEditorMessage(#SCI_MARKERDELETEALL, #MARKER_FoldVLine)
      SendEditorMessage(#SCI_MARKERDELETEALL, #MARKER_FoldVCorner)
      SendEditorMessage(#SCI_MARKERDELETEALL, #MARKER_FoldTCorner)
      SendEditorMessage(#SCI_MARKERDELETEALL, #MARKER_ProcedureStart)
      SendEditorMessage(#SCI_MARKERDELETEALL, #MARKER_ProcedureBack)
      For i = #MARKER_FirstIssue To #MARKER_LastIssue
        SendEditorMessage(#SCI_MARKERDELETEALL, i)
      Next i
      
      ; clear indicators
      SendEditorMessage(#SCI_SETINDICATORCURRENT, #INDICATOR_KeywordMatch)
      SendEditorMessage(#SCI_INDICATORCLEARRANGE, 0, SendEditorMessage(#SCI_GETTEXTLENGTH))
      SendEditorMessage(#SCI_SETINDICATORCURRENT, #INDICATOR_KeywordMismatch)
      SendEditorMessage(#SCI_INDICATORCLEARRANGE, 0, SendEditorMessage(#SCI_GETTEXTLENGTH))
      SendEditorMessage(#SCI_SETINDICATORCURRENT, #INDICATOR_Issue)
      SendEditorMessage(#SCI_INDICATORCLEARRANGE, 0, SendEditorMessage(#SCI_GETTEXTLENGTH))
    
    EndIf
    
    SetBackgroundColor()
    UpdateHighlighting()
    UpdateProcedureList() ; update list for current source
    UpdateVariableViewer()
    UpdateMenuStates()
    SetDebuggerMenuStates()
    
  EndProcedure

	; [ZC-SpeedSavePoint] added 23/11/2026 - #True while the colouring puts the "modified" state back (SetSourceModified()).
	; That sets Scintilla's save point again, which sends SCN_SAVEPOINTREACHED although nothing was saved and the text
	; is the same: the minimap and change bars then skip re-reading the whole file (about 240 ms on a 4700 line file,
	; on every scroll into lines not yet coloured).
	Global gbZCRestoringSave.b = #False
	Global gbZCProfColouring.b = #False		; [ZC-ScrollProf] added 23/11/2026 - #True inside SCN_STYLENEEDED (its case corrections are logged as such)

  Procedure UpdateHighlighting()   ; highlight everything after a prefs update
    Protected FoldingInfo$, count, i, anchorPos, currentPos, InBufferLength, *InBuffer, Modified
    
    If EnableColoring Or EnableCaseCorrection
      
      If *ActiveSource\IsCode
        
        ; Seems to be a scintilla bug: when we update the highlighting (for example set EnableASM mode)
        ; and the update modifies the text content (for example case-sensitivity) inside
        ; a folded procedure, we get a mixup and a crash (at a later point)
        ; I think this is a scintilla issue.
        ;
        ; So we unfold all foldpoints, do the update, fold again
        ;
        
        ; store and undo folding info
        FoldingInfo$ = CreateFoldingInformation()
        
        count = GetLinesCount(*ActiveSource)
        For i = 0 To count-1
          If IsFoldPoint(i)
            SetFoldState(i, 1)
          EndIf
        Next i
        
        anchorPos = SendEditorMessage(#SCI_GETANCHOR, 0, 0) ; save & restore the cursor pos
        currentPos = SendEditorMessage(#SCI_GETCURRENTPOS, 0, 0)
        
        InBufferLength = SendEditorMessage(#SCI_GETTEXTLENGTH, 0, 0)
        
        *InBuffer = AllocateMemory(InBufferLength+1)
        
        *HighlightBuffer = *InBuffer
        HighlightOffset = 0
        HighlightGadget = *ActiveSource\EditorGadget
        
        SendEditorMessage(#SCI_GETTEXT, InBufferLength, *InBuffer)
        
        SendEditorMessage(#SCI_SETUNDOCOLLECTION, #False, 0)
        
        If EnableColoring
          SendEditorMessage(#SCI_STARTSTYLING, 0, $FFFFFF) ; also overwrites the brace highlights
        EndIf
        
        ; now call the highlighting engine
        ;
        Modified = GetSourceModified()  ; because the case correction changes the modified state!
		ZC_HLPassStart(InBufferLength)	; [ZC-SpeedColour] added
        HighlightingEngine(*InBuffer, InBufferLength, SendEditorMessage(#SCI_GETCURRENTPOS, 0, 0), @HighlightCallback(), 1)
		gbZCRestoringSave = #True		; [ZC-SpeedSavePoint] added - not a real save
        SetSourceModified(Modified)
		gbZCRestoringSave = #False		; [ZC-SpeedSavePoint] added
        
        FreeMemory(*InBuffer)
        
        SendEditorMessage(#SCI_SETUNDOCOLLECTION, #True, 0)
        
        SendEditorMessage(#SCI_SETANCHOR, anchorPos, 0)
        SendEditorMessage(#SCI_SETCURRENTPOS, currentPos, 0)
        
        ApplyFoldingInformation(FoldingInfo$)
        
      ElseIf EnableColoring
        
        ; non-pb files
        InBufferLength = SendEditorMessage(#SCI_GETTEXTLENGTH, 0, 0)
        SendEditorMessage(#SCI_STARTSTYLING, 0, $FFFFFF) ; also overwrites the brace highlights
        SendEditorMessage(#SCI_SETSTYLING, InBufferLength, *NormalTextColor)
        
      EndIf
      
    EndIf
    
  EndProcedure
  
  
  ; Updates the folding states only, starting at the given line until at least
  ; lastline. The update will go further as long as the folding level changes,
  ; but it will stop at lastline when no changes are made.
  ; (this way it is faster while still doing a correct update)
  ;
  ; Also updates procedure background and issue markers in the
  ; indicated line range
  ;
  Procedure UpdateFolding(*Source.SourceFile, firstline, lastline)
    Protected Gadget, *Array.ParsedLines, highestline, FoldLevel, InsideMacro, InsideProcedure
    Protected InsideInlineASM, ProcedureFound, InlineASMFound, i, *Item.SourceItem, NeedRefresh
    Protected line, CurrentLineLevel, FoldFlag, MarkProcedure, MarkInlineASM, IssueMarker
    Protected IssuePriority, Markers, parentline
    
    If *Source\IsCode = 0
      ProcedureReturn
    EndIf
    
    Gadget             = *Source\EditorGadget
    *Array.ParsedLines = *Source\Parser\SourceItemArray
    
    highestline = ScintillaSendMessage(Gadget, #SCI_GETLINECOUNT) - 1
    If *Source\Parser\SourceItemCount < highestline+1
      highestline = *Source\Parser\SourceItemCount - 1
    EndIf
    
    If firstline < 0 ; could happen when re-highlighting the first line
      firstline = 0
    EndIf
    
    If lastline < 0 Or lastline > highestline
      lastline = highestline
    EndIf
    
    If EnableFolding And *Array
      
      If firstline = 0
        FoldLevel = #SC_FOLDLEVELBASE
      Else
        FoldLevel = ScintillaSendMessage(Gadget, #SCI_GETFOLDLEVEL, firstline, 0) & (~#SC_FOLDLEVELHEADERFLAG)
      EndIf
      
      ; We need to find out whether line is inside a macro for proper handling
      ; of the foldpoints from here on
      ; We also need to know if we are inside a procedure for the
      ; adding the "Procedure Background color" markers
      ;
      If firstline = 0
        InsideMacro     = 0
        InsideProcedure = 0
        InsideInlineASM = 0
      Else
        InsideMacro     = 0
        InsideProcedure = 0
        ProcedureFound  = 0 ; once we found that we are inside a procedure, there may be no more checks or it gets overwritten
        InsideInlineASM = 0
        InlineASMFound  = 0
        
        ; Note: In each line, we search left to right (because of the linkedlist),
        ;   but we look at the lines backwards. So to know if there is a Procedure/Macro
        ;   we count the open/close when we find a line with more "open" than "close",
        ;   we are inside it.
        ;
        For i = firstline-1 To 0 Step -1
          *Item.SourceItem = *Array\Line[i]\First
          While *Item
            Select *Item\Type
              Case #ITEM_Macro       : InsideMacro + 1
              Case #ITEM_MacroEnd    : InsideMacro - 1
              Case #ITEM_Procedure   : If ProcedureFound = 0: InsideProcedure + 1: EndIf
              Case #ITEM_ProcedureEnd: If ProcedureFound = 0: InsideProcedure - 1: EndIf
              
              Case #ITEM_InlineASM   : If InlineASMFound = 0: InsideInlineASM + 1: EndIf
              Case #ITEM_InlineASMEnd: If InlineASMFound = 0: InsideInlineASM - 1: EndIf
            EndSelect
            *Item = *Item\Next
          Wend
          
          If InsideMacro > 0 ; more 'Macro' on the line than 'EndMacro
            InsideMacro     = 1
            InsideProcedure = 0 ; inside a macro we ignore this
            Break
          Else
            If ProcedureFound = 0 And InsideProcedure > 0 ; more 'Procedure' than 'EndProcedure'
              InsideProcedure = 1
              ProcedureFound  = 1 ; do not abort here as we must check for a macro as well
            EndIf
            
            If InlineASMFound = 0 And InsideInlineASM > 0 ; more 'EnableJS' than 'EndEnableJS'
              InsideInlineASM = 1
              InlineASMFound  = 1 ; do not abort here as we must check for a macro as well
            EndIf
          EndIf
        Next i
      EndIf
      
      NeedRefresh = 0
      
      For line = firstline To highestline
        *Item.SourceItem = *Array\Line[line]\First
        
        CurrentLineLevel = FoldLevel
        FoldFlag         = 0
        MarkProcedure    = InsideProcedure
        MarkInlineASM    = InsideInlineASM
        IssueMarker      = -1
        IssuePriority    = 5
        
        While *Item
          If InsideMacro = 0
            Select *Item\Type
              Case #ITEM_FoldStart
                FoldFlag = #SC_FOLDLEVELHEADERFLAG
                FoldLevel + 1
              
              Case #ITEM_FoldEnd
                FoldLevel - 1
                If FoldLevel < #SC_FOLDLEVELBASE
                  FoldLevel = #SC_FOLDLEVELBASE
                EndIf
              
              Case #ITEM_Procedure
                InsideProcedure = 1
                MarkProcedure   = 1
              
              Case #ITEM_ProcedureEnd
                InsideProcedure = 0
                ; even when the procedure ends here, still mark the line
                
              Case #ITEM_InlineASM
                InsideInlineASM = 1
              
              Case #ITEM_InlineASMEnd
                InsideInlineASM = 0 
                MarkInlineASM   = 0 ; Don't mark the DisableJS line so it gets properly formatted
            EndSelect
          EndIf
          
          If *Item\Type = #ITEM_Macro
            InsideMacro = 1
            
          ElseIf *Item\Type = #ITEM_MacroEnd
            InsideMacro = 0
            
            ; Special fix when "EndMacro" is a folding keyword. As the #ITEM_FoldEnd
            ; comes before the EndMacro, it is ignored. So use the EndMacro as the
            ; trigger in this case then.
            ;
            If IsMacroFolding
              FoldLevel - 1
              If FoldLevel < #SC_FOLDLEVELBASE
                FoldLevel = #SC_FOLDLEVELBASE
              EndIf
            EndIf
            
          ElseIf *Item\Type = #ITEM_Issue And SelectElement(Issues(), *Item\Issue)
            If Issues()\Marker <> -1
              If IssueMarker = -1 Or Issues()\Priority < IssuePriority
                ; if multiple markers, the first or the one with higher priority wins
                IssueMarker   = Issues()\Marker
                IssuePriority = Issues()\Priority
              EndIf
            EndIf
            
          EndIf
          
          *Item = *Item\Next
        Wend
        
        ; the fold level changes only affect the following lines, not the current one
        ScintillaSendMessage(Gadget, #SCI_SETFOLDLEVEL, line, CurrentLineLevel|FoldFlag)
        
        ; to update our own folding markers, which have a lower priority than the default ones,
        ; which puts them below all other markers
        Markers = ScintillaSendMessage(Gadget, #SCI_MARKERGET, line, 0)
        
        ; Issue markers
        For i = #MARKER_FirstIssue To #MARKER_LastIssue
          If i = IssueMarker
            If Markers & (1<<i) = 0
              ScintillaSendMessage(Gadget, #SCI_MARKERADD, line, i)
              NeedRefresh = 1
            EndIf
          ElseIf Markers & (1<<i)
            ScintillaSendMessage(Gadget, #SCI_MARKERDELETE, line, i)
            NeedRefresh = 1
          EndIf
        Next i
        
        ; Procedure background marker
        If MarkProcedureBackground And MarkProcedure
          If Markers & (1<<#MARKER_ProcedureBack) = 0
            ScintillaSendMessage(Gadget, #SCI_MARKERADD, line, #MARKER_ProcedureBack)
            NeedRefresh = 1
          EndIf
        ElseIf Markers & (1<<#MARKER_ProcedureBack)
          ScintillaSendMessage(Gadget, #SCI_MARKERDELETE, line, #MARKER_ProcedureBack)
          NeedRefresh = 1
        EndIf
        
        ; EnableJS / EnableC / EnableASM marker
        If MarkInlineASM
          If Markers & (1 << #MARKER_InlineASM) = 0
            ScintillaSendMessage(Gadget, #SCI_MARKERADD, line, #MARKER_InlineASM)
            NeedRefresh = 1
          EndIf
        ElseIf Markers & (1 << #MARKER_InlineASM)
          ScintillaSendMessage(Gadget, #SCI_MARKERDELETE, line, #MARKER_InlineASM)
          NeedRefresh = 1
        EndIf
        
        ; Note: the 'Header' marker has the level of its previous state (ie: 'Procedure a()' line will have level 0)
        ;
        If FoldFlag = 0
          
          If CurrentLineLevel = #SC_FOLDLEVELBASE
            
            ; Here we add or remove the marker only when necessary, which save a lot of time on nearly identical file
            ;
            If Markers & (1 << #MARKER_FoldVLine)   : ScintillaSendMessage(Gadget, #SCI_MARKERDELETE, line, #MARKER_FoldVLine)   : EndIf
            If Markers & (1 << #MARKER_FoldVCorner) : ScintillaSendMessage(Gadget, #SCI_MARKERDELETE, line, #MARKER_FoldVCorner) : EndIf
            If Markers & (1 << #MARKER_FoldTCorner) : ScintillaSendMessage(Gadget, #SCI_MARKERDELETE, line, #MARKER_FoldTCorner) : EndIf
            
          ElseIf FoldLevel < CurrentLineLevel
            
            If FoldLevel = #SC_FOLDLEVELBASE
              
              
              If Markers & (1 << #MARKER_FoldVLine)       : ScintillaSendMessage(Gadget, #SCI_MARKERDELETE, line, #MARKER_FoldVLine)   : EndIf
              If Markers & (1 << #MARKER_FoldVCorner) = 0 : ScintillaSendMessage(Gadget, #SCI_MARKERADD,    line, #MARKER_FoldVCorner) : EndIf
              If Markers & (1 << #MARKER_FoldTCorner)     : ScintillaSendMessage(Gadget, #SCI_MARKERDELETE, line, #MARKER_FoldTCorner) : EndIf
              
            Else
              
              If Markers & (1 << #MARKER_FoldVLine)       : ScintillaSendMessage(Gadget, #SCI_MARKERDELETE, line, #MARKER_FoldVLine)   : EndIf
              If Markers & (1 << #MARKER_FoldVCorner)     : ScintillaSendMessage(Gadget, #SCI_MARKERDELETE, line, #MARKER_FoldVCorner) : EndIf
              If Markers & (1 << #MARKER_FoldTCorner) = 0 : ScintillaSendMessage(Gadget, #SCI_MARKERADD,    line, #MARKER_FoldTCorner) : EndIf
              
            EndIf
            
          ElseIf FoldLevel = CurrentLineLevel
            
            If Markers & (1 << #MARKER_FoldVLine) = 0 : ScintillaSendMessage(Gadget, #SCI_MARKERADD,    line, #MARKER_FoldVLine)   : EndIf
            If Markers & (1 << #MARKER_FoldVCorner)   : ScintillaSendMessage(Gadget, #SCI_MARKERDELETE, line, #MARKER_FoldVCorner) : EndIf
            If Markers & (1 << #MARKER_FoldTCorner)   : ScintillaSendMessage(Gadget, #SCI_MARKERDELETE, line, #MARKER_FoldTCorner) : EndIf
            
          Else ; No need to test, it's the last case: LastFoldLevel > FoldLevel
            
            If Markers & (1 << #MARKER_FoldVLine) = 0 : ScintillaSendMessage(Gadget, #SCI_MARKERADD,    line, #MARKER_FoldVLine)   : EndIf
            If Markers & (1 << #MARKER_FoldVCorner)   : ScintillaSendMessage(Gadget, #SCI_MARKERDELETE, line, #MARKER_FoldVCorner) : EndIf
            If Markers & (1 << #MARKER_FoldTCorner)   : ScintillaSendMessage(Gadget, #SCI_MARKERDELETE, line, #MARKER_FoldTCorner) : EndIf
            
          EndIf
          
        Else
          
          ; Here the mask doesn't work, so don't use it and make sure all the markers are removed
          ;
          If CurrentLineLevel = FoldLevel And CurrentLineLevel > #SC_FOLDLEVELBASE
            ; Special case: Fold start mark with no content inside of another fold. Add a normal | line
            ScintillaSendMessage(Gadget, #SCI_MARKERADD, line, #MARKER_FoldVLine)
          Else
            ScintillaSendMessage(Gadget, #SCI_MARKERDELETE, line, #MARKER_FoldVLine)
          EndIf
          ScintillaSendMessage(Gadget, #SCI_MARKERDELETE, line, #MARKER_FoldVCorner)
          ScintillaSendMessage(Gadget, #SCI_MARKERDELETE, line, #MARKER_FoldTCorner)
          
        EndIf
        
        ; When removing a fold mark of a folded line, all sublines are no longer viewable.
        ; To prevent this on folding updates, this command checks the folding structure
        ; and shows such lines.
        ;
        ; only check if the line is currently hidden
        If ScintillaSendMessage(Gadget, #SCI_GETLINEVISIBLE, line, 0) = 0
          ; If there is no parent, we must show the line
          ; If the parent is visible and unfolded, we must show it as well
          ;
          parentline = ScintillaSendMessage(Gadget, #SCI_GETFOLDPARENT, line, 0)
          If parentline = -1 Or (ScintillaSendMessage(Gadget, #SCI_GETLINEVISIBLE, parentline, 0) And ScintillaSendMessage(Gadget, #SCI_GETFOLDEXPANDED, parentline, 0))
            ScintillaSendMessage(Gadget, #SCI_SHOWLINES, line, line)
          EndIf
        EndIf
        
        ; If we passed the 'lastline', and the folding level does not change anymore,
        ; we can stop the update as the following lines should not change anymore as well
        ; this gains a lot of speed on large sources
        ;
        ; Note that we have to check the level of the next line as 'FoldLevel' always affects the following line!
        ; Note: just checking until we reach the base level is not enough, as there may be further change required
        If line > lastline+1 And ScintillaSendMessage(Gadget, #SCI_GETFOLDLEVEL, line+1, 0) & (~#SC_FOLDLEVELHEADERFLAG) = FoldLevel
          Break
        EndIf
        
      Next line
      
      ; there seems to be a refresh bug here sometimes, so force it
      If NeedRefresh
        RedrawGadget(Gadget)
      EndIf
      
    EndIf
    
    
  EndProcedure
  
  
  Procedure StreamTextIn(*Buffer, Length)
    NoUserChange = 1
    SendEditorMessage(#SCI_SETUNDOCOLLECTION, #False, 0) ; the undo buffer would keep a whole copy of the loaded text
    SendEditorMessage(#SCI_CLEARALL, 0, 0) ; should completely erase the old document and create a new one
    SendEditorMessage(#SCI_SETTEXT, 0, *Buffer)
    SendEditorMessage(#SCI_SETUNDOCOLLECTION, #True, 0)
    SendEditorMessage(#SCI_EMPTYUNDOBUFFER, 0, 0) ; so this loading cannot be undone
	
	CompilerIf #ZC_ChangeBars	; [ZC-ChangeBars] added - the change bars count from the loaded text (the undo buffer is empty now)
		ZC_ChangeBars_Reset()
	CompilerEndIf
	
    NoUserChange = 0
  EndProcedure
  
  Procedure StreamTextOut(*Buffer, Length)  ; length is always equal to the full source size
    NoUserChange = 1
    SendEditorMessage(#SCI_GETTEXT, Length+1, *Buffer) ; #SCI_GETTEXT returns length-1 bytes... very inconsistent of scintilla
    NoUserChange = 0
  EndProcedure
  
  Procedure GetSourceLength()
    ProcedureReturn SendEditorMessage(#SCI_GETLENGTH, 0, 0)
  EndProcedure
  
  
  Procedure RefreshEditorGadget()
  EndProcedure
  
  
  Procedure ChangeActiveLine(Line, TopOffset, bSaved.b = #False)  ; Line is 1 based [ZC-JumpTop] bSaved: put back a saved scroll place (a line of the window, as before)
                                               ; *ActiveSource\CurrentLineOld = 0 ; do not scan procedurelist again!
    SendEditorMessage(#SCI_LINESCROLL, -99999, -99999)
    SendEditorMessage(#SCI_ENSUREVISIBLE, Line-1, 0) ; Ensure the block is unfolded, if it was folded. Needs to be before #SCI_GOTOLINE (https://www.purebasic.fr/english/viewtopic.php?f=4&t=44871)

    ; [ZC-JumpTop] changed 10/12/2026 - the place in the window: the note lines, folds and wrapped lines above it counted
    ; (was only Line+TopOffset: with notes above it, the line came in at the bottom)
    If bSaved
      SendEditorMessage(#SCI_LINESCROLL, 0, Line+TopOffset)
    Else
      SendEditorMessage(#SCI_LINESCROLL, 0, SendEditorMessage(#SCI_VISIBLEFROMDOCLINE, Line-1, 0) + 1 + TopOffset)
    EndIf

    SendEditorMessage(#SCI_GOTOLINE, Line-1, 0)
    SetActiveGadget(*ActiveSource\EditorGadget)
    SendEditorMessage(#SCI_GRABFOCUS, 0, 0)
  EndProcedure
  
  
  Procedure SetBackgroundColor(Gadget = -1)
    Protected Color, i
    
    If Gadget = -1
      Gadget = *ActiveSource\EditorGadget
    EndIf
    
    If EnableColoring
      If ScintillaSendMessage(Gadget, #SCI_GETREADONLY, 0, 0)
        Color = Colors(#COLOR_DisabledBack)\DisplayValue
        If Colors(#COLOR_DisabledBack)\DisplayValue <> Colors(#COLOR_GlobalBackground)\DisplayValue
          ScintillaSendMessage(Gadget, #SCI_MARKERDEFINE, #MARKER_ProcedureBack, #SC_MARK_EMPTY) ; disable special procedure background color
        EndIf
        
      ElseIf Gadget <> *ActiveSource\EditorGadget Or *ActiveSource\IsCode
        Color = Colors(#COLOR_GlobalBackground)\DisplayValue
        
        If Colors(#COLOR_ProcedureBack)\Enabled <> 0 Or Colors(#COLOR_ProcedureBack)\DisplayValue <> Colors(#COLOR_GlobalBackground)\DisplayValue
          ScintillaSendMessage(Gadget, #SCI_MARKERDEFINE, #MARKER_ProcedureBack, #SC_MARK_BACKGROUND)
        EndIf
        
      Else
        Color = Colors(#COLOR_PlainBackground)\DisplayValue
        
      EndIf
    Else
      Color = $FFFFFF
    EndIf
    
    ; Apply the change to all styles, for the background change to disabled mode
    ; (which does not setup all coloring again!)
    ;
    ScintillaSendMessage(Gadget, #SCI_STYLESETBACK, #STYLE_DEFAULT, Color)
    For i = 1 To 16
      ScintillaSendMessage(Gadget, #SCI_STYLESETBACK, i, Color)
    Next i
    
  EndProcedure
  
  Procedure SetLineNumberColor()
  EndProcedure
  
  Procedure RemoveAllColoring()
    
    SendEditorMessage(#SCI_STYLECLEARALL, 0, 0)
    
  EndProcedure
  
  
  Procedure SetSourceModified(Modified)
    If *ActiveSource ; Fix a weird crash on OS X
      If Modified
        *ActiveSource\ScintillaModified = 1
      Else
        *ActiveSource\ScintillaModified = 0
        SendEditorMessage(#SCI_SETSAVEPOINT, 0, 0)
      EndIf
    EndIf
  EndProcedure
  
  
  Procedure GetSourceModified(*Source.SourceFile = 0) ; sometimes called when ActiveSource=0 on linux !?
    If *Source = 0
      *Source = *ActiveSource
    EndIf
    
    ; if the file was deleted on disk while open in the IDE, report it as edited as well
    If *Source And (*Source\ScintillaModified Or ScintillaSendMessage(*Source\EditorGadget, #SCI_GETMODIFY, 0, 0))
      ProcedureReturn 1
    Else
      ProcedureReturn 0
    EndIf
  EndProcedure
  
  Procedure GetFirstVisibleLine()
    ProcedureReturn SendEditorMessage(#SCI_GETFIRSTVISIBLELINE, 0, 0)
  EndProcedure
  
  Procedure GetLinesCount(*Source.SourceFile)
    ProcedureReturn ScintillaSendMessage(*Source\EditorGadget, #SCI_GETLINECOUNT, 0, 0)
  EndProcedure
  
  Procedure GetCursorPosition()
    Protected Position, LineStart
    
    Position = SendEditorMessage(#SCI_GETCURRENTPOS, 0, 0)
    *ActiveSource\CurrentLine = SendEditorMessage(#SCI_LINEFROMPOSITION, Position, 0) + 1
    
    LineStart = SendEditorMessage(#SCI_POSITIONFROMLINE, *ActiveSource\CurrentLine-1, 0)
    *ActiveSource\CurrentColumnBytes = Position - LineStart + 1
    *ActiveSource\CurrentColumnChars = CountCharacters(*ActiveSource\EditorGadget, LineStart, Position) + 1
    *ActiveSource\CurrentColumnDisplay = SendEditorMessage(#SCI_GETCOLUMN, Position, 0) + 1
  EndProcedure
  
  
  Procedure GetSelection(*LineStart.INTEGER, *RowStart.INTEGER, *LineEnd.INTEGER, *RowEnd.INTEGER)
    Protected StartPosition, EndPosition, LineStart, LineEnd, RowStart, RowEnd
    
    StartPosition = SendEditorMessage(#SCI_GETSELECTIONSTART, 0, 0)
    EndPosition   = SendEditorMessage(#SCI_GETSELECTIONEND, 0, 0)
    
    LineStart = SendEditorMessage(#SCI_LINEFROMPOSITION, StartPosition, 0)
    LineEnd   = SendEditorMessage(#SCI_LINEFROMPOSITION, EndPosition, 0)
    RowStart  = SendEditorMessage(#SCI_COUNTCODEUNITS, SendEditorMessage(#SCI_POSITIONFROMLINE, LineStart, 0), StartPosition) ; UTF-16 code units, so characters outside the BMP (like emojis) count as 2 PB chars
    RowEnd    = SendEditorMessage(#SCI_COUNTCODEUNITS, SendEditorMessage(#SCI_POSITIONFROMLINE, LineEnd, 0), EndPosition)
    
    If *LineStart: *LineStart\i = LineStart + 1: EndIf
    If *RowStart : *Rowstart\i  = RowStart  + 1: EndIf
    If *LineEnd  : *LineEnd\i   = LineEnd   + 1: EndIf
    If *RowEnd   : *RowEnd\i    = RowEnd    + 1: EndIf
    
  EndProcedure
  
  
  Procedure SetSelection(LineStart, RowStart, LineEnd, RowEnd)
    Protected StartPosition, EndPosition
    
    FlushEvents() ; some event causes this to not work! (dirty hack)
    
    StartPosition = SendEditorMessage(#SCI_POSITIONRELATIVE, SendEditorMessage(#SCI_POSITIONFROMLINE, LineStart-1, 0), RowStart - 1)
    
    If LineEnd = -1
      LineEnd = SendEditorMessage(#SCI_GETLINECOUNT, 0, 0)
    EndIf
    LineEnd-1
    
    EndPosition = SendEditorMessage(#SCI_POSITIONFROMLINE, LineEnd, 0)
    
    If RowEnd = -1
      If LineEnd = SendEditorMessage(#SCI_GETLINECOUNT, 0, 0) - 1  ; the last line has no newline
        EndPosition = SendEditorMessage(#SCI_GETLENGTH, 0, 0)
      Else
        EndPosition + SendEditorMessage(#SCI_LINELENGTH, LineEnd, 0) - 1
      EndIf
    Else
      EndPosition = SendEditorMessage(#SCI_POSITIONRELATIVE, EndPosition, RowEnd - 1)
    EndIf
    
    SendEditorMessage(#SCI_SETSEL, StartPosition, EndPosition)
    
    UpdateCursorPosition()
  EndProcedure
  
  
  Procedure.s GetLine(Index, *Source.SourceFile = 0)
    Protected range.TextRange, length, Line$
    
    If *Source = 0
      *Source = *ActiveSource
    EndIf
    
    range.TextRange\chrg\cpMin = ScintillaSendMessage(*Source\EditorGadget, #SCI_POSITIONFROMLINE, Index, 0)
    range\chrg\cpMax           = ScintillaSendMessage(*Source\EditorGadget, #SCI_GETLINEENDPOSITION, Index, 0)
    
    If range\chrg\cpMax > range\chrg\cpMin
      range\lpstrText = AllocateMemory(range\chrg\cpMax-range\chrg\cpMin+1)
      
      If range\lpstrText
        length = ScintillaSendMessage(*Source\EditorGadget, #SCI_GETTEXTRANGE, 0, @range)
        
        If *Source\Parser\Encoding = 1
          Line$ = PeekS(range\lpstrText, length, #PB_UTF8|#PB_ByteLength)
        Else
          Line$ = PeekS(range\lpstrText, length, #PB_Ascii)
        EndIf
        
        FreeMemory(range\lpstrText)
      EndIf
    EndIf
    
    ProcedureReturn Line$
  EndProcedure
  
  ; return true if Index line ends with a continuation
  Procedure HasLineContinuation(Index, *Source.SourceFile = 0)
    Protected Line$
    
    If (*Source And *Source\IsCode = 0) Or (*Source = 0 And *ActiveSource\IsCode = 0)
      ProcedureReturn #False ; non-pb file
    EndIf
    Line$ = GetLine(Index, *Source)
    ProcedureReturn IsContinuedLineStart(Line$)
  EndProcedure
  
  ; Get line with index, including any continued lines before or after
  ; *Offset\i will be filled with the char of set of the requested line in the returned string
  ; (will be > 0 if the requested line is a continuation of the line before it)
  ;
  ; Note: To return the exact multiline content (including the correct newline chars) from
  ;   the source, don't just call GetLine() and append the lines, but calculate the position
  ;   of the first and last line and get it as one buffer
  ;
  Procedure.s GetContinuationLine(Index, *Offset.INTEGER = 0, *Source.SourceFile = 0)
    Protected FirstLine, LineCount, LastLine, range.TextRange, length, Line$
    
    If *Source = 0
      *Source = *ActiveSource
    EndIf
    
    ; non-pb files have no continuations
    If *Source\IsCode = 0
      If *Offset: *Offset\i = 0: EndIf
      ProcedureReturn GetLine(Index, *Source)
    EndIf
    
    ; add any preceding lines
    FirstLine = Index
    While FirstLine > 0 And HasLineContinuation(FirstLine-1, *Source)
      FirstLine - 1
    Wend
    
    ; add any following lines
    LineCount = ScintillaSendMessage(*Source\EditorGadget, #SCI_GETLINECOUNT, 0, 0)
    LastLine = Index
    While LastLine < LineCount-1 And HasLineContinuation(LastLine, *Source)
      LastLine + 1
    Wend
    
    ; get the content
    range.TextRange\chrg\cpMin = ScintillaSendMessage(*Source\EditorGadget, #SCI_POSITIONFROMLINE, FirstLine, 0)
    range\chrg\cpMax           = ScintillaSendMessage(*Source\EditorGadget, #SCI_GETLINEENDPOSITION, LastLine, 0)
    
    If range\chrg\cpMax > range\chrg\cpMin
      range\lpstrText = AllocateMemory(range\chrg\cpMax-range\chrg\cpMin+1)
      
      If range\lpstrText
        length = ScintillaSendMessage(*Source\EditorGadget, #SCI_GETTEXTRANGE, 0, @range)
        
        If *Source\Parser\Encoding = 1
          Line$ = PeekS(range\lpstrText, length, #PB_UTF8)
        Else
          Line$ = PeekS(range\lpstrText, length, #PB_Ascii)
        EndIf
        
        FreeMemory(range\lpstrText)
      EndIf
    EndIf
    
    ; fill start offset (if requested)
    If *Offset
      *Offset\i = CountCharacters(*Source\EditorGadget, range\chrg\cpMin, ScintillaSendMessage(*Source\EditorGadget, #SCI_POSITIONFROMLINE, Index, 0))
    EndIf
    
    ;  Debug "[GetContinuationLine] " + Line$
    ;  Debug "[GetContinuationLine] " + Str(*Offset\i)
    
    ProcedureReturn Line$
  EndProcedure
  
  Procedure SetLine(Index, NewLine$)
    Protected *NewLine
    
    SendEditorMessage(#SCI_SETTARGETSTART, SendEditorMessage(#SCI_POSITIONFROMLINE, Index, 0), 0)
    SendEditorMessage(#SCI_SETTARGETEND, SendEditorMessage(#SCI_GETLINEENDPOSITION, Index, 0), 0)
    
    If *ActiveSource\Parser\Encoding = 1 ; ugly hack.. to be changed for unicode compatibility
      *NewLine = UTF8(NewLine$)
    Else
      *NewLine = Ascii(NewLine$)
    EndIf
    
    SendEditorMessage(#SCI_REPLACETARGET, -1, *NewLine)
    
    FreeMemory(*NewLine)
  EndProcedure
  
  ; Removes the spaces and tabs at the end of every line (the 'Remove trailing whitespace' option on save).
  ; The whitespace before the caret (and the anchor) is kept: it is typically the indentation that was just
  ; added on a new line, or a space just typed, and removing it would move the caret.
  ; Returns #True if the source was changed.
  ;
  Procedure RemoveTrailingWhitespace()
    Protected LineCount, Line, LineStart, LineEnd, TrimStart, Character, Current, Anchor, Changed
    
    LineCount = SendEditorMessage(#SCI_GETLINECOUNT, 0, 0)
    Current   = SendEditorMessage(#SCI_GETCURRENTPOS, 0, 0)
    Anchor    = SendEditorMessage(#SCI_GETANCHOR, 0, 0)
    
    ; Work backwards so later deletions do not invalidate earlier positions (nor the caret position)
    For Line = LineCount - 1 To 0 Step -1
      LineStart = SendEditorMessage(#SCI_POSITIONFROMLINE, Line, 0)
      LineEnd   = SendEditorMessage(#SCI_GETLINEENDPOSITION, Line, 0)
      TrimStart = LineEnd
      
      While TrimStart > LineStart
        Character = SendEditorMessage(#SCI_GETCHARAT, TrimStart - 1, 0)
        If Character = ' ' Or Character = 9
          TrimStart - 1
        Else
          Break
        EndIf
      Wend
      
      If Current > TrimStart And Current <= LineEnd
        TrimStart = Current
      EndIf
      If Anchor > TrimStart And Anchor <= LineEnd
        TrimStart = Anchor
      EndIf
      
      If TrimStart < LineEnd
        SendEditorMessage(#SCI_DELETERANGE, TrimStart, LineEnd - TrimStart)
        Changed = #True
      EndIf
    Next Line
    
    ProcedureReturn Changed
  EndProcedure
  
  ; Removes the newlines at the end of the source, then adds a single one if the source is not empty
  ; (the 'Normalize end of source file' option on save). Returns #True if the source was changed.
  ;
  Procedure NormalizeSourceFileEnd()
    Protected SourceLength, TrimStart, Character, *NewLine
    
    SourceLength = SendEditorMessage(#SCI_GETLENGTH, 0, 0)
    TrimStart    = SourceLength
    
    While TrimStart > 0
      Character = SendEditorMessage(#SCI_GETCHARAT, TrimStart - 1, 0)
      If Character = 10 Or Character = 13
        TrimStart - 1
      Else
        Break
      EndIf
    Wend
    
    ; Already a single newline at the end: nothing to do
    If TrimStart > 0 And SourceLength - TrimStart = #NewLineLength
      CompilerIf #NewLineLength = 1
        If SendEditorMessage(#SCI_GETCHARAT, TrimStart, 0) = 10
          ProcedureReturn #False
        EndIf
      CompilerElse
        If SendEditorMessage(#SCI_GETCHARAT, TrimStart, 0) = 13 And SendEditorMessage(#SCI_GETCHARAT, TrimStart + 1, 0) = 10
          ProcedureReturn #False
        EndIf
      CompilerEndIf
    EndIf
    
    If TrimStart = SourceLength And TrimStart = 0
      ProcedureReturn #False ; empty source
    EndIf
    
    If TrimStart < SourceLength
      SendEditorMessage(#SCI_DELETERANGE, TrimStart, SourceLength - TrimStart)
    EndIf
    
    If TrimStart > 0
      ; The save pipeline converts this native newline back to the source's selected format
      *NewLine = Ascii(#NewLine)
      SendEditorMessage(#SCI_APPENDTEXT, #NewLineLength, *NewLine)
      FreeMemory(*NewLine)
    EndIf
    
    ProcedureReturn #True
  EndProcedure
  
  Procedure BuildIndentVT()
    Protected i, old, new
    
    SortStructuredArray(IndentKeywords(), #PB_Sort_NoCase|#PB_Sort_Ascending, OffsetOf(IndentEntry\Keyword$), #PB_String, 0, NbIndentKeywords-1)
    For i = 0 To #MaxSizeHT
      IndentKeywordVT(i) = -1
    Next i
    
    old = 0
    For i = 0 To NbIndentKeywords-1
      ; update length field
      IndentKeywords(i)\Length = Len(IndentKeywords(i)\Keyword$)
      
      new = Asc(UCase(Left(IndentKeywords(i)\Keyword$, 1)))
      If new <> old
        IndentKeywordVT(new) = i
        old = new
      EndIf
    Next i
    
    ; Set the index for the small letters to the same as the ucase one,
    ; as our sort is case insensitive (so we can save one ucase on the check later)
    ;
    For i = 'A' To 'Z'
      IndentKeywordVT(i-'A'+'a') = IndentKeywordVT(i)
    Next i
    
  EndProcedure
  
  ; Cursor must point to a 0-terminated string!
  ; returns keyword index or -1
  ;
  Procedure IsIndentKeyword(*Cursor.Character)
    Protected c, r
    
    c = IndentKeywordVT(*Cursor\c)
    If c <> -1
      Repeat
        r = CompareMemoryString(*Cursor, @IndentKeywords(c)\Keyword$, #PB_String_NoCaseAscii, IndentKeywords(c)\Length)
        If r = #PB_String_Equal And ValidCharacters(PeekC(*Cursor + IndentKeywords(c)\Length * #CharSize)) = 0
          ProcedureReturn c
        Else
          c + 1
        EndIf
      Until r = #PB_String_Lower Or c >= NbIndentKeywords
    EndIf
    
    ProcedureReturn -1
  EndProcedure
  
  ; *InsideStructure (optional): true if the line starts inside a Structure or Interface block. Fields and
  ;   methods named like a keyword (like 'For.l' or 'Next()') are ignored there. Updated for the next line.
  ;
  Procedure GetIndentBalance(*Cursor.Character, *Before.INTEGER, *After.INTEGER, *InsideStructure.INTEGER = 0)
    Protected c, Keyword$
    
    *Before\i = 0
    *After\i = 0
    
    ; First skip whitespace
    While *Cursor\c = ' ' Or *Cursor\c = 9
      *Cursor + SizeOf(Character)
    Wend
    
    ; Check for direct ASM/JS lines
    If *Cursor\c = '!'
      ProcedureReturn 0 ; ignore this line for indent purposes
    EndIf
    
    
    While *Cursor\c
      ; Keyword check first, so something like ";>>" could be an indent keyword
      ;
      c = IsIndentKeyword(*Cursor)
      
      If c <> -1 And *InsideStructure
        Keyword$ = IndentKeywords(c)\Keyword$
        If *InsideStructure\i And IsBasicKeyword(Keyword$) And (PeekC(*Cursor + IndentKeywords(c)\Length * SizeOf(Character)) = '.' Or IsStructureBlockKeyword(Keyword$, 0, 0) = #False)
          c = -1 ; a field or method, the word is skipped below
          
        ElseIf IsBasicKeyword(Keyword$) = #KEYWORD_Structure Or IsBasicKeyword(Keyword$) = #KEYWORD_Interface
          *InsideStructure\i = #True
          
        ElseIf IsBasicKeyword(Keyword$) = #KEYWORD_EndStructure Or IsBasicKeyword(Keyword$) = #KEYWORD_EndInterface
          *InsideStructure\i = #False
          
        EndIf
      EndIf
      
      If c = -1
        
        ; Skip things like strings, comments, constants
        Select *Cursor\c
            
          Case '"'
            Repeat
              *Cursor + SizeOf(Character)
            Until *Cursor\c = 0 Or *Cursor\c = '"'
            If *Cursor\c
              *Cursor + SizeOf(Character)
            EndIf
            
          Case '~'
            *Cursor + SizeOf(Character)
            If *Cursor\c = '"'
              *Cursor + SizeOf(Character)
              While *Cursor\c And *Cursor\c <> '"'
                If *Cursor\c = '\' And PeekC(*Cursor + SizeOf(Character)) <> 0
                  *Cursor + (2 * SizeOf(Character))
                Else
                  *Cursor + SizeOf(Character)
                EndIf
              Wend
            EndIf
            If *Cursor\c
              *Cursor + SizeOf(Character)
            EndIf
            
          Case 39 ; '
            Repeat
              *Cursor + SizeOf(Character)
            Until *Cursor\c = 0 Or *Cursor\c = 39
            If *Cursor\c
              *Cursor + SizeOf(Character)
            EndIf
            
          Case '#'
            *Cursor + SizeOf(Character)
            While ValidCharacters(*Cursor\c)
              *Cursor + SizeOf(Character)
            Wend
            
          Case '\', '*'
            ; don't detect structure member or variables starting with * as indent keywords!
            ; (do so while skipping whitespace between \ and the word)
            *Cursor + SizeOf(Character)
            While *Cursor\c = ' ' Or *Cursor\c = 9
              *Cursor + SizeOf(Character)
            Wend
            While ValidCharacters(*Cursor\c)
              *Cursor + SizeOf(Character)
            Wend
            
          Case ';'
            ; break the search
            Break
            
          Default
            ; skip the entire word, to not detect a word at the end of another
            If ValidCharacters(*Cursor\c)
              While ValidCharacters(*Cursor\c)
                *Cursor + SizeOf(Character)
              Wend
            Else
              *Cursor + SizeOf(Character)
            EndIf
            
        EndSelect
        
      Else
        
        *Before\i + IndentKeywords(c)\Before
        If *After\i And *Before\i  ; If this is not the first keyword on this line, any before 'indent' of this keyword cancels out a previous 'after'
          *After\i + *Before\i
          *Before\i = 0
        EndIf
        *After\i  + IndentKeywords(c)\After
        
        *Cursor   + IndentKeywords(c)\Length * SizeOf(Character)
        
      EndIf
    Wend
    
  EndProcedure
  
  Procedure.s GetIndentPrefix(Line$)
    Protected Length, *Cursor.Character
    
    Length = 0
    *Cursor.Character = @Line$
    
    While *Cursor\c = 9 Or *Cursor\c = ' '
      Length + 1
      *Cursor + SizeOf(Character)
    Wend
    
    ProcedureReturn Left(Line$, Length)
  EndProcedure
  
  ; From one or more previous lines that end in a continuation, calculate
  ; the proper indent prefix for the following line
  ;
  ; for a good value, look at the expression that ends in the continuation
  ; and get the first token from that expression.
  ;
  ; Note that the only line separation here is always a single chr(10) (unix style)
  ;
  ; Example:
  ; a$ = foo(a, (b +
  ;              1),
  ;          c)
  ;
  Procedure.s GetIndentContinuationPrefix(Previous$)
    Protected *Cursor.Character, *Start, Token, Braces, *ExpressionStart.PTR, *WordEnd
    Protected *WordStart.PTR, Word$, Keyword, *LineStart.PTR, Prefix$
    ; Use this for a simple "block mode" indentation
    If UseTabIndentForSplittedLines
      If RealTab
        ProcedureReturn GetIndentPrefix(Previous$) + #TAB$
      Else
        ProcedureReturn GetIndentPrefix(Previous$) + Space(TabLength)
      EndIf
    EndIf
    
    ; the code below assumes a non-empty string
    If Previous$ = ""
      ProcedureReturn ""
    EndIf
    
    ; first block out any comments, as they cannot be read
    ; backward. further, replace and Strings or char constants
    ; by 'a' to mark them as a token so we can later ignore them
    *Cursor.Character = @Previous$
    Repeat
      Select *Cursor\c
          
        Case 0
          Break
          
        Case '"'
          *Cursor\c = 'a'
          *Cursor + #CharSize
          While *Cursor\c And *Cursor\c <> '"' And *Cursor\c <> 10
            *Cursor\c = 'a'
            *Cursor + #CharSize
          Wend
          If *Cursor\c = '"'
            *Cursor\c = 'a'
            *Cursor + #CharSize
          EndIf
          
        Case '~'
          If PeekC(*Cursor + #CharSize) = '"'
            *Cursor\c = 'a'
            *Cursor + #CharSize
            *Cursor\c = 'a'
            *Cursor + #CharSize
            While *Cursor\c And *Cursor\c <> '"' And *Cursor\c <> 10
              If *Cursor\c = '\' And PeekC(*Cursor + #CharSize) <> 0 And PeekC(*Cursor + #CharSize) <> 10
                *Cursor\c = 'a'
                *Cursor + #CharSize
                *Cursor\c = 'a'
                *Cursor + #CharSize
              Else
                *Cursor\c = 'a'
                *Cursor + #CharSize
              EndIf
            Wend
            If *Cursor\c = '"'
              *Cursor\c = 'a'
              *Cursor + #CharSize
            EndIf
          Else
            *Cursor + #CharSize
          EndIf
          
        Case 39
          *Cursor\c = 'a'
          *Cursor + #CharSize
          While *Cursor\c And *Cursor\c <> 39 And *Cursor\c <> 10
            *Cursor\c = 'a'
            *Cursor + #CharSize
          Wend
          If *Cursor\c = 39
            *Cursor\c = 'a'
            *Cursor + #CharSize
          EndIf
          
        Case ';'
          While *Cursor\c And *Cursor\c <> 10
            *Cursor\c = ' '
            *Cursor + #CharSize
          Wend
          
        Default
          *Cursor + #CharSize
          
      EndSelect
    ForEver
    
    ; now scan backwards
    *Cursor = @Previous$ + (Len(Previous$) - 1) * #CharSize
    *Start = @Previous$
    
    ; skip whitespace
    While *Cursor > *Start And (*Cursor\c = ' ' Or *Cursor\c = 9)
      *Cursor - #CharSize
    Wend
    
    ; check the continuation token. we need to know the kind:
    ; 0: ,
    ; 1: + |
    ; 2: And Or XOr
    If *Cursor\c = ','
      Token = 0
    ElseIf *Cursor\c = '+' Or *Cursor\c = '|'
      Token = 1
    Else
      Token = 2
    EndIf
    
    ; skip token
    If ValidCharacters(*Cursor\c)
      ; a logical operator
      While *Cursor > *Start And ValidCharacters(*Cursor\c)
        *Cursor - #CharSize
      Wend
    Else
      ; | or +
      *Cursor - #CharSize
    EndIf
    
    ; parse backwards until the beginning of the expression that is cut in half
    ; track braced expressions properly
    Braces = 0
    *ExpressionStart.PTR = 0
    
    While *Cursor > *Start
      
      ; skip space
      While *Cursor > *Start And (*Cursor\c = ' ' Or *Cursor\c = 9)
        *Cursor - #CharSize
      Wend
      
      ; check token
      Select *Cursor\c
          
        Case ')', ']', '}'
          Braces + 1
          *Cursor - #CharSize
          
        Case '(', '[', '{'
          If Braces = 0
            *ExpressionStart = *Cursor + #CharSize
            Break ; beginning of the expression
          EndIf
          Braces - 1
          *Cursor - #CharSize
          
        Case ','
          If Braces = 0 And Token <> 0
            *ExpressionStart = *Cursor + #CharSize
            Break ; beginning of the expression
          EndIf
          *Cursor - #CharSize
          
        Case ':'
          If *Cursor > *Start And PeekC(*Cursor - #CharSize) = ':'
            ; a module separator. keep going beyond this
            *Cursor - #CharSize*2
          Else
            ; an expression separator. this is always the beginning of the expression
            *ExpressionStart = *Cursor + #CharSize
            Break
          EndIf
          
        Case '='
          If Braces = 0 And Token = 1
            *ExpressionStart = *Cursor + #CharSize
            Break ; for + or |, an '=' is considered the start
          EndIf
          *Cursor - #CharSize
          
        Case '+', '-', '*', '/', '|', '&', '!'
          If Braces = 0 And Token = 1
            ; keep on searching, but use this as a fallback, so in case of lines like
            ; 'a + b +' (no = in the line), the first '+' is used as the expression start
            *ExpressionStart = *Cursor + #CharSize
          EndIf
          *Cursor - #CharSize
          
        Default
          If ValidCharacters(*Cursor\c)
            ; a word. isolate it
            *WordEnd = *Cursor
            While *Cursor > *Start And ValidCharacters(*Cursor\c)
              *Cursor - #CharSize
            Wend
            *WordStart.PTR = *Cursor
            If ValidCharacters(*WordStart\c) = 0
              *WordStart + #CharSize
            EndIf
            
            ; check if the word is preceded by a '\' or a '.' or a '#' (then it is never a keyword)
            While *Cursor > *Start And (*Cursor\c = ' ' Or *Cursor\c = 9)
              *Cursor - #CharSize
            Wend
            
            If *Cursor\c <> '\' And *Cursor\c <> '.' And *Cursor\c <> '#' And *Cursor\c <> '*'
              ; identify the keyword
              Word$ = PeekS(*WordStart, (*WordEnd - *WordStart) / #CharSize + 1)
              Keyword = IsBasicKeyword(Word$)
              
              ; check if it is a keyword that begins an expression that can have a line continuation
              Select Keyword
                Case #KEYWORD_Align,
                     #KEYWORD_Break,
                     #KEYWORD_Debug,
                     #KEYWORD_Define,
                     #KEYWORD_Dim, ; in case of "Global Dim"
                     #KEYWORD_Case,
                     #KEYWORD_CompilerCase,
                     #KEYWORD_CompilerElseIf,
                     #KEYWORD_CompilerError,
                     #KEYWORD_CompilerIf,
                     #KEYWORD_CompilerWarning,
                     #KEYWORD_Debug,
                     #KEYWORD_DebugLevel,
                     #KEYWORD_ElseIf,
                     #KEYWORD_End,
                     #KEYWORD_Enumeration,
                     #KEYWORD_EnumerationBinary,
                     #KEYWORD_Global,
                     #KEYWORD_If,
                     #KEYWORD_Import,
                     #KEYWORD_ImportC,
                     #KEYWORD_IncludeBinary,
                     #KEYWORD_IncludeFile,
                     #KEYWORD_IncludePath,
                     #KEYWORD_NewList,
                     #KEYWORD_NewMap,
                     #KEYWORD_ProcedureReturn,
                     #KEYWORD_Protected,
                     #KEYWORD_Select,
                     #KEYWORD_Shared,
                     #KEYWORD_Static,
                     #KEYWORD_Step,
                     #KEYWORD_Threaded,
                     #KEYWORD_Until,
                     #KEYWORD_While,
                     #KEYWORD_XIncludeFile
                  *ExpressionStart = *WordEnd + #CharSize
                  Break
                  
                Case #KEYWORD_To
                  ; Special case. We want all these results to work:
                  ;
                  ;   Case 1 To 10,
                  ;        20 To 30
                  ;
                  ;   Case 1 To 10 +
                  ;             1
                  ;
                  ;   For i = 1 To 1 +
                  ;                1
                  ;
                  ; In one case we can't to ignore the "To" in the other case it is the stop keyword.
                  ; Fortunately, in one case, the token is "," and in the other it is "+" or "|" and there is
                  ; no overlap. So just check what continuation token we have to decide whether to ignore the To
                  ; or not.
                  ;
                  If Token <> 0
                    *ExpressionStart = *WordEnd + #CharSize
                    Break
                  EndIf
                  
                  
                Case #KEYWORD_Data
                  ; special case as it can be "Data$ or Data.i"
                  ; note that "Data.s{10}" is not allowed which makes this simpler
                  *ExpressionStart = *WordEnd + #CharSize
                  If *ExpressionStart\c = '$'
                    *ExpressionStart + #CharSize
                  Else
                    ; skip whitespace
                    While *ExpressionStart\c = ' ' Or *ExpressionStart\c = 9
                      *ExpressionStart + #CharSize
                    Wend
                    ; skip type
                    If *ExpressionStart\c = '.'
                      *ExpressionStart + #CharSize
                      While *ExpressionStart\c = ' ' Or *ExpressionStart\c = 9
                        *ExpressionStart + #CharSize
                      Wend
                      While ValidCharacters(*ExpressionStart\c)
                        *ExpressionStart + #CharSize
                      Wend
                    EndIf
                  EndIf
                  Break
                  
                  ; if not an expression start, just continue
              EndSelect
              
            Else
              *Cursor - #CharSize
            EndIf
          Else
            ; any other character
            *Cursor - #CharSize
          EndIf
          
      EndSelect
      
    Wend
    
    ; no start found
    If *ExpressionStart = 0
      ProcedureReturn ""
    EndIf
    
    ; skip any further whitespace until the first expression token
    While *ExpressionStart\c = ' ' Or *ExpressionStart\c = 9
      *ExpressionStart + #CharSize
    Wend
    
    ; if we ended here on a newline, it means the first expression token
    ; is actually on the next line
    ; after this we can not hit a newline again, because the line must have at least a continuation token
    If *ExpressionStart\c = 10
      *ExpressionStart + #CharSize
      
      ; skip more whitespace
      While *ExpressionStart\c = ' ' Or *ExpressionStart\c = 9
        *ExpressionStart + #CharSize
      Wend
    EndIf
    
    ; find the start of this line
    *LineStart.PTR = *ExpressionStart
    While *LineStart > *Start And *LineStart\c <> 10
      *LineStart - #CharSize
    Wend
    If *LineStart\c = 10
      *LineStart + #CharSize
    EndIf
    
    ; get the prefix
    Prefix$ = PeekS(*LineStart, (*ExpressionStart-*LineStart) / #CharSize)
    
    ; in the prefix, replace anything that is not whitespace with spaces
    *Cursor = @Prefix$
    While *Cursor\c
      If *Cursor\c <> 9
        *Cursor\c = ' '
      EndIf
      *Cursor + #CharSize
    Wend
    
    ; done
    ProcedureReturn Prefix$
  EndProcedure
  
  ; Get the position of the comment sign in the given line (character index, not tab position)
  ; If the line has no comment sign, then the result is -1
  Procedure GetCommentPosition(Line$)
    Protected HasCode, *Cursor.Character
    
    HasCode = 0
    *Cursor.Character = @Line$
    
    Repeat
      Select *Cursor\c
          
        Case 0
          ; no comment sign found
          ProcedureReturn -1
          
        Case ';'
          ProcedureReturn (*Cursor - @Line$) / #CharSize
          
        Case '!'
          If HasCode = 0
            ; it is an inline asm or JS line, so do not see ; as a comment anymore
            ProcedureReturn -1
          Else
            *Cursor + #CharSize
          EndIf
          
        Case '"'
          HasCode = 1
          *Cursor + #CharSize
          While *Cursor\c And *Cursor\c <> '"'
            *Cursor + #CharSize
          Wend
          If *Cursor\c = '"'
            *Cursor + #CharSize
          EndIf
          
        Case '~'
          HasCode = 1
          *Cursor + #CharSize
          If *Cursor\c = '"'
            *Cursor + #CharSize
            While *Cursor\c And *Cursor\c <> '"'
              If *Cursor\c = '\' And PeekC(*Cursor + #CharSize) <> 0
                *Cursor + (2 * #CharSize)
              Else
                *Cursor + #CharSize
              EndIf
            Wend
            If *Cursor\c = '"'
              *Cursor + #CharSize
            EndIf
          EndIf
          
        Case 39 ; ' char
          HasCode = 1
          *Cursor + #CharSize
          While *Cursor\c And *Cursor\c <> 39
            *Cursor + #CharSize
          Wend
          If *Cursor\c = 39
            *Cursor + #CharSize
          EndIf
          
        Case 9, ' '
          *Cursor + #CharSize
          
        Default
          HasCode = 1
          *Cursor + #CharSize
          
      EndSelect
    ForEver
    
  EndProcedure
  
  ; returns true if the line is only whitespace (maybe with a comment)
  Procedure IsWhitespaceOnly(Line$)
    Protected Comment
    
    ; cut comments
    Comment = GetCommentPosition(Line$)
    If Comment >= 0
      Line$ = Left(Line$, Comment)
    EndIf
    
    If RemoveString(RemoveString(Line$, " "), Chr(9)) = ""
      ProcedureReturn #True
    Else
      ProcedureReturn #False
    EndIf
  EndProcedure
  
  ; returns true if the line can be used as anchor for the indentation of the following lines:
  ; it must not be whitespace only, unless its comment contains an indent keyword (like ";>")
  Procedure IsIndentAnchor(Line$)
    Protected After, Before
    
    If IsWhitespaceOnly(Line$)
      GetIndentBalance(@Line$, @Before, @After)
      If Before = 0 And After = 0
        ProcedureReturn #False
      EndIf
    EndIf
    
    ProcedureReturn #True
  EndProcedure
  
  ; Count the columns that the string takes including real tab chars (starts at 0)
  Procedure CountColumns(String$)
    Protected Position, *Cursor.Character
    
    Position = 0
    *Cursor.Character = @String$
    
    While *Cursor\c
      If *Cursor\c = 9
        Position = (Position - (Position % TabLength)) + TabLength
      Else
        Position + 1
      EndIf
      *Cursor + #CharSize
    Wend
    
    ProcedureReturn Position
  EndProcedure
  
  
  ; If Line$ and Previous$ both have a comment inside and it is possible, line up the comment sign
  ; in Line$ with the one in Previous$. If not possible, return Line$ without modification
  Procedure.s AlignLineComments(Line$, Previous$)
    Protected PreviousComment, LineComment, PreviousPrefix$, LinePrefix$, PreviousColumns
    Protected LineColumns, MaxTabColumn, Whitespace$
    
    PreviousComment = GetCommentPosition(Previous$)
    LineComment     = GetCommentPosition(Line$)
    
    If PreviousComment < 0 Or LineComment < 0
      ; one does not have a comment
      ProcedureReturn Line$
    EndIf
    
    PreviousPrefix$ = Left(Previous$, PreviousComment)
    
    ; Cut from the Line$ prefix all trailing whitespace (in case the ; must be moved left)
    LinePrefix$ = Left(Line$, LineComment)
    While Right(LinePrefix$, 1) = " " Or Right(LinePrefix$, 1) = Chr(9)
      LinePrefix$ = Left(LinePrefix$, Len(LinePrefix$)-1)
    Wend
    
    PreviousColumns = CountColumns(PreviousPrefix$)
    LineColumns     = CountColumns(LinePrefix$)
    
    If LineColumns > PreviousColumns
      ; the Line$ has a longer non-whitespace prefix than Previous$, so we cannot move the ;
      ProcedureReturn Line$
    EndIf
    
    ; calculate the right whitespace to add
    If RealTab
      MaxTabColumn = PreviousColumns - (PreviousColumns % TabLength)
      Whitespace$ = ""
      While CountColumns(LinePrefix$ + Whitespace$) < MaxTabColumn
        Whitespace$ + Chr(9)
      Wend
      ; may still need to add some space after the last tab if it is not tab-aligned
      Whitespace$ + Space(PreviousColumns - CountColumns(LinePrefix$ + Whitespace$))
    Else
      Whitespace$ = Space(PreviousColumns - LineColumns)
    EndIf
    
    ProcedureReturn LinePrefix$ + Whitespace$ + Right(Line$, Len(Line$)-LineComment)
    
  EndProcedure
  
  
  Procedure UpdateIndent(FirstLine, LastLine)
    Protected line, Line$, Prefix$, InsideStructure, BalanceAfter, BalanceBefore, CommentAnchor$
    Protected *Cursor.Character, *LineStart.Character, FullLine$, Balance, PrefixLength, Cut
    Protected Previous$, ContinuedPrefix$, Modified
    
    If *ActiveSource\IsCode = 0
      ProcedureReturn
    EndIf
    
    ; make sure the first line to update is not a continued line
    While FirstLine > 0 And HasLineContinuation(FirstLine-1)
      FirstLine - 1
    Wend
    
    ; do not move lastline, even if it has continuations, as this is the
    ; line that is being edited (in sensitive indentation mode), so moving the line below is wrong (next edited line)
    
    If FirstLine > 0
      ; Use the previous non-empty line as anchor for the balance and the prefix
      line = FirstLine - 1
      Line$ = GetLine(line)
      While line > 0 And IsIndentAnchor(Line$) = #False
        line - 1
        Line$ = GetLine(line)
      Wend
      If line = 0 And IsIndentAnchor(Line$) = #False
        line = FirstLine-1
        Line$ = GetLine(line)  ; no non-empty line found, just use the previous line then
      Else
        Line$ = GetContinuationLine(line) ; make sure we have a line with all continuations for the prefix and balance
      EndIf
      
      Prefix$ = GetIndentPrefix(Line$)
      InsideStructure = IsInsideStructureBlock(line)
      GetIndentBalance(@Line$, @BalanceBefore, @BalanceAfter, @InsideStructure)
      CommentAnchor$ = GetLine(FirstLine - 1)
    Else
      Prefix$ = ""
      CommentAnchor$ = ""
      BalanceBefore = 0
      BalanceAfter = 0
      InsideStructure = #False
    EndIf
    
    Line = FirstLine
    While Line <= LastLine
      
      ; We don't want auto indent in an inline asm block as it's the not the same keywords
      If IsInsideASMBlock(Line)
        Line + 1
        Continue
      EndIf
      
      ; this is always a fresh line (not a continuated one)
      Line$ = GetLine(Line)
      *Cursor.Character = @Line$
      
      ; cut the old prefix
      While *Cursor\c = 9 Or *Cursor\c = ' '
        *Cursor + SizeOf(Character)
      Wend
      *LineStart.Character = *Cursor
      
      ; The new balance is the 'after' balance from the previous line + the 'before' from this one
      ; use the full one (including continuations) for the balance calc
      FullLine$ = GetContinuationLine(Line)
      Balance = BalanceAfter
      GetIndentBalance(@FullLine$, @BalanceBefore, @BalanceAfter, @InsideStructure)
      Balance + BalanceBefore
      
      ; Modify the Prefix$ according to the before balance for this line
      If Balance > 0
        If RealTab
          Prefix$ + RSet("", Balance, Chr(9))
        Else
          Prefix$ + Space(Balance * TabLength)
        EndIf
        
      Else
        ; we must cut away from the Prefix$ string, which could be a combination
        ; of tab and spaces if the user has a messy style :)
        PrefixLength = Len(Prefix$)
        While Prefix$ And Balance < 0
          If Right(Prefix$, 1) = Chr(9)
            Prefix$ = Left(Prefix$, PrefixLength-1)
            PrefixLength - 1
          Else
            ; Cut up to TabLength spaces, unless another Tab is reached
            Cut = 0
            While Cut < PrefixLength And Cut < TabLength And Mid(Prefix$, PrefixLength-Cut, 1) = " "
              Cut + 1
            Wend
            Prefix$ = Left(Prefix$, PrefixLength-Cut)
            PrefixLength - Cut
          EndIf
          Balance + 1
        Wend
        
      EndIf
      
      If *LineStart\c = 0
        
        ; Apply the line change (whitespace only line)
        If Line$ <> Prefix$
          SetLine(Line, Prefix$)
          Modified = #True
        EndIf
        CommentAnchor$ = ""
        
      Else
        
        ; Apply the line change and adjust comment position (if needed)
        CommentAnchor$ = AlignLineComments(Prefix$ + PeekS(*LineStart), CommentAnchor$)
        If Line$ <> CommentAnchor$
          SetLine(Line, CommentAnchor$)
          Modified = #True
        EndIf
        
      EndIf
      
      ; now process any continuations of the line
      If Line < LastLine And IsContinuedLineStart(Line$)
        
        ; for a smart indentation, we must track all continued lines in this block
        Previous$ = Prefix$ + PeekS(*LineStart)
        Repeat
          Line + 1
          
          ; get prefix
          ContinuedPrefix$ = GetIndentContinuationPrefix(Previous$)
          
          ; get line and cut old prefix
          Line$ = GetLine(Line)
          *Cursor.Character = @Line$
          While *Cursor\c = 9 Or *Cursor\c = ' '
            *Cursor + SizeOf(Character)
          Wend
          
          ; update line and adjust comment position if needed
          CommentAnchor$ = AlignLineComments(ContinuedPrefix$ + PeekS(*Cursor), CommentAnchor$)
          If Line$ <> CommentAnchor$
            SetLine(Line, CommentAnchor$)
            Modified = #True
          EndIf
          Previous$ + Chr(10) + ContinuedPrefix$ + PeekS(*Cursor)
        Until Line = LastLine Or IsContinuedLineStart(Line$) = 0
        
      EndIf
      
      ; on to next line
      Line + 1
    Wend
    
    ProcedureReturn Modified
    
  EndProcedure
  
  
  Procedure UpdateBraceHighlight(Cursor, SecondTry=#False)
    Protected Line, LineStart, char, Line$, StartOffset, goodbrace, bracepos, *Cursor.Character
    Protected *Forward.PTR
    
    If EnableBraceMatch And (Colors(#COLOR_GoodBrace)\Enabled Or Colors(#COLOR_BadBrace)\Enabled) And *ActiveSource\IsCode
      
      Line      = SendEditorMessage(#SCI_LINEFROMPOSITION, Cursor, 0)
      LineStart = SendEditorMessage(#SCI_POSITIONFROMLINE, line, 0)
      
      If Cursor > LineStart ; we want to highlight the brace before, not after the cursor!
        Cursor-1
      EndIf
      
      ;
      ; Note: the automatic SCI_BRACEMATCH does not handle '' or ; correctly, also
      ;       it returns ( [ ) as correct, which it is not, so do our own search
      ;
      char = SendEditorMessage(#SCI_GETCHARAT, Cursor, 0)
      
      ; check first that we have a brace that is outside of string/comment
      If (char = '(' Or char = ')' Or char = '[' Or char = ']' Or char = '{' Or char = '}') And CheckStringComment(Cursor) = 0
        
        ; include any line continuation in the search
        Line$ = GetContinuationLine(Line, @StartOffset)
        LineStart = SendEditorMessage(#SCI_POSITIONRELATIVE, LineStart, -StartOffset)
        
        ClearList(BraceStack())
        AddElement(BraceStack())
        BraceStack() = char
        goodbrace = 0
        bracepos  = Cursor ; position of the other brace
        
        ; search in the needed direction
        If char = '(' Or char = '[' Or char = '{' ; forward
          *Cursor.Character = @Line$ + (CountCharacters(*ActiveSource\EditorGadget, LineStart, Cursor)+1) * #CharSize
          
          While *Cursor\c
            
            If *Cursor\c = '"' ; we found a string
              Repeat
                *Cursor + SizeOf(Character)
              Until *Cursor\c = 0 Or *Cursor\c = '"'
              
            ElseIf *Cursor\c = '~' And PeekC(*Cursor + #CharSize) = '"'
              *Cursor + (2 * #CharSize)
              While *Cursor\c And *Cursor\c <> '"'
                If *Cursor\c = '\' And PeekC(*Cursor + #CharSize) <> 0
                  *Cursor + 2*SizeOf(Character)
                Else
                  *Cursor + SizeOf(Character)
                EndIf
              Wend
              
            ElseIf *Cursor\c = 39 ; ' string
              Repeat
                *Cursor + SizeOf(Character)
              Until *Cursor\c = 0 Or *Cursor\c = 39
              
            ElseIf *Cursor\c = ';' ; comment
                                   ; skip the comment but continue in case of a line continuation
              While *Cursor\c And *Cursor\c <> 10 And *Cursor\c <> 13
                *Cursor + #CharSize
              Wend
              
            ElseIf *Cursor\c = '(' Or *Cursor\c = '[' Or *Cursor\c = '{'
              AddElement(BraceStack())
              BraceStack() = *Cursor\c
              
            ElseIf (*Cursor\c = ')' And BraceStack() = '(') Or (*Cursor\c = ']' And BraceStack() = '[') Or (*Cursor\c = '}' And BraceStack() = '{')
              DeleteElement(BraceStack())
              If ListSize(BraceStack()) = 0 ; we found the matching brace
                bracepos = SendEditorMessage(#SCI_POSITIONRELATIVE, LineStart, (*Cursor - @Line$) / #CharSize)
                goodbrace = 1
                Break
              EndIf
              
            ElseIf *Cursor\c = ')' Or *Cursor\c = ']' Or *Cursor\c = '}'
              ; we found a mismatch here, so highlight both with BRACEGOOD, but change the color to indicate a mismatch
              bracepos = SendEditorMessage(#SCI_POSITIONRELATIVE, LineStart, (*Cursor - @Line$) / #CharSize)
              goodbrace = -1
              Break
              
            EndIf
            
            *Cursor + #CharSize
          Wend
          
        Else ; backward search
          *Cursor.Character = @Line$ + (CountCharacters(*ActiveSource\EditorGadget, LineStart, Cursor)-1) * #CharSize
          
          ; Note: Comments after a line continuation will mess up the backward search
          ; So first do a forward run to block out comments, strings and char constants
          *Forward.PTR = @Line$
          While *Forward < *Cursor
            If *Forward\c = '"'
              *Forward\c = ' ': *Forward +  #CharSize
              While *Forward\c And *Forward\c <> '"'
                *Forward\c = ' ': *Forward + #CharSize
              Wend
              If *Forward\c
                *Forward\c = ' ': *Forward +  #CharSize
              EndIf
              
            ElseIf *Forward\c = '~' And *Forward\c[1] = '"'
              *Forward\c = ' ': *Forward +  #CharSize
              *Forward\c = ' ': *Forward +  #CharSize
              While *Forward\c And *Forward\c <> '"'
                If *Forward\c = '\' And *Forward\c[1] <> 0
                  *Forward\c = ' ': *Forward + #CharSize
                  *Forward\c = ' ': *Forward + #CharSize
                Else
                  *Forward\c = ' ': *Forward + #CharSize
                EndIf
              Wend
              If *Forward\c
                *Forward\c = ' ': *Forward +  #CharSize
              EndIf
              
            ElseIf *Forward\c = 39
              *Forward + #CharSize
              While *Forward\c And *Forward\c <> 39
                *Forward\c = ' ': *Forward + #CharSize
              Wend
              If *Forward\c
                *Forward + #CharSize
              EndIf
              
            ElseIf *Forward\c = ';'
              While *Forward\c And *Forward\c <> 10 And *Forward\c <> 13
                *Forward\c = ' ': *Forward + #CharSize
              Wend
              
            Else
              *Forward + #CharSize
            EndIf
          Wend
          
          ; no more need to check string or comment now
          While *Cursor >= @Line$
            
            If *Cursor\c = ')' Or *Cursor\c = ']' Or *Cursor\c = '}'
              AddElement(BraceStack())
              BraceStack() = *Cursor\c
              
            ElseIf (*Cursor\c = '(' And BraceStack() = ')') Or (*Cursor\c = '[' And BraceStack() = ']') Or (*Cursor\c = '{' And BraceStack() = '}')
              DeleteElement(BraceStack())
              If ListSize(BraceStack()) = 0 ; we found the matching brace
                bracepos = SendEditorMessage(#SCI_POSITIONRELATIVE, LineStart, (*Cursor - @Line$) / #CharSize)
                goodbrace = 1
                Break
              EndIf
              
            ElseIf *Cursor\c = '(' Or *Cursor\c = '[' Or *Cursor\c = '{'
              ; we found a mismatch here, so highlight both with BRACEGOOD, but change the color to indicate a mismatch
              bracepos = SendEditorMessage(#SCI_POSITIONRELATIVE, LineStart, (*Cursor - @Line$) / #CharSize)
              goodbrace = -1
              Break
              
            EndIf
            
            *Cursor - #CharSize
          Wend
          
        EndIf
        
        ; Note: the bad brace highlighting is only capable of marking one brace, but if we
        ; find 2 mismatching braces (ie "[ ... )") we use the "good brace" mark but change the
        ; color so it indicates the right thing:
        ;
        If goodbrace = 1
          ; highlight 2 braces in good color
          SendEditorMessage(#SCI_STYLESETFORE, #STYLE_BRACELIGHT, Colors(#COLOR_GoodBrace)\DisplayValue)
          SendEditorMessage(#SCI_BRACEHIGHLIGHT, Cursor, bracepos)
        ElseIf goodbrace = -1
          ; highlight 2 braces in bad color
          SendEditorMessage(#SCI_STYLESETFORE, #STYLE_BRACELIGHT, Colors(#COLOR_BadBrace)\DisplayValue)
          SendEditorMessage(#SCI_BRACEHIGHLIGHT, Cursor, bracepos)
        Else
          ; highlight one brace as bad (no color change)
          SendEditorMessage(#SCI_BRACEBADLIGHT, bracepos, 0)
        EndIf
        
      ElseIf SecondTry = #False And char <> 10 And char <> 13
        ; Try again with the character following the cursor if there was no brace before
        ; The Cursor+2 is because we subtract 1 again inside the call
        UpdateBraceHighlight(Cursor+2, #True)
        
      Else
        ; remove all brace highlighting
        SendEditorMessage(#SCI_BRACEBADLIGHT, -1, 0)
      EndIf
      
    EndIf
    
  EndProcedure
  
  
  
  Procedure UpdateKeywordHighlight(selStart, SetHighlight)
    Protected Line$, EndIndex, StartIndex, Word$, Keyword, OriginalLine, *OriginalItem.SourceItem
    Protected IsMismatch, IsMatch, *StartItem.SourceItem, StartLine, *Item.SourceItem, Line
    Static NewList Items.SourceItemPair() ; static to avoid re-creation on every call
    Static *LastGadget, LastHasHighlight     ; avoid clearing the whole source on every caret move
    
    ; Clear any old highlight (only if one may be showing, always when switching gadgets to be sure)
    ;
    If LastHasHighlight Or *LastGadget <> *ActiveSource\EditorGadget
      SendEditorMessage(#SCI_SETINDICATORCURRENT, #INDICATOR_KeywordMatch)
      SendEditorMessage(#SCI_INDICATORCLEARRANGE, 0, SendEditorMessage(#SCI_GETTEXTLENGTH))
      
      SendEditorMessage(#SCI_SETINDICATORCURRENT, #INDICATOR_KeywordMismatch)
      SendEditorMessage(#SCI_INDICATORCLEARRANGE, 0, SendEditorMessage(#SCI_GETTEXTLENGTH))
      
      SendEditorMessage(#SCI_SETHIGHLIGHTGUIDE, 0)
    EndIf
    
    *LastGadget = *ActiveSource\EditorGadget
    LastHasHighlight = #False
    
    ; Try to locate a matching keyword
    ;
    If EnableKeywordMatch And SetHighlight And *ActiveSource\IsCode And (Colors(#COLOR_GoodBrace)\Enabled Or Colors(#COLOR_BadBrace)\Enabled) And CheckStringComment(selStart) = 0
      Line$ = GetCurrentLine()
      
      If Line$
        If GetWordBoundary(@Line$, Len(Line$), *ActiveSource\CurrentColumnChars-1, @StartIndex, @EndIndex, 0) And EndIndex-StartIndex+1 > 0
          Word$   = PeekS(@Line$ + StartIndex * #CharSize, EndIndex - StartIndex + 1)
          Keyword = IsBasicKeyword(Word$)
          
          If Keyword
            LastHasHighlight = #True ; something may get marked below
            OriginalLine = *ActiveSource\CurrentLine-1
            
            ; Re-scan the current line to ensure all scanned tokens are up to date
            ; (also update procedure browser etc if needed, as any changes are missed there else)
            If ScanLine(*ActiveSource, OriginalLine)
              UpdateFolding(*ActiveSource, OriginalLine, OriginalLine+2)
              
              ; defere other updates to a later time
              *ActiveSource\ParserDataChanged = #True
            EndIf
            
            ; find the SourceItem in that represents this keyword
            *OriginalItem.SourceItem = LocateSourceItem(@*ActiveSource\Parser, OriginalLine, CharsToBytes(Line$, 0, *ActiveSource\Parser\Encoding, StartIndex))
            If *OriginalItem And *OriginalItem\Type = #ITEM_Keyword
              IsMismatch = 0
              IsMatch    = 0
              
              *StartItem.SourceItem = *OriginalItem
              StartLine = OriginalLine
              
              If Keyword = #KEYWORD_ProcedureReturn
                If FindProcedureStart(@*ActiveSource\Parser, @StartLine, @*StartItem)
                  ; This is not the actual start keyword (the token is the procedure name here)
                  While *StartItem
                    If *StartItem\Type = #ITEM_Keyword And (*StartItem\Keyword = #KEYWORD_Procedure Or *StartItem\Keyword = #KEYWORD_ProcedureC Or *StartItem\Keyword = #KEYWORD_ProcedureDLL Or *StartItem\Keyword = #KEYWORD_ProcedureCDLL)
                      Break
                    EndIf
                    Parser_PreviousItem(*ActiveSource\Parser, *StartItem, StartLine)
                  Wend
                Else
                  *StartItem = 0
                EndIf
                
                If *StartItem
                  IsMatch = 1
                  If Colors(#COLOR_GoodBrace)\Enabled
                    SendEditorMessage(#SCI_SETINDICATORCURRENT, #INDICATOR_KeywordMatch)
                    SendEditorMessage(#SCI_INDICATORFILLRANGE, SendEditorMessage(#SCI_POSITIONFROMLINE, StartLine)+*StartItem\Position, *StartItem\Length)
                  EndIf
                Else
                  IsMismatch = 1
                  *StartItem = *OriginalItem ; reset to our original item (so we have no 0 pointer below)
                  StartLine  = OriginalLine
                EndIf
                
              ElseIf Keyword = #KEYWORD_Break Or Keyword = #KEYWORD_Continue
                If FindLoopStart(@*ActiveSource\Parser, @StartLine, @*StartItem)
                  IsMatch = 1
                  If Colors(#COLOR_GoodBrace)\Enabled
                    SendEditorMessage(#SCI_SETINDICATORCURRENT, #INDICATOR_KeywordMatch)
                    SendEditorMessage(#SCI_INDICATORFILLRANGE, SendEditorMessage(#SCI_POSITIONFROMLINE, StartLine)+*StartItem\Position, *StartItem\Length)
                  EndIf
                Else
                  IsMismatch = 1
                  *StartItem = *OriginalItem ; reset to our original item (so we have no 0 pointer below)
                  StartLine  = OriginalLine
                EndIf
              EndIf
              
              
              ; Search and mark all backward matches/mismatches
              *Item.SourceItem = *StartItem
              Line             = StartLine
              Repeat
                If MatchKeywordBackward(@*ActiveSource\Parser, @Line, @*Item)
                  If *Item
                    IsMatch = 1
                    If Colors(#COLOR_GoodBrace)\Enabled
                      SendEditorMessage(#SCI_SETINDICATORCURRENT, #INDICATOR_KeywordMatch)
                      SendEditorMessage(#SCI_INDICATORFILLRANGE, SendEditorMessage(#SCI_POSITIONFROMLINE, Line)+*Item\Position, *Item\Length)
                    EndIf
                  Else
                    Break ; reached the end of the match chain
                  EndIf
                Else
                  If *Item And Colors(#COLOR_BadBrace)\Enabled
                    SendEditorMessage(#SCI_SETINDICATORCURRENT, #INDICATOR_KeywordMismatch)
                    SendEditorMessage(#SCI_INDICATORFILLRANGE, SendEditorMessage(#SCI_POSITIONFROMLINE, Line)+*Item\Position, *Item\Length)
                  EndIf
                  
                  IsMismatch = 1 ; always break here
                  Break
                EndIf
              ForEver
              
              ; Search and mark all forward matches/mismatches
              *Item.SourceItem = *StartItem
              Line             = StartLine
              Repeat
                If MatchKeywordForward(@*ActiveSource\Parser, @Line, @*Item)
                  If *Item
                    IsMatch = 1
                    If Colors(#COLOR_GoodBrace)\Enabled
                      SendEditorMessage(#SCI_SETINDICATORCURRENT, #INDICATOR_KeywordMatch)
                      SendEditorMessage(#SCI_INDICATORFILLRANGE, SendEditorMessage(#SCI_POSITIONFROMLINE, Line)+*Item\Position, *Item\Length)
                    EndIf
                  Else
                    Break ; reached the end of the match chain
                  EndIf
                Else
                  If *Item And Colors(#COLOR_BadBrace)\Enabled
                    SendEditorMessage(#SCI_SETINDICATORCURRENT, #INDICATOR_KeywordMismatch)
                    SendEditorMessage(#SCI_INDICATORFILLRANGE, SendEditorMessage(#SCI_POSITIONFROMLINE, Line)+*Item\Position, *Item\Length)
                  EndIf
                  
                  IsMismatch = 1 ; always break here
                  Break
                EndIf
              ForEver
              
              ; Check for Break, Continue, ProcedureReturn keywords to mark
              ; We can pass anything here
              If FindBreakKeywords(@*ActiveSource\Parser, *StartItem, StartLine, Items())
                If Colors(#COLOR_GoodBrace)\Enabled
                  ForEach Items()
                    If Items()\Item <> *OriginalItem
                      SendEditorMessage(#SCI_SETINDICATORCURRENT, #INDICATOR_KeywordMatch)
                      SendEditorMessage(#SCI_INDICATORFILLRANGE, SendEditorMessage(#SCI_POSITIONFROMLINE, Items()\Line)+Items()\Item\Position, Items()\Item\Length)
                    EndIf
                  Next Items()
                EndIf
                
                IsMatch = 1
                ClearList(Items())
              EndIf
              
              ; Mark the original item
              ; (use *OriginalItem's byte-based Position/Length, not the char-based StartIndex/EndIndex from
              ; GetWordBoundary(), which would misplace the indicator on lines with multi-byte UTF-8 characters)
              If IsMatch
                If Colors(#COLOR_GoodBrace)\Enabled
                  SendEditorMessage(#SCI_SETINDICATORCURRENT, #INDICATOR_KeywordMatch)
                  SendEditorMessage(#SCI_INDICATORFILLRANGE, SendEditorMessage(#SCI_POSITIONFROMLINE, OriginalLine)+*OriginalItem\Position, *OriginalItem\Length)

                  ; Unfortunately, this does not seem to work. Would have been cool to highlight the matching indent guide,
                  ; but it just never changes the color. Dunno what to do about it.
                  ;                 If ShowIndentGuides And FirstMatchColumn = LastMatchColumn
                  ;                   SendEditorMessage(#SCI_STYLESETFORE, #STYLE_BRACELIGHT, Colors(#COLOR_GoodBrace)\DisplayValue)
                  ;                   Column = SendEditorMessage(#SCI_GETCOLUMN, SendEditorMessage(#SCI_POSITIONFROMLINE, FirstMatchLine) + FirstMatchColumn)
                  ;                   SendEditorMessage(#SCI_SETHIGHLIGHTGUIDE, Column)
                  ;                 EndIf
                EndIf

              ElseIf IsMismatch
                If Colors(#COLOR_BadBrace)\Enabled
                  SendEditorMessage(#SCI_SETINDICATORCURRENT, #INDICATOR_KeywordMismatch)
                  SendEditorMessage(#SCI_INDICATORFILLRANGE, SendEditorMessage(#SCI_POSITIONFROMLINE, OriginalLine)+*OriginalItem\Position, *OriginalItem\Length)
                EndIf
                
              EndIf
              
            EndIf
          EndIf
          
        EndIf
        
      EndIf
      
    EndIf
    
  EndProcedure
  
  ; Checks if the char at the given position ends an operand (so a following '*' or '%' is an operator)
  ;
  Procedure IsOperandEndAt(Position)
    Protected Char
    
    If Position < 0
      ProcedureReturn #False
    EndIf
    
    Char = SendEditorMessage(#SCI_GETCHARAT, Position) & $FF
    ProcedureReturn Bool((Char >= 'a' And Char <= 'z') Or (Char >= 'A' And Char <= 'Z') Or (Char >= '0' And Char <= '9') Or Char = '_' Or Char = ')' Or Char = ']' Or Char >= 128)
  EndProcedure
  
  ; Checks if the scintilla word ending at the given position is a keyword, or a keyword with a type ('Protected.i')
  ;
  Procedure IsKeywordEndAt(Position)
    Protected WordStart, Word$, i
    
    WordStart = SendEditorMessage(#SCI_WORDSTARTPOSITION, Position+1, #True)
    For i = WordStart To Position
      Word$ + Chr(SendEditorMessage(#SCI_GETCHARAT, i) & $FF)
    Next i
    
    If IsBasicKeyword(Word$)
      ProcedureReturn #True
    ElseIf WordStart > 0 And SendEditorMessage(#SCI_GETCHARAT, WordStart-1) = '.' And IsOperandEndAt(WordStart-2)
      ProcedureReturn IsKeywordEndAt(WordStart-2)
    EndIf
    
    ProcedureReturn #False
  EndProcedure
  
  ; Checks if the '*' or '%' at the given position is an operator (multiplication, modulo) and not the prefix of
  ; a pointer name or binary number: it is one if it follows an operand, spaces allowed, but not a keyword ('ProcedureReturn *Buffer')
  ;
  Procedure IsOperatorAt(Position)
    Protected Char, OperandEnd
    
    Char = SendEditorMessage(#SCI_GETCHARAT, Position)
    If Char <> '*' And Char <> '%'
      ProcedureReturn #False
    EndIf
    
    OperandEnd = Position-1
    While OperandEnd >= 0
      Char = SendEditorMessage(#SCI_GETCHARAT, OperandEnd)
      If Char <> ' ' And Char <> #TAB
        Break
      EndIf
      OperandEnd-1
    Wend
    
    If IsOperandEndAt(OperandEnd) = #False
      ProcedureReturn #False
    EndIf
    
    Char = SendEditorMessage(#SCI_GETCHARAT, OperandEnd)
    If OperandEnd < Position-1 And Char <> ')' And Char <> ']' And IsKeywordEndAt(OperandEnd)
      ProcedureReturn #False
    EndIf
    
    ProcedureReturn #True
  EndProcedure
  
  ; Checks if the given range is a whole word, using the scintilla definition of a word.
  ; As '*' and '%' are word chars (for pointers and binary numbers), a multiplication like 'a*b' or a modulo like 'a%b'
  ; is a single scintilla word, so such an operator is considered a word boundary too
  ;
  Procedure IsWholeWordRange(Position, Length)
    Protected Char, WordEnd, OperandEnd
    
    Char = SendEditorMessage(#SCI_GETCHARAT, Position)
    If Char = '*' Or Char = '%'
      ; a pointer name or a binary number, unless it is actually an operator
      If IsOperatorAt(Position) Or SendEditorMessage(#SCI_WORDSTARTPOSITION, Position, #True) <> Position
        ProcedureReturn #False
      EndIf
      
    ElseIf SendEditorMessage(#SCI_WORDSTARTPOSITION, Position, #True) <> Position
      ; only a word start after an operator
      If Position < 1 Or IsOperatorAt(Position-1) = #False
        ProcedureReturn #False
      EndIf
      
    EndIf
    
    ; the range must be the whole scintilla word, or end right before an operator with no other operator in it
    WordEnd = SendEditorMessage(#SCI_WORDENDPOSITION, Position, #True)
    If WordEnd = Position + Length
      ProcedureReturn #True
    EndIf
    
    For OperandEnd = Position+1 To WordEnd-1
      If IsOperatorAt(OperandEnd)
        ProcedureReturn Bool(OperandEnd = Position + Length)
      EndIf
    Next OperandEnd
    
    ProcedureReturn #False
  EndProcedure
  
  ; Called on a double-click, after Scintilla selected the word under the mouse. As '*' and '%' are word chars,
  ; 'a*b' or 'a%b' is a single scintilla word: reduce the selection to the operand at the given position
  ;
  Procedure SelectOperandOnDoubleClick(Position)
    Protected selStart, selEnd, OperandStart, OperandEnd, i
    
    If SendEditorMessage(#SCI_GETSELECTIONS) <> 1 Or SendEditorMessage(#SCI_SELECTIONISRECTANGLE)
      ProcedureReturn
    EndIf
    
    ; only change a selected word (not a line selected with a double-click in the margin)
    selStart = SendEditorMessage(#SCI_GETSELECTIONSTART)
    selEnd = SendEditorMessage(#SCI_GETSELECTIONEND)
    If selStart = selEnd Or SendEditorMessage(#SCI_WORDENDPOSITION, selStart, #True) <> selEnd Or Position < selStart Or Position > selEnd
      ProcedureReturn
    EndIf
    
    ; the position is between 2 chars: use the char after it, or the one before it at the end of the word or on an operator
    If Position = selEnd Or IsOperatorAt(Position)
      If Position > selStart
        Position - 1
      Else
        Position + 1 ; operator at the word start ('Price *Quantity')
      EndIf
    EndIf
    If Position >= selEnd Or IsOperatorAt(Position)
      ProcedureReturn
    EndIf
    
    OperandStart = selStart
    OperandEnd = selEnd
    For i = selStart To selEnd-1
      If IsOperatorAt(i)
        If i < Position
          OperandStart = i+1
        Else
          OperandEnd = i
          Break
        EndIf
      EndIf
    Next i
    
    If OperandStart <> selStart Or OperandEnd <> selEnd
      SendEditorMessage(#SCI_SETSEL, OperandStart, OperandEnd)
    EndIf
  EndProcedure
  
  Procedure UpdateSelectionRepeat(selStart=-1, selEnd=-1)
    Protected *BufferStart, *BufferEnd, *Pointer.Ascii, *Selection, SelectionLength, FirstLower
    Protected FirstUpper, Position
    Static *LastActiveGadget, LastSelStart, LastSelEnd, LastHasMarks ; reduce number of updates
    Protected iZCByte.i, iZCFirstLow.i, iZCFirstUp.i, bZCHit.i	; [ZC-SpeedRepeat]
    
    ; exit if nothing changed
    If selStart <> -1 And *LastActiveGadget = *ActiveSource\EditorGadget And LastSelStart = selStart And LastSelEnd = selEnd
      ProcedureReturn
    EndIf
    
    ; get these values if not passed by the caller
    If selStart = -1
      selStart = SendEditorMessage(#SCI_GETSELECTIONSTART, 0, 0)
      selEnd = SendEditorMessage(#SCI_GETSELECTIONEND  , 0, 0)
    EndIf
    
    SendEditorMessage(#SCI_SETINDICATORCURRENT, #INDICATOR_SelectionRepeat)
    
    ; clear any old marks if needed (always clear when switching gadgets to be sure)
    If *LastActiveGadget <> *ActiveSource\EditorGadget Or LastHasMarks
      SendEditorMessage(#SCI_INDICATORCLEARRANGE, 0, SendEditorMessage(#SCI_GETTEXTLENGTH))
    EndIf
    
    ; remember these for next time
    *LastActiveGadget = *ActiveSource\EditorGadget
    LastSelStart = selStart
    LastSelEnd = selEnd
    LastHasMarks = #False
    
    ; only mark anything if a full word is selected, to avoid slow updates on large selections
    ;
    If Colors(#COLOR_SelectionRepeat)\Enabled And
       selStart <> selEnd And
       IsWholeWordRange(selStart, selEnd-selStart)
      
      ; do the scan on the scintilla internal buffer to avoid copying the whole source
      ; note that this still has some cost, as Scintilla must close the editing gap within its buffer
      *BufferStart = SendEditorMessage(#SCI_GETCHARACTERPOINTER, 0, 0)
      *BufferEnd = *BufferStart + GetSourceLength() - (selEnd-selStart)
      *Pointer.Ascii = *BufferStart
      
      *Selection = *BufferStart + selStart
      SelectionLength = selEnd-selStart
      
      ; [ZC-SpeedRepeat] the first letter (either case) is checked before the full compare: before,
      ; CompareMemoryString() was called at every byte of the file (a million calls in a 1 MB file)
      iZCFirstLow	= PeekA(*Selection)							; [ZC-SpeedRepeat]
      iZCFirstUp	= iZCFirstLow								; [ZC-SpeedRepeat]
      
      If iZCFirstLow >= 'A' And iZCFirstLow <= 'Z'				; [ZC-SpeedRepeat] same folding as #PB_String_NoCaseAscii
        iZCFirstLow + 32
      ElseIf iZCFirstLow >= 'a' And iZCFirstLow <= 'z'
        iZCFirstUp - 32
      EndIf													; [ZC-SpeedRepeat]
      
      ; Look for repetitions of the selection
      While *Pointer <= *BufferEnd
        bZCHit	= #False										; [ZC-SpeedRepeat]
        iZCByte	= *Pointer\a									; [ZC-SpeedRepeat]
        
        If iZCByte = iZCFirstLow Or iZCByte = iZCFirstUp		; [ZC-SpeedRepeat]
          
          If CompareMemoryString(*Pointer, *Selection, #PB_String_NoCaseAscii, SelectionLength, #PB_UTF8) = #PB_String_Equal
            bZCHit		= #True									; [ZC-SpeedRepeat]
            Position	= *Pointer-*BufferStart
            ; don't mark the selection itself and check that this is a whole word before marking it
            If Position <> selStart And IsWholeWordRange(Position, SelectionLength)	; [ZC-Merge2] upstream #420 (selection repeat around *)
              SendEditorMessage(#SCI_INDICATORFILLRANGE, *Pointer-*BufferStart, SelectionLength)
              LastHasMarks = #True
            EndIf
          EndIf
          
        EndIf													; [ZC-SpeedRepeat]
        
        If bZCHit												; [ZC-SpeedRepeat]
          *Pointer + SelectionLength
        Else
          *Pointer + 1
        EndIf
      Wend
      
    EndIf
  EndProcedure
  
  
  Procedure JumpToMatchingKeyword()
    Protected selStart, selEnd, Line$, EndIndex, StartIndex, Word$, Keyword, OriginalLine
    Protected *OriginalItem.SourceItem, *Item.SourceItem, Line, Result, EndBytePosition
    Protected NewList Items.SourceItemPair() ; No need for static as this is not called that often
    
    If *ActiveSource\IsCode = 0
      ProcedureReturn
    EndIf
    
    UpdateCursorPosition() ; make sure the position is up to date
    
    selStart = SendEditorMessage(#SCI_GETSELECTIONSTART)
    selEnd   = SendEditorMessage(#SCI_GETSELECTIONEND)
    
    ; Try to locate a matching keyword
    ;
    If selStart = selEnd And CheckStringComment(selStart) = 0
      Line$ = GetCurrentLine()
      
      If Line$
        If GetWordBoundary(@Line$, Len(Line$), *ActiveSource\CurrentColumnChars-1, @StartIndex, @EndIndex, 0) And EndIndex-StartIndex+1 > 0
          Word$   = PeekS(@Line$ + StartIndex * #CharSize, EndIndex - StartIndex + 1)
          Keyword = IsBasicKeyword(Word$)
          
          If Keyword
            OriginalLine = *ActiveSource\CurrentLine-1
            
            ; Re-scan the current line to ensure all scanned tokens are up to date
            ; (also update procedure browser etc if needed, as any changes are missed there else)
            If ScanLine(*ActiveSource, OriginalLine)
              UpdateFolding(*ActiveSource, OriginalLine, *ActiveSource\CurrentLine+2)
              UpdateProcedureList()
              UpdateVariableViewer()
              *ActiveSource\ModifiedSinceUpdate = 0
              *ActiveSource\ParserDataChanged = #False ; full update was done here
            EndIf
            
            ; find the SourceItem in that represents this keyword
            *OriginalItem.SourceItem = LocateSourceItem(@*ActiveSource\Parser, OriginalLine, CharsToBytes(Line$, 0, *ActiveSource\Parser\Encoding, StartIndex))
            If *OriginalItem And *OriginalItem\Type = #ITEM_Keyword
              *Item.SourceItem = 0
              
              ; special treatment is needed for some keywords
              Select *OriginalItem\Keyword
                  
                Case #KEYWORD_For, #KEYWORD_ForEach, #KEYWORD_Repeat, #KEYWORD_While, #KEYWORD_Procedure, #KEYWORD_ProcedureC, #KEYWORD_ProcedureDLL, #KEYWORD_ProcedureCDLL
                  ; Loop/procedure start, check for Break & Continue
                  If FindBreakKeywords(@*ActiveSource\Parser, *OriginalItem, OriginalLine, Items())
                    If FirstElement(Items())
                      *Item = Items()\Item
                      Line  = Items()\Line
                    EndIf
                  EndIf
                  
                Case #KEYWORD_Break, #KEYWORD_Continue, #KEYWORD_ProcedureReturn
                  ; Find the loop/procedure start and check if there are break/continue/procedurereturn _after_ this one
                  *Item = *OriginalItem
                  Line  = OriginalLine
                  If *OriginalItem\Keyword = #KEYWORD_ProcedureReturn
                    Result = FindProcedureStart(@*ActiveSource\Parser, @Line, @*Item)
                    If Result
                      ; This is not the actual start keyword (the token is the procedure name here)
                      While *Item
                        If *Item\Type = #ITEM_Keyword And (*Item\Keyword = #KEYWORD_Procedure Or *Item\Keyword = #KEYWORD_ProcedureC Or *Item\Keyword = #KEYWORD_ProcedureDLL Or *Item\Keyword = #KEYWORD_ProcedureCDLL)
                          Break
                        EndIf
                        Parser_PreviousItem(*ActiveSource\Parser, *Item, Line)
                      Wend
                      If *Item = 0
                        Result = 0
                      EndIf
                    EndIf
                  Else
                    Result = FindLoopStart(@*ActiveSource\Parser, @Line, @*Item)
                  EndIf
                  
                  If Result
                    *OriginalItem = *Item ; this is now our reference item, if we find no more 'Break', look for the end keyword below (So Break->Until matches correctly)
                    OriginalLine = Line
                    *Item = 0
                    
                    If FindBreakKeywords(@*ActiveSource\Parser, *OriginalItem, OriginalLine, Items())
                      EndBytePosition = CharsToBytes(Line$, 0, *ActiveSource\Parser\Encoding, EndIndex)
                      ForEach Items()
                        If Items()\Line > *ActiveSource\CurrentLine-1 Or (Items()\Line = *ActiveSource\CurrentLine-1 And Items()\Item\Position > EndBytePosition)
                          *Item = Items()\Item
                          Line  = Items()\Line
                          Break
                        EndIf
                      Next Items()
                    EndIf
                  Else
                    *Item = 0
                  EndIf
                  
              EndSelect
              
              ; default search
              If *Item = 0
                *Item = *OriginalItem
                Line  = OriginalLine
                
                ; search forward first
                If MatchKeywordForward(@*ActiveSource\Parser, @Line, @*Item) = #False Or *Item = 0
                  ; In case of failure, search backward, but go as far as possible (so we jump to the beginning keyword always then)
                  While MatchKeywordBackward(@*ActiveSource\Parser, @OriginalLine, @*OriginalItem) And *OriginalItem ; *Item is zero if no matches needed
                    *Item = *OriginalItem
                    Line  = OriginalLine
                  Wend
                EndIf
              EndIf
              
              ; jump there
              If *Item
                SendEditorMessage(#SCI_GOTOPOS, SendEditorMessage(#SCI_POSITIONFROMLINE, Line) + *Item\Position)
                SendEditorMessage(#SCI_ENSUREVISIBLE, line, 0)
                
                UpdateCursorPosition()
              EndIf
              
            EndIf
          EndIf
        EndIf
      EndIf
    EndIf
    
  EndProcedure
  
  ; Check if zoom level has really changed, and if so, apply it to all open files
  Procedure HandleZoomChange()
    Protected NewZoom
    
    If *ActiveSource And *ActiveSource\IsForm = 0 And *ActiveSource <> *ProjectInfo
      NewZoom = SendEditorMessage(#SCI_GETZOOM)
      If NewZoom <> CurrentZoom
        SynchronizingZoom = #True
        ForEach FileList()
          If FileList()\IsForm = 0 And @FileList() <> *ProjectInfo And @FileList() <> *ActiveSource
            ScintillaSendMessage(FileList()\EditorGadget, #SCI_SETZOOM, NewZoom)
          EndIf
        Next
        ChangeCurrentElement(FileList(), *ActiveSource)
        CurrentZoom = NewZoom
        SynchronizingZoom = #False
      EndIf
    EndIf
  EndProcedure
  
  ; This is used by the Template/ MacroError windows
  ProcedureDLL EmptyScintillaCallback(EditorGadget, *scinotify.SCNotification)
    ;
    ; Empty scintillacallback. Needed because the scintilla lib on windows can not do
    ; without one!
    ;
  EndProcedure
  
  ; [ZC-SpeedPanels] while typing, the Procedure Browser, Variable Viewer and Issues list were rebuilt on
  ; every line change and every Enter (the Variable Viewer goes through every project file). Now they are
  ; rebuilt once, #ZC_PanelsDelay ms after the last change (see #TIMER_ZCPanels in UserInterface.pb).
  #ZC_PanelsDelay = 300
  
  Procedure ZC_PanelsLater()
    RemoveWindowTimer(#WINDOW_Main, #TIMER_ZCPanels)				; start the wait again
    AddWindowTimer(#WINDOW_Main, #TIMER_ZCPanels, #ZC_PanelsDelay)
  EndProcedure
  ; [ZC-SpeedPanels] end
  
  CompilerIf #ZC_Links	; [ZC-Features] the web links, only when built in (to "; [ZC-Links] end")

  ; [ZC-Links] web addresses in the editor: underlined, Ctrl+click opens them in the browser.
  ; Only the lines on screen are looked at, on each SCN_UPDATEUI (typing, scrolling, switching files), and
  ; only when that text has changed: setting the underlines makes Scintilla send SCN_UPDATEUI again.
  Structure ZC_SciRange		; Sci_TextRange
    lMin.l
    lMax.l
    *pText
  EndStructure

  Global iZCLinkGadget.i, iZCLinkFrom.i, sZCLinkSeen.s	; what was looked at last time
  Global sZCLinkOpen.s									; the address Ctrl+clicked, opened when the mouse is let go

  ; the end of an address that starts at iStart (1-based) in sText: up to a space, quote or bracket,
  ; without full stops / commas etc. at the end ("see https://x.org/a." -> https://x.org/a)
  Procedure.i iZC_LinkEnd(sText.s, iStart.i)
    Protected iEnd.i = iStart, iLen.i = Len(sText), iC.i

    While iEnd <= iLen
      iC = Asc(Mid(sText, iEnd, 1))

      If iC <= 32 Or iC >= 127 Or FindString(~"\"'<>()[]{}`|", Chr(iC))
        Break
      EndIf

      iEnd + 1
    Wend

    While iEnd > iStart And FindString(".,;:!?", Mid(sText, iEnd - 1, 1))
      iEnd - 1
    Wend

    ProcedureReturn iEnd		; the first character after it
  EndProcedure

  ; underlines one kind of address (sStart = "http://", "https://" or "www.") in the text on screen
  Procedure ZC_LinkFind(EditorGadget, sText.s, sLow.s, sStart.s, iFrom.i)
    Protected iPos.i = 1, iEnd.i, iBefore.i

    Repeat
      iPos = FindString(sLow, sStart, iPos)

      If iPos = 0
        Break
      EndIf

      If iPos > 1
        iBefore = Asc(Mid(sLow, iPos - 1, 1))
      Else
        iBefore = 32
      EndIf

      ; "www." only on its own (not the www. inside https://www.x.org, already done) and not in a longer word
      If sStart <> "www." Or (iBefore <> '/' And iBefore <> '.' And (iBefore < 'a' Or iBefore > 'z') And (iBefore < '0' Or iBefore > '9'))
        iEnd = iZC_LinkEnd(sText, iPos)

        If iEnd - iPos > Len(sStart)			; something after the start
          ScintillaSendMessage(EditorGadget, #SCI_INDICATORFILLRANGE, iFrom + iPos - 1, iEnd - iPos)
        EndIf

        iPos = iEnd
      Else
        iPos + Len(sStart)
      EndIf

    ForEver

  EndProcedure

  Procedure ZC_LinksMark(EditorGadget)
    Protected iFirst.i, iLast.i, iFrom.i, iTo.i, *pText, stRange.ZC_SciRange, sText.s, sLow.s

    ; [ZC-LinksPref] off in Preferences > Editor: the underlines taken off once per editor (they may be there from
    ; before the box was unticked), then nothing more is done. -EditorGadget marks "cleared, off".
    If iZCLinks = 0

      If iZCLinkGadget <> -EditorGadget
        ScintillaSendMessage(EditorGadget, #SCI_SETINDICATORCURRENT, #INDICATOR_ZCLink, 0)
        ScintillaSendMessage(EditorGadget, #SCI_INDICATORCLEARRANGE, 0, ScintillaSendMessage(EditorGadget, #SCI_GETLENGTH, 0, 0))
        iZCLinkGadget	= -EditorGadget
        sZCLinkSeen		= ""
      EndIf

      ProcedureReturn
    EndIf

    iFirst	= ScintillaSendMessage(EditorGadget, #SCI_DOCLINEFROMVISIBLE, ScintillaSendMessage(EditorGadget, #SCI_GETFIRSTVISIBLELINE, 0, 0), 0)
    iLast	= ScintillaSendMessage(EditorGadget, #SCI_DOCLINEFROMVISIBLE, ScintillaSendMessage(EditorGadget, #SCI_GETFIRSTVISIBLELINE, 0, 0) + ScintillaSendMessage(EditorGadget, #SCI_LINESONSCREEN, 0, 0) + 1, 0)
    iFrom	= ScintillaSendMessage(EditorGadget, #SCI_POSITIONFROMLINE, iFirst, 0)
    iTo		= ScintillaSendMessage(EditorGadget, #SCI_GETLINEENDPOSITION, iLast, 0)

    If iTo <= iFrom
      ProcedureReturn
    EndIf

    *pText = AllocateMemory(iTo - iFrom + 1)

    If *pText = 0
      ProcedureReturn
    EndIf

    stRange\lMin	= iFrom
    stRange\lMax	= iTo
    stRange\pText	= *pText
    ScintillaSendMessage(EditorGadget, #SCI_GETTEXTRANGE, 0, @stRange)
    sText = PeekS(*pText, iTo - iFrom, #PB_Ascii)		; one character per byte, so positions stay the same
    FreeMemory(*pText)

    If EditorGadget = iZCLinkGadget And iFrom = iZCLinkFrom And sText = sZCLinkSeen
      ProcedureReturn									; nothing new on screen
    EndIf

    iZCLinkGadget	= EditorGadget
    iZCLinkFrom		= iFrom
    sZCLinkSeen		= sText
    sLow			= LCase(sText)

    ScintillaSendMessage(EditorGadget, #SCI_SETINDICATORCURRENT, #INDICATOR_ZCLink, 0)
    ScintillaSendMessage(EditorGadget, #SCI_INDICATORCLEARRANGE, iFrom, iTo - iFrom)

    If FindString(sLow, "http") Or FindString(sLow, "www.")
      ZC_LinkFind(EditorGadget, sText, sLow, "https://",	iFrom)
      ZC_LinkFind(EditorGadget, sText, sLow, "http://",	iFrom)
      ZC_LinkFind(EditorGadget, sText, sLow, "www.",		iFrom)
    EndIf

  EndProcedure

  ; the address under the position (Ctrl+click), "" when there is none
  Procedure.s sZC_LinkAt(EditorGadget, iPos.i)
    Protected iStart.i, iEnd.i, *pText, stRange.ZC_SciRange, sLink.s

    If ScintillaSendMessage(EditorGadget, #SCI_INDICATORVALUEAT, #INDICATOR_ZCLink, iPos) = 0
      ProcedureReturn ""
    EndIf

    iStart	= ScintillaSendMessage(EditorGadget, #SCI_INDICATORSTART, #INDICATOR_ZCLink, iPos)
    iEnd	= ScintillaSendMessage(EditorGadget, #SCI_INDICATOREND,   #INDICATOR_ZCLink, iPos)

    If iEnd <= iStart Or iEnd - iStart > 2000
      ProcedureReturn ""
    EndIf

    *pText = AllocateMemory(iEnd - iStart + 1)

    If *pText
      stRange\lMin	= iStart
      stRange\lMax	= iEnd
      stRange\pText	= *pText
      ScintillaSendMessage(EditorGadget, #SCI_GETTEXTRANGE, 0, @stRange)
      sLink = PeekS(*pText, iEnd - iStart, #PB_Ascii)
      FreeMemory(*pText)
    EndIf

    If LCase(Left(sLink, 4)) = "www."
      sLink = "https://" + sLink
    EndIf

    ProcedureReturn sLink
  EndProcedure

  ; [ZC-LinkSafe] added 04/12/2026 - the address without ?... and #..., and its last part (the file name, "" = none)
  Procedure.s sZC_LinkBare(sLink.s)
    Protected iPos.i = FindString(sLink, "#")

    If iPos : sLink = Left(sLink, iPos - 1) : EndIf
    iPos = FindString(sLink, "?")
    If iPos : sLink = Left(sLink, iPos - 1) : EndIf
    ProcedureReturn sLink
  EndProcedure

  ; [ZC-LinkSafe] the page a download is on: GitHub's release page, or the folder the file is in
  Procedure.s sZC_LinkPage(sLink.s)
    Protected sBare.s = sZC_LinkBare(sLink), sLow.s, sPath.s, iCount.i, iIdx.i, sOwner.s, sRepo.s

    sLow = LCase(sBare)

    If Left(sLow, 23) = "https://api.github.com/" And LCase(StringField(Mid(sBare, 24), 1, "/")) = "repos"	; the API: the same thing on github.com
      sPath	= Mid(sBare, 24)
      sOwner	= StringField(sPath, 2, "/")
      sRepo	= StringField(sPath, 3, "/")

      If LCase(StringField(sPath, 4, "/")) = "releases"
        If LCase(StringField(sPath, 5, "/")) = "latest" : ProcedureReturn "https://github.com/" + sOwner + "/" + sRepo + "/releases/latest" : EndIf
        If LCase(StringField(sPath, 5, "/")) = "tags" And StringField(sPath, 6, "/") <> "" : ProcedureReturn "https://github.com/" + sOwner + "/" + sRepo + "/releases/tag/" + StringField(sPath, 6, "/") : EndIf
        ProcedureReturn "https://github.com/" + sOwner + "/" + sRepo + "/releases"
      EndIf

      ProcedureReturn "https://github.com/" + sOwner + "/" + sRepo
    EndIf

    If Left(sLow, 19) = "https://github.com/"
      sPath	= Mid(sBare, 20)
      iCount	= CountString(sPath, "/") + 1

      If LCase(StringField(sPath, 3, "/")) = "releases"

        If LCase(StringField(sPath, 4, "/")) = "latest" And LCase(StringField(sPath, 5, "/")) = "download"		; /releases/latest/download/x.exe
          ProcedureReturn "https://github.com/" + StringField(sPath, 1, "/") + "/" + StringField(sPath, 2, "/") + "/releases/latest"
        ElseIf LCase(StringField(sPath, 4, "/")) = "download" And iCount >= 6								; /releases/download/TAG/x.exe
          ProcedureReturn "https://github.com/" + StringField(sPath, 1, "/") + "/" + StringField(sPath, 2, "/") + "/releases/tag/" + StringField(sPath, 5, "/")
        EndIf

      EndIf

    EndIf

    iIdx = Len(sBare)		; anywhere else: the folder it is in

    While iIdx > 0 And Mid(sBare, iIdx, 1) <> "/"
      iIdx - 1
    Wend

    If iIdx > 8		; past "https://"
      ProcedureReturn Left(sBare, iIdx)
    EndIf

    ProcedureReturn sLink
  EndProcedure

  ; opens the address in the default browser
  ; [ZC-LinkSafe] changed 04/12/2026 - a link to a program or an archive (.exe, .msi, .zip ...) or to GitHub's API asks first:
  ; Yes = the page it is on (GitHub's release page), No = the link itself, Cancel = nothing
  Procedure ZC_LinkOpen(sLink.s)
    Protected sBare.s = sZC_LinkBare(sLink), sFile.s, sExt.s, sPage.s, iAnswer.i, bApi.b

    sFile	= StringField(sBare, CountString(sBare, "/") + 1, "/")	; its last part
    sExt	= LCase(GetExtensionPart(sFile))
    bApi	= Bool(Left(LCase(sBare), 23) = "https://api.github.com/")

    If bApi Or (sExt <> "" And FindString(",exe,msi,msix,appx,bat,cmd,com,ps1,vbs,vbe,wsf,scr,dll,jar,reg,zip,7z,rar,cab,iso,", "," + sExt + ","))
      sPage = sZC_LinkPage(sLink)

      If bApi
        iAnswer = MessageRequester("Open link", "This is GitHub's API - a browser shows it as raw data:" + #LF$ + sLink + #LF$ + #LF$ + "Yes = open the page on github.com instead:" + #LF$ + sPage + #LF$ + #LF$ + "No = open the API address anyway" + #LF$ + "Cancel = nothing", #PB_MessageRequester_YesNoCancel | #PB_MessageRequester_Info)
      Else
        iAnswer = MessageRequester("Open link - this downloads a file", "This link downloads " + sFile + " - " + UCase(sExt) + " files can run programs on your PC:" + #LF$ + sLink + #LF$ + #LF$ + "Yes = open the page it is on instead, to see what it is first:" + #LF$ + sPage + #LF$ + #LF$ + "No = download " + sFile + #LF$ + "Cancel = nothing", #PB_MessageRequester_YesNoCancel | #PB_MessageRequester_Warning)
      EndIf

      Select iAnswer
        Case #PB_MessageRequester_Yes	: sLink = sPage
        Case #PB_MessageRequester_No	; the link as it is
        Default							: ProcedureReturn
      EndSelect

    EndIf

    CompilerIf #CompileWindows
      RunProgram(sLink)
    CompilerElseIf #CompileMac
      RunProgram("open", sLink, "")
    CompilerElse
      RunProgram("xdg-open", sLink, "")
    CompilerEndIf

    ChangeStatus("Opened " + sLink, 3000)
  EndProcedure
  ; [ZC-Links] end

  CompilerEndIf	; [ZC-Features] #ZC_Links

	CompilerIf #ZC_Swatches	; [ZC-Features] the colour swatches, only when built in (to "; [ZC-Swatch] end")

	; [ZC-Swatch] added 15/11/2026 - colour values in the editor get a box in their own colour round them:
	;   RGB(r, g, b) / RGBA(r, g, b, a) with plain numbers (decimal or $hex), and $BBGGRR (6 hex digits) on a
	;   line that mentions a colour (Color, Colour, RGB, Fore, Back). Ctrl+click on one opens the colour
	;   picker; the colour picked is written back in the same form. Like the web links: only the lines on
	;   screen are looked at, on each SCN_UPDATEUI, and only when that text has changed.
	#ZC_Swatch_Alpha = 70		; the fill (0-255); the outline is solid

	Structure ZC_SwatchRange	; Sci_TextRange
		lMin.l
		lMax.l
		*pText
	EndStructure

	; [ZC-Switches] Global iZCSwatches (1 = on) moved to Common.pb: Preferences.pb reads it before this file
	Global iZCSwatchGadget.i, iZCSwatchFrom.i, sZCSwatchSeen.s	; what was looked at last time
	Global iZCSwatchPickGadget.i, iZCSwatchPickPos.i = -1	; the swatch Ctrl+clicked, picked when the mouse is let go (-1 = none)

	; #True when the character before iPos (1 based) in sLow can't be part of a name
	Procedure.b bZC_SwatchWordStart(sLow.s, iPos.i)
		Protected sChar.s

		If iPos <= 1
			ProcedureReturn #True
		EndIf

		sChar = Mid(sLow, iPos - 1, 1)
		ProcedureReturn Bool(FindString("abcdefghijklmnopqrstuvwxyz0123456789_$#*\", sChar) = 0)
	EndProcedure

	; one RGB() argument: a plain number 0-255 (decimal or $hex), -1 = not a plain number
	Procedure.i iZC_SwatchByte(sArg.s)
		Protected iPos.i, sChar.s, sDigits.s = "0123456789"

		sArg = Trim(ReplaceString(sArg, #TAB$, " "))

		If Left(sArg, 1) = "$"
			sDigits = "0123456789abcdef"
			iPos	= 2
		Else
			iPos	= 1
		EndIf

		If iPos > Len(sArg) Or Len(sArg) > 9
			ProcedureReturn -1
		EndIf

		While iPos <= Len(sArg)
			sChar = Mid(sArg, iPos, 1)

			If FindString(sDigits, sChar) = 0
				ProcedureReturn -1
			EndIf

			iPos + 1
		Wend

		iPos = Val(sArg)

		If iPos > 255
			iPos = 255
		EndIf

		ProcedureReturn iPos
	EndProcedure

	; boxes one swatch (iStart 1 based in the text on screen, iLen characters) in its colour
	Procedure ZC_SwatchBox(EditorGadget, iFrom.i, iStart.i, iLen.i, iColour.i)
		ScintillaSendMessage(EditorGadget, #SCI_SETINDICATORVALUE, (iColour & $FFFFFF) | #SC_INDICVALUEBIT, 0)
		ScintillaSendMessage(EditorGadget, #SCI_INDICATORFILLRANGE, iFrom + iStart - 1, iLen)
	EndProcedure

	; the RGB( and RGBA( calls in the text on screen
	Procedure ZC_SwatchFindRGB(EditorGadget, sLow.s, iFrom.i)
		Protected iPos.i = 1, iOpen.i, iClose.i, iArgs.i, iR.i, iG.i, iB.i, sArgs.s

		Repeat
			iPos = FindString(sLow, "rgb", iPos)

			If iPos = 0
				Break
			EndIf

			If Mid(sLow, iPos + 3, 1) = "("
				iOpen = iPos + 3
			ElseIf Mid(sLow, iPos + 3, 2) = "a("
				iOpen = iPos + 4
			Else
				iOpen = 0
			EndIf

			If iOpen And bZC_SwatchWordStart(sLow, iPos)
				iClose = FindString(sLow, ")", iOpen)

				If iClose And iClose - iOpen < 60 And FindString(Mid(sLow, iOpen + 1, iClose - iOpen - 1), "(") = 0
					sArgs = Mid(sLow, iOpen + 1, iClose - iOpen - 1)
					iArgs = CountString(sArgs, ",") + 1
					iR = iZC_SwatchByte(StringField(sArgs, 1, ","))
					iG = iZC_SwatchByte(StringField(sArgs, 2, ","))
					iB = iZC_SwatchByte(StringField(sArgs, 3, ","))

					If iR >= 0 And iG >= 0 And iB >= 0 And ((iOpen = iPos + 3 And iArgs = 3) Or (iOpen = iPos + 4 And iArgs = 4))
						ZC_SwatchBox(EditorGadget, iFrom, iPos, iClose - iPos + 1, RGB(iR, iG, iB))
					EndIf

					iPos = iClose
				EndIf

			EndIf

			iPos + 3
		ForEver

	EndProcedure

	; the $BBGGRR values (6 hex digits) on lines that mention a colour
	Procedure ZC_SwatchFindHex(EditorGadget, sLow.s, iFrom.i)
		Protected iPos.i = 1, iEnd.i, iLineStart.i, iLineEnd.i, sLine.s, sHex.s = "0123456789abcdef"

		Repeat
			iPos = FindString(sLow, "$", iPos)

			If iPos = 0
				Break
			EndIf

			iEnd = iPos + 1

			While iEnd <= Len(sLow) And FindString(sHex, Mid(sLow, iEnd, 1))
				iEnd + 1
			Wend

			; exactly 6 digits, not followed by more of a name
			If iEnd - iPos = 7 And FindString("ghijklmnopqrstuvwxyz_", Mid(sLow, iEnd, 1)) = 0 And bZC_SwatchWordStart(sLow, iPos)
				iLineStart	= iPos

				While iLineStart > 1 And Mid(sLow, iLineStart - 1, 1) <> #LF$
					iLineStart - 1
				Wend

				iLineEnd = FindString(sLow, #LF$, iPos)

				If iLineEnd = 0
					iLineEnd = Len(sLow) + 1
				EndIf

				sLine = Mid(sLow, iLineStart, iLineEnd - iLineStart)

				If FindString(sLine, "colo") Or FindString(sLine, "rgb") Or FindString(sLine, "fore") Or FindString(sLine, "back")
					ZC_SwatchBox(EditorGadget, iFrom, iPos, 7, Val(Mid(sLow, iPos, 7)))
				EndIf

			EndIf

			iPos = iEnd
		ForEver

	EndProcedure

	Procedure ZC_SwatchMark(EditorGadget)
		Protected iFirst.i, iLast.i, iFrom.i, iTo.i, *pText, stRange.ZC_SwatchRange, sText.s

		; off: the boxes taken off once per editor, then nothing more is done (-EditorGadget = "cleared, off")
		If iZCSwatches = 0

			If iZCSwatchGadget <> -EditorGadget
				ScintillaSendMessage(EditorGadget, #SCI_SETINDICATORCURRENT, #INDICATOR_ZCSwatch, 0)
				ScintillaSendMessage(EditorGadget, #SCI_INDICATORCLEARRANGE, 0, ScintillaSendMessage(EditorGadget, #SCI_GETLENGTH, 0, 0))
				iZCSwatchGadget	= -EditorGadget
				sZCSwatchSeen	= ""
			EndIf

			ProcedureReturn
		EndIf

		iFirst	= ScintillaSendMessage(EditorGadget, #SCI_DOCLINEFROMVISIBLE, ScintillaSendMessage(EditorGadget, #SCI_GETFIRSTVISIBLELINE, 0, 0), 0)
		iLast	= ScintillaSendMessage(EditorGadget, #SCI_DOCLINEFROMVISIBLE, ScintillaSendMessage(EditorGadget, #SCI_GETFIRSTVISIBLELINE, 0, 0) + ScintillaSendMessage(EditorGadget, #SCI_LINESONSCREEN, 0, 0) + 1, 0)
		iFrom	= ScintillaSendMessage(EditorGadget, #SCI_POSITIONFROMLINE, iFirst, 0)
		iTo		= ScintillaSendMessage(EditorGadget, #SCI_GETLINEENDPOSITION, iLast, 0)

		If iTo <= iFrom
			ProcedureReturn
		EndIf

		*pText = AllocateMemory(iTo - iFrom + 1)

		If *pText = 0
			ProcedureReturn
		EndIf

		stRange\lMin	= iFrom
		stRange\lMax	= iTo
		stRange\pText	= *pText
		ScintillaSendMessage(EditorGadget, #SCI_GETTEXTRANGE, 0, @stRange)
		sText = LCase(PeekS(*pText, iTo - iFrom, #PB_Ascii))		; one character per byte, so positions stay the same
		FreeMemory(*pText)

		If EditorGadget = iZCSwatchGadget And iFrom = iZCSwatchFrom And sText = sZCSwatchSeen
			ProcedureReturn											; nothing new on screen
		EndIf

		iZCSwatchGadget	= EditorGadget
		iZCSwatchFrom	= iFrom
		sZCSwatchSeen	= sText

		ScintillaSendMessage(EditorGadget, #SCI_SETINDICATORCURRENT, #INDICATOR_ZCSwatch, 0)
		ScintillaSendMessage(EditorGadget, #SCI_INDICATORCLEARRANGE, iFrom, iTo - iFrom)

		If FindString(sText, "rgb")
			ZC_SwatchFindRGB(EditorGadget, sText, iFrom)
		EndIf

		If FindString(sText, "$")
			ZC_SwatchFindHex(EditorGadget, sText, iFrom)
		EndIf

	EndProcedure

	; Ctrl+click let go on a swatch: the colour picker, and the colour picked written back in the same form
	Procedure ZC_SwatchPick(EditorGadget, iPos.i)
		Protected iStart.i, iEnd.i, iColour.i, iNew.i, *pText, stRange.ZC_SwatchRange, sOld.s, sNew.s, sArgs.s

		If ScintillaSendMessage(EditorGadget, #SCI_INDICATORVALUEAT, #INDICATOR_ZCSwatch, iPos) = 0
			ProcedureReturn
		EndIf

		iStart	= ScintillaSendMessage(EditorGadget, #SCI_INDICATORSTART, #INDICATOR_ZCSwatch, iPos)
		iEnd	= ScintillaSendMessage(EditorGadget, #SCI_INDICATOREND,   #INDICATOR_ZCSwatch, iPos)

		If iEnd <= iStart Or iEnd - iStart > 80
			ProcedureReturn
		EndIf

		*pText = AllocateMemory(iEnd - iStart + 1)

		If *pText = 0
			ProcedureReturn
		EndIf

		stRange\lMin	= iStart
		stRange\lMax	= iEnd
		stRange\pText	= *pText
		ScintillaSendMessage(EditorGadget, #SCI_GETTEXTRANGE, 0, @stRange)
		sOld = PeekS(*pText, iEnd - iStart, #PB_Ascii)
		FreeMemory(*pText)

		iColour	= ScintillaSendMessage(EditorGadget, #SCI_INDICATORVALUEAT, #INDICATOR_ZCSwatch, iPos) & $FFFFFF
		iNew	= ColorRequester(iColour)

		If iNew = -1 Or iNew = iColour
			ProcedureReturn											; cancelled, or the same colour
		EndIf

		If Left(sOld, 1) = "$"
			sNew = "$" + RSet(Hex(iNew & $FFFFFF), 6, "0")
		ElseIf LCase(Left(sOld, 5)) = "rgba("
			sArgs	= Mid(sOld, 6, Len(sOld) - 6)
			sNew	= Left(sOld, 5) + Str(Red(iNew)) + ", " + Str(Green(iNew)) + ", " + Str(Blue(iNew)) + ", " + Trim(StringField(sArgs, 4, ",")) + ")"
		Else
			sNew = Left(sOld, 4) + Str(Red(iNew)) + ", " + Str(Green(iNew)) + ", " + Str(Blue(iNew)) + ")"
		EndIf

		ScintillaSendMessage(EditorGadget, #SCI_BEGINUNDOACTION, 0, 0)
		ScintillaSendMessage(EditorGadget, #SCI_SETTARGETSTART, iStart, 0)
		ScintillaSendMessage(EditorGadget, #SCI_SETTARGETEND, iEnd, 0)
		ScintillaSendMessage(EditorGadget, #SCI_REPLACETARGET, -1, ToUTF8(sNew))
		ScintillaSendMessage(EditorGadget, #SCI_ENDUNDOACTION, 0, 0)
		sZCSwatchSeen = ""											; boxed again in the new colour
		ChangeStatus("Colour changed to " + sNew, 3000)
	EndProcedure
	; the Ctrl+click remembered on SCN_INDICATORRELEASE: the extra cursor it made dropped, then the picker
	Procedure ZC_SwatchPickPending()
		Protected iGadget.i = iZCSwatchPickGadget, iPos.i = iZCSwatchPickPos

		If iPos < 0
			ProcedureReturn
		EndIf

		iZCSwatchPickPos = -1		; first: the picker's own events must not open it again
		ScintillaSendMessage(iGadget, #SCI_SETEMPTYSELECTION, ScintillaSendMessage(iGadget, #SCI_GETCURRENTPOS, 0, 0), 0)
		ZC_SwatchPick(iGadget, iPos)
	EndProcedure
	; [ZC-Swatch] end

	CompilerEndIf	; [ZC-Features] #ZC_Swatches

	CompilerIf #ZC_Sticky	; [ZC-Features] the sticky procedure line, only when built in (to "; [ZC-Sticky] end")

	; [ZC-Sticky] added 16/11/2026 - when the view is scrolled down inside a procedure, so that its Procedure
	; line is off the top, that line is shown in the status bar ("in: Procedure.s sName(sText.s)"), so you
	; always know which procedure you are looking at. Looked at on each SCN_UPDATEUI, worked out again only
	; when the top line or the text length changes; it looks back at most #ZC_Sticky_MaxBack lines.
	#ZC_Sticky_MaxBack	= 3000		; lines looked back for the Procedure line
	#ZC_Sticky_Field	= 2			; the status bar field (added after the message field, so field 1 stays)
	#ZC_Sticky_MaxLen	= 90		; longer lines are cut, with "..."

	Structure ZC_StickyRange	; Sci_TextRange
		lMin.l
		lMax.l
		*pText
	EndStructure

	; [ZC-Switches] Global iZCSticky (1 = on) moved to Common.pb: Preferences.pb reads it before this file
	Global iZCStickyGadget.i, iZCStickyTop.i = -1, iZCStickyLength.i, sZCStickyShown.s, iZCStickyBar.i	; what was looked at / shown last, and on which status bar

	; the text from iFrom to iTo (bytes) of an editor
	Procedure.s sZC_StickyText(EditorGadget, iFrom.i, iTo.i)
		Protected *pText, stRange.ZC_StickyRange, sText.s

		If iTo <= iFrom
			ProcedureReturn ""
		EndIf

		*pText = AllocateMemory(iTo - iFrom + 1)

		If *pText
			stRange\lMin	= iFrom
			stRange\lMax	= iTo
			stRange\pText	= *pText
			ScintillaSendMessage(EditorGadget, #SCI_GETTEXTRANGE, 0, @stRange)
			sText = PeekS(*pText, iTo - iFrom, #PB_UTF8 | #PB_ByteLength)
			FreeMemory(*pText)
		EndIf

		ProcedureReturn sText
	EndProcedure

	Procedure ZC_StickyUpdate(EditorGadget)
		Protected iTop.i, iLength.i, iLine.i, iStop.i, iStart.i, iEnd.i, sWord.s, sShow.s, iQuote.i, iPos.i, sChar.s

		If IsStatusBar(#STATUSBAR) = 0
			ProcedureReturn
		EndIf

		If iZCSticky = 0											; [ZC-Switches] changed - switched off: the field emptied once

			If sZCStickyShown <> ""
				sZCStickyShown = ""
				ZC_SBLog("Sticky  (cleared)")	; [ZC-SBLog] added 19/12/2026
				StatusBarText(#STATUSBAR, #ZC_Sticky_Field, "", #PB_StatusBar_BorderLess)
			EndIf

			ProcedureReturn
		EndIf

		iTop	= ScintillaSendMessage(EditorGadget, #SCI_DOCLINEFROMVISIBLE, ScintillaSendMessage(EditorGadget, #SCI_GETFIRSTVISIBLELINE, 0, 0), 0)
		iLength	= ScintillaSendMessage(EditorGadget, #SCI_GETLENGTH, 0, 0)

		If StatusBarID(#STATUSBAR) <> iZCStickyBar				; the status bar was made again (GUI rebuilt): it is empty
			iZCStickyBar	= StatusBarID(#STATUSBAR)
			iZCStickyTop	= -1
			sZCStickyShown	= "-"
		EndIf

		If EditorGadget = iZCStickyGadget And iTop = iZCStickyTop And iLength = iZCStickyLength
			ProcedureReturn											; same place, same text: nothing to do
		EndIf

		iZCStickyGadget	= EditorGadget
		iZCStickyTop	= iTop
		iZCStickyLength	= iLength

		; back from the line above the top: a Procedure line = inside it, an EndProcedure line = not in one
		iStop = iTop - #ZC_Sticky_MaxBack

		If iStop < 0
			iStop = 0
		EndIf

		For iLine = iTop - 1 To iStop Step -1
			iStart	= ScintillaSendMessage(EditorGadget, #SCI_GETLINEINDENTPOSITION, iLine, 0)
			iEnd	= ScintillaSendMessage(EditorGadget, #SCI_GETLINEENDPOSITION, iLine, 0)

			If iEnd - iStart >= 9
				sWord = LCase(sZC_StickyText(EditorGadget, iStart, iStart + 15))

				If Left(sWord, 12) = "endprocedure"
					Break
				ElseIf Left(sWord, 9) = "procedure" And Left(sWord, 15) <> "procedurereturn"
					sShow = sZC_StickyText(EditorGadget, iStart, iEnd)

					; without its comment (a ; outside a string)
					For iPos = 1 To Len(sShow)
						sChar = Mid(sShow, iPos, 1)

						If sChar = #DQUOTE$
							iQuote ! 1
						ElseIf sChar = ";" And iQuote = 0
							sShow = Left(sShow, iPos - 1)
							Break
						EndIf

					Next

					sShow = Trim(ReplaceString(sShow, #TAB$, " "))

					If Len(sShow) > #ZC_Sticky_MaxLen
						sShow = Left(sShow, #ZC_Sticky_MaxLen - 3) + "..."
					EndIf

					sShow = "in: " + sShow
					Break
				EndIf

			EndIf

		Next

		If sShow <> sZCStickyShown								; only when it changes (the dark status bar repaints)
			sZCStickyShown = sShow
			ZC_SBLog("Sticky  " + sShow)	; [ZC-SBLog] added 19/12/2026
			StatusBarText(#STATUSBAR, #ZC_Sticky_Field, sShow, #PB_StatusBar_BorderLess)
		EndIf

	EndProcedure
	; [ZC-Sticky] end

	CompilerEndIf	; [ZC-Features] #ZC_Sticky

	; [ZC-ColourAhead] added 23/11/2026 ------------------------------------------------------------------
	; Scintilla colours from the top down, only as far as is needed to show the view. Jumping far down a big file
	; (e.g. 4700 lines) then colours everything above in one go: 1 - 2 seconds of a frozen editor. So the active
	; file is coloured in the background instead, a piece at a time on a timer (#ZC_Ahead_WorkMs of work per tick,
	; the piece grows or shrinks to fit), through the same SCN_STYLENEEDED code as the view uses. It starts when
	; a file shows lines not yet coloured (SCN_UPDATEUI), waits #ZC_Ahead_PauseMs after typing, and stops when the
	; whole file is coloured.
	#ZC_Ahead_TickMs	= 30		; the timer
	#ZC_Ahead_PauseMs	= 800		; ms after the last typed change before colouring on
	#ZC_Ahead_WorkMs	= 25		; the work wanted per tick
	#ZC_Ahead_MinLines	= 25		; the smallest piece
	#ZC_Ahead_MaxLines	= 2000		; the biggest piece

	Global gbZCAheadOn.b		= #False	; the timer is running
	Global gbZCAheadBusy.b		= #False	; #True while a piece is being coloured (its case corrections aren't typing)
	Global giZCAheadLines.i		= 100		; lines coloured per tick (adjusted to #ZC_Ahead_WorkMs)
	Global gqZCAheadLastEdit.q	= 0			; ElapsedMilliseconds() of the last typed change

	Declare ZC_ColourAheadTick()

	Procedure ZC_ColourAheadStop()
		If gbZCAheadOn
			RemoveWindowTimer(#WINDOW_Main, #TIMER_ZCColourAhead)
			UnbindEvent(#PB_Event_Timer, @ZC_ColourAheadTick(), #WINDOW_Main, #TIMER_ZCColourAhead)
			gbZCAheadOn = #False
		EndIf
	EndProcedure

	; one tick: the next piece of the active file coloured, or the timer stopped when it is all done
	Procedure ZC_ColourAheadTick()
		Protected iGadget.i, iLength.i, iEndStyled.i, iLine.i, iTo.i, qStart.q, qTook.q

		If *ActiveSource = 0 Or *ActiveSource\IsCode = 0 Or (EnableColoring = 0 And EnableCaseCorrection = 0)
			ZC_ColourAheadStop()
			ProcedureReturn
		EndIf

		If ElapsedMilliseconds() - gqZCAheadLastEdit < #ZC_Ahead_PauseMs		; still typing: wait
			ProcedureReturn
		EndIf

		iGadget = *ActiveSource\EditorGadget

		If IsGadget(iGadget) = 0
			ZC_ColourAheadStop()
			ProcedureReturn
		EndIf

		iLength		= ScintillaSendMessage(iGadget, #SCI_GETLENGTH,		0, 0)
		iEndStyled	= ScintillaSendMessage(iGadget, #SCI_GETENDSTYLED,	0, 0)

		If iEndStyled >= iLength		; all coloured
			ZC_ColourAheadStop()
			ProcedureReturn
		EndIf

		iLine	= ScintillaSendMessage(iGadget, #SCI_LINEFROMPOSITION,	iEndStyled,				0)
		iTo		= ScintillaSendMessage(iGadget, #SCI_POSITIONFROMLINE,	iLine + giZCAheadLines,	0)

		If iTo < 0 Or iTo > iLength		; (past the last line: -1)
			iTo = iLength
		EndIf

		qStart			= ElapsedMilliseconds()
		gbZCAheadBusy	= #True
		ScintillaSendMessage(iGadget, #SCI_COLOURISE, iEndStyled, iTo)		; -> SCN_STYLENEEDED, as for the view
		ZC_LoadTime("    colour ahead (bound timer)", qStart)	; [ZC-LoadCallbacks] added 19/12/2026
		gbZCAheadBusy	= #False
		qTook			= ElapsedMilliseconds() - qStart

		; the next piece sized to the time this one took
		If qTook > #ZC_Ahead_WorkMs * 2 And giZCAheadLines > #ZC_Ahead_MinLines
			giZCAheadLines / 2
		ElseIf qTook < #ZC_Ahead_WorkMs / 2 And giZCAheadLines < #ZC_Ahead_MaxLines
			giZCAheadLines * 2
		EndIf

	EndProcedure

	; called on SCN_UPDATEUI for the active editor: lines not coloured yet -> the timer starts
	Procedure ZC_ColourAheadCheck(iGadget.i)
		If gbZCAheadOn = #False And *ActiveSource And *ActiveSource\IsCode And iGadget = *ActiveSource\EditorGadget

			If ScintillaSendMessage(iGadget, #SCI_GETENDSTYLED, 0, 0) < ScintillaSendMessage(iGadget, #SCI_GETLENGTH, 0, 0)
				BindEvent(#PB_Event_Timer, @ZC_ColourAheadTick(), #WINDOW_Main, #TIMER_ZCColourAhead)
				AddWindowTimer(#WINDOW_Main, #TIMER_ZCColourAhead, #ZC_Ahead_TickMs)
				gbZCAheadOn = #True
			EndIf

		EndIf
	EndProcedure
	; [ZC-ColourAhead] end ----------------------------------------------------------------------------------

  ProcedureDLL ZC_SciCallBackInner(EditorGadget, *scinotify.SCNotification)	; [ZC-LoadCallbacks] 19/12/2026 was ScintillaCallBack(): the timing wrapper after it has that name now
	Protected qZCUi.q	; [ZC-LoadUpdateUI] added 19/12/2026
    Protected selStart, selEnd, OldLine$, HighlightLine$, anchorPos, currentPos, EndStyled, Modified	; [ZC-Merge2] upstream #579
    Protected position, line, firstLine, lastLine, cursorLine, CloseVisibleWindow, Prefix$
    Protected range.TextRange, lineNumber, *Buffer, reallength, *Debugger.DebuggerData, *ChangedSource.SourceFile
    Protected iZCPickFrom, iZCPickLine, iZCPickTo	; [ZC-Explicit] 18/12/2026 were undeclared (EnableExplicit)
    ; some functions here use ScintillaSendMessage instead of SendEditorMessage, because also not the
    ; active source may receive some events!
	Protected qZCProfAll.q	= ElapsedMilliseconds()		; [ZC-ScrollProf] added 23/11/2026 - the whole callback, timed (logged at its end)
	Protected qZCProfPart.q								; [ZC-ScrollProf] one part of SCN_UPDATEUI, timed
	Protected sZCProfWhat.s								; [ZC-ScrollProf] the notification's name for the log
	Protected iZCProfFrom.i								; [ZC-ScrollProf] STYLENEEDED: the line the colouring starts at

	CompilerIf #IsDebugMode		; [ZC-ScrollProf]

		If *scinotify\nmhdr\code = #SCN_STYLENEEDED
			iZCProfFrom = ScintillaSendMessage(EditorGadget, #SCI_LINEFROMPOSITION, ScintillaSendMessage(EditorGadget, #SCI_GETENDSTYLED, 0, 0), 0) + 1
		EndIf

	CompilerEndIf
    
    Select *scinotify\nmhdr\code
        
      Case #SCN_FOCUSIN
        ; Add the 4 main keyboard shortcuts (Ctrl+C,Ctrl+X,Ctrl+V,Ctrl+A) used by Scintilla component
        AddStringShortcuts()
        DualView_FocusIn(EditorGadget) ; [ZC-DualView] clicked into the other view: make it the active source
        
      Case #SCN_FOCUSOUT
        ; Remove the 4 main keyboard shortcuts (Ctrl+C,Ctrl+X,Ctrl+V,Ctrl+A) to restore the default StringGadget behavior
        DelStringShortcuts()
        
      Case #SCN_MODIFYATTEMPTRO
        ChangeStatus(Language("Debugger","EditError"), -1)
        CompilerIf #CompileWindows
          MessageBeep_(#MB_OK)
        CompilerEndIf
        
      Case #SCN_SAVEPOINTLEFT
        UpdateSourceStatus(-1)
        
      Case #SCN_SAVEPOINTREACHED
        UpdateSourceStatus(-1)

		If gbZCRestoringSave = #False	; [ZC-SpeedSavePoint] added - only a real save / open / undo back to the saved text

			CompilerIf #ZC_Minimap	; [ZC-Features]
				ZC_MinimapSavePoint(EditorGadget)	; [ZC-Minimap7] added - the minimap's "changed since saved" marks start again from here
			CompilerEndIf
			CompilerIf #ZC_ChangeBars	; [ZC-ChangeBars3] added - saved: the change bars turn green
				ZC_ChangeBars_SavePoint(EditorGadget)
			CompilerEndIf

		EndIf							; [ZC-SpeedSavePoint]
        
        ; [ZC-Merge2] #SCN_DOUBLECLICK as upstream has it now (#420: SelectOperandOnDoubleClick())
      Case #SCN_DOUBLECLICK
        If *ActiveSource And EditorGadget = *ActiveSource\EditorGadget And *ActiveSource\IsCode
          ; select only the operand under the mouse, not the whole 'a*b'
          SelectOperandOnDoubleClick(*scinotify\position)
          
          ; Note: This check is done in a separate event callback for linux,
          ;   as we have no way of knowing the modifier keys here in the
          ;   scintilla callback
          ;
          CompilerIf #CompileLinuxGtk = 0
            AutoCompleteKeywordInserted = 0
            
            ; Note: there is a focus problem when switching the active source from here
            ;       (the new file never gets the editing focus (though it is in the foreground)
            ;       To prevent this, defer the actual action to the main loop
            ;       See EventLoopCallback() in UserInterface.pb
            CtrlDoubleClickHappened = #True
          CompilerEndIf
        EndIf
        
      CompilerIf #ZC_Links Or #ZC_Swatches	; [ZC-Features] [ZC-Swatch] changed: was #ZC_Links only (the swatches use the same two notifications)
      Case 2023		; [ZC-Links] SCN_INDICATORCLICK: Ctrl+click on an underlined address
			CompilerIf #ZC_Links	; [ZC-Swatch] added
        If iZCLinks And *scinotify\modifiers & #SCMOD_CTRL		; [ZC-LinksPref] + iZCLinks
          sZCLinkOpen = sZC_LinkAt(EditorGadget, *scinotify\position)
        EndIf
			CompilerEndIf		; [ZC-Swatch] added

			CompilerIf #ZC_Swatches	; [ZC-Swatch] added - Ctrl+click on a colour swatch: picked when the mouse is let go
				If iZCSwatches And *scinotify\modifiers & #SCMOD_CTRL And ScintillaSendMessage(EditorGadget, #SCI_INDICATORVALUEAT, #INDICATOR_ZCSwatch, *scinotify\position)
					iZCSwatchPickGadget	= EditorGadget
					iZCSwatchPickPos	= *scinotify\position
				EndIf
			CompilerEndIf		; [ZC-Swatch]

      Case 2024		; [ZC-Links] SCN_INDICATORRELEASE: opened when the mouse is let go
			CompilerIf #ZC_Links	; [ZC-Swatch] added
        If sZCLinkOpen <> ""
					CompilerIf #ZC_MultiCursor	; [ZC-MultiCursor] added - drop the extra cursor the Ctrl+click made
						ScintillaSendMessage(EditorGadget, #SCI_SETEMPTYSELECTION, ScintillaSendMessage(EditorGadget, #SCI_GETCURRENTPOS, 0, 0), 0)
					CompilerEndIf		; [ZC-MultiCursor]
          ZC_LinkOpen(sZCLinkOpen)
          sZCLinkOpen = ""
        EndIf
			CompilerEndIf		; [ZC-Swatch] added

			CompilerIf #ZC_Swatches	; [ZC-Swatch] added
				ZC_SwatchPickPending()	; the colour picker, when a swatch was Ctrl+clicked
			CompilerEndIf		; [ZC-Swatch]
      CompilerEndIf	; [ZC-Features]

      Case #SCN_UPDATEUI
			qZCUi = ElapsedMilliseconds()	; [ZC-LoadUpdateUI] added 19/12/2026 - each part of SCN_UPDATEUI timed while a project loads
		ZC_ColourAheadCheck(EditorGadget)	; [ZC-ColourAhead] added - lines not coloured yet: colour them in the background
			ZC_LoadTime("    UPDATEUI: colour-ahead check", qZCUi) : qZCUi = ElapsedMilliseconds()	; [ZC-LoadUpdateUI] added 19/12/2026
		CompilerIf #ZC_Navigate		; [ZC-ScopeColour] added 25/11/2026 - the Globals on screen in gold
			ZC_Scope_Mark(EditorGadget)
		CompilerEndIf
			ZC_LoadTime("    UPDATEUI: Globals in gold (scope)", qZCUi) : qZCUi = ElapsedMilliseconds()	; [ZC-LoadUpdateUI] added 19/12/2026
		CompilerIf #ZC_Spell		; [ZC-Spell] added 25/11/2026 - misspelt words in comments and strings on screen
			ZC_Spell_Mark(EditorGadget)
		CompilerEndIf
			ZC_LoadTime("    UPDATEUI: spelling", qZCUi) : qZCUi = ElapsedMilliseconds()	; [ZC-LoadUpdateUI] added 19/12/2026
		CompilerIf #ZC_Rules		; [ZC-QuickFix] added 28/11/2026 - the cursor on a line with a Linter note: the light bulb in the status bar
			; ZC_QF_CaretHint(EditorGadget)	; [ZC-NoLintStatus] 10/12/2026 off: no Linter notes in the status bar

			If giZCLintHeldLine >= 0	; [ZC-LintHold] added 04/12/2026 - off the line whose new notes wait: shown in a second
				ZC_Rules_CaretMoved()
			EndIf

		CompilerEndIf
			ZC_LoadTime("    UPDATEUI: Linter bulb", qZCUi) : qZCUi = ElapsedMilliseconds()	; [ZC-LoadUpdateUI] added 19/12/2026
		CompilerIf #ZC_Snippets		; [ZC-SnipLeave] added 25/11/2026 - the cursor left the snippet being filled in: its boxes go
			If gbZCSnipOn
				ZC_Snip_CaretMoved(EditorGadget)
			EndIf
		CompilerEndIf
			ZC_LoadTime("    UPDATEUI: snippets", qZCUi) : qZCUi = ElapsedMilliseconds()	; [ZC-LoadUpdateUI] added 19/12/2026
		CompilerIf #ZC_ParamHint	; [ZC-ParamHint] added - the cursor moved: the lit parameter follows (or the tip goes)
			ZC_ParamHint_Update(#False)
		CompilerEndIf
			ZC_LoadTime("    UPDATEUI: parameter hint", qZCUi) : qZCUi = ElapsedMilliseconds()	; [ZC-LoadUpdateUI] added 19/12/2026
        CompilerIf #ZC_Links	; [ZC-Features]
			qZCProfPart = ElapsedMilliseconds()												; [ZC-ScrollProf]
        	ZC_LinksMark(EditorGadget)		; [ZC-Links] the addresses on screen underlined (scrolling too)
			ZC_DebugTime("Scroll", "  UPDATEUI: web links  (ZC_LinksMark)",		qZCProfPart, 5)	; [ZC-ScrollProf]
        CompilerEndIf
			ZC_LoadTime("    UPDATEUI: web links", qZCUi) : qZCUi = ElapsedMilliseconds()	; [ZC-LoadUpdateUI] added 19/12/2026
		CompilerIf #ZC_Swatches	; [ZC-Features]
			qZCProfPart = ElapsedMilliseconds()												; [ZC-ScrollProf]
			ZC_SwatchMark(EditorGadget)		; [ZC-Swatch] added - the colours on screen boxed in their own colour
			ZC_DebugTime("Scroll", "  UPDATEUI: colour swatches  (ZC_SwatchMark)",	qZCProfPart, 5)	; [ZC-ScrollProf]
		CompilerEndIf			; [ZC-Swatch]
			ZC_LoadTime("    UPDATEUI: colour swatches", qZCUi) : qZCUi = ElapsedMilliseconds()	; [ZC-LoadUpdateUI] added 19/12/2026
		CompilerIf #ZC_Sticky	; [ZC-Features]
			qZCProfPart = ElapsedMilliseconds()												; [ZC-ScrollProf]
			ZC_StickyUpdate(EditorGadget)	; [ZC-Sticky] added - the Procedure line in the status bar when it is off the top
			ZC_DebugTime("Scroll", "  UPDATEUI: sticky line  (ZC_StickyUpdate)",	qZCProfPart, 5)	; [ZC-ScrollProf]
		CompilerEndIf			; [ZC-Sticky]
			ZC_LoadTime("    UPDATEUI: in: Procedure (sticky)", qZCUi) : qZCUi = ElapsedMilliseconds()	; [ZC-LoadUpdateUI] added 19/12/2026
		CompilerIf #ZC_Minimap	; [ZC-Features]
			ZC_MinimapNudge()				; [ZC-Minimap] added - caret, scroll or text changed: the minimap follows
		CompilerEndIf
			ZC_LoadTime("    UPDATEUI: minimap", qZCUi) : qZCUi = ElapsedMilliseconds()	; [ZC-LoadUpdateUI] added 19/12/2026

        ; [ZC-SpeedScroll] changed: also sent for scrolling alone (updated = 4 / 8). Nothing below changes
        ; when the view only scrolls, so it is skipped then: 1 = SC_UPDATE_CONTENT, 2 = SC_UPDATE_SELECTION
        If *ActiveSource And *scinotify\updated & 3	; [ZC-SpeedScroll] was: If *ActiveSource
          selStart = SendEditorMessage(#SCI_GETSELECTIONSTART, 0, 0)
          selEnd = SendEditorMessage(#SCI_GETSELECTIONEND  , 0, 0)
          
          ; clear block selection stack on any manual change of the selection
          If *scinotify\updated = #SC_UPDATE_SELECTION And BlockSelectionUpdated = #False And LastElement(BlockSelectionStack())
            Debug "---- BlockSelectionStack clear ------"
            ClearList(BlockSelectionStack())
          EndIf
          ; reset the flag so the next selection change clears the block selection stack
          BlockSelectionUpdated = #False
          
          ; [ZC-SpeedFindBox] changed: only touch the checkbox when "is there a selection" changes. It was set on
          ; every caret move, and the dark theme repaints a checkbox at once when it is enabled / disabled.
          If IsWindow(#WINDOW_Find)
            If Bool(selStart <> selEnd) <> FindSelectionShown	; [ZC-SpeedFindBox] (-1 after the window opened: set once)
              FindSelectionShown = Bool(selStart <> selEnd)		; [ZC-SpeedFindBox]

							; [ZC-FindIn] changed: no selection any more: "Search in: Selection" goes back to the current file
							; (was: untick and grey out the "Selection only" box)
							If selStart = selEnd And GetGadgetState(#GADGET_Find_SearchIn) = 1	; [ZC-FindIn] 1 = selection
								SetGadgetState(#GADGET_Find_SearchIn, 0)							; [ZC-FindIn] 0 = current file
							EndIf

            EndIf																						; [ZC-SpeedFindBox]
          EndIf
			ZC_LoadTime("    UPDATEUI: Find window selection box", qZCUi) : qZCUi = ElapsedMilliseconds()	; [ZC-LoadUpdateUI] added 19/12/2026
          
          UpdateCursorPosition()
			ZC_LoadTime("    UPDATEUI: cursor position", qZCUi) : qZCUi = ElapsedMilliseconds()	; [ZC-LoadUpdateUI] added 19/12/2026
          
          ; [ZC-VarPick] a name selected on one line (e.g. double-clicked): pick its row in the Variable Viewer panel
          If iZCVarDebugWin And *scinotify\updated & 2 And selStart <> selEnd And selEnd - selStart < 100 And *ActiveSource\IsCode
            If SendEditorMessage(#SCI_LINEFROMPOSITION, selStart, 0) = SendEditorMessage(#SCI_LINEFROMPOSITION, selEnd, 0)
              GetSelection(@iZCPickLine, @iZCPickFrom, 0, @iZCPickTo)
              iZC_VarPick(Mid(GetLine(iZCPickLine - 1), iZCPickFrom, iZCPickTo - iZCPickFrom), *ActiveSource\FileName$, iZCPickLine)
            EndIf
          EndIf
			ZC_LoadTime("    UPDATEUI: Variable panel pick", qZCUi) : qZCUi = ElapsedMilliseconds()	; [ZC-LoadUpdateUI] added 19/12/2026
          
          If *ActiveSource\IsCode And selStart = selEnd And SendEditorMessage(#SCI_GETREADONLY, 0, 0) = 0 And giZCBulkLoad = #False ; [ZC-LoadFast] 19/12/2026 no Quick Help while a project loads (~45 ms each); do not update quickhelp when in debugger mode
            giZCInQuickHelp = 1	; [ZC-ModernStatus6] added 10/12/2026 - its status text is noted (drawn centred in the modern look)
            QuickHelpFromLine(*ActiveSource\CurrentLine-1, *ActiveSource\CurrentColumnChars-1)
            giZCInQuickHelp = 0
          EndIf
			ZC_LoadTime("    UPDATEUI: Quick Help", qZCUi) : qZCUi = ElapsedMilliseconds()	; [ZC-LoadUpdateUI] added 19/12/2026
          
          ; add the old line to the lines history, if the jump since the last #SCN_UPDATEUI
          ; was more than 20 lines. (ie, not moved by keyboard, but by mouse or something else)
          ;
          If *ActiveSource\CurrentLine > *ActiveSource\LineHistory[0]+20 Or *ActiveSource\CurrentLine < *ActiveSource\LineHistory[0]-20
            ; move the buffer...
            MoveMemory(@*ActiveSource\LineHistory[0], @*ActiveSource\LineHistory[1], (#MAX_LineHistory-1)*4)
          EndIf
          *ActiveSource\LineHistory[0] = *ActiveSource\CurrentLine ; the 0 index is always the last seen line
          
          ; an update is only needed if the user typed something since the last one
          ; since we have this check, we can do an update even when the user is selecting stuff (as no typing happens between the selections)
          If *ActiveSource\ModifiedSinceUpdate = 1 And *ActiveSource\IsCode
            
            If *ActiveSource\CurrentLine <> *ActiveSource\CurrentLineOld And *ActiveSource\CurrentLineOld > 0
              OldLine$ = GetLine(*ActiveSource\CurrentLineOld-1) ; use the case corrected line!
              
              ; update highlighting of the old line, as now keywords are not highlighted with the cursor inside (so do it when the mouse is moved away)
              ;
              If (EnableColoring Or EnableCaseCorrection) And OldLine$ <> ""
                ; the last line has no newline: styling it would go past the end of the document and crash Scintilla
                HighlightLine$ = OldLine$
                If *ActiveSource\CurrentLineOld < SendEditorMessage(#SCI_GETLINECOUNT, 0, 0)
                  HighlightLine$ + #NewLine
                EndIf
                anchorPos = SendEditorMessage(#SCI_GETANCHOR, 0, 0) ; save & restore the cursor pos
                currentPos = SendEditorMessage(#SCI_GETCURRENTPOS, 0, 0)
                
                If *ActiveSource\Parser\Encoding = 1
                  *HighlightBuffer = UTF8(HighlightLine$)
                Else
                  *HighlightBuffer = Ascii(HighlightLine$)
                EndIf
                
                HighlightOffset = SendEditorMessage(#SCI_POSITIONFROMLINE, *ActiveSource\CurrentLineOld-1, 0)
                HighlightGadget = *ActiveSource\EditorGadget
                
                ScintillaSendMessage(EditorGadget, #SCI_SETUNDOCOLLECTION, #False, 0)
                
                ; Styling this line moves the Scintilla 'end styled' position to its end. If the text before it is not styled
                ; yet (ie: after a redo), it would never get a #SCN_STYLENEEDED, so put the position back afterwards.
                EndStyled = SendEditorMessage(#SCI_GETENDSTYLED, 0, 0)
                
                If EnableColoring
                  SendEditorMessage(#SCI_STARTSTYLING, HighlightOffset, $FFFFFF)
                EndIf
                
                ; now call the highlighting engine
                ;
                Modified = GetSourceModified()  ; because the case correction changes the modified state!
				ZC_HLPassStart(MemoryAsciiLength(*HighlightBuffer))	; [ZC-SpeedColour] added
                HighlightingEngine(*HighlightBuffer, MemoryAsciiLength(*HighlightBuffer), -1, @HighlightCallback(), 1, IsInsideASMBlock(*ActiveSource\CurrentLineOld-1), IsInsideStructureBlock(*ActiveSource\CurrentLineOld-1))
				gbZCRestoringSave = #True		; [ZC-SpeedSavePoint] added - not a real save
                SetSourceModified(Modified)
				gbZCRestoringSave = #False		; [ZC-SpeedSavePoint] added
                
                ; [ZC-SpeedEndStyled] changed 23/11/2026 - also put the end-styled position back when it was AFTER this line.
				; Styling the old line dropped it to this line's end, so all the lines below counted as uncoloured again and
				; the next scroll re-coloured 1000s of them (1.4 s on forge.pb). Not when the line has asm / structure in it:
				; EnableASM / DisableASM / Structure / EndStructure change how the lines below are coloured, so those colour again.
                If EnableColoring And EndStyled < HighlightOffset
                  SendEditorMessage(#SCI_STARTSTYLING, EndStyled, $FFFFFF)

				ElseIf EnableColoring And EndStyled > SendEditorMessage(#SCI_GETENDSTYLED, 0, 0) And Bool(FindString(OldLine$, "asm", 1, #PB_String_NoCase) Or FindString(OldLine$, "structure", 1, #PB_String_NoCase)) = #False	; [ZC-SpeedEndStyled] added
					SendEditorMessage(#SCI_STARTSTYLING, EndStyled, $FFFFFF)																																		; [ZC-SpeedEndStyled] added

                EndIf

                FreeMemory(*HighlightBuffer)
                
                ScintillaSendMessage(EditorGadget, #SCI_SETUNDOCOLLECTION, #True, 0)
                SendEditorMessage(#SCI_SETANCHOR, anchorPos, 0)
                SendEditorMessage(#SCI_SETCURRENTPOS, currentPos, 0)
              EndIf
              
              ; re-scanning one line is very fast now, so do it always
              If ScanLine(*ActiveSource, *ActiveSource\CurrentLineOld-1) ; returns true if line content changed, very cool
                UpdateFolding(*ActiveSource, *ActiveSource\CurrentLineOld-1, *ActiveSource\CurrentLineOld+2)
                ZC_PanelsLater()			; [ZC-SpeedPanels] was: UpdateProcedureList() + UpdateVariableViewer()
                *ActiveSource\ModifiedSinceUpdate = 0
                *ActiveSource\ParserDataChanged = #False ; full update done here
              EndIf
              
              ; If the parse data changed (because of autocomplete scan for example) do any
              ; needed update of parser data now
              If *ActiveSource\ParserDataChanged
                ZC_PanelsLater()			; [ZC-SpeedPanels] was: UpdateProcedureList() + UpdateVariableViewer()
                *ActiveSource\ParserDataChanged = #False
              EndIf
              
            EndIf
          EndIf
          
          If IsInsideASMBlock(*ActiveSource\CurrentLine-1) = #False
            
            ; highlight matching braces
            UpdateBraceHighlight(selStart)
            
            ; highlight matching keywords
            If selStart = selEnd
              UpdateKeywordHighlight(selStart, #True)
            Else
              UpdateKeywordHighlight(selStart, #False)  ; remove any old highlight
            EndIf
            
          EndIf
          
          ; highlight strings matching the selection
          UpdateSelectionRepeat(selStart, selEnd)
          
          *ActiveSource\CurrentLineOld = *ActiveSource\CurrentLine
        EndIf
        
        
			ZC_LoadTime("    UPDATEUI: line repaint and the rest", qZCUi) : qZCUi = ElapsedMilliseconds()	; [ZC-LoadUpdateUI] added 19/12/2026
      Case #SCN_MODIFIED
        ; [ZC-SpeedScan] count text changes per editor, so switching to a tab can skip the full scan when
        ; nothing changed since the last one (see ChangeActiveSourcecode)
        If *scinotify\modificationType & (#SC_MOD_INSERTTEXT | #SC_MOD_DELETETEXT)	; [ZC-SpeedScan]
          iZCEditCount(Str(EditorGadget)) = iZCEditCount(Str(EditorGadget)) + 1		; [ZC-SpeedScan]
          *ChangedSource = GetGadgetData(EditorGadget) ; not always the active source (see ChangeTextEncoding())  [ZC-Merge2] upstream #559 (SourceManagement.pb uses it)
          If *ChangedSource
            *ChangedSource\TextChangeCount + 1
          EndIf

			CompilerIf #ZC_Snippets		; [ZC-Snippets] added 25/11/2026 - a snippet being filled in: its parts' places kept up to date
				If gbZCSnipOn
					ZC_Snip_Modified(EditorGadget, *scinotify\modificationType, *scinotify\position, *scinotify\length)
				EndIf
			CompilerEndIf

			; [ZC-ColourAhead] added - typed (not the background colouring's case corrections): wait before colouring on
			; changed 23/11/2026: only while the editor has the focus, so loading the file isn't taken for typing
			If gbZCAheadBusy = #False And GetActiveGadget() = EditorGadget
				gqZCAheadLastEdit = ElapsedMilliseconds()
			EndIf

			; [ZC-ScrollProf] added 23/11/2026 - every text change logged: where, how big, and whether the colouring made it
			CompilerIf #IsDebugMode
				ZC_DebugLog("Scroll", "    text " + StringField("inserted,deleted", 1 + Bool(*scinotify\modificationType & #SC_MOD_DELETETEXT), ",") + " at line " + Str(ScintillaSendMessage(EditorGadget, #SCI_LINEFROMPOSITION, *scinotify\position, 0) + 1) + ", " + Str(*scinotify\length) + " bytes" + StringField("  (by hand / the IDE),  (case correction while colouring)", 1 + Bool(gbZCProfColouring), ",") + "  editor " + Str(EditorGadget) + "  event " + Str(giZCProfEvent))
			CompilerEndIf

        EndIf																		; [ZC-SpeedScan]
        
        If *ActiveSource\IsCode
          *ActiveSource\ModifiedSinceUpdate = 1 ; the source has been modified
          If EnableLineNumbers And *scinotify\modificationType & (#SC_MOD_INSERTTEXT | #SC_MOD_DELETETEXT)
            UpdateLineNumbers(*ActiveSource)
          EndIf
		  
		  CompilerIf #ZC_LiveCheck	; [ZC-LiveCheck] added - the text changed: check again once typing stops
			  If *scinotify\modificationType & (#SC_MOD_INSERTTEXT | #SC_MOD_DELETETEXT)
				  ZC_Live_Changed()
			  EndIf
		  CompilerEndIf
		  CompilerIf #ZC_ChangeBars	; [ZC-ChangeBars3] added - the change bars drawn again once the changes pause
			  If *scinotify\modificationType & (#SC_MOD_INSERTTEXT | #SC_MOD_DELETETEXT)
				  ZC_ChangeBars_Changed()
			  EndIf
		  CompilerEndIf
		  CompilerIf #ZC_Rules	; [ZC-LintPause] added 04/12/2026 - the Linter checks again once typing pauses (when chosen)
			  If giZCLintPause And *scinotify\modificationType & (#SC_MOD_INSERTTEXT | #SC_MOD_DELETETEXT)
				  ZC_Rules_Changed()
			  EndIf

			  If gbZCProfColouring = #False And *scinotify\modificationType & (#SC_MOD_INSERTTEXT | #SC_MOD_DELETETEXT)	; [ZC-LintStale] added 09/12/2026 - typed: the notes go grey, the line's own go
				  ZC_Rules_Edited(*scinotify\position, *scinotify\linesAdded)
			  EndIf
		  CompilerEndIf
          
          ; Separate open/close handling to allo close+direct re-open (important in structure mode)
          If AutoCompleteWindowOpen And *scinotify\modificationType & #SC_MOD_DELETETEXT And *scinotify\length = 1
            AutoComplete_WordUpdate()
          EndIf
          
          If AutoCompleteWindowOpen = 0 And *scinotify\modificationType & #SC_MOD_DELETETEXT And *scinotify\length = 1 And AutoComplete_CheckAutoPopup()
            position = SendEditorMessage(#SCI_GETCURRENTPOS, 0, 0)
            line = SendEditorMessage(#SCI_LINEFROMPOSITION, position, 0)
            position = CountCharacters(*ActiveSource\EditorGadget, SendEditorMessage(#SCI_POSITIONFROMLINE, line, 0), position)
            If CheckSearchStringComment(line, position, 1)
              OpenAutoCompleteWindow(#True)
            EndIf
          EndIf
          
          If *scinotify\modificationType & (#SC_MOD_INSERTTEXT | #SC_MOD_DELETETEXT) And NoUserChange = 0
            ; the document just changed, so any position remembered by FindText() for 'Find Next'
            ; continuation is potentially stale (e.g. Backspace deleting the just-found match
            ; leaves the caret at the same offset as FindLastSetSelection, but FindSearchContinueMarker
            ; wasn't shifted back) -> invalidate it, so the next Find/FindNext searches from the
            ; live caret position instead of the stale marker (https://www.purebasic.fr/english/viewtopic.php?t=88888)
            FindLastSetSelection = -1

            If *scinotify\linesAdded >= 1 Or *scinotify\linesAdded <= -1
              line = ScintillaSendMessage(EditorGadget, #SCI_LINEFROMPOSITION, *scinotify\position, 0)
              
              ; correct the line structure
              SourceLineCorrection(*ActiveSource, line, *scinotify\linesAdded)
              
              ; scan all new lines and update folding markers (for Ctrl+D etc)
              If *scinotify\linesAdded > 0
                PartialSourceScan(*ActiveSource, line, line+*scinotify\linesAdded)
                UpdateFolding(*ActiveSource, line, line+*scinotify\linesAdded+1) ; this is quite fast now, but doing the full source is still a bit costly
              Else
                PartialSourceScan(*ActiveSource, line, line+1)
                UpdateFolding(*ActiveSource, line-1, line+10) ; must go line-1 because the foldlevel of the line itself could change due to the update
              EndIf
              
              ZC_PanelsLater()			; [ZC-SpeedPanels] was: UpdateProcedureList() + UpdateVariableViewer()
            EndIf
            
          EndIf
        EndIf
        
        
      Case #SCN_NEEDSHOWN
        firstLine = ScintillaSendMessage(EditorGadget, #SCI_LINEFROMPOSITION, *scinotify\position, 0)
        lastLine = ScintillaSendMessage(EditorGadget, #SCI_LINEFROMPOSITION, *scinotify\position+*scinotify\length-1, 0)
        For line = firstLine To lastLine
          ScintillaSendMessage(EditorGadget, #SCI_ENSUREVISIBLE, line, 0)
        Next line
        
        ; An empty range (ie: text inserted by an undo in a folded block) is not covered by the loop above
        If *scinotify\length = 0
          ScintillaSendMessage(EditorGadget, #SCI_ENSUREVISIBLE, firstLine, 0)
        EndIf
        
        ; if the last line needed visible is a fold point we must expand that!
        ; -> fixes a problem when hitting enter on a folded procedure line
        ; -> second problem: typing "Procedure" above a folded procedure expands that one too!
        ;    (so check If the cursor is actually on this last line (to check for the 1st condition))
        ;
        If ScintillaSendMessage(EditorGadget, #SCI_GETFOLDLEVEL, lastLine, 0) & #SC_FOLDLEVELHEADERFLAG And ScintillaSendMessage(EditorGadget, #SCI_GETFOLDEXPANDED, lastLine, 0) = 0
          cursorLine = ScintillaSendMessage(EditorGadget, #SCI_LINEFROMPOSITION, ScintillaSendMessage(EditorGadget, #SCI_GETCURRENTPOS, 0, 0), 0)
          If cursorLine = lastLine
            ScintillaSendMessage(EditorGadget, #SCI_TOGGLEFOLD, lastLine, 0)
          EndIf
        EndIf
        
      Case #SCN_MARGINCLICK
        line = ScintillaSendMessage(EditorGadget, #SCI_LINEFROMPOSITION, *scinotify\position, 0)
        If *scinotify\modifiers = #SCI_CTRL ; set marker
          If SendEditorMessage(#SCI_MARKERGET, line, 0) & 1<<#MARKER_Marker
            SendEditorMessage(#SCI_MARKERDELETE, line, #MARKER_Marker)
          Else
            SendEditorMessage(#SCI_MARKERADD, line, #MARKER_Marker)
          EndIf
          
        ElseIf *scinotify\modifiers = #SCI_ALT And *ActiveSource\IsCode ; set breakpoint
          Debugger_BreakPoint(line)
          
        ElseIf *ActiveSource\IsCode ; check folding points
			CompilerIf #ZC_Rules	; [ZC-QuickFix] added 28/11/2026 - a Linter arrow clicked: the light bulb menu (a fold line: Shift+click)
				If bZC_QF_MarginClick(EditorGadget, line, *scinotify\modifiers | (#SCI_SHIFT * Bool(*scinotify\margin = 2))) = #False	; [ZC-BulbMargin] the bulbs' own margin: no fold box there, so a plain click is enough
			CompilerEndIf
          If ScintillaSendMessage(EditorGadget, #SCI_GETFOLDLEVEL, line, 0) & #SC_FOLDLEVELHEADERFLAG
            ScintillaSendMessage(EditorGadget, #SCI_TOGGLEFOLD, line, 0)
          EndIf
			CompilerIf #ZC_Rules	; [ZC-QuickFix]
				EndIf
			CompilerEndIf
        EndIf
        
      Case #SCN_ZOOM
        UpdateLineNumbers(*ActiveSource, #True)	; [ZC-SpeedMargin] the font size changed: measure again
        If SynchronizingZoom = 0
          HandleZoomChange()
        EndIf
        
      Case #SCN_CHARADDED
        If *ActiveSource And EditorGadget = *ActiveSource\EditorGadget
          *ActiveSource\ModifiedSinceUpdate = 1 ; the source has been modified
		  
		  CompilerIf #ZC_ParamHint	; [ZC-ParamHint] added - "(" / "," typed: the parameter tip (")" may close it)
			  If *scinotify\ch = '(' Or *scinotify\ch = ',' Or *scinotify\ch = ')'
				  ZC_ParamHint_Update(Bool(*scinotify\ch <> ')'))
			  EndIf
		  CompilerEndIf
          
          ; With structure autocomplete, while typing a \, we can have one autocomplete to close
          ; and then directly re-open in structure mode for the structure, so handle this case
          If AutoCompleteWindowOpen
            If *scinotify\ch = '\' ; this always has to force a close! (AutoComplete_WordUpdate() cannot detect this in structure mode)
              ; Don't hide the window yet, as it may re-open in structure mode just below: on Linux, the focus-out
              ; event of the hidden window arrives after the re-open, and closes it again
              AutoCompleteWindowOpen = 0
              CloseVisibleWindow = #True
            Else
              AutoComplete_WordUpdate()
            EndIf
          EndIf
          
          If AutoCompleteWindowOpen = 0 And (*scinotify\ch = '\' Or *scinotify\ch = ':' Or ValidCharacters(*scinotify\ch & $FF)) And AutoComplete_CheckAutoPopup()
            position = SendEditorMessage(#SCI_GETCURRENTPOS, 0, 0)
            line = SendEditorMessage(#SCI_LINEFROMPOSITION, position, 0)
            position = CountCharacters(*ActiveSource\EditorGadget, SendEditorMessage(#SCI_POSITIONFROMLINE, line, 0), position)
            If CheckSearchStringComment(line, position, 1)
              OpenAutoCompleteWindow(#True)
            EndIf
          EndIf
          
          If CloseVisibleWindow And AutoCompleteWindowOpen = 0 ; not re-opened, so close the still visible window
            AutoCompleteWindowOpen = 1
            AutoComplete_Close()
          EndIf
          
          
          ; We also get a #SCN_MODIFIED for newlines, so the source scanning
          ; for autocomplete is done there.
          ;
          If *scinotify\ch = 10 And IndentMode <> #INDENT_None ; Check only for the '10' as on Windows, '13' and '10' are both sent ! '10' also works on Linux
            
            line = SendEditorMessage(#SCI_LINEFROMPOSITION, SendEditorMessage(#SCI_GETCURRENTPOS, 0, 0), 0)
            If IndentMode = #INDENT_Block Or (*ActiveSource\IsCode = 0) ; always fallback to block mode in non-pb files
              
              ; block mode, just get the previous indent
              Prefix$ = GetIndentPrefix(GetLine(line-1))
              If Prefix$ <> ""
                
                ; This trick allows us to undo the whole newline action including the
                ; indent in one step without glitches. We first undo the return operation,
                ; then insert the newline + prefix for the next line.
                ;
                ; All other combinations (#SCI_BEGINUNDOACTION etc) will cause the cursor
                ; to be in the wrong position after an undo.
                ;
                ; NOTE: leads to ugly flicker on linux
                ;
                ; NOTE: This trick is a problem in the following situation
                ;       - On a line like "  Foo: Bar", select the "Bar" and hit enter
                ;       - The SCI_UNDO will remove the selection, so after the SCI_REPLACESEL
                ;         the "Bar" will remain even though it should have been removed by the enter press!
                ;
                ; So just don't use this trick at all. Two UNDO steps are not so bad as a wrong
                ; behavior on an enter press!
                ;
                ;CompilerIf #CompileWindows
                ;  SendEditorMessage(#SCI_UNDO, 0, 0)
                ;  Prefix$ = #NewLine + Prefix$
                ;CompilerEndIf
                
                SendEditorMessage(#SCI_REPLACESEL, 0, ToAscii(Prefix$))
              EndIf
              
            ElseIf *ActiveSource\IsCode ; only in pb-mode
                                        ; sensitive mode
                                        ; update the previous and current line, then just set the cursor correctly
                                        ; do not propagate indent changes past the new line
              SendEditorMessage(#SCI_BEGINUNDOACTION)
              UpdateIndent(line-1, line)
              SendEditorMessage(#SCI_ENDUNDOACTION)
              Position = SendEditorMessage(#SCI_POSITIONFROMLINE, line)+Len(GetIndentPrefix(GetLine(line)))
              SendEditorMessage(#SCI_SETSEL, Position, Position)
              
            EndIf
          EndIf
          
        EndIf
        UpdateBraceHighlight(SendEditorMessage(#SCI_GETCURRENTPOS, 0, 0))
        AutoCompleteKeywordInserted = 0 ; in everycase, set this variable to 0 now!
        
        
      Case #SCN_STYLENEEDED
		gbZCProfColouring = #True		; [ZC-ScrollProf] added (cleared at the end of the callback)
        If EnableColoring Or EnableCaseCorrection
          If *ActiveSource\IsCode
            range.TextRange\chrg\cpMin  = ScintillaSendMessage(EditorGadget, #SCI_GETENDSTYLED, 0, 0)
            lineNumber                  = ScintillaSendMessage(EditorGadget, #SCI_LINEFROMPOSITION, range\chrg\cpMin, 0)
            range\chrg\cpMin            = ScintillaSendMessage(EditorGadget, #SCI_POSITIONFROMLINE, lineNumber, 0)
            range\chrg\cpMax            = *scinotify\position
            
            ;Debug Str(range\chrg\cpMin) +"->"+ Str(range\chrg\cpMax)
            
            *Buffer = AllocateMemory(range\chrg\cpMax - range\chrg\cpMin + 1)
            If *Buffer
              anchorPos = ScintillaSendMessage(EditorGadget, #SCI_GETANCHOR, 0, 0) ; save & restore the cursor pos
              currentPos = ScintillaSendMessage(EditorGadget, #SCI_GETCURRENTPOS, 0, 0)
              
              range\lpstrText = *Buffer
              reallength = ScintillaSendMessage(EditorGadget, #SCI_GETTEXTRANGE, 0, @range)
              *HighlightBuffer = *Buffer
              HighlightOffset = range\chrg\cpMin
              HighlightGadget = EditorGadget
              
              If reallength > range\chrg\cpMax - range\chrg\cpMin
                reallength = range\chrg\cpMax - range\chrg\cpMin ; just a safeguard. seen some weird overflow problem here
              EndIf
              
              ScintillaSendMessage(EditorGadget, #SCI_SETUNDOCOLLECTION, #False, 0)
              
              If EnableColoring
                ScintillaSendMessage(EditorGadget, #SCI_STARTSTYLING, HighlightOffset, $1F) ; do not overwrite indicators (brace highlight)
              EndIf
              
              Modified = GetSourceModified()
			  ZC_HLPassStart(reallength)	; [ZC-SpeedColour] added
              HighlightingEngine(*Buffer, reallength, currentPos-range\chrg\cpMin , @HighlightCallback(), 1, IsInsideASMBlock(lineNumber), IsInsideStructureBlock(lineNumber))
			  gbZCRestoringSave = #True		; [ZC-SpeedSavePoint] added - not a real save
              SetSourceModified(Modified)
			  gbZCRestoringSave = #False	; [ZC-SpeedSavePoint] added
              
              ScintillaSendMessage(EditorGadget, #SCI_SETUNDOCOLLECTION, #True, 0)
              
              FreeMemory(*Buffer)
              
              ScintillaSendMessage(EditorGadget, #SCI_SETANCHOR, anchorPos, 0)
              ScintillaSendMessage(EditorGadget, #SCI_SETCURRENTPOS, currentPos, 0)
            EndIf
            
          ElseIf EnableColoring
            ; non-pb files
            HighlightOffset = ScintillaSendMessage(EditorGadget, #SCI_GETENDSTYLED, 0, 0)
            ScintillaSendMessage(EditorGadget, #SCI_STARTSTYLING, HighlightOffset, $1F)
            ScintillaSendMessage(EditorGadget, #SCI_SETSTYLING, *scinotify\position-HighlightOffset, *NormalTextColor)
          EndIf
        EndIf
        
        ScintillaSendMessage(EditorGadget, #SCI_BEGINUNDOACTION, 0, 0)  ; will make any typed word undoable
        ScintillaSendMessage(EditorGadget, #SCI_ENDUNDOACTION, 0, 0)
        
      Case 2021	; [ZC-NavMenu] added 24/11/2026 - SCN_CALLTIPCLICK: the Peek Definition tip clicked: go there (from the main loop)
        If gbZCNavPeekOn
          PostEvent(#ZC_Event_NavRef, #WINDOW_Main, 0, 0, -1)
        EndIf

      Case #SCN_DWELLSTART
        ; warning: scintilla also fires this event when we dwell outside of the
        ;   window with the mouse, *scinotify\position is -1 in this case, so
        ;   filter it. (also filters cases where we are not near any character)
        ;
		; [ZC-HoverLog] test log: does the dwell arrive, and which test below stops it?
		If *ActiveSource
			ZC_HoverLog("DWELLSTART pos " + Str(*scinotify\position) + "  from gadget " + Str(EditorGadget) + "  active gadget " + Str(GetActiveGadget()) + "  source's editor " + Str(*ActiveSource\EditorGadget) + "  IsCode " + Str(*ActiveSource\IsCode))
		Else
			ZC_HoverLog("DWELLSTART pos " + Str(*scinotify\position) + "  no *ActiveSource")
		EndIf

        If gbZCNavPeekOn And ScintillaSendMessage(EditorGadget, #SCI_CALLTIPACTIVE, 0, 0) = 0	; [ZC-NavMenu] the Peek tip has gone (Esc ...)
          gbZCNavPeekOn = #False
        EndIf

        If *scinotify\position > 0 And *ActiveSource And GetActiveGadget() = *ActiveSource\EditorGadget And *ActiveSource\IsCode And gbZCNavPeekOn = #False	; [ZC-NavMenu] + not while the Peek tip is up
          IsMouseDwelling    = 1 ; to know if the mouse still dwells when the result is received
          MouseDwellPosition = *scinotify\position
          
          *Debugger.DebuggerData = 0
          If *ActiveSource <> *ProjectInfo
            *Debugger = GetDebuggerForFile(*ActiveSource)
          EndIf
          
          If *Debugger
            Debugger_EvaluateAtCursor(*scinotify\position)  ; evaluate by debugger
          Else
            ; Todo: find a less intrusive way to display this info
            ; DisplayItemAtCursor(*scinotify\position)  ; display type info by source parser
            CompilerIf #ZC_LiveCheck	; [ZC-LiveCheck] added - on the error line the error comes first
              If bZC_Live_Hover(*scinotify\position) = #False
                ZC_HoverInfo(*scinotify\position)  ; [ZC-HoverInfo] added - a tip saying what the word is (ZC_HoverInfo.pb)
              EndIf
            CompilerElse
              ZC_HoverInfo(*scinotify\position)  ; [ZC-HoverInfo] added - a tip saying what the word is (ZC_HoverInfo.pb)
            CompilerEndIf
          EndIf
        EndIf
        
      Case #SCN_DWELLEND
        IsMouseDwelling = 0
		If gbZCNavPeekOn = #False Or ScintillaSendMessage(EditorGadget, #SCI_CALLTIPACTIVE, 0, 0) = 0	; [ZC-NavMenu] the Peek tip stays till Esc or a click
		CompilerIf #ZC_ParamHint	; [ZC-ParamHint] added - the mouse moving on mustn't take the parameter tip away
			If bZC_ParamHint_On() = #False
				ScintillaSendMessage(EditorGadget, #SCI_CALLTIPCANCEL)
			EndIf
		CompilerElse
			ScintillaSendMessage(EditorGadget, #SCI_CALLTIPCANCEL)
		CompilerEndIf
		EndIf	; [ZC-NavMenu]

    EndSelect

	; [ZC-ScrollProf] added 23/11/2026 - a notification taking 10 ms or more goes in %TEMP%\ZC-Scroll.txt
	CompilerIf #IsDebugMode

		If ElapsedMilliseconds() - qZCProfAll >= 10

			Select *scinotify\nmhdr\code

				Case #SCN_STYLENEEDED
					sZCProfWhat = "STYLENEEDED  colouring lines " + Str(iZCProfFrom) + " - " + Str(ScintillaSendMessage(EditorGadget, #SCI_LINEFROMPOSITION, *scinotify\position, 0) + 1)	; [ZC-ScrollProf] + the start line

					If gbZCAheadBusy		; [ZC-ColourAhead]
						sZCProfWhat + "  (background)"
					EndIf

					; [ZC-ScrollProf] added - who asked: which editor, what it shows, its size, the main loop's event
					sZCProfWhat + "  | editor " + Str(EditorGadget)
					If *ActiveSource And EditorGadget = *ActiveSource\EditorGadget
						sZCProfWhat + " (active)"
					EndIf
					sZCProfWhat + "  view " + Str(ScintillaSendMessage(EditorGadget, #SCI_GETFIRSTVISIBLELINE, 0, 0) + 1) + " +" + Str(ScintillaSendMessage(EditorGadget, #SCI_LINESONSCREEN, 0, 0))
					sZCProfWhat + "  caret line " + Str(ScintillaSendMessage(EditorGadget, #SCI_LINEFROMPOSITION, ScintillaSendMessage(EditorGadget, #SCI_GETCURRENTPOS, 0, 0), 0) + 1)
					sZCProfWhat + "  size " + Str(GadgetWidth(EditorGadget)) + "x" + Str(GadgetHeight(EditorGadget))
					sZCProfWhat + "  event " + Str(giZCProfEvent)


				Case #SCN_UPDATEUI
					sZCProfWhat = "UPDATEUI  updated=" + Str(*scinotify\updated) + "  top line " + Str(ScintillaSendMessage(EditorGadget, #SCI_GETFIRSTVISIBLELINE, 0, 0) + 1)

				Case #SCN_MODIFIED
					sZCProfWhat = "MODIFIED  type=$" + Hex(*scinotify\modificationType)

				Case #SCN_PAINTED
					sZCProfWhat = "PAINTED"

				Default
					sZCProfWhat = "code " + Str(*scinotify\nmhdr\code)

			EndSelect

			ZC_DebugTime("Scroll", "Scintilla " + sZCProfWhat, qZCProfAll, 10)

		EndIf

	CompilerEndIf

	If *scinotify\nmhdr\code = #SCN_STYLENEEDED		; [ZC-ScrollProf] added
		gbZCProfColouring = #False
	EndIf

  EndProcedure

  ; [ZC-LoadCallbacks] added 19/12/2026 - a timing wrapper round the real callback above (renamed ZC_SciCallBackInner):
  ; while a project loads (giZCLoadTiming), each notification that takes 20 ms or more goes into ZC_StartStop.log
  ProcedureDLL ScintillaCallBack(EditorGadget, *scinotify.SCNotification)
	Protected qT.q

	If giZCLoadTiming
		qT = ElapsedMilliseconds()
		ZC_SciCallBackInner(EditorGadget, *scinotify)
		ZC_LoadTime("    Scintilla notification " + Str(*scinotify\nmhdr\code), qT)
	Else
		ZC_SciCallBackInner(EditorGadget, *scinotify)
	EndIf

  EndProcedure
  
  CompilerIf #CompileLinuxGtk
    
    ; Workaround for the Scintilla shortcut *eating* on Linux.
    ; Enter key handling for the other OS is done via #MENU_Scintilla_Enter shortcut
    ;
    ProcedureCDLL ScintillaShortcutHandler(*Widget, *Event.GdkEventKey, user_data)
      Protected LineEnd, LineStart, Accelerators, NbEntriesFound
      
      If *Event\keyval = $FF09 Or *Event\keyval = $FF0D Or *Event\keyval = $FF8D ; handle the autocomplete events
        
        If AutoCompleteKeywordInserted And *Event\keyval = $FF09 And *Event\state & (1 << 2) = 0 And KeyboardShortcuts(#MENU_AutoComplete_OK) = #PB_Shortcut_Tab
          AutoComplete_InsertEndKEyword()
          ProcedureReturn 1 ; drop this message
          
        ElseIf AutoCompleteKeywordInserted And (*Event\keyval = $FF0D Or *Event\keyval = $FF8D) And *Event\state & (1 << 2) = 0 And KeyboardShortcuts(#MENU_AutoComplete_OK) = #PB_Shortcut_Return
          AutoComplete_InsertEndKEyword()
          ProcedureReturn 1 ; drop this message
          
        ElseIf *Event\keyval = $FF09 And *Event\state & (1 << 2) = 0 ; it was a tab
          GetSelection(@LineStart, 0, @LineEnd, 0)
          If LineStart = LineEnd ; normal tab
			CompilerIf #ZC_Snippets		; [ZC-Snippets] added 25/11/2026 - a snippet's next or last part [ZC-SnipKey] (Ctrl+J writes one out)
				If bZC_Snip_Tab(Bool(*Event\state & 1))
					ProcedureReturn 1
				EndIf
			CompilerEndIf
            If *Event\state & 1  ; shift key
              SendEditorMessage(#SCI_BACKTAB, 0, 0)
            Else
              SendEditorMessage(#SCI_TAB, 0, 0)
            EndIf
          Else
            If *Event\state & 1 ; shift key
              RemoveTab()
            Else
              InsertTab()
            EndIf
          EndIf
          ProcedureReturn 1
          
        ElseIf *Event\keyval = $FF09 And *Event\state & (1 << 2) ;  Ctrl+Tab... switch sources
          If *Event\state & 1
            If KeyboardShortcuts(#MENU_NextOpenedFile) = #PB_Shortcut_Control|#PB_Shortcut_Shift|#PB_Shortcut_Tab
              ChangeCurrentFile(0)
              ProcedureReturn 1
            ElseIf KeyboardShortcuts(#MENU_PreviousOpenedFile) = #PB_Shortcut_Control|#PB_Shortcut_Shift|#PB_Shortcut_Tab
              ChangeCurrentFile(1)
              ProcedureReturn 1
            EndIf
          Else
            If KeyboardShortcuts(#MENU_NextOpenedFile) = #PB_Shortcut_Control|#PB_Shortcut_Tab
              ChangeCurrentFile(0)
              ProcedureReturn 1
            ElseIf KeyboardShortcuts(#MENU_PreviousOpenedFile) = #PB_Shortcut_Control|#PB_Shortcut_Tab
              ChangeCurrentFile(1)
              ProcedureReturn 1
            EndIf
          EndIf
          
          
        ElseIf *Event\keyval = $FF0D Or *Event\keyval = $FF8D  ; it was an enter (second one is numpad enter)
          SendEditorMessage(#SCI_BEGINUNDOACTION) ; undo the newline and its auto indentation in one step
          SendEditorMessage(#SCI_NEWLINE, 0, 0)
          SendEditorMessage(#SCI_ENDUNDOACTION)
          ProcedureReturn 1
          
        EndIf
        
      ElseIf *Event\keyval = $FE20 ; #GDK_Multi_Key.. simulated through a shift+tab newer keyboards ?
        If *Event\state & (1 << 2) And KeyboardShortcuts(#MENU_NextOpenedFile) = #PB_Shortcut_Control|#PB_Shortcut_Shift|#PB_Shortcut_Tab
          ChangeCurrentFile(0)
        ElseIf *Event\state & (1 << 2) And KeyboardShortcuts(#MENU_PreviousOpenedFile) = #PB_Shortcut_Control|#PB_Shortcut_Shift|#PB_Shortcut_Tab
          ChangeCurrentFile(1)
        Else
          GetSelection(@LineStart, 0, @LineEnd, 0)
          If LineStart = LineEnd  ; normal tab
            SendEditorMessage(#SCI_TAB, 0, 0)
          Else
            RemoveTab()
          EndIf
        EndIf
        ProcedureReturn 1
        
      EndIf
      
      ; Get the accelerator table from the top window and try to fire the accelerator
      ; If it is in the table, it will return 1 (the event is stopped) and the accelerator
      ; will be fired -> the event will be generated.
      ; This is needed when Scintilla gets the key before the window, e.g. while a mouse button
      ; is held in the editor (GTK grab): the Ctrl+<letter> keys are mapped to SCI_NULL with
      ; SCI_CLEARCMDKEY, so Scintilla would swallow them and the shortcut would be lost.
      ;
      Accelerators = g_object_get_data_(gtk_widget_get_toplevel_(*Widget), "pb_accelerators")
      If Accelerators
        
        ; gtk_accel_groups_activate_() works as well for our case, but it's not sure that the shortcut is
        ; really in our accelerator list, so check it. Note the '& $F' for the query, without which it fails
        ;
        If gtk_accel_group_query_(Accelerators, *Event\keyval, *Event\state & $F, @NbEntriesFound)
          ProcedureReturn gtk_accel_groups_activate_(gtk_widget_get_toplevel_(*Widget), *Event\keyval, *Event\state)
        EndIf
      EndIf
      
      ProcedureReturn 0
    EndProcedure
    
    ; Special handler for the double-click on linux, as the Scintilla event does
    ; not provide the modifier keys, so we do not know if Ctrl+Double-click was done.
    ;
    ProcedureC ScintillaDoubleclickHandler(*Widget, *Event.GdkEventButton, user_data)
      Protected Word$
      
      If *Event\type = #GDK_2BUTTON_PRESS And *Event\button = 1
        
        AutoCompleteKeywordInserted = 0
        If *ActiveSource
          Word$ = LCase(GetCurrentWord())
          If Word$ = "includefile" Or Word$ = "xincludefile" Or Word$ = "includebinary"
            OpenIncludeOnDoubleClick()
            
          ElseIf *Event\state & #GDK_CONTROL_MASK
            JumpToProcedure()
            ProcedureReturn #True ; prevent event from reaching the gadget (messes up selection!)
            
          EndIf
        EndIf
        
      EndIf
      
      ProcedureReturn #False
    EndProcedure
    
  CompilerEndIf
  
  
  
  Procedure ApplyWordChars(Gadget = #PB_All)
    Protected WordChars$, k, *Ascii, *Source
    
    ; Do not allow whitespace characters!
    ExtraWordChars$ = RemoveString(ExtraWordChars$, " ")
    ExtraWordChars$ = RemoveString(ExtraWordChars$, #TAB$)
    ExtraWordChars$ = RemoveString(ExtraWordChars$, #CR$)
    ExtraWordChars$ = RemoveString(ExtraWordChars$, #LF$)
    
    ; Do not allow empty string
    If ExtraWordChars$ = ""
      ExtraWordChars$ = #WORDCHARS_Default
    EndIf
    
    ; add *@$# (or custom) to the word characters, so they get included in the selection
    ; when you double-click a word (to so select constants/variables easily)
    
    WordChars$ = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_" + ExtraWordChars$
    For k = 192 To 255
      WordChars$+Chr(k) ; For ASCII mode, to have "é, à" etc. (https://www.purebasic.fr/english/viewtopic.php?f=4&t=57421)
    Next
    *Ascii = ToAscii(WordChars$)
    
    If Gadget <> #PB_All
      ; Apply to one specific gadget
      ScintillaSendMessage(Gadget, #SCI_SETWORDCHARS, 0, *Ascii)
    Else
      ; Apply to all sources
      *Source = @FileList()
      ForEach FileList()
        If @FileList() <> *ProjectInfo
          If Not FileList()\IsForm
            ScintillaSendMessage(FileList()\EditorGadget, #SCI_SETWORDCHARS, 0, *Ascii)
          EndIf
        EndIf
      Next
      ChangeCurrentElement(FileList(), *Source)
    EndIf
    
  EndProcedure
  
  
  
  Procedure CreateEditorGadget()
    Protected c, *AsciiOne
    
    FileList()\EditorGadget = ScintillaGadget(#PB_Any, 0, 0, 1, 1, @ScintillaCallBack())   ; do not create with size 0 as on linux that means as small as possible and looks ugly
    FileList()\CurrentLineOld = 1                                                          ; fix a problem with folding on new source
    FileList()\ScannedTextChangeCount = -1                                                 ; never scanned
    SetGadgetData(FileList()\EditorGadget, @FileList())                                    ; for ScintillaCallBack(), which only gets the gadget
    
    ; Note: The ChangeActiveSourceCode() here is not really needed. It is only used to set *ActiveSource,
    ;   This produces a flicker in the ErrorLog though, as the empty source has "log hidden" set,
    ;   so it is hidden and when later the "log shown" is set it is shown again which looks ugly.
    ;   So just change *ActiveSource here and not switch sources yet.
    ;   This is called later again anyway.
    ;
    ;ChangeActiveSourcecode()
    *ActiveSource = @FileList()
    
    ; use all bits for styling (in newer scintilla versions, indicators work differently anyway)
    ; this allows 255 style definitions (room for the dynamic issue styles)
    SendEditorMessage(#SCI_SETSTYLEBITS, 8)

	; [ZC-SpeedModMask] added 23/11/2026 - only text inserts / deletes are sent as #SCN_MODIFIED. Scintilla's default is ALL
	; changes, so every SCI_SETSTYLING (one per word while colouring) and every indicator / marker / fold change also came
	; back through ScintillaCallBack() (~70,000 times for forge.pb), and set ModifiedSinceUpdate as if text was typed.
	; The #SCN_MODIFIED code only uses #SC_MOD_INSERTTEXT / #SC_MOD_DELETETEXT (undo / redo still come with those).
	; ZC_DualView.pb reads this mask (SCI_GETMODEVENTMASK) and puts it back, so it keeps working.
	SendEditorMessage(#SCI_SETMODEVENTMASK, #SC_MOD_INSERTTEXT | #SC_MOD_DELETETEXT, 0)

    ; remove the tab and enter shortcut to handle it ourselves (for the autocomplete)
    ;
    SendEditorMessage(#SCI_CLEARCMDKEY, #SCK_TAB, 0)
    SendEditorMessage(#SCI_CLEARCMDKEY, #SCK_TAB | (#SCMOD_SHIFT << 16), 0)
    SendEditorMessage(#SCI_CLEARCMDKEY, #SCK_RETURN, 0)
    
    ; remove all shortcuts involving text chars. They produce strange output, and some
    ; even make the IDE crash. Also some will collide with the IDE ones on linux.
    ;
    For c = 'A' To 'Z'
      If c <> 'D' ; do not remove CTRL+D
        SendEditorMessage(#SCI_CLEARCMDKEY, c | ((#SCMOD_CTRL) << 16), 0)
      EndIf
      SendEditorMessage(#SCI_CLEARCMDKEY, c | ((#SCMOD_ALT) << 16), 0)
      SendEditorMessage(#SCI_CLEARCMDKEY, c | ((#SCMOD_SHIFT|#SCMOD_CTRL) << 16), 0)
      SendEditorMessage(#SCI_CLEARCMDKEY, c | ((#SCMOD_SHIFT|#SCMOD_ALT) << 16), 0)
      SendEditorMessage(#SCI_CLEARCMDKEY, c | ((#SCMOD_ALT|#SCMOD_CTRL) << 16), 0)
      SendEditorMessage(#SCI_CLEARCMDKEY, c | ((#SCMOD_SHIFT|#SCMOD_CTRL|#SCMOD_ALT) << 16), 0)
    Next c
    
    ; they somehow don't work with shift, so use ctrl
    SendEditorMessage(#SCI_ASSIGNCMDKEY, #SCK_ADD | (#SCMOD_CTRL << 16), #SCI_ZOOMIN)
    SendEditorMessage(#SCI_ASSIGNCMDKEY, #SCK_SUBTRACT | (#SCMOD_CTRL << 16), #SCI_ZOOMOUT)
    
    ; workaround for the linux shortcut problem
    ;
    CompilerIf #CompileLinuxGtk
      GtkSignalConnect(GadgetID(*ActiveSource\EditorGadget), "key-press-event", @ScintillaShortcutHandler(), 0)
      GtkSignalConnect(GadgetID(*ActiveSource\EditorGadget), "button-press-event", @ScintillaDoubleClickHandler(), 0)
    CompilerEndIf
    
    ; We stay with WM_DROPFILES for Windows, as somehow PB's own D+D stuff is
    ; not working right as Scintilla has its own D+D handling...
    ;
    CompilerIf #CompileWindows = 0
      EnableGadgetDrop(*ActiveSource\EditorGadget, #PB_Drop_Files, #PB_Drag_Copy)
    CompilerEndIf
    
    SendEditorMessage(#SCI_SETZOOM, CurrentZoom)
    
    SendEditorMessage(#SCI_SETTABINDENTS, 0, 0) ; just write tabs/spaces as normal
    SendEditorMessage(#SCI_USEPOPUP, 0, 0)      ; disable the scintilla popup to enable the ide one.
    
    SendEditorMessage(#SCI_SETMARGINTYPEN, 0, #SC_MARGIN_NUMBER)
    SendEditorMessage(#SCI_SETMARGINTYPEN, 1, #SC_MARGIN_SYMBOL)
    
    SendEditorMessage(#SCI_SETMARGINMASKN, 1, -1)
    SendEditorMessage(#SCI_SETMARGINSENSITIVEN, 1, 1)
    
    SendEditorMessage(#SCI_MARKERDEFINE, #MARKER_Marker           , #SC_MARK_SHORTARROW)  ; editor bookmark
    SendEditorMessage(#SCI_MARKERDEFINE, #MARKER_CurrentLine      , #SC_MARK_BACKGROUND)  ; current line back
    SendEditorMessage(#SCI_MARKERDEFINE, #MARKER_CurrentLineSymbol, #SC_MARK_ARROW)       ; current line symbol
    SendEditorMessage(#SCI_MARKERDEFINE, #MARKER_Error            , #SC_MARK_BACKGROUND)  ; error back
    SendEditorMessage(#SCI_MARKERDEFINE, #MARKER_ErrorSymbol      , #SC_MARK_CIRCLE)      ; error symbol
    SendEditorMessage(#SCI_MARKERDEFINE, #MARKER_Warning          , #SC_MARK_BACKGROUND)  ; warning back
    SendEditorMessage(#SCI_MARKERDEFINE, #MARKER_WarningSymbol    , #SC_MARK_CHARACTER+'!')   ; warning symbol
    SendEditorMessage(#SCI_MARKERDEFINE, #MARKER_Breakpoint       , #SC_MARK_BACKGROUND)      ; breakpoint back
    SendEditorMessage(#SCI_MARKERDEFINE, #MARKER_BreakpointSymbol , #SC_MARK_SMALLRECT)       ; breakpoint symbol
    
    SendEditorMessage(#SCI_MARKERDEFINE, #SC_MARKNUM_FOLDEROPEN,    #SC_MARK_BOXMINUS)
    SendEditorMessage(#SCI_MARKERDEFINE, #SC_MARKNUM_FOLDER,        #SC_MARK_BOXPLUS)
    SendEditorMessage(#SCI_MARKERDEFINE, #SC_MARKNUM_FOLDEREND,     #SC_MARK_BOXPLUSCONNECTED)
    SendEditorMessage(#SCI_MARKERDEFINE, #SC_MARKNUM_FOLDEROPENMID, #SC_MARK_BOXMINUSCONNECTED)
    
    SendEditorMessage(#SCI_MARKERDEFINE, #SC_MARKNUM_FOLDERSUB,     #SC_MARK_EMPTY)
    SendEditorMessage(#SCI_MARKERDEFINE, #SC_MARKNUM_FOLDERTAIL,    #SC_MARK_EMPTY)
    SendEditorMessage(#SCI_MARKERDEFINE, #SC_MARKNUM_FOLDERMIDTAIL, #SC_MARK_EMPTY)
    
    SendEditorMessage(#SCI_MARKERDEFINE, #MARKER_FoldVLine,         #SC_MARK_VLINE)
    SendEditorMessage(#SCI_MARKERDEFINE, #MARKER_FoldVCorner,       #SC_MARK_LCORNER)
    SendEditorMessage(#SCI_MARKERDEFINE, #MARKER_FoldTCorner,       #SC_MARK_TCORNER)
    
    SendEditorMessage(#SCI_MARKERDEFINE, #MARKER_ProcedureStart,    #SC_MARK_EMPTY)      ; this is invisible to track procedure lines
    SendEditorMessage(#SCI_MARKERDEFINE, #MARKER_ProcedureBack,     #SC_MARK_BACKGROUND) ; this is the actual visible mark
    
    SendEditorMessage(#SCI_SETFOLDFLAGS, 0, 0)
    
    *AsciiOne = Ascii("1")
    SendEditorMessage(#SCI_SETPROPERTY , ToAscii("fold"), *AsciiOne)
    FreeMemory(*AsciiOne)
    
    SendEditorMessage(#SCI_INDICSETSTYLE, #INDICATOR_KeywordMatch, #INDIC_PLAIN)
    SendEditorMessage(#SCI_INDICSETSTYLE, #INDICATOR_KeywordMismatch, #INDIC_PLAIN)

    ; Scintilla draws the INDIC_PLAIN underline up to 3 pixels below the baseline. Fonts with a small descent
    ; (like the bitmap 'Courier' font, especially on non-latin Windows) clip it, so the keyword match was invisible.
    ; https://www.purebasic.fr/english/viewtopic.php?t=82666
    SendEditorMessage(#SCI_SETEXTRADESCENT, 1, 0)

    SendEditorMessage(#SCI_INDICSETSTYLE, #INDICATOR_SelectionRepeat, #INDIC_STRAIGHTBOX)
    SendEditorMessage(#SCI_INDICSETALPHA, #INDICATOR_SelectionRepeat, 255)
    SendEditorMessage(#SCI_INDICSETOUTLINEALPHA, #INDICATOR_SelectionRepeat, 255)
    SendEditorMessage(#SCI_INDICSETUNDER, #INDICATOR_SelectionRepeat, #True)
    
    ; The issue background can't be the style background: the background markers (procedure background)
    ; and the current line are drawn over it (https://www.purebasic.fr/english/viewtopic.php?t=61215)
    ; An indicator under the text is drawn over them. Its color is the indicator value (one per issue).
    SendEditorMessage(#SCI_INDICSETSTYLE, #INDICATOR_Issue, #INDIC_FULLBOX)
    SendEditorMessage(#SCI_INDICSETALPHA, #INDICATOR_Issue, 255)
    SendEditorMessage(#SCI_INDICSETOUTLINEALPHA, #INDICATOR_Issue, 255)
    SendEditorMessage(#SCI_INDICSETUNDER, #INDICATOR_Issue, #True)
    SendEditorMessage(#SCI_INDICSETFLAGS, #INDICATOR_Issue, #SC_INDICFLAG_VALUEFORE)

    CompilerIf #ZC_Links	; [ZC-Features]
    ; [ZC-Links] web addresses (mostly in comments) underlined in blue, brighter under the mouse; Ctrl+click opens them
    SendEditorMessage(#SCI_INDICSETSTYLE, #INDICATOR_ZCLink, #INDIC_PLAIN)
    SendEditorMessage(#SCI_INDICSETFORE,  #INDICATOR_ZCLink, RGB(70, 150, 255))
    SendEditorMessage(2680, #INDICATOR_ZCLink, #INDIC_PLAIN)				; SCI_INDICSETHOVERSTYLE
    SendEditorMessage(2682, #INDICATOR_ZCLink, RGB(140, 200, 255))		; SCI_INDICSETHOVERFORE
    CompilerEndIf

	CompilerIf #ZC_Swatches	; [ZC-Features]
		; [ZC-Swatch] added - a box round each colour value: faint fill and solid outline, both in the value's own colour
		SendEditorMessage(#SCI_INDICSETSTYLE,			#INDICATOR_ZCSwatch, #INDIC_STRAIGHTBOX)
		SendEditorMessage(#SCI_INDICSETALPHA,			#INDICATOR_ZCSwatch, #ZC_Swatch_Alpha)
		SendEditorMessage(#SCI_INDICSETOUTLINEALPHA,	#INDICATOR_ZCSwatch, 255)
		SendEditorMessage(#SCI_INDICSETUNDER,			#INDICATOR_ZCSwatch, #True)
		SendEditorMessage(#SCI_INDICSETFLAGS,			#INDICATOR_ZCSwatch, #SC_INDICFLAG_VALUEFORE)
	CompilerEndIf			; [ZC-Swatch]

	CompilerIf #ZC_LiveCheck	; [ZC-LiveCheck] added - the red wavy line under an error
		ZC_Live_Setup()
	CompilerEndIf

	CompilerIf #ZC_ChangeBars	; [ZC-ChangeBars] added - the bar colours, and the history on (a new empty source starts here)
		ZC_ChangeBars_Setup()
		ZC_ChangeBars_Reset()
	CompilerEndIf

	CompilerIf #ZC_MultiCursor	; [ZC-Features]
		; [ZC-MultiCursor] added 15/11/2026 - Ctrl+click adds another cursor and typing goes into every one (Esc drops
		; the extras); Alt+drag selects a column, also past the line ends; a column copied pastes one line per cursor
		SendEditorMessage(2563, iZCMultiCursor)	; SCI_SETMULTIPLESELECTION - [ZC-Switches] changed: was 1 (Preferences > Editor)
		SendEditorMessage(2565, iZCMultiCursor)	; SCI_SETADDITIONALSELECTIONTYPING - [ZC-Switches] changed: was 1
		SendEditorMessage(2614, 1)	; SCI_SETMULTIPASTE: SC_MULTIPASTE_EACH
		SendEditorMessage(2596, 1)	; SCI_SETVIRTUALSPACEOPTIONS: SCVS_RECTANGULARSELECTION
		SendEditorMessage(2668, 1)	; SCI_SETMOUSESELECTIONRECTANGULARSWITCH: Alt pressed during a drag makes it a column
	CompilerEndIf				; [ZC-MultiCursor]
    
    
    ApplyWordChars(*ActiveSource\EditorGadget)
    
    SendEditorMessage(#SCI_SETMOUSEDWELLTIME, 750, 0)
    
    ; Auto adjust the horizontal scrollbar. Could have a performance impact according to the doc, to verify in practice
    ; https://www.purebasic.fr/english/viewtopic.php?f=23&t=50693
    ;
    ; Note: with new scintilla on OS X, this is broken (the horizontal scroll doesn't adjust at all)
    ; Also on OS X 10.8+ the scrollbar is hidden by default (new OS X scroll, so it's not an issue anymore)
    ; It fixes this issue:
    ;
    CompilerIf #CompileMacCocoa = 0
      SendEditorMessage(#SCI_SETSCROLLWIDTH, 1) ; 10 pixels width at start, and will grow if necessary
      SendEditorMessage(#SCI_SETSCROLLWIDTHTRACKING, 1)
    CompilerEndIf
    
    ;   ; Test for the Trond guy
    ;  SendEditorMessage(#SCI_SETBUFFEREDDRAW, 0, 0)
    ;  SendEditorMessage(#SCI_SETTWOPHASEDRAW, 0, 0) ; this produces no flickering, so we can turn it off
    
    ; Set up the highlighting for this GAdget: (moved to affect Prefs changes as well)
    SetUpHighlightingColors()
    
  EndProcedure
  
  
  Procedure SetReadOnly(Gadget, State)
    
    CompilerIf #SpiderBasic
      ; As a Javascript app is never blocking, we can't know if it finished running, so never disable the sources
      ProcedureReturn
    CompilerEndIf
      
    
    ScintillaSendMessage(Gadget, #SCI_SETREADONLY, State, 0)
    
    If State
      ScintillaSendMessage(Gadget, #SCI_SETCARETLINEVISIBLE, #False)
      ;ScintillaSendMessage(Gadget, #SCI_SETCARETSTYLE, 0) ; Hide the caret - Don't hide it as we can still select block of code, so it does look weird
    Else
      ScintillaSendMessage(Gadget, #SCI_SETCARETLINEVISIBLE, #True)
      ;ScintillaSendMessage(Gadget, #SCI_SETCARETSTYLE, 1) ; Show the caret

      ; When hiding the caret line, the back color is reset on new Scintilla 5.3.6. So re-apply it.
      If EnableColoring And giZCModern	; [ZC-ModernPolish] the softer band of the modern look
        ScintillaSendMessage(Gadget, #SCI_SETCARETLINEBACK, iZC_ThemeSoftLine(Colors(#COLOR_CurrentLine)\DisplayValue, Colors(#COLOR_GlobalBackground)\DisplayValue), 0)
      ElseIf EnableColoring				; [ZC-ModernPolish] was If
        ScintillaSendMessage(Gadget, #SCI_SETCARETLINEBACK, Colors(#COLOR_CurrentLine)\DisplayValue, 0)
      Else
        ScintillaSendMessage(Gadget, #SCI_SETCARETLINEBACK, $FFFFFF, 0)
      EndIf
    EndIf
    
    SetBackgroundColor(Gadget) ; updates the 'disabled background color'
  EndProcedure
  
  Procedure InsertCodeString(String$, MoveCursor = #False)
    Protected Format, BeforePos, Converted$, AfterPos, FindPos
    ; String$: The string to insert.
    ; MoveCursor: If #True, the cursor will be relocated to the location of the caret symbol after insertion and the symbol deleted.
    ;             Otherwise, caret symbols will be inserted literally.
    
    Define Find.Sci_TextToFind
    
    If *ActiveSource\Parser\Encoding = 1 ; utf8
      Format = #PB_UTF8
    Else
      Format = #PB_Ascii
    EndIf
      
    ; Embed insertion into a single transaction, otherwise the caret symbol will reappear in an Undo action.
    SendEditorMessage(#SCI_BEGINUNDOACTION, 0, 0)
    
    BeforePos = SendEditorMessage(#SCI_GETCURRENTPOS, 0, 0)
    Converted$ = Space(StringByteLength(String$, Format))
    PokeS(@Converted$, String$, -1, Format)
    SendEditorMessage(#SCI_REPLACESEL, 0, @Converted$)
    
    ; Remove caret symbol and move cursor, if a position is specified.
    If MoveCursor And FindString(String$, "^")
      If *ActiveSource\Parser\Encoding = 1 ; utf8
        Find\lpstrText = UTF8("^")
      Else
        Find\lpstrText = Ascii("^")
      EndIf
      
      AfterPos = SendEditorMessage(#SCI_GETCURRENTPOS, 0, 0)
      Find\chrg\cpMin = BeforePos
      Find\chrg\cpMax = AfterPos
      FindPos = SendEditorMessage(#SCI_FINDTEXT, #SCFIND_NONE, @Find)
      SendEditorMessage(#SCI_DELETERANGE, FindPos, 1)
      SendEditorMessage(#SCI_GOTOPOS, FindPos)
      
      FreeMemory(Find\lpstrText)
    
    EndIf
    
    SendEditorMessage(#SCI_ENDUNDOACTION, 0, 0)
    
  EndProcedure
  
  Procedure Undo()
    SendEditorMessage(#SCI_UNDO, 0, 0)
  EndProcedure
  
  Procedure Redo()
    SendEditorMessage(#SCI_REDO, 0, 0)
  EndProcedure
  
  Procedure Cut()
    SendEditorMessage(#SCI_CUT, 0, 0)
  EndProcedure
  
  Procedure Copy()
    SendEditorMessage(#SCI_COPY, 0, 0)
  EndProcedure
  
  Procedure Paste()
    ; update our foldmark fix as there are some problems
    ;lineOld = SendEditorMessage(#SCI_LINEFROMPOSITION, SendEditorMessage(#SCI_GETCURRENTPOS, 0, 0), 0)
    SendEditorMessage(#SCI_PASTE, 0, 0)
    ;lineNew = SendEditorMessage(#SCI_LINEFROMPOSITION, SendEditorMessage(#SCI_GETCURRENTPOS, 0, 0), 0)
    ;UpdateFoldingMarks(*ActiveSource\EditorGadget, lineOld, lineNew)
  EndProcedure
  
  Procedure PasteAsComment()
    Protected ClipboardText$, NumLines, i, NewText$
    
    ClipboardText$ = GetClipboardText()
    If ClipboardText$ <> ""
      ClipboardText$ = ReplaceString(ClipboardText$, #CRLF$, #LF$)
      ClipboardText$ = ReplaceString(ClipboardText$, #CR$,   #LF$)
      NumLines = 1 + CountString(ClipboardText$, #LF$)
      For i = 1 To NumLines
        If i > 1
          NewText$ + #LF$
        EndIf
        NewText$ + "; " + StringField(ClipboardText$, i, #LF$)
      Next i
      InsertCodeString(NewText$)
    EndIf
  EndProcedure
  
  Procedure.s InvertCase(Text$)
    Protected *C.CHARACTER = @Text$
    While (*C\c)
      Protected Upper.c = Asc(UCase(Chr(*C\c)))
      Protected Lower.c = Asc(LCase(Chr(*C\c)))
      If Upper <> Lower
        If *C\c = Upper
          *C\c = Lower
        Else
          *C\c = Upper
        EndIf
      EndIf
      *C + SizeOf(CHARACTER)
    Wend
    ProcedureReturn Text$
  EndProcedure
  
  Procedure AdjustSelection(Mode)
    Protected Current, Anchor, SelStart, SelEnd, WordStart, WordEnd, BufferSize, *Buffer, *Inverted
    ; Mode
    ; 0  = Upper case selection
    ; 1  = Lower case selection
    ; 2  = Invert case selection (Hello --> hELLO)
    ; 3  = Select whole word at cursor
    If *ActiveSource And *ActiveSource\IsForm = 0
      Current  = SendEditorMessage(#SCI_GETCURRENTPOS)
      Anchor   = SendEditorMessage(#SCI_GETANCHOR)
      SelStart = SendEditorMessage(#SCI_GETSELECTIONSTART)
      SelEnd   = SendEditorMessage(#SCI_GETSELECTIONEND)
      If (SelStart = SelEnd) Or (Mode = 3)
        WordStart = SendEditorMessage(#SCI_WORDSTARTPOSITION, SelStart, #True)
        WordEnd   = SendEditorMessage(#SCI_WORDENDPOSITION, SelEnd, #True)
        If WordStart < WordEnd
          SelStart = WordStart
          SelEnd   = WordEnd
          SendEditorMessage(#SCI_SETSEL, SelStart, SelEnd)
        EndIf
      EndIf
      If SelStart < SelEnd
        SendEditorMessage(#SCI_BEGINUNDOACTION)
        Select Mode
          Case 0 ; Upper Case
            SendEditorMessage(#SCI_UPPERCASE)
          Case 1 ; Lower Case
            SendEditorMessage(#SCI_LOWERCASE)
          Case 2 ; Invert Case
            BufferSize = SendEditorMessage(#SCI_GETSELTEXT, 0, #Null)
            If BufferSize > 0
              ; The returned size doesn't include the NUL terminator written by #SCI_GETSELTEXT, and the inverted text
              ; may not have the same UTF-8 length, so it goes into its own buffer
              *Buffer = AllocateMemory(BufferSize + 1)
              If *Buffer
                SendEditorMessage(#SCI_GETSELTEXT, 0, *Buffer)
                If (*ActiveSource\Parser\Encoding = 1) ; UTF-8
                  *Inverted = UTF8(InvertCase(PeekS(*Buffer, BufferSize, #PB_UTF8 | #PB_ByteLength)))
                Else
                  *Inverted = Ascii(InvertCase(PeekS(*Buffer, BufferSize, #PB_Ascii)))
                EndIf
                If *Inverted
                  SendEditorMessage(#SCI_REPLACESEL, 0, *Inverted)
                  FreeMemory(*Inverted)
                EndIf
                FreeMemory(*Buffer)
              EndIf
            EndIf
          Case 3 ; Select Word
            ;
        EndSelect
        If Mode <> 3
          SendEditorMessage(#SCI_SETCURRENTPOS, Current)
          SendEditorMessage(#SCI_SETANCHOR, Anchor)
        EndIf
        SendEditorMessage(#SCI_ENDUNDOACTION)
      EndIf
    EndIf
  EndProcedure
  
  Procedure SelectAll()
    SendEditorMessage(#SCI_SELECTALL, 0, 0)
  EndProcedure
  
  Procedure ZoomStep(Direction)
    If Direction > 0
      SendEditorMessage(#SCI_ZOOMIN)
    ElseIf Direction < 0
      SendEditorMessage(#SCI_ZOOMOUT)
    EndIf
  EndProcedure
  
  Procedure ZoomDefault()
    SendEditorMessage(#SCI_SETZOOM, #ZOOM_Default)
  EndProcedure
  
  Procedure AddMarker()
    
    UpdateCursorPosition()
    If SendEditorMessage(#SCI_MARKERGET, *ActiveSource\CurrentLine-1, 0) & 1<<#MARKER_Marker  ; marker set
      SendEditorMessage(#SCI_MARKERDELETE, *ActiveSource\CurrentLine-1, #MARKER_Marker)
    Else
      SendEditorMessage(#SCI_MARKERADD, *ActiveSource\CurrentLine-1, #MARKER_Marker)
    EndIf
    
  EndProcedure
  
  Procedure ClearMarkers()
    SendEditorMessage(#SCI_MARKERDELETEALL, #MARKER_Marker, 0)
  EndProcedure
  
  Procedure MarkerJump()
    Protected line
    
    UpdateCursorPosition()
    line = SendEditorMessage(#SCI_MARKERNEXT, *ActiveSource\CurrentLine, 1<<#MARKER_Marker)
    If line = -1
      line = SendEditorMessage(#SCI_MARKERNEXT, 0, 1<<#MARKER_Marker)
    EndIf
    
    If line <> -1
      ChangeActiveLine(line+1, 0)
    EndIf
    
  EndProcedure
  
  Procedure.s GetMarkerString()  ; get a list of all markers as a string
    Protected marker, string$
    
    marker = SendEditorMessage(#SCI_MARKERNEXT, 0, 1<<#MARKER_Marker)
    If marker <> -1
      string$ = Str(marker+1)
      Repeat
        marker = SendEditorMessage(#SCI_MARKERNEXT, marker+1, 1<<#MARKER_Marker)
        If marker <> -1
          string$ + ","+Str(marker+1)
        EndIf
      Until marker = -1
      ProcedureReturn string$
    Else
      ProcedureReturn ""
    EndIf
  EndProcedure
  
  Procedure ApplyMarkerString(Markers$) ; apply a string of marker numbers to the file
    Protected index, field$
    
    SendEditorMessage(#SCI_MARKERDELETEALL, #MARKER_Marker, 0)
    index = 1
    Repeat
      field$ = StringField(Markers$, index, ",")
      If field$ <> ""
        SendEditorMessage(#SCI_MARKERADD, Val(field$)-1, #MARKER_Marker)
      EndIf
      index + 1
    Until field$ = ""
  EndProcedure
  
  Procedure SetFoldLevel(Line, Level)
    ScintillaSendMessage(*ActiveSource\EditorGadget, #SCI_SETFOLDLEVEL, Line, #SC_FOLDLEVELBASE+Level)
  EndProcedure
  
  Procedure SetFoldPoint(Line)
    ScintillaSendMessage(*ActiveSource\EditorGadget, #SCI_SETFOLDLEVEL, Line, ScintillaSendMessage(*ActiveSource\EditorGadget, #SCI_GETFOLDLEVEL, Line, 0) | #SC_FOLDLEVELHEADERFLAG)
  EndProcedure
  
  Procedure IsFoldPoint(Line)
    ProcedureReturn ScintillaSendMessage(*ActiveSource\EditorGadget, #SCI_GETFOLDLEVEL, Line, 0) & #SC_FOLDLEVELHEADERFLAG
  EndProcedure
  
  Procedure SetFoldState(Line, State)
    If State  ; SCI_SETFOLDEXPANDED acts strange when loading the file, so do it like this
      If ScintillaSendMessage(*ActiveSource\EditorGadget, #SCI_GETFOLDEXPANDED, Line, 0) = 0
        ScintillaSendMessage(*ActiveSource\EditorGadget, #SCI_TOGGLEFOLD, Line, 0)
      EndIf
    Else
      If ScintillaSendMessage(*ActiveSource\EditorGadget, #SCI_GETFOLDEXPANDED, Line, 0)
        ScintillaSendMessage(*ActiveSource\EditorGadget, #SCI_TOGGLEFOLD, Line, 0)
      EndIf
    EndIf
  EndProcedure
  
  Procedure GetFoldState(Line)
    ProcedureReturn ScintillaSendMessage(*ActiveSource\EditorGadget, #SCI_GETFOLDEXPANDED, Line, 0)
  EndProcedure
  
  
  Procedure HideLineNumbers(*Source.SourceFile, Hide)
    
    If Hide
      ScintillaSendMessage(*Source\EditorGadget, #SCI_SETMARGINWIDTHN, 0, 0)
    Else
      UpdateLineNumbers(*Source, #True)	; [ZC-SpeedMargin] shown again (also after font changes): always measure
    EndIf
    
  EndProcedure
  
  
  Procedure UpdateLineNumbers(*Source.SourceFile, bForce.i = #False)	; [ZC-SpeedMargin] bForce: measure even if the digits are the same
    Static NewMap iZCDigits.i()	; [ZC-SpeedMargin] digits last measured, per editor gadget
    Protected iDigits.i			; [ZC-SpeedMargin]
    Protected NbLines, Lines$		; [ZC-Merge2] upstream #579
    
    If EnableLineNumbers
      NbLines = ScintillaSendMessage(*Source\EditorGadget, #SCI_GETLINECOUNT, 0, 0)
      
      If NbLines < 10 ; When editing small sources, the width is always jumping from 9<->10, so let's have at least 2 digits space always displayed
        NbLines = 10
      EndIf
      
      ; [ZC-SpeedMargin] the width only changes with the number of digits (99 -> 100 lines): it was measured
      ; with the font on every typed character. Zoom and font changes pass bForce.
      iDigits = Len(Str(NbLines))													; [ZC-SpeedMargin]

      If bForce = #False And FindMapElement(iZCDigits(), Str(*Source\EditorGadget)) And iZCDigits() = iDigits	; [ZC-SpeedMargin]
        ProcedureReturn																; [ZC-SpeedMargin]
      EndIf																			; [ZC-SpeedMargin]

      iZCDigits(Str(*Source\EditorGadget)) = iDigits								; [ZC-SpeedMargin]
      
      Lines$ = "_" + RSet("9", Len(Str(NbLines)), "9")
      ScintillaSendMessage(*Source\EditorGadget, #SCI_SETMARGINWIDTHN, 0, ScintillaSendMessage(*Source\EditorGadget, #SCI_TEXTWIDTH, #STYLE_LINENUMBER, ToAscii(Lines$)))
    EndIf
    
  EndProcedure
  
  
  Procedure AutoComplete_GetWordPosition(*X.INTEGER, *Y.INTEGER, *W.INTEGER, *H.INTEGER)
    Protected Position, Line$, EndIndex, StartIndex, OffsetX, OffsetY
    
    ; *X\i and *Y\i MUST be set.
    ; *W\i and *H\i CAN be changed, otherwise they are the user default.
    
    Position = SendEditorMessage(#SCI_GETCURRENTPOS, 0, 0)
    
    ; Try to get the position of the word start, which looks better
    ;
    Line$ = GetCurrentLine()
    If Line$
      If GetWordBoundary(@Line$, Len(Line$), *ActiveSource\CurrentColumnChars-1, @StartIndex, @EndIndex, 1)
        Position = SendEditorMessage(#SCI_POSITIONFROMLINE, -1, 0) + CharsToBytes(Line$, 0, *ActiveSource\Parser\Encoding, StartIndex)
      EndIf
    EndIf
    
    OffsetX = GadgetX(*ActiveSource\EditorGadget, #PB_Gadget_ScreenCoordinate)
    OffsetY = GadgetY(*ActiveSource\EditorGadget, #PB_Gadget_ScreenCoordinate) + EditorFontSize
    
    CompilerIf #CompileWindows
      ; Doesn't work the same on OSX (#SCI_POINTXFROMPOSITION probably doesn't return unscaled coordinates)
      OffsetX = DesktopScaledX(OffsetX)
      OffsetY = DesktopScaledY(OffsetY)
    CompilerEndIf
    
    *X\i = SendEditorMessage(#SCI_POINTXFROMPOSITION, 0, Position) + OffsetX
    *Y\i = SendEditorMessage(#SCI_POINTYFROMPOSITION, 0, Position) + OffsetY
    
    CompilerIf #CompileWindows
      Protected size.RECT
      
      *Y\i + 8
      
      GetWindowRect_(WindowID(#WINDOW_Main), @size.RECT)
      
      If *X\i + *W\i > size\right
        *X\i = size\right - *W\i - 5
      EndIf
      
      If *Y\i + *H\i > size\bottom - 5
        *H\i = size\bottom - *Y\i - 5
      EndIf
      
      *X\i = DesktopUnscaledX(*X\i)
      *Y\i = DesktopUnscaledY(*Y\i)
    CompilerEndIf
    
    CompilerIf #CompileLinux
      *Y\i + 8
      
      If *X\i + *W\i > WindowX(#WINDOW_Main)+WindowWidth(#WINDOW_Main)
        *X\i = WindowX(#WINDOW_Main)+WindowWidth(#WINDOW_Main)-*W\i - 5
      EndIf
      
      If *Y\i + *H\i > WindowY(#WINDOW_Main)+WindowHeight(#WINDOW_Main)+16
        *H\i = (WindowY(#WINDOW_Main)+WindowHeight(#WINDOW_Main)+16)-*Y\i-5 ; cannot move the window up, so make it smaller
      EndIf
    CompilerEndIf
    
    CompilerIf #CompileMac
      *Y\i + 6
      
      If *X\i + *W\i > WindowX(#WINDOW_Main)+WindowWidth(#WINDOW_Main)
        *X\i = WindowX(#WINDOW_Main)+WindowWidth(#WINDOW_Main)-*W\i - 5
      EndIf
      
      If *Y\i + *H\i > WindowY(#WINDOW_Main)+WindowHeight(#WINDOW_Main)+16
        *H\i = (WindowY(#WINDOW_Main)+WindowHeight(#WINDOW_Main)+16)-*Y\i-5 ; cannot move the window up, so make it smaller
      EndIf
    CompilerEndIf
    
  EndProcedure
  
  
  Procedure AutoComplete_SelectWord()
    Protected Line$, Column, EndIndex, StartIndex, LinePosition, InsertPosition
    
    Line$ = GetCurrentLine()
    If Line$
      Column = *ActiveSource\CurrentColumnChars-1
      
      If GetWordBoundary(@Line$, Len(Line$), Column, @StartIndex, @EndIndex, 1)
        LinePosition = SendEditorMessage(#SCI_POSITIONFROMLINE, -1, 0)
        InsertPosition = SendEditorMessage(#SCI_POSITIONRELATIVE, LinePosition, StartIndex)
        SendEditorMessage(#SCI_SETSEL, InsertPosition, LinePosition+*ActiveSource\CurrentColumnBytes-1)
      EndIf
    EndIf
    
  EndProcedure
  
  
  Structure FindRectangleLine
    Line.i  ; line of the selected range
    Start.i ; selected range in the line (offsets from the line start)
    End.i
  EndStructure
  
  ; [ZC-Regex] ---------------------------------------------------------------------------------
  ; Find/Replace with a PCRE2 regular expression ("Regular expression (PCRE2)" ticked).
  ; Same options and behaviour as FindText(): case, whole words, no comments/strings,
  ; selection only (also rectangular), autowrap, find previous, replace and replace all.
  ;
  ; The whole source is searched with PureBasic's RegularExpression library (PCRE2), so
  ; lookbehind/lookahead and ^ $ at line starts/ends work as expected. The replacement text
  ; may use the groups of the match: \0 or $0 (whole match), \1..\9 or $1..$9, plus \t, \n
  ; (the source's own line ending), \r, \\ and $$.
  
  Structure FindRegexMatch
    Start.i     ; byte positions of the match in the editor
    End.i
    Checked.i   ; 0 = not checked yet, 1 = valid, -1 = skipped (comment, string, whole word, rectangle)
    Replace$    ; replacement text with the groups filled in (only for replace)
    Text$       ; the matched text (only for replace with a greedy .* / .+, for the warning)
  EndStructure
  
  ; With a greedy .* or .+ : how much did this match take?
  ; 0 = one word, 1 = more than one word, 2 = the whole line (or ran on into the next line)
  Procedure FindRegexGreedyKind(*Match.FindRegexMatch)
    Protected line, LineEnd, LineIndent	; [ZC-Explicit] 18/12/2026 were undeclared (EnableExplicit)
    line = SendEditorMessage(#SCI_LINEFROMPOSITION, *Match\Start, 0)
    
    If *Match\End > *Match\Start And SendEditorMessage(#SCI_LINEFROMPOSITION, *Match\End, 0) > line
      ProcedureReturn 2
    EndIf
    
    LineIndent = SendEditorMessage(#SCI_GETLINEINDENTPOSITION, line, 0)
    LineEnd    = SendEditorMessage(#SCI_GETLINEENDPOSITION, line, 0)
    
    If LineEnd > LineIndent And *Match\Start <= LineIndent And *Match\End >= LineEnd
      ProcedureReturn 2
    EndIf
    
    If FindString(*Match\Text$, " ") Or FindString(*Match\Text$, #TAB$)
      ProcedureReturn 1
    EndIf
    
    ProcedureReturn 0
  EndProcedure
  
  ; Ask before replacing: Words = matches that take more than one word, Lines = of them the whole line.
  ; Returns #True to go on. A "Yes" is remembered for this expression, so it is not asked again.
  Procedure FindRegexAskGreedy(Words, Lines, *First.FindRegexMatch)
    Protected First$, Message$	; [ZC-Explicit] 18/12/2026 were undeclared (EnableExplicit)
    First$ = Trim(ReplaceString(ReplaceString(ReplaceString(*First\Text$, #CRLF$, " | "), #LF$, " | "), #CR$, " | "))
    
    If Len(First$) > 80
      First$ = Left(First$, 80) + "..."
    EndIf
    
    Message$ = Language("Find","GreedyWarning") + #NewLine + #NewLine
    Message$ + Str(Words) + " " + Language("Find","GreedyWords")
    
    If Lines
      Message$ + ", " + Str(Lines) + " " + Language("Find","GreedyLines")
    EndIf
    
    Message$ + "." + #NewLine + #NewLine
    Message$ + Language("Find","GreedyFirst") + " " + Str(SendEditorMessage(#SCI_LINEFROMPOSITION, *First\Start, 0) + 1) + ":" + #NewLine
    Message$ + "    " + First$ + #NewLine + #NewLine
    Message$ + Language("Find","GreedyTip") + #NewLine + #NewLine
    Message$ + Language("Find","GreedyAsk")
    
    If MessageRequester(#ProductName$, Message$, #FLAG_Warning | #PB_MessageRequester_YesNo) = #PB_MessageRequester_Yes
      FindRegexGreedyOk$ = FindSearchString$
      ProcedureReturn #True
    EndIf
    
    ProcedureReturn #False
  EndProcedure
  
  ; replacement text for the current match of the regular expression
  Procedure.s FindRegexReplacement(Regex, Replace$)
    Protected Char$, Digit, Group, Length, NewLine$, Next$, Result$	; [ZC-Explicit] 18/12/2026 were undeclared (EnableExplicit)
    Protected i	; [ZC-Explicit] 19/12/2026 were undeclared (EnableExplicit)
    Result$ = ""
    Length  = Len(Replace$)
    i       = 1
    
    Select SendEditorMessage(#SCI_GETEOLMODE, 0, 0)
      Case #SC_EOL_CRLF : NewLine$ = #CRLF$
      Case #SC_EOL_CR   : NewLine$ = #CR$
      Default           : NewLine$ = #LF$
    EndSelect
    
    While i <= Length
      Char$ = Mid(Replace$, i, 1)
      Next$ = Mid(Replace$, i+1, 1)
      Digit = Asc(Next$)
      
      If (Char$ = "\" Or Char$ = "$") And Digit >= '0' And Digit <= '9'
        Group = Digit - '0'
        
        If Group = 0
          Result$ + RegularExpressionMatchString(Regex)
        ElseIf Group <= CountRegularExpressionGroups(Regex)
          Result$ + RegularExpressionGroup(Regex, Group)
        EndIf
        
        i + 2
        
      ElseIf Char$ = "\" And Next$ <> ""
        
        Select Next$
          Case "t" : Result$ + #TAB$
          Case "n" : Result$ + NewLine$
          Case "r" : Result$ + #CR$
          Case "\" : Result$ + "\"
          Case "$" : Result$ + "$"
          Default  : Result$ + Char$ + Next$
        EndSelect
        
        i + 2
        
      ElseIf Char$ = "$" And Next$ = "$"
        Result$ + "$"
        i + 2
        
      Else
        Result$ + Char$
        i + 1
      EndIf
    Wend
    
    ProcedureReturn Result$
  EndProcedure
  
  ; check one match against the options (only done when needed, so big files stay quick)
  Procedure FindRegexCheck(*Match.FindRegexMatch, List Rectangle.FindRectangleLine(), *Text, TextLength)
    Protected line, linestart, position, Success	; [ZC-Explicit] 18/12/2026 were undeclared (EnableExplicit)
    If *Match\Checked = 0
      line      = SendEditorMessage(#SCI_LINEFROMPOSITION, *Match\Start, 0)
      linestart = SendEditorMessage(#SCI_POSITIONFROMLINE, line, 0)
      position  = CountCharacters(*ActiveSource\EditorGadget, linestart, *Match\Start)
      Success   = CheckSearchStringComment(line, position, 0)
      
      If Success And ListSize(Rectangle()) > 0 ; must be inside the range selected on its line
        Success = 0
        ForEach Rectangle()
          If Rectangle()\Line = line
            If *Match\Start-linestart >= Rectangle()\Start And *Match\End-linestart <= Rectangle()\End
              Success = 1
            EndIf
            Break
          EndIf
        Next
      EndIf
      
      If Success And FindWholeWord
        Success = IsWholeWordMatch(*Text, *Text + TextLength, *Text + *Match\Start, *Match\End - *Match\Start)
      EndIf
      
      If Success
        *Match\Checked = 1
      Else
        *Match\Checked = -1
      EndIf
    EndIf
    
    ProcedureReturn Bool(*Match\Checked = 1)
  EndProcedure
  
  ; select a found match and scroll it into view (like FindText() does)
  Procedure FindRegexShow(Start, Stop)
    Protected line	; [ZC-Explicit] 18/12/2026 were undeclared (EnableExplicit)
    line = SendEditorMessage(#SCI_LINEFROMPOSITION, Start, 0)
    SendEditorMessage(#SCI_ENSUREVISIBLE, line, 0)
    SendEditorMessage(#SCI_LINESCROLL, -99999, -99999)
    SendEditorMessage(#SCI_LINESCROLL, 0, SendEditorMessage(#SCI_VISIBLEFROMDOCLINE, line, 0) - 3)	; [ZC-JumpTop] was line-3
    SendEditorMessage(#SCI_SETSEL, Start, Stop)
  EndProcedure
  
  Procedure FindTextRegex(Mode, Reverse = #False) ; 1=find, 2=replace, 3=replace all, 4=count ; [ZC-FindCount]
    Protected *First, *Replace, *Text, BytePos, CharPos, Greedy, GreedyRegex, Kind	; [ZC-Explicit] 18/12/2026 were undeclared (EnableExplicit)
    Protected LastFound, line, Lines, linestart, MatchChar, MatchEnd, MatchesFound, MatchStart
    Protected Question$, RangeEnd, RangeStart, Regex, SelectionEnd, SelectionStart, StringMode, Text$
    Protected TextLength, Wanted, Words
    Protected *Found.FindRegexMatch, i	; [ZC-Explicit] 19/12/2026 were undeclared (EnableExplicit)
    NewList Match.FindRegexMatch()
    NewList Rectangle.FindRectangleLine()
    
    If FindSearchString$ = ""
      ProcedureReturn 0
    EndIf
    
    Regex = CreateRegularExpression(#PB_Any, FindSearchString$, FindRegexFlags())
    If Regex = 0
      MessageRequester(#ProductName$, Language("Find","RegexError") + ":" + #NewLine + RegularExpressionError(), #FLAG_Error)
      ProcedureReturn 0
    EndIf
    
    If *ActiveSource\Parser\Encoding = 1 ; UTF8
      StringMode = #PB_UTF8
    Else
      StringMode = #PB_Ascii
    EndIf
    
    ; for replace: does the expression use a greedy .* or .+ ? (a "." not escaped with "\",
    ; not followed by ? or + which make it lazy / possessive). Not asked again once answered "Yes".
    Greedy = #False
    If (Mode = 2 Or Mode = 3) And FindRegexGreedyOk$ <> FindSearchString$ ; [ZC-FindCount] not when counting
      GreedyRegex = CreateRegularExpression(#PB_Any, "(?<!\\)(?:\\\\)*\.[*+](?![?+])")
      If GreedyRegex
        Greedy = MatchRegularExpression(GreedyRegex, FindSearchString$)
        FreeRegularExpression(GreedyRegex)
      EndIf
    EndIf
    
    SelectionStart = SendEditorMessage(#SCI_GETSELECTIONSTART, 0, 0)
    SelectionEnd   = SendEditorMessage(#SCI_GETSELECTIONEND  , 0, 0)
    TextLength     = SendEditorMessage(#SCI_GETTEXTLENGTH, 0, 0)
    RangeStart     = 0
    RangeEnd       = TextLength
    
    If FindSelectionOnly
      RangeStart = SelectionStart
      RangeEnd   = SelectionEnd
      
      ; rectangular selection: only the part selected on each line counts (as in FindText())
      If SendEditorMessage(#SCI_SELECTIONISRECTANGLE, 0, 0)
        For i = 0 To SendEditorMessage(#SCI_GETSELECTIONS, 0, 0)-1
          AddElement(Rectangle())
          Rectangle()\Line  = SendEditorMessage(#SCI_LINEFROMPOSITION, SendEditorMessage(#SCI_GETSELECTIONNSTART, i, 0), 0)
          linestart         = SendEditorMessage(#SCI_POSITIONFROMLINE, Rectangle()\Line, 0)
          Rectangle()\Start = SendEditorMessage(#SCI_GETSELECTIONNSTART, i, 0) - linestart
          Rectangle()\End   = SendEditorMessage(#SCI_GETSELECTIONNEND, i, 0) - linestart
        Next i
      EndIf
    EndIf
    
    ; collect all matches inside the range. PureBasic gives character positions (UTF-16), the
    ; editor uses byte positions: convert by moving on from the previous match (fast).
    ;
    *Text    = SendEditorMessage(#SCI_GETCHARACTERPOINTER, 0, 0)
    Text$    = PeekS(*Text, -1, StringMode)
    BytePos  = 0
    CharPos  = 0
    
    If ExamineRegularExpression(Regex, Text$)
      While NextRegularExpressionMatch(Regex)
        MatchChar  = RegularExpressionMatchPosition(Regex) - 1
        MatchStart = SendEditorMessage(#SCI_POSITIONRELATIVECODEUNITS, BytePos, MatchChar - CharPos)
        MatchEnd   = SendEditorMessage(#SCI_POSITIONRELATIVECODEUNITS, MatchStart, RegularExpressionMatchLength(Regex))
        BytePos    = MatchStart
        CharPos    = MatchChar
        
        If MatchEnd = 0 And RegularExpressionMatchLength(Regex) > 0 ; past the end (should not happen)
          Break
        EndIf
        
        If MatchStart >= RangeStart And MatchEnd <= RangeEnd
          AddElement(Match())
          Match()\Start = MatchStart
          Match()\End   = MatchEnd
          
          ; the groups are only known now, so fill in the replacement here
          If Mode = 3 Or (Mode = 2 And MatchStart = SelectionStart And MatchEnd = SelectionEnd)
            Match()\Replace$ = FindRegexReplacement(Regex, FindReplaceString$)
            
            If Greedy
              Match()\Text$ = RegularExpressionMatchString(Regex)
            EndIf
          EndIf
          
        ElseIf MatchStart > RangeEnd
          Break
        EndIf
      Wend
    EndIf
    
    FreeRegularExpression(Regex)
    Text$ = ""
    
    *Found = 0	; [ZC-Explicit] type moved to the declaration
    MatchesFound = 0
    

		; [ZC-FindCount] count: every match that passes the same checks as Find (comments, strings, whole word, selection)

		If Mode = 4												; [ZC-FindCount]
			ClearList(FindAllHits())								; [ZC-FindAll]

			ForEach Match()										; [ZC-FindCount]

				If FindRegexCheck(@Match(), Rectangle(), *Text, TextLength)	; [ZC-FindCount]
					MatchesFound + 1								; [ZC-FindCount]
					AddElement(FindAllHits())						; [ZC-FindAll] remember it for Find All
					FindAllHits()\iLine	= SendEditorMessage(#SCI_LINEFROMPOSITION, Match()\Start, 0)	; [ZC-FindAll]
					FindAllHits()\iStart	= Match()\Start			; [ZC-FindAll]
					FindAllHits()\iEnd		= Match()\End			; [ZC-FindAll]
				EndIf												; [ZC-FindCount]

			Next													; [ZC-FindCount]

			ProcedureReturn MatchesFound							; [ZC-FindCount]

		EndIf													; [ZC-FindCount]

    If Mode = 3
      ; ---- replace all: from the last match to the first, so the positions stay right ----
      
      ; greedy .* / .+ taking more than one word, or whole lines? then ask first
      If Greedy
        Words  = 0
        Lines  = 0
        *First = 0
        
        ForEach Match()
          If FindRegexCheck(@Match(), Rectangle(), *Text, TextLength)
            Kind = FindRegexGreedyKind(@Match())
            
            If Kind
              Words + 1
              
              If Kind = 2
                Lines + 1
              EndIf
              
              If *First = 0
                *First = @Match()
              EndIf
            EndIf
          EndIf
        Next
        
        If Words And FindRegexAskGreedy(Words, Lines, *First) = #False
          SetActiveGadget(*ActiveSource\EditorGadget)
          ProcedureReturn 0
        EndIf
      EndIf
      
      If LastElement(Match())
        Repeat
          If FindRegexCheck(@Match(), Rectangle(), *Text, TextLength)
            If StringMode = #PB_UTF8
              *Replace = UTF8(Match()\Replace$)
            Else
              *Replace = Ascii(Match()\Replace$)
            EndIf
            
            Delta = StringByteLength(Match()\Replace$, StringMode) - (Match()\End - Match()\Start)
            SendEditorMessage(#SCI_SETTARGETRANGE, Match()\Start, Match()\End)
            SendEditorMessage(#SCI_REPLACETARGET, -1, *Replace)
            FreeMemory(*Replace)
            
            ; the text pointer is no longer valid after a change: get it again for the next checks
            *Text      = SendEditorMessage(#SCI_GETCHARACTERPOINTER, 0, 0)
            TextLength = SendEditorMessage(#SCI_GETTEXTLENGTH, 0, 0)
            
            SelectionEnd + Delta
            MatchesFound + 1
            
            If ListSize(Rectangle()) > 0 ; the selected part of this line grows/shrinks too
              line = SendEditorMessage(#SCI_LINEFROMPOSITION, Match()\Start, 0)
              ForEach Rectangle()
                If Rectangle()\Line = line
                  Rectangle()\End + Delta
                  Break
                EndIf
              Next
            EndIf
          EndIf
        Until PreviousElement(Match()) = 0
      EndIf
      
      FindLastSetSelection     = -1
      FindSearchContinueMarker = 0
      
      If FindSelectionOnly
        SendEditorMessage(#SCI_SETSEL, SelectionStart, SelectionEnd)
      EndIf
      
      If MatchesFound > 0 And *ActiveSource\IsCode
        ; rescan source and update lists
        FullSourceScan(*ActiveSource)
        UpdateFolding(*ActiveSource, 0, -1)
        UpdateProcedureList()
        UpdateVariableViewer()
      EndIf
      
      MessageRequester(#ProductName$, Language("Find","SearchComplete")+"."+#NewLine+Str(MatchesFound)+" "+Language("Find","MatchesFound")+".", #FLAG_Info)
      SetActiveGadget(*ActiveSource\EditorGadget)
      ProcedureReturn Bool(MatchesFound > 0)
    EndIf
    
    If Mode = 2
      ; ---- replace: only when the selection is exactly a match, then find the next one ----
      
      ForEach Match()
        If Match()\Start = SelectionStart And Match()\End = SelectionEnd
          If FindRegexCheck(@Match(), Rectangle(), *Text, TextLength)
            
            ; greedy .* / .+ taking more than one word, or the whole line? then ask first
            If Greedy
              Kind = FindRegexGreedyKind(@Match())
              
              If Kind And FindRegexAskGreedy(1, Bool(Kind = 2), @Match()) = #False
                SetActiveGadget(*ActiveSource\EditorGadget)
                ProcedureReturn 0
              EndIf
            EndIf
            
            If StringMode = #PB_UTF8
              *Replace = UTF8(Match()\Replace$)
            Else
              *Replace = Ascii(Match()\Replace$)
            EndIf
            
            FindRegexShow(Match()\Start, Match()\End)
            SendEditorMessage(#SCI_REPLACESEL, 0, *Replace)
            FreeMemory(*Replace)
            SendEditorMessage(#SCI_SETSEL, Match()\Start, Match()\Start + StringByteLength(Match()\Replace$, StringMode))
            
            ; scan changed lines and do updates as needed
            line = SendEditorMessage(#SCI_LINEFROMPOSITION, Match()\Start, 0)
            If PartialSourceScan(*ActiveSource, line, line) ; returns true if changed
              UpdateFolding(*ActiveSource, line, line+5)
              UpdateProcedureList()
              UpdateVariableViewer()
            EndIf
            
            ; continue after the replaced text with a normal find
            FindLastSetSelection     = Match()\Start
            FindSearchContinueMarker = Match()\Start + StringByteLength(Match()\Replace$, StringMode)
            FindLastSearchString$    = FindSearchString$
            ProcedureReturn FindTextRegex(1, Reverse)
          EndIf
          Break
        EndIf
      Next
      
      ; nothing to replace: act like "find", starting at the selection
      FindLastSetSelection = -1
    EndIf
    
    ; ---- find the next (or previous) match ----
    
    ; continuing from the match found last time? then skip over it
    LastFound = Bool(SelectionStart = FindLastSetSelection And FindLastSearchString$ = FindSearchString$)
    
    If Reverse
      If LastElement(Match())
        Repeat
          If LastFound
            Wanted = Bool(Match()\Start < SelectionStart)
          Else
            Wanted = Bool(Match()\End <= SelectionEnd)
          EndIf
          
          If Wanted And FindRegexCheck(@Match(), Rectangle(), *Text, TextLength)
            *Found = @Match()
            Break
          EndIf
        Until PreviousElement(Match()) = 0
      EndIf
      
    Else
      ForEach Match()
        If LastFound ; FindSearchContinueMarker = where the next match may start
          Wanted = Bool(Match()\Start >= FindSearchContinueMarker)
        Else
          Wanted = Bool(Match()\Start >= SelectionStart)
        EndIf
        
        If Wanted And FindRegexCheck(@Match(), Rectangle(), *Text, TextLength)
          *Found = @Match()
          Break
        EndIf
      Next
    EndIf
    
    ; nothing more: wrap around (AutoWrap or when asked), like FindText()
    If *Found = 0 And ListSize(Match()) > 0
      If Reverse
        Question$ = Language("Find","NoMoreMatches")+"."+#NewLine+Language("Find","ContinueSearchReverse")
      Else
        Question$ = Language("Find","NoMoreMatches")+"."+#NewLine+Language("Find","ContinueSearch")
      EndIf
      
      If FindAutoWrap Or MessageRequester(#ProductName$, Question$, #FLAG_Question|#PB_MessageRequester_OkCancel) = #PB_MessageRequester_ResultOk
        If Reverse
          If LastElement(Match())
            Repeat
              If FindRegexCheck(@Match(), Rectangle(), *Text, TextLength)
                *Found = @Match()
                Break
              EndIf
            Until PreviousElement(Match()) = 0
          EndIf
        Else
          ForEach Match()
            If FindRegexCheck(@Match(), Rectangle(), *Text, TextLength)
              *Found = @Match()
              Break
            EndIf
          Next
        EndIf
        
        If *Found = 0
          MessageRequester(#ProductName$, Language("Find","NoMoreMatches")+".", #FLAG_Info)
        EndIf
      EndIf
      
    ElseIf *Found = 0
      MessageRequester(#ProductName$, Language("Find","NoMoreMatches")+".", #FLAG_Info)
    EndIf
    
    If *Found
      FindRegexShow(*Found\Start, *Found\End)
      FindLastSetSelection  = *Found\Start
      FindLastSearchString$ = FindSearchString$
      
      If *Found\End > *Found\Start
        FindSearchContinueMarker = *Found\End
      Else
        FindSearchContinueMarker = *Found\End + 1 ; empty match: the next one must start further on
      EndIf
    Else
      SendEditorMessage(#SCI_SETSEL, SelectionStart, SelectionEnd)
    EndIf
    
    SetActiveGadget(*ActiveSource\EditorGadget)
    ProcedureReturn Bool(*Found <> 0)
  EndProcedure
  ; [ZC-Regex] end ----------------------------------------------------------------------------
  
  Procedure FindText(Mode, Reverse = #False) ; 1=find, 2=replace, 3=replace all, 4=count ; [ZC-FindCount] (returns the number of matches)
    Protected MatchesFound, ContinueQuestionAsked, SelectionStart, SelectionEnd, Find.SCI_TextToFind	; [ZC-Merge2] upstream #579
    Protected StringMode, *ReplaceString, i, linestart, Flags, Result, line, position, Success
    Protected *Text
    
    If FindRegex ; [ZC-Regex] regular expression search
      ProcedureReturn FindTextRegex(Mode, Reverse)
    EndIf

		If Mode = 4										; [ZC-FindAll] count: the matches are collected for Find All
			ClearList(FindAllHits())						; [ZC-FindAll]
		EndIf											; [ZC-FindAll]

    MatchesFound = 0
    ContinueQuestionAsked = 0
    NewList Rectangle.FindRectangleLine() ; selected ranges of a rectangular selection
    
    If FindSearchString$ <> ""
      
      SelectionStart = SendEditorMessage(#SCI_GETSELECTIONSTART, 0, 0)
      SelectionEnd   = SendEditorMessage(#SCI_GETSELECTIONEND  , 0, 0)
      
      Find.SCI_TextToFind
      
      If *ActiveSource\Parser\Encoding = 1 ; UTF8
        StringMode = #PB_UTF8
        Find\lpstrText = UTF8(FindSearchString$)
        *ReplaceString = UTF8(FindReplaceString$)
      Else
        StringMode = #PB_Ascii
        Find\lpstrText = Ascii(FindSearchString$)
        *ReplaceString = Ascii(FindReplaceString$)
      EndIf
      
      If FindSelectionOnly
        Find\chrg\cpMin = SelectionStart
        Find\chrg\cpMax = SelectionEnd
        
        ; With a rectangular selection, the selection start and end cover the whole lines between them,
        ; so keep the range selected in each line to only accept the matches inside the rectangle
        ; (https://www.purebasic.fr/english/viewtopic.php?t=43268)
        ;
        If SendEditorMessage(#SCI_SELECTIONISRECTANGLE, 0, 0)
          For i = 0 To SendEditorMessage(#SCI_GETSELECTIONS, 0, 0)-1
            AddElement(Rectangle())
            Rectangle()\Line  = SendEditorMessage(#SCI_LINEFROMPOSITION, SendEditorMessage(#SCI_GETSELECTIONNSTART, i, 0), 0)
            linestart         = SendEditorMessage(#SCI_POSITIONFROMLINE, Rectangle()\Line, 0)
            Rectangle()\Start = SendEditorMessage(#SCI_GETSELECTIONNSTART, i, 0) - linestart
            Rectangle()\End   = SendEditorMessage(#SCI_GETSELECTIONNEND, i, 0) - linestart
          Next i
        EndIf
        
      ElseIf Mode = 3 Or Mode = 4 ; [ZC-FindCount] count: the whole file, like replace all
        Find\chrg\cpMin = 0
        Find\chrg\cpMax = SendEditorMessage(#SCI_GETTEXTLENGTH, 0, 0)
        
      Else
        If Reverse
          ; Reverse search: #SCI_FINDTEXT support it if 'max' is lower than 'min'
          ;
          If Mode <> 2 And SelectionStart = FindLastSetSelection And FindLastSearchString$ = FindSearchString$
            Find\chrg\cpMin = FindSearchContinueMarker-1
          Else
            Find\chrg\cpMin = SelectionEnd
          EndIf
          Find\chrg\cpMax = 0
          
        Else
          If Mode <> 2 And SelectionStart = FindLastSetSelection And FindLastSearchString$ = FindSearchString$
            Find\chrg\cpMin = FindSearchContinueMarker
          Else
            Find\chrg\cpMin = SelectionStart
          EndIf
          Find\chrg\cpMax = SendEditorMessage(#SCI_GETTEXTLENGTH, 0, 0)
        EndIf
        
      EndIf
      
      If FindCaseSensitive: Flags | #SCFIND_MATCHCASE: EndIf

      Repeat
        Result = SendEditorMessage(#SCI_FINDTEXT, Flags, @Find)
        If Result <> -1
          line = SendEditorMessage(#SCI_LINEFROMPOSITION, Find\chrgText\cpMin, 0)
          linestart = SendEditorMessage(#SCI_POSITIONFROMLINE, line, 0)
          position = CountCharacters(*ActiveSource\EditorGadget, linestart, Find\chrgText\cpMin)
          Success = CheckSearchStringComment(line, position, 0)
          
          If Success And ListSize(Rectangle()) > 0 ; must be inside the range selected on its line
            Success = 0
            ForEach Rectangle()
              If Rectangle()\Line = line
                If Find\chrgText\cpMin-linestart >= Rectangle()\Start And Find\chrgText\cpMax-linestart <= Rectangle()\End
                  Success = 1
                EndIf
                Break ; keep this element, for the range update after a replace
              EndIf
            Next
          EndIf

          If Success And FindWholeWord ; not #SCFIND_WHOLEWORD, see IsWholeWordMatch()
            *Text = SendEditorMessage(#SCI_GETCHARACTERPOINTER, 0, 0)
            Success = IsWholeWordMatch(*Text, *Text + SendEditorMessage(#SCI_GETTEXTLENGTH, 0, 0), *Text + Find\chrgText\cpMin, Find\chrgText\cpMax - Find\chrgText\cpMin)
          EndIf
        Else
          Success = 0
        EndIf
        
        If Success
          MatchesFound + 1
          
          Select Mode
              
            Case 1 ; find
              
              SendEditorMessage(#SCI_ENSUREVISIBLE, line, 0)
              SendEditorMessage(#SCI_LINESCROLL, -99999, -99999)
              SendEditorMessage(#SCI_LINESCROLL, 0, SendEditorMessage(#SCI_VISIBLEFROMDOCLINE, line, 0) - 3)	; [ZC-JumpTop] was Line-3
              SendEditorMessage(#SCI_SETSEL, Find\chrgText\cpMin, Find\chrgText\cpMax)
              FindLastSetSelection = Find\chrgText\cpMin
              FindSearchContinueMarker = Find\chrgText\cpMin + StringByteLength(FindSearchString$, StringMode) ; skip the found string on the next search
              Mode = 1                                                                                     ; make sure the 'replace' mode is not done twice
              
            Case 2 ; replace
                   ; do a replace only, if the result is what is marked before
              If Find\chrgText\cpMin = SelectionStart And Find\chrgText\cpMax = SelectionEnd
                SendEditorMessage(#SCI_ENSUREVISIBLE, line, 0)
                SendEditorMessage(#SCI_LINESCROLL, -99999, -99999)
                SendEditorMessage(#SCI_LINESCROLL, 0, SendEditorMessage(#SCI_VISIBLEFROMDOCLINE, line, 0) - 3)	; [ZC-JumpTop] was Line-3
                SendEditorMessage(#SCI_SETSEL, Find\chrgText\cpMin, Find\chrgText\cpMax)
                SendEditorMessage(#SCI_REPLACESEL, 0, *ReplaceString)
                SendEditorMessage(#SCI_SETSEL, Find\chrgText\cpMin, Find\chrgText\cpMin + StringByteLength(FindReplaceString$, StringMode))
                
                ; scan changed line and do updates as needed
                If PartialSourceScan(*ActiveSource, line, line) ; returns true if changed
                  UpdateFolding(*ActiveSource, line, line+5)
                  UpdateProcedureList()
                  UpdateVariableViewer()
                EndIf
                
                FindLastSetSelection = Find\chrgText\cpMin
                FindSearchContinueMarker = Find\chrgText\cpMin + StringByteLength(FindReplaceString$, StringMode) ; skip the replaced string on the next search
                                                                                                              ; after this, a normal "find" is done
                
                
              Else ; otherwise, act like "find"
                SendEditorMessage(#SCI_ENSUREVISIBLE, line, 0)
                SendEditorMessage(#SCI_LINESCROLL, -99999, -99999)
                SendEditorMessage(#SCI_LINESCROLL, 0, SendEditorMessage(#SCI_VISIBLEFROMDOCLINE, line, 0) - 3)	; [ZC-JumpTop] was Line-3
                SendEditorMessage(#SCI_SETSEL, Find\chrgText\cpMin, Find\chrgText\cpMax)
                FindLastSetSelection = Find\chrgText\cpMin
                FindSearchContinueMarker = Find\chrgText\cpMin ; so the next 'replace' will find this again
                Mode = 1
              EndIf
              
            Case 3 ; replace all
              
              SendEditorMessage(#SCI_SETSEL, Find\chrgText\cpMin, Find\chrgText\cpMax)
              SendEditorMessage(#SCI_REPLACESEL, 0, *ReplaceString)
              FindLastSetSelection = -1
              FindSearchContinueMarker = 0
              
              If ListSize(Rectangle()) > 0 ; the end of the selected range moves with the replacement
                Rectangle()\End + StringByteLength(FindReplaceString$, StringMode) - StringByteLength(FindSearchString$, StringMode)
              EndIf

				Case 4						; [ZC-FindCount] count: nothing changes, just go on to the next one
					AddElement(FindAllHits())						; [ZC-FindAll] remember it for Find All
					FindAllHits()\iLine	= line					; [ZC-FindAll]
					FindAllHits()\iStart	= Find\chrgText\cpMin	; [ZC-FindAll]
					FindAllHits()\iEnd		= Find\chrgText\cpMax	; [ZC-FindAll]

          EndSelect
          

				If Mode = 4															; [ZC-FindCount] count: carry on after the match (no replace text)
					Find\chrg\cpMin = Find\chrgText\cpMin + StringByteLength(FindSearchString$, StringMode)	; [ZC-FindCount]
				Else																; [ZC-FindCount]
          Find\chrg\cpMin = Find\chrgText\cpMin + StringByteLength(FindReplaceString$, StringMode)
          SelectionEnd + StringByteLength(FindReplaceString$, StringMode) - StringByteLength(FindSearchString$, StringMode)
          Find\chrg\cpMax + StringByteLength(FindReplaceString$, StringMode) - StringByteLength(FindSearchString$, StringMode)
				EndIf																; [ZC-FindCount]

          
        Else
          
          If Mode = 1 Or Mode = 4 Or FindReplaceString$ = "" ; [ZC-FindCount] Mode 4 added
            Find\chrg\cpMin = Find\chrgText\cpMin + StringByteLength(FindSearchString$, StringMode)
          Else
            Find\chrg\cpMin = Find\chrgText\cpMin + StringByteLength(FindReplaceString$, StringMode)
          EndIf
          
        EndIf
        
        If Result = -1 And Success = 0 And Mode <> 3 And Mode <> 4 ; [ZC-FindCount] no wrap question when counting
          SendEditorMessage(#SCI_SETSEL, SelectionStart, SelectionEnd)
          If ContinueQuestionAsked = 0
            ContinueQuestionAsked = 1
            
            ; We use OkCancel instead of YesNo as the 'Esc' key is handled with a 'Cancel' button
            ;
            If Reverse
              If FindAutoWrap Or (MessageRequester(#ProductName$, Language("Find","NoMoreMatches")+"."+#NewLine+Language("Find","ContinueSearchReverse"), #FLAG_Question|#PB_MessageRequester_OkCancel) = #PB_MessageRequester_ResultOk)
                Find\chrg\cpMin = SendEditorMessage(#SCI_GETTEXTLENGTH, 0, 0)
                Find\chrg\cpMax = 0
                Result = 0 ; do not end the loop yet!
              EndIf
            Else
              If FindAutoWrap Or (MessageRequester(#ProductName$, Language("Find","NoMoreMatches")+"."+#NewLine+Language("Find","ContinueSearch"), #FLAG_Question|#PB_MessageRequester_OkCancel) = #PB_MessageRequester_ResultOk)
                Find\chrg\cpMin = 0
                Result = 0 ; do not end the loop yet!
              EndIf
            EndIf
          Else
            MessageRequester(#ProductName$, Language("Find","NoMoreMatches")+".", #FLAG_Info)
          EndIf
          
        ElseIf Result <> -1 And Success = 0 And Mode <> 3 And Mode <> 4 ; [ZC-FindCount]
          ; If an occurrence was found, but ignored (comment or string), must continue
          If Reverse
            Find\chrg\cpMin = Result - StringByteLength(FindSearchString$, StringMode)
          Else
            Find\chrg\cpMin = Result + StringByteLength(FindSearchString$, StringMode)
          EndIf
          
        EndIf
        
      Until Result = -1 Or (Success And Mode <> 3 And Mode <> 4) ; [ZC-FindCount] count goes on to the end
      

			If Mode <> 4								; [ZC-FindAll] counting must not change where Find Next goes on from
				FindLastSearchString$ = FindSearchString$
			EndIf										; [ZC-FindAll]
      
      FreeMemory(Find\lpstrText) ; its the utf8/ascii buffer
      FreeMemory(*ReplaceString)
      

			If Mode = 4								; [ZC-FindCount] count: the selection was not touched, the Find window keeps the focus
				ProcedureReturn MatchesFound		; [ZC-FindCount]
			EndIf									; [ZC-FindCount]

      If Mode = 2 And Success ; in case of Mode 2, do a normal find too!
        ProcedureReturn FindText(1, Reverse)
        
      Else
        
        If Mode = 3 And FindSelectionOnly
          SendEditorMessage(#SCI_SETSEL, SelectionStart, SelectionEnd)
        EndIf
        If Mode = 3
          
          If MatchesFound > 0 And *ActiveSource\IsCode
            ; rescan source and update lists
            FullSourceScan(*ActiveSource)
            UpdateFolding(*ActiveSource, 0, -1)
            UpdateProcedureList()
            UpdateVariableViewer()
          EndIf
          
          MessageRequester(#ProductName$, Language("Find","SearchComplete")+"."+#NewLine+Str(MatchesFound)+" "+Language("Find","MatchesFound")+".", #FLAG_Info)
        EndIf
        
        SetActiveGadget(*ActiveSource\EditorGadget)
      EndIf
    EndIf
    
    ProcedureReturn Success
  EndProcedure
  
  Procedure ResizeEditorGadget(Gadget, X, Y, Width, Height)
    ResizeGadget(Gadget, x, y, Width, Height)
  EndProcedure
  
  Procedure FreeEditorGadget(Gadget)
    DeleteMapElement(iZCEditCount(), Str(Gadget))	; [ZC-SpeedScan] a new editor may get this number later
    DeleteMapElement(iZCScanCount(), Str(Gadget))	; [ZC-SpeedScan]
    FreeGadget(Gadget)
  EndProcedure
  
  Procedure HideEditorGadget(Gadget, Hide)
    HideGadget(Gadget, Hide)
  EndProcedure
  
	; [ZC-Trace] while tracing: a box around the line the debugger stopped at (its text, from the first
	; character that isn't a space or tab to the end of the line)
	Procedure ZC_TraceBox(iLine.i)
		Protected iStart.i, iEnd.i

		SendEditorMessage(#SCI_INDICSETSTYLE,	#INDICATOR_ZCTrace, 7)			; 7 = INDIC_ROUNDBOX
		SendEditorMessage(#SCI_INDICSETFORE,	#INDICATOR_ZCTrace, RGB(255, 165, 0))	; orange: shows on dark and light themes
		SendEditorMessage(2523,					#INDICATOR_ZCTrace, 50)			; SCI_INDICSETALPHA: the fill, faint
		SendEditorMessage(2558,					#INDICATOR_ZCTrace, 255)		; SCI_INDICSETOUTLINEALPHA: the frame, solid
		SendEditorMessage(#SCI_SETINDICATORCURRENT, #INDICATOR_ZCTrace, 0)
		SendEditorMessage(#SCI_INDICATORCLEARRANGE, 0, SendEditorMessage(#SCI_GETLENGTH, 0, 0))

		iStart	= SendEditorMessage(#SCI_GETLINEINDENTPOSITION, iLine, 0)
		iEnd	= SendEditorMessage(#SCI_GETLINEENDPOSITION, iLine, 0)

		If iEnd <= iStart									; an empty line: still something to see
			iStart	= SendEditorMessage(#SCI_POSITIONFROMLINE, iLine, 0)
			iEnd	= iStart + 1
		EndIf

		SendEditorMessage(#SCI_INDICATORFILLRANGE, iStart, iEnd - iStart)
	EndProcedure

  Procedure MarkCurrentLine(LineNumber) ; works on current source
    Protected Position
    Protected iZCTop	; [ZC-Explicit] 18/12/2026 were undeclared (EnableExplicit)
    
    SendEditorMessage(#SCI_MARKERADD, LineNumber-1, #MARKER_CurrentLine)  ; line background
    SendEditorMessage(#SCI_MARKERADD, LineNumber-1, #MARKER_CurrentLineSymbol)  ; marker symbol

		If giZCTrace						; [ZC-Trace] the box around the line
			ZC_TraceBox(LineNumber - 1)
		EndIf

    
    ; set the line into view (don't use ChangeActiveLine() here as it will scroll the line to top
    Position = SendEditorMessage(#SCI_POSITIONFROMLINE, LineNumber-1, 0)
    SendEditorMessage(#SCI_ENSUREVISIBLE, LineNumber-1, 0) ; Ensure the block is unfolded, if it was folded. Needs to be before #SCI_GOTOLINE (https://www.purebasic.fr/english/viewtopic.php?f=4&t=44871)
    SendEditorMessage(#SCI_SETSEL, Position, Position)
    SendEditorMessage(#SCI_SCROLLCARET, 0, 0)
		
		If giZCTrace		; [ZC-TraceTop] while tracing the line is kept 5th from the top of the editor
			iZCTop = SendEditorMessage(#SCI_VISIBLEFROMDOCLINE, LineNumber - 1, 0) - 4
			If iZCTop < 0 : iZCTop = 0 : EndIf
			SendEditorMessage(#SCI_SETFIRSTVISIBLELINE, iZCTop, 0)
		EndIf
		
  EndProcedure
  
  Procedure ClearCurrentLine(*Source.SourceFile)  ; works on all sources
    ScintillaSendMessage(*Source\EditorGadget, #SCI_MARKERDELETEALL, #MARKER_CurrentLine, 0)
    ScintillaSendMessage(*Source\EditorGadget, #SCI_MARKERDELETEALL, #MARKER_CurrentLineSymbol, 0)
		ScintillaSendMessage(*Source\EditorGadget, #SCI_SETINDICATORCURRENT, #INDICATOR_ZCTrace, 0)		; [ZC-Trace] the trace box too
		ScintillaSendMessage(*Source\EditorGadget, #SCI_INDICATORCLEARRANGE, 0, ScintillaSendMessage(*Source\EditorGadget, #SCI_GETLENGTH, 0, 0))
    If *Source = *ActiveSource ; removing background markers sometimes is only done when redrawing.. really annoying!
      RedrawGadget(*Source\EditorGadget)
    EndIf
  EndProcedure
  
  Procedure MarkErrorLine(LineNumber)  ; works on current source
    SendEditorMessage(#SCI_MARKERADD, LineNumber-1, #MARKER_Error)
    SendEditorMessage(#SCI_MARKERADD, LineNumber-1, #MARKER_ErrorSymbol)
  EndProcedure
  
  Procedure MarkWarningLine(LineNumber)  ; works on current source
    SendEditorMessage(#SCI_MARKERADD, LineNumber-1, #MARKER_Warning)
    SendEditorMessage(#SCI_MARKERADD, LineNumber-1, #MARKER_WarningSymbol)
  EndProcedure
  
  Procedure ClearErrorLines(*Source.SourceFile)  ; works on all sources
    ScintillaSendMessage(*Source\EditorGadget, #SCI_MARKERDELETEALL, #MARKER_Warning, 0)
    ScintillaSendMessage(*Source\EditorGadget, #SCI_MARKERDELETEALL, #MARKER_WarningSymbol, 0)
    ScintillaSendMessage(*Source\EditorGadget, #SCI_MARKERDELETEALL, #MARKER_Error, 0)
    ScintillaSendMessage(*Source\EditorGadget, #SCI_MARKERDELETEALL, #MARKER_ErrorSymbol, 0)
    If *Source = *ActiveSource ; removing background markers sometimes is only done when redrawing.. really annoying!
      RedrawGadget(*Source\EditorGadget)
    EndIf
  EndProcedure
  
  Procedure GetBreakPoint(*Source.SourceFile, LineNumber)
    ProcedureReturn ScintillaSendMessage(*Source\EditorGadget, #SCI_MARKERNEXT, LineNumber, 1<<#MARKER_Breakpoint)
  EndProcedure
  
  Procedure ClearBreakPoint(LineNumber)
    SendEditorMessage(#SCI_MARKERDELETE, LineNumber, #MARKER_Breakpoint)
    SendEditorMessage(#SCI_MARKERDELETE, LineNumber, #MARKER_BreakpointSymbol)
    RedrawGadget(*ActiveSource\EditorGadget)
  EndProcedure
  
  Procedure MarkBreakPoint(LineNumber)
    SendEditorMessage(#SCI_MARKERADD, LineNumber, #MARKER_Breakpoint)
    SendEditorMessage(#SCI_MARKERADD, LineNumber, #MARKER_BreakpointSymbol)
  EndProcedure
  
  Procedure ClearAllBreakPoints(*Source.SourceFile)
    ScintillaSendMessage(*Source\EditorGadget, #SCI_MARKERDELETEALL, #MARKER_Breakpoint, 0)
    ScintillaSendMessage(*Source\EditorGadget, #SCI_MARKERDELETEALL, #MARKER_BreakpointSymbol, 0)
    If *Source = *ActiveSource ; removing background markers sometimes is only done when redrawing.. really annoying!
      RedrawGadget(*Source\EditorGadget)
    EndIf
  EndProcedure
  
CompilerEndIf
