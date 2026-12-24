; --------------------------------------------------------------------------------------------
;  Copyright (c) Fantaisie Software. All rights reserved.
;  Dual licensed under the GPL and Fantaisie Software licenses.
;  See LICENSE and LICENSE-FANTAISIE in the project root for license information.
; --------------------------------------------------------------------------------------------
;  [ZC-Licence] MODIFIED FILE - changed by Zeb & Claude (unofficial dark-mode IDE fork, not by Fantaisie Software).
;  Based on fantaisie-software/purebasic, branch devel, commit d6bf109 of 2026-11-18 ([ZC-Merge] merged 2026-11-20, first based on edb9c0e of 2026-10-08). Last modified 2026-12-10 ([ZC-FindMark2] the matches of a project / folder search coloured); before: 2026-12-10 ([ZC-Progress] the progress bar); before: 2026-12-10 ([ZC-ModernFindWin] flat gadgets in the Modern look); 2026-12-10 ([ZC-FindSmooth] no flicker while the window is resized); 2026-12-10 ([ZC-FindBlue] no blue flash in the boxes while the window is resized); 2026-12-10 ([ZC-ModernFind] Find All's results on the Find results page in the modern look); 2026-11-25 ([ZC-LogJump]); 2026-11-17 ([ZC-FindSel]); 2026-10-30 ([ZC-FindIn]).
;  Every change is marked [ZC-...]; see CHANGES-DarkMode.txt. Changes released under the GPL v3.
;  [ZC-Credit] Extra term for these changes (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------


; [ZC-Regex] ---------------------------------------------------------------------------------
; "Regular expression (PCRE2)" option of the Find/Replace window.
; While it is ticked, the search text is checked as you type: green when it is a valid
; expression, red when it is not (the error is shown next to the checkbox).
; The search itself is done by FindTextRegex() in ScintillaHighlighting.pb.

Global FindRegexColor = -1 ; text colour of the search field, -1 = normal colours

; flags used for checking and for searching, from the flag checkboxes (and "Case Sensitive")
Procedure FindRegexFlags()
  Protected Flags	; [ZC-Explicit] 19/12/2026 the regex flags being built (undeclared before)
  Flags = 0
  
  If FindRegexMultiLine  : Flags | #PB_RegularExpression_MultiLine  : EndIf ; ^ and $ at every line start / end
  If FindRegexAnyNewLine : Flags | #PB_RegularExpression_AnyNewLine : EndIf ; CRLF, LF and CR all count as line ends
  If FindRegexDotAll     : Flags | #PB_RegularExpression_DotAll     : EndIf ; . matches line ends too
  If FindRegexExtended   : Flags | #PB_RegularExpression_Extended   : EndIf ; spaces ignored, # starts a comment
  
  If FindCaseSensitive = 0
    Flags | #PB_RegularExpression_NoCase
  EndIf
  
  ProcedureReturn Flags
EndProcedure

; read the regex checkboxes into the globals; the flag boxes only make sense with "Regular expression" ticked
Procedure ReadFindRegexOptions()
  FindRegex           = GetGadgetState(#GADGET_Find_Regex)
  FindRegexMultiLine  = GetGadgetState(#GADGET_Find_MultiLine)
  FindRegexAnyNewLine = GetGadgetState(#GADGET_Find_AnyNewLine)
  FindRegexDotAll     = GetGadgetState(#GADGET_Find_DotAll)
  FindRegexExtended   = GetGadgetState(#GADGET_Find_Extended)
  FindCaseSensitive   = GetGadgetState(#GADGET_Find_Case)
  
  DisableGadget(#GADGET_Find_MultiLine,  Bool(FindRegex = 0))
  DisableGadget(#GADGET_Find_AnyNewLine, Bool(FindRegex = 0))
  DisableGadget(#GADGET_Find_DotAll,     Bool(FindRegex = 0))
  DisableGadget(#GADGET_Find_Extended,   Bool(FindRegex = 0))
EndProcedure

CompilerIf #CompileWindows
  Global FindRegexOldProc, FindRegexEdit
  
  ; The edit field inside the combobox asks its parent for its colours (WM_CTLCOLOREDIT).
  ; Let PureBasic / DarkMode answer as usual (background), then put our own text colour on top.
  Procedure FindRegexComboProc(hWnd, uMsg, wParam, lParam)
    Protected Result	; [ZC-Explicit] 18/12/2026 were undeclared (EnableExplicit)
    Result = CallWindowProc_(FindRegexOldProc, hWnd, uMsg, wParam, lParam)
    
    If uMsg = #WM_CTLCOLOREDIT And lParam = FindRegexEdit And FindRegexColor <> -1
      SetTextColor_(wParam, FindRegexColor)
    EndIf
    
    ProcedureReturn Result
  EndProcedure
  
  Procedure FindRegexSubclass()
    Protected Info.COMBOBOXINFO	; [ZC-Explicit] 18/12/2026 were undeclared (EnableExplicit)
    ; [ZC-Explicit] 18/12/2026 was: Info.COMBOBOXINFO (now declared above)
    Info\cbSize = SizeOf(COMBOBOXINFO)
    
    FindRegexEdit = 0
    If SendMessage_(GadgetID(#GADGET_Find_FindWord), $164, 0, @Info) And Info\hwndItem ; $164 = CB_GETCOMBOBOXINFO
      FindRegexEdit    = Info\hwndItem
      FindRegexOldProc = SetWindowLongPtr_(GetParent_(FindRegexEdit), #GWLP_WNDPROC, @FindRegexComboProc())
    EndIf
  EndProcedure
CompilerEndIf

; [ZC-FindBlue] added 10/12/2026 - Zeb & Claude ------------------------------------------------
; Windows selects all the text of an editable drop-down box each time the box is resized, and takes the
; selection off again just after: a blue flash. While one is being resized that selection is not made.
CompilerIf #CompileWindows

	Global giZCFindSizing.i		; > 0 while one of the boxes is being resized

	Procedure.i iZC_FindBlueProc(hWnd.i, uMsg.i, wParam.i, lParam.i)	; the box and the edit field in it
		Protected iOld.i = GetProp_(hWnd, "ZCFindBlue"), iResult.i

		If iOld = 0
			ProcedureReturn DefWindowProc_(hWnd, uMsg, wParam, lParam)
		EndIf

		Select uMsg

			Case #WM_SIZE, #WM_WINDOWPOSCHANGED
				giZCFindSizing	+ 1
				iResult			= CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
				giZCFindSizing	- 1
				ProcedureReturn iResult

			Case #WM_ENTERSIZEMOVE								; [ZC-FindSmooth] (only the window gets these two) its border is held:
				SetWindowLongPtr_(hWnd, #GWL_EXSTYLE, GetWindowLongPtr_(hWnd, #GWL_EXSTYLE) | #WS_EX_COMPOSITED)	; drawn off the screen, then shown in one go

			Case #WM_EXITSIZEMOVE								; [ZC-FindSmooth] let go: drawn as usual again
				SetWindowLongPtr_(hWnd, #GWL_EXSTYLE, GetWindowLongPtr_(hWnd, #GWL_EXSTYLE) & ~#WS_EX_COMPOSITED)
				RedrawWindow_(hWnd, 0, 0, #RDW_INVALIDATE | #RDW_ERASE | #RDW_ALLCHILDREN)

			Case #EM_SETSEL

				If giZCFindSizing
					ProcedureReturn 0
				EndIf

			Case #WM_NCDESTROY									; going: its own procedure back
				SetWindowLongPtr_(hWnd, #GWLP_WNDPROC, iOld)
				RemoveProp_(hWnd, "ZCFindBlue")

		EndSelect

		ProcedureReturn CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
	EndProcedure

	Procedure ZC_FindBlueHook(hWnd.i)

		If hWnd And GetProp_(hWnd, "ZCFindBlue") = 0
			SetProp_(hWnd, "ZCFindBlue", GetWindowLongPtr_(hWnd, #GWLP_WNDPROC))
			SetWindowLongPtr_(hWnd, #GWLP_WNDPROC, @iZC_FindBlueProc())
		EndIf

	EndProcedure

	; [ZC-FindSmooth] added 10/12/2026 - the Find window: no flicker while it is resized (its gadgets were moved and
	; painted one by one, each on a background just wiped clean)
	Procedure ZC_FindSmooth(hWnd.i)
		SetWindowLongPtr_(hWnd, #GWL_STYLE, GetWindowLongPtr_(hWnd, #GWL_STYLE) | #WS_CLIPCHILDREN)	; the background isn't wiped under the gadgets
		ZC_FindBlueHook(hWnd)
	EndProcedure

	Procedure ZC_FindBlueCombo(iGadget.i)
		Protected stInfo.COMBOBOXINFO

		stInfo\cbSize = SizeOf(COMBOBOXINFO)

		If SendMessage_(GadgetID(iGadget), $164, 0, @stInfo) And stInfo\hwndItem	; $164 = CB_GETCOMBOBOXINFO
			ZC_FindBlueHook(stInfo\hwndItem)
			ZC_FindBlueHook(GetParent_(stInfo\hwndItem))
		EndIf

	EndProcedure

CompilerEndIf
; [ZC-FindBlue] end ----------------------------------------------------------------------------

; check the search text and colour it (called on every change of the text or of the checkbox)
Procedure UpdateFindRegexState()
  Protected ColorInvalid, ColorValid, Info$, Regex, Text$	; [ZC-Explicit] 18/12/2026 were undeclared (EnableExplicit)
  Info$          = ""
  FindRegexColor = -1
  
  If GetGadgetState(#GADGET_Find_Regex)
    Text$ = GetGadgetText(#GADGET_Find_FindWord)
    
    If Text$ <> ""
      
      ; colours that stay readable on a light and on a dark background
      ColorValid   = RGB(0, 140, 0)
      ColorInvalid = RGB(210, 0, 0)
      
      CompilerIf #CompileWindows
        If DarkMode::IsEnabled()
          ColorValid   = RGB(110, 215, 110)
          ColorInvalid = RGB(255, 110, 110)
        EndIf
      CompilerEndIf
      
      Regex = CreateRegularExpression(#PB_Any, Text$, FindRegexFlags())
      
      If Regex
        FreeRegularExpression(Regex)
        FindRegexColor = ColorValid
        Info$          = Language("Find","RegexValid")
      Else
        FindRegexColor = ColorInvalid
        Info$          = RegularExpressionError()
      EndIf
      
    EndIf
  EndIf
  
  SetGadgetText(#GADGET_Find_RegexInfo, Info$)
  GadgetToolTip(#GADGET_Find_RegexInfo, Info$) ; the whole error, in case it is too long for the window
  
  If FindRegexColor = -1
    SetGadgetColor(#GADGET_Find_RegexInfo, #PB_Gadget_FrontColor, #PB_Default)
  Else
    SetGadgetColor(#GADGET_Find_RegexInfo, #PB_Gadget_FrontColor, FindRegexColor)
  EndIf
  
  CompilerIf #CompileWindows
    If FindRegexEdit
      InvalidateRect_(FindRegexEdit, 0, #True) ; repaint the search text in its new colour
    EndIf
  CompilerEndIf
EndProcedure

; ---- Patterns list ----
; Built-in patterns: fixed here (each one tested with PCRE2 on PureBasic source), the user can't
; change or remove them. The user's own patterns are in FindUserPatterns(), saved in the
; preferences ([FindRegexPatterns] in PureBasic.prefs) and can be added and removed.
; Item data in the combobox: 0 = heading, >0 = built-in pattern n, <0 = own pattern -n

Global NewList FindBuiltInPatterns.FindRegexPattern()

Procedure BuiltInPattern(Name$, Pattern$, HasReplace = #False, Replace$ = "")
  AddElement(FindBuiltInPatterns())
  FindBuiltInPatterns()\Name$      = Name$
  FindBuiltInPatterns()\Pattern$   = Pattern$
  FindBuiltInPatterns()\HasReplace = HasReplace
  FindBuiltInPatterns()\Replace$   = Replace$
EndProcedure

Procedure InitBuiltInPatterns()
  If ListSize(FindBuiltInPatterns()) = 0
    
    BuiltInPattern("Declarations", "") ; heading
    BuiltInPattern("Procedure lines  (name in $1)", "^[ \t]*Procedure(?:C|DLL|CDLL)?(?:\.\w+)?[ \t]+(\w+)")
    BuiltInPattern("Declare lines  (name in $1)", "^[ \t]*Declare(?:C|DLL|CDLL)?(?:\.\w+)?[ \t]+(\w+)")
    BuiltInPattern("Macro lines  (name in $1)", "^[ \t]*Macro[ \t]+(\w+)")
    BuiltInPattern("Structure lines  (name in $1)", "^[ \t]*Structure[ \t]+(\w+)")
    BuiltInPattern("Module / DeclareModule lines  (name in $1)", "^[ \t]*(?:Declare)?Module[ \t]+(\w+)")
    BuiltInPattern("Interface lines  (name in $1)", "^[ \t]*Interface[ \t]+(\w+)")
    BuiltInPattern("Prototype lines  (name in $1)", "^[ \t]*Prototype(?:C)?(?:\.\w+)?[ \t]+(\w+)")
    BuiltInPattern("Enumeration lines", "^[ \t]*Enumeration(?:Binary)?\b.*$")
    BuiltInPattern("Constant definitions  (name in $1)", "^[ \t]*(#\w+\$?)[ \t]*=")
    BuiltInPattern("Labels  (DataSection, Goto; name in $1)", "^[ \t]*(\w+):[ \t]*(?:;.*)?$")
    BuiltInPattern("Include lines  (XIncludeFile, IncludeBinary, IncludePath)", "^[ \t]*X?Include(?:File|Binary|Path)\b.*$")
    BuiltInPattern("Compiler directives  (CompilerIf, CompilerSelect...)", "^[ \t]*Compiler(?:If|ElseIf|Else|EndIf|Select|Case|Default|EndSelect|Error|Warning)\b.*$")
    BuiltInPattern("Global / Protected / Shared / Static / Define", "\b(?:Global|Protected|Shared|Static|Define)\b")
    
    BuiltInPattern("Names and variables", "") ; heading
    BuiltInPattern("Calls and commands  (name in $1)", "\b(\w+)[ \t]*\(")
    BuiltInPattern("Windows API calls  (name_ in $1)", "\b(\w+_)\(")
    BuiltInPattern("#PB_ constants", "#PB_\w+")
    BuiltInPattern("All constants", "#\w+\$?")
    BuiltInPattern("Variables with a type prefix  (iIndex, sName...)", "(?-i)\b[ilbwqsfdaucp][A-Z]\w*")
    BuiltInPattern("Typed names  (x.l, p.Point, Procedure.i)", "(?-i)\b\w+\.(?:[ibwlqfdsacu]|[A-Z]\w*)\b")
    BuiltInPattern("Pointers  (*ptr)", "(?<![\w)\]])\*[A-Za-z_]\w*")
    BuiltInPattern("Address of  (@var, @Proc())", "@\w+(?:\(\))?")
    BuiltInPattern("Structure fields  (p\x, *ptr\x\y)", "\b\w+(?:\\\w+)+")
    
    BuiltInPattern("Numbers and strings", "") ; heading
    BuiltInPattern("Strings", Chr(34) + "[^" + Chr(34) + "\r\n]*" + Chr(34))
    BuiltInPattern("Escaped strings  (~" + Chr(34) + "..." + Chr(34) + ")", "~" + Chr(34) + "(?:[^" + Chr(34) + "\\\r\n]|\\.)*" + Chr(34))
    BuiltInPattern("Empty strings  (" + Chr(34) + Chr(34) + ")", "(?<!" + Chr(34) + ")" + Chr(34) + Chr(34) + "(?!" + Chr(34) + ")")
    BuiltInPattern("Character constants  ('A')", "'[^'\r\n]+'")
    BuiltInPattern("Hex numbers  ($FF)", "\$[0-9A-Fa-f]+")
    BuiltInPattern("Binary numbers  (%1011)", "(?<![\w)\]])%[01]+\b")
    BuiltInPattern("Decimal numbers  (3.14, 1.5e10)", "\b\d+\.\d+(?:[eE][+-]?\d+)?\b")
    BuiltInPattern("Numbers of 3 or more digits  (magic numbers)", "(?<![\w$#.%])\d{3,}\b")
    BuiltInPattern("Web addresses", "https?://[^\s" + Chr(34) + "']+")
    
    BuiltInPattern("GUI and events", "") ; heading
    BuiltInPattern("Gadget commands  (ButtonGadget(...))", "\b\w+Gadget[ \t]*\(")
    BuiltInPattern("#PB_Any results  (variable in $1)", "(\w+)[ \t]*=[ \t]*\w+[ \t]*\([ \t]*#PB_Any\b")
    BuiltInPattern("Event functions  (EventGadget()...)", "\bEvent\w*\(\)")
    BuiltInPattern("Colours  (RGB(...), RGBA(...))", "\bRGBA?[ \t]*\([^)\r\n]*\)")
    
    BuiltInPattern("Code checks", "") ; heading
    BuiltInPattern("Comments  (tick: Don't search in Strings)", ";.*$")
    BuiltInPattern("TODO / FIXME / HACK comments", ";.*\b(?:TODO|FIXME|HACK|XXX)\b.*$")
    BuiltInPattern("Commented-out code lines", "^[ \t]*;[ \t]*(?:If|For|While|Repeat|Select|Debug|Procedure|Protected|Global|Define|\w+[ \t]*=|\w+[ \t]*\()")
    BuiltInPattern("Debug lines", "^[ \t]*Debug\b.*$")
    BuiltInPattern("ProcedureReturn lines", "^[ \t]*ProcedureReturn\b.*$")
    BuiltInPattern("Delay() calls", "\bDelay[ \t]*\(")
    BuiltInPattern("Lines longer than 120 characters", "^.{121,}$")
    BuiltInPattern("Several statements on one line  ( : )", "\S[ \t]+:[ \t]+\S")
    BuiltInPattern("Same word twice  (the the, EndIf EndIf)", "\b(\w+)[ \t]+\1\b")
    BuiltInPattern("Lines indented with spaces", "^ +(?=\S)")
    BuiltInPattern("Indents mixing tabs and spaces", "^(?:\t+ +| +\t)[ \t]*(?=\S)")
    
    BuiltInPattern("Tidy up  (fills in the replacement)", "") ; heading
    BuiltInPattern("Trailing spaces and tabs  -> removed", "[ \t]+$", #True, "")
    BuiltInPattern("Runs of empty lines  -> one empty line", "(?:[ \t]*\R){3,}", #True, "\n\n")
    BuiltInPattern("Comment out Debug lines", "^([ \t]*)(Debug\b)", #True, "$1;$2")
    BuiltInPattern("Uncomment Debug lines", "^([ \t]*);[ \t]*(Debug\b)", #True, "$1$2")
    BuiltInPattern("Delete Debug lines", "^[ \t]*Debug\b.*\R", #True, "")
    BuiltInPattern("Space after commas  (tick: Don't search in Strings)", ",(?=[^\s,])", #True, ", ")
    BuiltInPattern("4 leading spaces  -> tab  (Replace All again for each level)", "^(\t*) {4}", #True, "$1\t")
  EndIf
EndProcedure

; [ZC-Regex] pad a description to iWidth pixels so the patterns after it line up in one column.
; Must be called between StartDrawing() and StopDrawing() with the list's font selected.
; A ComboBox list doesn't expand Tab characters, so the width is measured in the list's own font
; and made up with spaces, then hair spaces (about 1 pixel each) for the last pixel or two.
Procedure.s PadPatternName(sName.s, iWidth.i)
  Protected sPadded.s = sName, iBefore.i, iHair.i
  
  While TextWidth(sPadded + " ") <= iWidth
    sPadded + " "
  Wend
  
  For iHair = 1 To 8 ; hair spaces: at most 8, and stop if the font draws them with no width
    iBefore = TextWidth(sPadded)
    
    If TextWidth(sPadded + Chr($200A)) > iWidth Or TextWidth(sPadded + Chr($200A)) = iBefore
      Break
    EndIf
    
    sPadded + Chr($200A)
  Next iHair
  
  ProcedureReturn sPadded
EndProcedure

; (re)fill the Patterns combobox: built-in ones, then the user's own
; [ZC-Regex] the descriptions are padded to the longest one, so all the patterns line up
Procedure FillFindPatterns()
  Protected iImage.i, bDrawing.i, iWidth.i, iColumn.i, sIndent.s = "      ", sGap.s = "      "
  Protected i	; [ZC-Explicit] 19/12/2026 were undeclared (EnableExplicit)
  
  InitBuiltInPatterns()
  ClearGadgetItems(#GADGET_Find_Patterns)
  
  AddGadgetItem(#GADGET_Find_Patterns, -1, Language("Find","PatternChoose"))
  SetGadgetItemData(#GADGET_Find_Patterns, 0, 0)
  
  ; measure the descriptions in the list's own font
  iImage = CreateImage(#PB_Any, 1, 1)
  
  If iImage And StartDrawing(ImageOutput(iImage))
    bDrawing = #True
    DrawingFont(GetGadgetFont(#GADGET_Find_Patterns))
    
    ForEach FindBuiltInPatterns()
      
      If FindBuiltInPatterns()\Pattern$ <> "" And TextWidth(FindBuiltInPatterns()\Name$) > iWidth
        iWidth = TextWidth(FindBuiltInPatterns()\Name$)
      EndIf
      
    Next
    
    ForEach FindUserPatterns()
      
      If TextWidth(FindUserPatterns()\Name$) > iWidth
        iWidth = TextWidth(FindUserPatterns()\Name$)
      EndIf
      
    Next
    
    iColumn = iWidth + TextWidth(sGap) ; where every pattern starts
  EndIf
  
  i = 0
  ForEach FindBuiltInPatterns()
    i + 1
    
    If FindBuiltInPatterns()\Pattern$ = "" ; a heading: can't be chosen
      AddGadgetItem(#GADGET_Find_Patterns, -1, "") ; [ZC-Regex] empty line above each heading, easier on the eye
      SetGadgetItemData(#GADGET_Find_Patterns, CountGadgetItems(#GADGET_Find_Patterns)-1, 0)
      AddGadgetItem(#GADGET_Find_Patterns, -1, "----- " + FindBuiltInPatterns()\Name$ + " -----")
      SetGadgetItemData(#GADGET_Find_Patterns, CountGadgetItems(#GADGET_Find_Patterns)-1, 0)
    Else
      
      If bDrawing
        AddGadgetItem(#GADGET_Find_Patterns, -1, sIndent + PadPatternName(FindBuiltInPatterns()\Name$, iColumn) + FindBuiltInPatterns()\Pattern$)
      Else
        AddGadgetItem(#GADGET_Find_Patterns, -1, sIndent + FindBuiltInPatterns()\Name$ + sGap + FindBuiltInPatterns()\Pattern$)
      EndIf
      
      SetGadgetItemData(#GADGET_Find_Patterns, CountGadgetItems(#GADGET_Find_Patterns)-1, i)
    EndIf
    
  Next
  
  If ListSize(FindUserPatterns()) > 0
    AddGadgetItem(#GADGET_Find_Patterns, -1, "") ; [ZC-Regex] empty line above the heading
    SetGadgetItemData(#GADGET_Find_Patterns, CountGadgetItems(#GADGET_Find_Patterns)-1, 0)
    AddGadgetItem(#GADGET_Find_Patterns, -1, Language("Find","PatternUser"))
    SetGadgetItemData(#GADGET_Find_Patterns, CountGadgetItems(#GADGET_Find_Patterns)-1, 0)
    
    i = 0
    ForEach FindUserPatterns()
      i + 1
      
      If bDrawing
        AddGadgetItem(#GADGET_Find_Patterns, -1, sIndent + PadPatternName(FindUserPatterns()\Name$, iColumn) + FindUserPatterns()\Pattern$)
      Else
        AddGadgetItem(#GADGET_Find_Patterns, -1, sIndent + FindUserPatterns()\Name$ + sGap + FindUserPatterns()\Pattern$)
      EndIf
      
      SetGadgetItemData(#GADGET_Find_Patterns, CountGadgetItems(#GADGET_Find_Patterns)-1, -i)
    Next
  EndIf
  
  If bDrawing
    StopDrawing()
  EndIf
  
  If iImage
    FreeImage(iImage)
  EndIf
  ; [ZC-Regex] end of padding
  
  SetGadgetState(#GADGET_Find_Patterns, 0)
  DisableGadget(#GADGET_Find_PatternRemove, #True)
EndProcedure

; a pattern was chosen: put it in the search box (and its replacement), tick "Regular expression"
Procedure UseFindPattern()
  Protected *Pattern.FindRegexPattern
  Protected Item, ItemData	; [ZC-Explicit] 18/12/2026 were undeclared (EnableExplicit)
  
  Item = GetGadgetState(#GADGET_Find_Patterns)
  If Item < 0
    ProcedureReturn
  EndIf
  
  ItemData = GetGadgetItemData(#GADGET_Find_Patterns, Item)
  DisableGadget(#GADGET_Find_PatternRemove, Bool(ItemData >= 0)) ; only own patterns can be removed
  
  If ItemData > 0
    *Pattern = SelectElement(FindBuiltInPatterns(), ItemData-1)
  ElseIf ItemData < 0
    *Pattern = SelectElement(FindUserPatterns(), -ItemData-1)
  Else
    *Pattern = 0 ; heading line
  EndIf
  
  If *Pattern
    SetGadgetText(#GADGET_Find_FindWord, *Pattern\Pattern$)
    
    If *Pattern\HasReplace
      SetGadgetText(#GADGET_Find_ReplaceWord, *Pattern\Replace$)
    EndIf
    
    SetGadgetState(#GADGET_Find_Regex, 1)
    ReadFindRegexOptions()
    UpdateFindRegexState()
    SetActiveGadget(#GADGET_Find_FindWord)
  EndIf
EndProcedure

; "Add": the search text (and the replacement, if "Replace with" is ticked) as an own pattern
Procedure AddFindPattern()
  Protected Name$, Pattern$, Regex	; [ZC-Explicit] 18/12/2026 were undeclared (EnableExplicit)
  Pattern$ = GetGadgetText(#GADGET_Find_FindWord)
  Regex    = 0
  
  If Pattern$ <> ""
    Regex = CreateRegularExpression(#PB_Any, Pattern$, FindRegexFlags())
  EndIf
  
  If Regex = 0
    MessageRequester(#ProductName$, Language("Find","PatternInvalid"), #FLAG_Info)
    ProcedureReturn
  EndIf
  FreeRegularExpression(Regex)
  
  ForEach FindBuiltInPatterns()
    If FindBuiltInPatterns()\Pattern$ = Pattern$
      MessageRequester(#ProductName$, Language("Find","PatternExists") + ":" + #NewLine + FindBuiltInPatterns()\Name$, #FLAG_Info)
      ProcedureReturn
    EndIf
  Next
  
  ForEach FindUserPatterns()
    If FindUserPatterns()\Pattern$ = Pattern$
      MessageRequester(#ProductName$, Language("Find","PatternExists") + ":" + #NewLine + FindUserPatterns()\Name$, #FLAG_Info)
      ProcedureReturn
    EndIf
  Next
  
  Name$ = Trim(InputRequester(#ProductName$, Language("Find","PatternName") + ":", ""))
  
  If Name$ <> ""
    LastElement(FindUserPatterns())
    AddElement(FindUserPatterns())
    FindUserPatterns()\Name$    = Name$
    FindUserPatterns()\Pattern$ = Pattern$
    
    If GetGadgetState(#GADGET_Find_DoReplace)
      FindUserPatterns()\HasReplace = #True
      FindUserPatterns()\Replace$   = GetGadgetText(#GADGET_Find_ReplaceWord)
    EndIf
    
    FillFindPatterns()
    SetGadgetState(#GADGET_Find_Patterns, CountGadgetItems(#GADGET_Find_Patterns)-1) ; show the new one
    DisableGadget(#GADGET_Find_PatternRemove, #False)
  EndIf
EndProcedure

; "Remove": only for the user's own patterns
Procedure RemoveFindPattern()
  Protected Item, ItemData	; [ZC-Explicit] 18/12/2026 were undeclared (EnableExplicit)
  Item = GetGadgetState(#GADGET_Find_Patterns)
  If Item < 0
    ProcedureReturn
  EndIf
  
  ItemData = GetGadgetItemData(#GADGET_Find_Patterns, Item)
  
  If ItemData < 0
    If MessageRequester(#ProductName$, Language("Find","PatternRemoveAsk") + #NewLine + #NewLine + GetGadgetItemText(#GADGET_Find_Patterns, Item), #FLAG_Question | #PB_MessageRequester_YesNo) = #PB_MessageRequester_Yes
      If SelectElement(FindUserPatterns(), -ItemData-1)
        DeleteElement(FindUserPatterns())
      EndIf
      FillFindPatterns()
    EndIf
  EndIf
EndProcedure
; [ZC-Regex] end ----------------------------------------------------------------------------


; [ZC-FindCount] -----------------------------------------------------------------------------
; [ZC-FindAll] changed: the count is now shown by itself (no button), and the button is "Find All",
; which lists every line with a match in the log panel under the editor (like Notepad++).
; Double-click a line there to jump to it. Uses the same options as Find Next
; (case, whole word, comments, strings, selection only, regular expression).

; [ZC-FindAll] one match, filled by FindText(4) / FindTextRegex(4)
Structure FindAllHit
	iLine.i		; 0 based
	iStart.i	; byte positions in the editor
	iEnd.i
EndStructure

Global NewList FindAllHits.FindAllHit()		; [ZC-FindAll] all matches of the last count

; [ZC-FindAll] what is in the log panel after Find All, so a double-click can find its line again
Structure FindAllRow
	sText.s		; the row exactly as written into the log
	iLine.i
	iStart.i
	iEnd.i
	sFile.s		; [ZC-FindProject] the project file of the row ("" = a row of the current file)
	iRow.i		; [ZC-FindProject] its row in the log panel
	iCol.i		; [ZC-FindProject] the match: column and length in characters
	iLen.i		; [ZC-FindProject]
EndStructure

Global NewList FindAllRows.FindAllRow()		; [ZC-FindAll]
Global *FindAllSource.SourceFile			; [ZC-FindAll] the source the rows belong to

; [ZC-FindMark] added 06/12/2026 - Zeb & Claude ------------------------------------------------
; Find All: the matches in each log row are drawn coloured (like the editor's hits). Each row's
; matches are kept by its text: "start,length;" in characters of the row as shown. Windows only:
; the Log (a ListBox) is drawn by Windows, then each visible match is drawn again over it.

Global NewMap gmp_ZCFindMark.s()			; [ZC-FindMark] row text -> "start,length;start,length;"

#ZC_SCI_CountCharacters	= 2633				; [ZC-FindMark] SCI_COUNTCHARACTERS: characters between two byte positions
#ZC_FindMarkPad			= 2					; [ZC-FindMark] where a ListBox row's text starts (pixels in from the left)
#ZC_FindMarkFore		= $0AD6FF			; [ZC-FindMark] text of a match: amber (BGR of RGB(255, 214, 10))
#ZC_FindMarkBack		= $004A5C			; [ZC-FindMark] behind it: dark amber (BGR of RGB(92, 74, 0))

; [ZC-FindMark] note one match of a row: sRaw = the source line (tabs not yet turned to spaces),
; iCol / iLen = the match in characters of sRaw
Procedure ZC_FindMarkAdd(sRow.s, sRaw.s, iCol.i, iLen.i)
	Protected sShown.s	= ReplaceString(sRaw, #TAB$, "    ")
	Protected iPrefix.i	= Len(sRow) - Len(sShown)								; "Line  74:  " before the line
	Protected iStart.i	= iPrefix + Len(ReplaceString(Left(sRaw, iCol), #TAB$, "    "))
	Protected iWide.i	= Len(ReplaceString(Mid(sRaw, iCol + 1, iLen), #TAB$, "    "))

	If iPrefix >= 0 And iWide > 0
		gmp_ZCFindMark(sRow) + Str(iStart) + "," + Str(iWide) + ";"
	EndIf

EndProcedure

CompilerIf #CompileWindows

	Global giZCFindMarkOld.i					; [ZC-FindMark] the Log's window procedure before ours

	; [ZC-FindMark] draw the matches of the visible rows over what Windows has drawn
	Procedure ZC_FindMarkPaint(hWnd.i)
		Protected hDC.i, hOldFont.i
		Protected iRow.i, iCount.i, iScroll.i, iX.i, iPart.i, iStart.i, iWide.i, iTextLen.i
		Protected sRow.s, sMarks.s, sPart.s
		Protected rcClient.RECT, rcItem.RECT, rcMark.RECT
		Protected szBefore.SIZE, szHit.SIZE

		GetClientRect_(hWnd, @rcClient)
		iCount	= SendMessage_(hWnd, #LB_GETCOUNT, 0, 0)
		iRow	= SendMessage_(hWnd, #LB_GETTOPINDEX, 0, 0)
		iScroll	= GetScrollPos_(hWnd, #SB_HORZ)

		hDC			= GetDC_(hWnd)
		hOldFont	= SelectObject_(hDC, SendMessage_(hWnd, #WM_GETFONT, 0, 0))
		SetTextColor_(hDC, #ZC_FindMarkFore)
		SetBkColor_(hDC, #ZC_FindMarkBack)

		While iRow >= 0 And iRow < iCount
			SendMessage_(hWnd, #LB_GETITEMRECT, iRow, @rcItem)

			If rcItem\top >= rcClient\bottom
				Break
			EndIf

			iTextLen = SendMessage_(hWnd, #LB_GETTEXTLEN, iRow, 0)

			If iTextLen > 0
				sRow = Space(iTextLen)
				SendMessage_(hWnd, #LB_GETTEXT, iRow, @sRow)

				If FindMapElement(gmp_ZCFindMark(), sRow)
					sMarks = gmp_ZCFindMark()

					For iPart = 1 To CountString(sMarks, ";")
						sPart	= StringField(sMarks, iPart, ";")
						iStart	= Val(StringField(sPart, 1, ","))
						iWide	= Val(StringField(sPart, 2, ","))

						If iStart + iWide <= iTextLen
							GetTextExtentPoint32_(hDC, @sRow, iStart, @szBefore)
							GetTextExtentPoint32_(hDC, @sRow + iStart * SizeOf(Character), iWide, @szHit)

							iX				= rcItem\left + #ZC_FindMarkPad + szBefore\cx - iScroll
							rcMark\left		= iX - 2											; 2 pixels spare each side: covers the
							rcMark\right	= iX + szHit\cx + 2									; text Windows drew under it
							rcMark\top		= rcItem\top
							rcMark\bottom	= rcItem\bottom

							ExtTextOut_(hDC, iX, rcItem\top, #ETO_OPAQUE | #ETO_CLIPPED, @rcMark, @sRow + iStart * SizeOf(Character), iWide, 0)
						EndIf

					Next

				EndIf

			EndIf

			iRow + 1
		Wend

		SelectObject_(hDC, hOldFont)
		ReleaseDC_(hWnd, hDC)
	EndProcedure

	Procedure.i iZC_FindMarkProc(hWnd.i, uMsg.i, wParam.i, lParam.i)
		Protected iResult.i = CallWindowProc_(giZCFindMarkOld, hWnd, uMsg, wParam, lParam)

		If uMsg = #WM_PAINT And MapSize(gmp_ZCFindMark())
			ZC_FindMarkPaint(hWnd)
		EndIf

		ProcedureReturn iResult
	EndProcedure

CompilerEndIf

; [ZC-FindMark] after the rows are in the Log: hook it (once) and draw it again
Procedure ZC_FindMarkShow()

	CompilerIf #CompileWindows

		If giZCFindMarkOld = 0
			giZCFindMarkOld = SetWindowLongPtr_(GadgetID(#GADGET_ErrorLog), #GWL_WNDPROC, @iZC_FindMarkProc())
		EndIf

		InvalidateRect_(GadgetID(#GADGET_ErrorLog), 0, #True)

	CompilerEndIf

EndProcedure
; [ZC-FindMark] end ----------------------------------------------------------------------------

Global iFindSkipped.i						; [ZC-FindSkip] matches left out by "Don't search in Comments / Strings"

#ZC_FindCountTimer	= 2							; [ZC-SpeedFindCount] timer of the Find window: count after typing
#ZC_FindCountDelay	= 250						; [ZC-SpeedFindCount] ms after the last key

; [ZC-FindProject] "Search all project files": the totals of the last project search
Global bFindProjectCount.i					; [ZC-FindProject] the last count was over the whole project
Global iFindProjectFiles.i					; [ZC-FindProject] files searched
Global iFindProjectFilesHit.i				; [ZC-FindProject] files with matches
Global NewList FindProjectRows.s()			; [ZC-FindProject] the log rows of the last Find All

; [ZC-FindIn] -----------------------------------------------------------------------------------
; "Search in" replaces the "Selection only" and "Search all project files" checkboxes, and brings
; Find in Files into this window ("Folder", with folder, file types and sub folders). The count
; line and Find All show how long a project / folder search took ([ZC-FindTime]).

Enumeration	; the items of #GADGET_Find_SearchIn
	#ZC_FindIn_File
	#ZC_FindIn_Selection
	#ZC_FindIn_Project
	#ZC_FindIn_Folder
EndEnumeration

Global bFindFolderCount.i					; [ZC-FindIn] the last count / Find All was a folder search
Global sFindBaseFolder.s					; [ZC-FindIn] its folder (the log shows names relative to it)
Global iFindTimeMs.i						; [ZC-FindTime] how long the last project / folder search took, in ms
Global iZCCountMs.i							; [ZC-FindTime] the same, handed over by the count thread
Global iZCCountGen.i						; [ZC-FindThread] number of the newest count; an older thread stops when it changes [ZC-Explicit] moved up from below: it was used before it was declared

; [ZC-FindIn] what "Search in" is set to; "Project files" without an open project is the current file
Procedure.i giFindSearchIn()
	Protected iIn.i = giFindSearchIn

	If IsWindow(#WINDOW_Find)
		iIn = GetGadgetState(#GADGET_Find_SearchIn)
	EndIf

	If iIn = #ZC_FindIn_Project And IsProject = 0
		iIn = #ZC_FindIn_File
	ElseIf iIn < #ZC_FindIn_File Or iIn > #ZC_FindIn_Folder
		iIn = #ZC_FindIn_File
	EndIf

	ProcedureReturn iIn
EndProcedure

; [ZC-FindIn] the folder to search, ending in a separator ("" = none given)
Procedure.s sFindFolderPath()
	Protected sFolder.s = Trim(GetGadgetText(#GADGET_Find_Folder))

	If sFolder <> "" And Right(sFolder, 1) <> #Separator
		sFolder + #Separator
	EndIf

	ProcedureReturn sFolder
EndProcedure

; [ZC-FindIn] the folder gadgets only take part with "Search in: Folder"
Procedure UpdateFindInState()
	Protected bOff.i = Bool(GetGadgetState(#GADGET_Find_SearchIn) <> #ZC_FindIn_Folder)

	DisableGadget(#GADGET_Find_Folder,			bOff)
	DisableGadget(#GADGET_Find_FolderBrowse,	bOff)
	DisableGadget(#GADGET_Find_Types,			bOff)
	DisableGadget(#GADGET_Find_SubFolders,		bOff)
EndProcedure

; [ZC-FindIn] the files of a folder in the order Find in Files used (Grep()): sub folders first, then the
; files for each type in turn, each file once. iGen <> 0: stops (#False) when a newer count started.
; Only used when ZCSearch.dll isn't there (it does this itself).
Procedure.i bZC_FolderFiles(sFolder.s, sTypes.s, bSub.i, List lFiles.s(), iGen.i)
	Protected iDir.i
	Protected iField.i
	Protected sType.s
	Protected sName.s
	Protected bAll.i
	Protected NewMap mSeen.i()

	If iGen And iGen <> iZCCountGen
		FreeMap(mSeen())
		ProcedureReturn #False
	EndIf

	If bSub
		iDir = ExamineDirectory(#PB_Any, sFolder, "")

		If iDir

			While NextDirectoryEntry(iDir)
				sName = DirectoryEntryName(iDir)

				If DirectoryEntryType(iDir) = #PB_DirectoryEntry_Directory And sName <> "." And sName <> ".."

					CompilerIf #CompileWindows

						If DirectoryEntryAttributes(iDir) & $400	; a link / junction: not followed (no endless loops)
							Continue
						EndIf

					CompilerEndIf

					If bZC_FolderFiles(sFolder + sName + #Separator, sTypes, bSub, lFiles(), iGen) = #False
						FinishDirectory(iDir)
						FreeMap(mSeen())
						ProcedureReturn #False
					EndIf

				EndIf

			Wend

			FinishDirectory(iDir)
		EndIf

	EndIf

	If Trim(sTypes) = ""
		sTypes = "*.*"
	EndIf

	For iField = 1 To CountString(sTypes, ",") + 1
		sType = Trim(StringField(sTypes, iField, ","))

		If sType = ""
			Continue
		EndIf

		bAll = Bool(sType = "*" Or sType = "*.*")

		If bAll
			sType = ""										; every file
		EndIf

		iDir = ExamineDirectory(#PB_Any, sFolder, sType)

		If iDir

			While NextDirectoryEntry(iDir)

				If DirectoryEntryType(iDir) = #PB_DirectoryEntry_File
					sName = DirectoryEntryName(iDir)

					If FindMapElement(mSeen(), LCase(sName)) = 0
						mSeen(LCase(sName)) = 1
						AddElement(lFiles())
						lFiles() = sFolder + sName
					EndIf

				EndIf

			Wend

			FinishDirectory(iDir)
		EndIf

		If bAll
			Break											; every file is in already
		EndIf

	Next

	FreeMap(mSeen())
	ProcedureReturn #True
EndProcedure
; [ZC-FindIn] (more below: ZC_FindAddRows and the folder parts of the searches) ------------------

Declare.i iSearchProject(bRows.i)			; [ZC-FindProject] further down
Declare ZC_FindCountStart()					; [ZC-FindThread] further down

; [ZC-FindThread] the project count runs in a thread (see ZC_FindCountStart)
#ZC_Event_FindCount	= #PB_Event_FirstCustomValue + 271	; posted by the thread when its count is ready
; [ZC-Explicit] 19/12/2026 Global iZCCountGen.i moved up to line 698 (it was used before this line)
Global iZCCountTotal.i, iZCCountFiles.i, iZCCountHit.i, iZCCountSkipped.i	; [ZC-FindThread] the finished count

; [ZC-FindSkip] "12 match(es) in entire file (3 skipped in strings/comments)" - for the count line and Find All
Procedure.s FindCountText(iCount.i)
	Protected sText.s

	sText = Str(iCount) + " " + Language("Find","CountMatches") + " "

	If bFindProjectCount And bFindFolderCount	; [ZC-FindIn] "57 match(es) in 12 file(s) (340 searched)"
		sText + Language("Find","CountIn") + " " + Str(iFindProjectFilesHit) + " " + Language("Find","CountInFolder") + " (" + Str(iFindProjectFiles) + " " + Language("Find","CountSearched") + ")"	; [ZC-FindIn]
	ElseIf bFindProjectCount				; [ZC-FindProject] "57 match(es) in 4 project file(s) (11 searched)" ([ZC-FindIn] was If)
		sText + Language("Find","CountIn") + " " + Str(iFindProjectFilesHit) + " " + Language("Find","CountInProject") + " (" + Str(iFindProjectFiles) + " " + Language("Find","CountSearched") + ")"	; [ZC-FindProject]
	ElseIf FindSelectionOnly				; [ZC-FindProject] changed: was If
		sText + Language("Find","CountInSelection")
	Else
		sText + Language("Find","CountInFile")
	EndIf

	If iFindSkipped > 0
		sText + "  (" + Str(iFindSkipped) + " " + Language("Find","CountSkipped") + ")"
	EndIf

	If bFindProjectCount					; [ZC-FindTime] how long the project / folder search took
		sText + "  -  " + Str(iFindTimeMs) + " ms"
	EndIf

	ProcedureReturn sText
EndProcedure

; show the count under the buttons (iCount < 0 = empty the line)
Procedure ShowFindCount(iCount.i)
	Protected sInfo.s
	Protected sTip.s

	If iCount >= 0
		sInfo = Language("Find","Count") + ": " + FindCountText(iCount)		; [ZC-FindSkip] changed: text made by FindCountText()
	EndIf

	SetGadgetText(#GADGET_Find_CountInfo, sInfo)

	; [ZC-FindSkip] skipped matches: amber text and a tip, so a low count doesn't look like a broken search

	If iCount >= 0 And iFindSkipped > 0
		sTip = Language("Find","CountSkippedTip")

		CompilerIf #CompileWindows

			If DarkMode::IsEnabled()
				SetGadgetColor(#GADGET_Find_CountInfo, #PB_Gadget_FrontColor, RGB(240, 170, 70))
			Else
				SetGadgetColor(#GADGET_Find_CountInfo, #PB_Gadget_FrontColor, RGB(176, 96, 0))
			EndIf

		CompilerElse
			SetGadgetColor(#GADGET_Find_CountInfo, #PB_Gadget_FrontColor, RGB(176, 96, 0))
		CompilerEndIf

	Else
		SetGadgetColor(#GADGET_Find_CountInfo, #PB_Gadget_FrontColor, #PB_Default)
	EndIf

	GadgetToolTip(#GADGET_Find_CountInfo, sTip)
EndProcedure

; [ZC-FindAll] changed: read the options, count the matches in the current source and show the count.
; Returns the count, or -1 when there is nothing to count. Called on every change in the window.
Procedure.i CountFindMatches()
	Protected iCount.i = -1
	Protected iRegex.i
	Protected bValid.i = #True
	Protected iAll.i									; [ZC-FindSkip] count with comments and strings included
	Protected bNoComments.i, bNoStrings.i				; [ZC-FindSkip] the user's settings, put back after

	If IsWindow(#WINDOW_Find) = 0
		ProcedureReturn -1
	EndIf

	; [ZC-FindProject] "Search all project files" ticked: count in every file of the project

	bFindProjectCount	= Bool(giFindSearchIn() = #ZC_FindIn_Project Or giFindSearchIn() = #ZC_FindIn_Folder)	; [ZC-FindProject] [ZC-FindIn] changed: from "Search in"
	bFindFolderCount	= Bool(giFindSearchIn() = #ZC_FindIn_Folder)											; [ZC-FindIn]

	If bFindProjectCount						; [ZC-FindProject]
		ZC_FindCountStart()						; [ZC-FindThread] was iSearchProject(#False) + ShowFindCount(): counted in a thread,
		ProcedureReturn -1						; [ZC-FindThread] the window kept working while it counts (shown when it is done)
	EndIf										; [ZC-FindProject]

	If *ActiveSource And *ActiveSource <> *ProjectInfo And *ActiveSource\IsForm = 0
		FindCaseSensitive	= GetGadgetState(#GADGET_Find_Case)
		FindWholeWord		= GetGadgetState(#GADGET_Find_WholeWord)
		FindNoComments		= GetGadgetState(#GADGET_Find_NoComments)
		FindNoStrings		= GetGadgetState(#GADGET_Find_NoStrings)
		FindSelectionOnly	= Bool(GetGadgetState(#GADGET_Find_SearchIn) = #ZC_FindIn_Selection)
		ReadFindRegexOptions()
		FindSearchString$	= GetGadgetText(#GADGET_Find_FindWord)

		If FindSearchString$ <> ""

			If FindRegex									; an invalid expression: the red error is already shown, no count

				iRegex = CreateRegularExpression(#PB_Any, FindSearchString$, FindRegexFlags())

				If iRegex
					FreeRegularExpression(iRegex)
				Else
					bValid = #False
				EndIf

			EndIf

			iFindSkipped = 0									; [ZC-FindSkip]

			If bValid

				; [ZC-FindSkip] how many would there be without "Don't search in Comments / Strings"?
				; (done first: the real count below then leaves its own matches in FindAllHits())

				If FindNoComments Or FindNoStrings					; [ZC-FindSkip]
					bNoComments		= FindNoComments				; [ZC-FindSkip]
					bNoStrings		= FindNoStrings					; [ZC-FindSkip]
					FindNoComments	= 0								; [ZC-FindSkip]
					FindNoStrings	= 0								; [ZC-FindSkip]
					iAll			= FindText(4)					; [ZC-FindSkip]
					FindNoComments	= bNoComments					; [ZC-FindSkip]
					FindNoStrings	= bNoStrings					; [ZC-FindSkip]
				EndIf												; [ZC-FindSkip]

				iCount = FindText(4)						; 4 = count, see FindText() / FindTextRegex()

				If iAll > iCount									; [ZC-FindSkip]
					iFindSkipped = iAll - iCount					; [ZC-FindSkip]
				EndIf												; [ZC-FindSkip]

			EndIf

		EndIf

	EndIf

	ShowFindCount(iCount)
	ProcedureReturn iCount
EndProcedure

; [ZC-FindProject] ---------------------------------------------------------------------------
; "Search all project files": Find All looks through every file of the open project and lists
; the matching lines in the log panel, grouped by file. Double-click a line there to open that
; file and go to the match. Files open in the IDE are searched as they are in the editor (also
; when not saved yet), the others are read from disk. Uses Case Sensitive, Whole Words Only,
; Don't search in Comments / Strings and Regular expression; Selection only is for one file.

; [ZC-FindProject] one match found in a project file
Structure FindProjectHit
	iLine.i		; 0 based
	iCol.i		; 0 based, in characters
	iLen.i		; in characters
EndStructure

; [ZC-FindProject] mark what each character of a line is: 0 = code, 1 = string, 2 = comment
Procedure FindMarkLine(sLine.s, Array aMark.a(1))
	Protected iLength.i		= Len(sLine)
	Protected iAddress.i	= @sLine
	Protected iPos.i
	Protected iChar.i
	Protected iQuote.i		; the character that ends the string we are in (0 = not in a string)
	Protected bEscape.i		; a ~"..." string: \ escapes the next character

	ReDim aMark(iLength + 1)
	FillMemory(@aMark(), iLength + 1, 0)

	While iPos < iLength
		iChar = PeekC(iAddress + iPos * SizeOf(Character))

		If iQuote
			aMark(iPos) = 1

			If bEscape And iChar = 92							; \ in a ~"..." string: the next character belongs to it
				iPos + 1

				If iPos < iLength
					aMark(iPos) = 1
				EndIf

			ElseIf iChar = iQuote
				iQuote = 0
			EndIf

		ElseIf iChar = 59										; ; = the rest of the line is a comment
			FillMemory(@aMark(iPos), iLength - iPos, 2)
			Break

		ElseIf iChar = 34										; " starts a string
			iQuote		= 34
			bEscape		= Bool(iPos > 0 And PeekC(iAddress + (iPos - 1) * SizeOf(Character)) = 126)	; ~"
			aMark(iPos)	= 1

			If bEscape
				aMark(iPos - 1) = 1
			EndIf

		ElseIf iChar = 39										; ' starts a character constant
			iQuote		= 39
			bEscape		= #False
			aMark(iPos)	= 1
		EndIf

		iPos + 1
	Wend

EndProcedure

; [ZC-FindProject] is this a character of a word (for Whole Words Only)?
Procedure.i bFindWordChar(iChar.i)

	If iChar > #MaxSizeHT
		ProcedureReturn #True									; letters of other languages
	EndIf

	ProcedureReturn Bool(ValidCharacters(iChar))
EndProcedure

; [ZC-FindProject] a project file read from disk, kept until its date or size changes
Structure FindProjectCacheEntry
	iDate.i
	qSize.q
	bText.i		; #False = binary or unreadable
	sText.s
EndStructure

Global NewMap FindProjectCache.FindProjectCacheEntry()
Global iZCFindMutex.i = CreateMutex()		; [ZC-FindThread] guards FindProjectCache() (main thread and count thread)
Global iZCCountThread.i						; [ZC-ZCFree] the newest count thread, so the shutdown can wait for it

; [ZC-FindProject] read a text file from disk. Returns #False for a binary file (a 0 byte in it)
; or one that can't be read.
Procedure.i bFindReadDiskText(sFile.s, *sText.String)
	Protected iFile.i
	Protected iFormat.i
	Protected iStart.i
	Protected iCheck.i
	Protected iByte.i
	Protected iBuffer.i

	*sText\s = ""

	iFile = ReadFile(#PB_Any, sFile, #PB_File_SharedRead)

	If iFile = 0
		ProcedureReturn #False
	EndIf

	iFormat	= ReadStringFormat(iFile)
	iStart	= Loc(iFile)

	If iFormat = #PB_Ascii Or iFormat = #PB_UTF8				; no BOM or UTF-8: look for a 0 byte first (an image etc.)
		iCheck = Lof(iFile) - iStart

		If iCheck > 8192
			iCheck = 8192
		EndIf

		If iCheck > 0
			iBuffer = AllocateMemory(iCheck)

			If iBuffer
				ReadData(iFile, iBuffer, iCheck)

				For iByte = 0 To iCheck - 1

					If PeekA(iBuffer + iByte) = 0
						FreeMemory(iBuffer)
						CloseFile(iFile)
						ProcedureReturn #False
					EndIf

				Next

				FreeMemory(iBuffer)
			EndIf

		EndIf

		FileSeek(iFile, iStart)
		iFormat = #PB_UTF8										; no BOM: the IDE saves as UTF-8
	EndIf

	If iFormat = #PB_UTF8 Or iFormat = #PB_Unicode
		*sText\s = ReadString(iFile, iFormat | #PB_File_IgnoreEOL)
		CloseFile(iFile)
		ProcedureReturn #True
	EndIf

	CloseFile(iFile)
	ProcedureReturn #False										; UTF-32 etc.: not a PureBasic source
EndProcedure


; [ZC-FindProject] the text of a project file: from the editor when it is open, else from disk.
; Returns #False for a binary file or one that can't be read.
; The count runs on every key press, so files read from disk are kept until they change.
; [ZC-FindThread] the text of a file open in the IDE, from its editor (main thread only), LF line ends
Procedure.i bFindEditorText(*Source.SourceFile, *sText.String)
	Protected iLength.i
	Protected iBuffer.i

	*sText\s = ""
	iLength = ScintillaSendMessage(*Source\EditorGadget, #SCI_GETLENGTH, 0, 0)
	iBuffer = AllocateMemory(iLength + 1)

	If iBuffer = 0
		ProcedureReturn #False
	EndIf

	ScintillaSendMessage(*Source\EditorGadget, #SCI_GETTEXT, iLength + 1, iBuffer)	; #SCI_GETTEXT wants the size + 1

	If *Source\Parser\Encoding = 1
		*sText\s = PeekS(iBuffer, iLength, #PB_UTF8 | #PB_ByteLength)
	Else
		*sText\s = PeekS(iBuffer, iLength, #PB_Ascii)
	EndIf

	FreeMemory(iBuffer)
	*sText\s = ReplaceString(ReplaceString(*sText\s, #CRLF$, #LF$), #CR$, #LF$)	; [ZC-SpeedProjCache] line ends made LF here
	ProcedureReturn #True
EndProcedure

; [ZC-FindThread] a file from disk through the cache (kept until its date or size changes). Used by the
; main thread (Find All) and the count thread, so the cache is locked while it is used.
Procedure.i bFindCachedText(sFile.s, *sText.String)
	Protected iDate.i
	Protected qSize.q
	Protected bText.i

	iDate	= GetFileDate(sFile, #PB_Date_Modified)
	qSize	= FileSize(sFile)

	LockMutex(iZCFindMutex)

	If FindMapElement(FindProjectCache(), sFile) And FindProjectCache()\iDate = iDate And FindProjectCache()\qSize = qSize
		*sText\s	= FindProjectCache()\sText
		bText		= FindProjectCache()\bText
		UnlockMutex(iZCFindMutex)
		ProcedureReturn bText
	EndIf

	UnlockMutex(iZCFindMutex)

	bText		= bFindReadDiskText(sFile, *sText)											; read outside the lock
	*sText\s	= ReplaceString(ReplaceString(*sText\s, #CRLF$, #LF$), #CR$, #LF$)	; [ZC-SpeedProjCache] kept with LF line ends

	LockMutex(iZCFindMutex)
	AddMapElement(FindProjectCache(), sFile)
	FindProjectCache()\iDate	= iDate
	FindProjectCache()\qSize	= qSize
	FindProjectCache()\bText	= bText
	FindProjectCache()\sText	= *sText\s
	UnlockMutex(iZCFindMutex)

	ProcedureReturn bText
EndProcedure

Procedure.i bFindProjectFileText(*File.ProjectFile, *sText.String)	; [ZC-FindThread] changed: now uses the two procedures above

	If *File\Source And *File\Source\IsForm = 0 And *File\Source\EditorGadget
		ProcedureReturn bFindEditorText(*File\Source, *sText)
	EndIf

	ProcedureReturn bFindCachedText(*File\FileName$, *sText)
EndProcedure

; [ZC-FindProject] the file name as shown in the log: relative to the project folder when inside it
Procedure.s sFindProjectName(sFile.s)
	Protected sFolder.s = GetPathPart(ProjectFile$)

	If bFindFolderCount					; [ZC-FindIn] a folder search: relative to that folder
		sFolder = sFindBaseFolder
	EndIf

	If sFolder <> "" And LCase(Left(sFile, Len(sFolder))) = LCase(sFolder)
		ProcedureReturn Mid(sFile, Len(sFolder) + 1)
	EndIf

	ProcedureReturn sFile
EndProcedure

; [ZC-FindProject] find all matches in one file's text (line ends already made LF only).
; Returns the number of matches; *iSkipped gets those left out by Don't search in
; Comments / Strings; aLine() gets the lines of the text, for the log.
; [ZC-FindThread] changed: the search text and options are passed in (were the Find window's globals),
; so the count thread can use it while the window's settings change
Procedure.i iFindInProjectText(sText.s, iRegex.i, List lHits.FindProjectHit(), *iSkipped.Integer, Array aLine.s(1), sFindText.s, bCase.i, bWhole.i, bNoComments.i, bNoStrings.i)
	Protected iLines.i
	Protected iLine.i
	Protected iPos.i
	Protected iNext.i
	Protected iCol.i
	Protected iLen.i
	Protected iLow.i
	Protected iHigh.i
	Protected iMiddle.i
	Protected iMode.i
	Protected iCount.i
	Protected bOk.i
	Protected sFind.s
	Protected sLine.s
	Protected iEnd.i		; [ZC-WholeWord]
	Protected iMarkLine.i	= -1
	Protected iTextLength.i	= Len(sText)
	Dim aMark.a(0)			; code / string / comment of iMarkLine

	ClearList(lHits())

	; split into lines

	iLines = CountString(sText, #LF$) + 1
	Dim aStart.i(iLines)		; where each line starts in sText (0 based, in characters)
	ReDim aLine(iLines)
	iPos = 1

	For iLine = 0 To iLines - 1
		iNext = FindString(sText, #LF$, iPos)

		If iNext = 0
			iNext = iTextLength + 1
		EndIf

		aStart(iLine)	= iPos - 1
		aLine(iLine)	= Mid(sText, iPos, iNext - iPos)
		iPos			= iNext + 1
	Next

	; collect the matches as (line, column, length)

	If iRegex

		If ExamineRegularExpression(iRegex, sText)

			While NextRegularExpressionMatch(iRegex)
				iLen = RegularExpressionMatchLength(iRegex)

				If iLen > 0
					iPos	= RegularExpressionMatchPosition(iRegex) - 1
					iLow	= 0
					iHigh	= iLines - 1

					While iLow < iHigh								; the line the match starts on
						iMiddle = (iLow + iHigh + 1) / 2

						If aStart(iMiddle) <= iPos
							iLow = iMiddle
						Else
							iHigh = iMiddle - 1
						EndIf

					Wend

					AddElement(lHits())
					lHits()\iLine	= iLow
					lHits()\iCol	= iPos - aStart(iLow)
					lHits()\iLen	= iLen
				EndIf

			Wend

		EndIf

	Else
		sFind = sFindText			; [ZC-FindThread] was FindSearchString$

		If bCase					; [ZC-FindThread] was FindCaseSensitive
			iMode = #PB_String_CaseSensitive
		Else
			iMode = #PB_String_NoCase
		EndIf

		For iLine = 0 To iLines - 1
			iPos = FindString(aLine(iLine), sFind, 1, iMode)

			While iPos
				AddElement(lHits())
				lHits()\iLine	= iLine
				lHits()\iCol	= iPos - 1
				lHits()\iLen	= Len(sFind)
				iPos = FindString(aLine(iLine), sFind, iPos + Len(sFind), iMode)
			Wend

		Next

	EndIf

	; Whole Words Only, Don't search in Comments / Strings

	ForEach lHits()
		bOk		= #True
		sLine	= aLine(lHits()\iLine)
		iCol	= lHits()\iCol

		If bWhole					; [ZC-FindThread] was FindWholeWord
			; [ZC-WholeWord] changed: an edge is only checked where the match itself starts / ends with a
			; word character (as Notepad++ does), so e.g. "\[ZC-" is still found with Whole Words Only
			iEnd = iCol + lHits()\iLen		; [ZC-WholeWord] 1 based position of the match's last character

			If iCol > 0 And bFindWordChar(Asc(Mid(sLine, iCol + 1, 1))) And bFindWordChar(Asc(Mid(sLine, iCol, 1)))
				bOk = #False
			ElseIf iEnd < Len(sLine) And bFindWordChar(Asc(Mid(sLine, iEnd, 1))) And bFindWordChar(Asc(Mid(sLine, iEnd + 1, 1)))
				bOk = #False
			ElseIf lHits()\iLen = 1 And iCol > 0 And Mid(sLine, iCol, 1) = "." And FindString("ibwlqfdsacu", LCase(Mid(sLine, iCol + 1, 1)))	; [ZC-WholeWordType]
				bOk = #False												; [ZC-WholeWordType] a type suffix (.i .s ...), not the variable i / s
			EndIf

		EndIf

		If bOk And (bNoComments Or bNoStrings)	; [ZC-FindThread] were FindNoComments / FindNoStrings

			If iMarkLine <> lHits()\iLine
				iMarkLine = lHits()\iLine
				FindMarkLine(sLine, aMark())
			EndIf

			If (bNoStrings And aMark(iCol) = 1) Or (bNoComments And aMark(iCol) = 2)	; [ZC-FindThread]
				*iSkipped\i + 1
				bOk = #False
			EndIf

		EndIf

		If bOk
			iCount + 1
		Else
			DeleteElement(lHits())
		EndIf

	Next

	FreeArray(aStart())
	FreeArray(aMark())
	ProcedureReturn iCount
EndProcedure

; [ZC-FindIn] the log rows of one file with matches (was inside iSearchProject(), now shared with the
; folder search): "file  -  3 match(es)", then each line once (the first match on it is selected on a jump)
Procedure ZC_FindAddRows(sFile.s, iCount.i, List lHits.FindProjectHit(), Array aLine.s(1))
	Protected iLastLine.i = -1
	Protected iWidth.i
	Protected sRow.s

	AddElement(FindProjectRows())
	FindProjectRows() = sFindProjectName(sFile) + "  -  " + Str(iCount) + " " + Language("Find","CountMatches")

	LastElement(lHits())
	iWidth = Len(Str(lHits()\iLine + 1))			; widest line number, so the numbers line up

	ForEach lHits()

		If lHits()\iLine <> iLastLine
			iLastLine	= lHits()\iLine
			sRow		= "    " + Language("Find","FindAllLine") + " " + RSet(Str(iLastLine + 1), iWidth) + ":  " + ReplaceString(aLine(iLastLine), #TAB$, "    ")

			AddElement(FindProjectRows())
			FindProjectRows() = sRow

			AddElement(FindAllRows())
			FindAllRows()\sText	= sRow
			FindAllRows()\sFile	= sFile
			FindAllRows()\iRow	= ListSize(FindProjectRows())	; row 0 is the summary line
			FindAllRows()\iLine	= iLastLine
			FindAllRows()\iCol	= lHits()\iCol
			FindAllRows()\iLen	= lHits()\iLen
		EndIf

		ZC_FindMarkAdd(sRow, aLine(iLastLine), lHits()\iCol, lHits()\iLen)	; [ZC-FindMark] every match of the row, coloured

	Next

EndProcedure

; [ZC-RustSearch] ------------------------------------------------------------------------------
; ZCSearch.dll (written in Rust, source in purebasic-devel\ZCSearch) searches the project files on
; every CPU core at once. It follows the same rules as iFindInProjectText() above (Case Sensitive,
; Whole Words Only, Don't search in Comments / Strings, regex flags) and gives lines / columns in
; characters like PureBasic strings. When the DLL isn't next to PureBasic.exe, or it can't use an
; expression, the PureBasic search is used as before. Windows x64 only.

CompilerIf #CompileWindows And #PB_Compiler_Processor = #PB_Processor_x64

	; flags for ZCS_Run() (the same values are in ZCSearch\src\lib.rs)
	#ZCS_Regex			= 1
	#ZCS_Case			= 2
	#ZCS_Whole			= 4
	#ZCS_NoComments		= 8
	#ZCS_NoStrings		= 16
	#ZCS_MultiLine		= 32
	#ZCS_AnyNewLine		= 64
	#ZCS_DotAll			= 128
	#ZCS_Extended		= 256
	#ZCS_CountOnly		= 512
	#ZCS_NoCache		= 1024		; [ZC-RustGrep] read from disk without keeping the text (Find in Files)

	; results of ZCS_Run()
	#ZCS_Nothing		= -1		; empty search text
	#ZCS_BadPattern		= -2		; the DLL can't use this expression: the PureBasic search does it
	#ZCS_Stopped		= -3		; a newer count was started

	PrototypeC.i	ZCSProtoNew()
	PrototypeC		ZCSProtoAddFile(*Search, sFile.s, *Text, iLength.i)
	PrototypeC.i	ZCSProtoRun(*Search, sFind.s, iFlags.l, *Gen, iGen.i)
	PrototypeC.i	ZCSProtoInfo(*Search, iWhat.l)
	PrototypeC.i	ZCSProtoFileCount(*Search, iFile.i)
	PrototypeC.l	ZCSProtoHit(*Search, iFile.i, iHit.i, *Line, *Col, *Len)
	PrototypeC.i	ZCSProtoLine(*Search, iFile.i, iLine.i)
	PrototypeC		ZCSProtoFree(*Search)
	PrototypeC.i	ZCSProtoAddFolder(*Search, sFolder.s, sPatterns.s, bRecurse.l, *Gen, iGen.i)	; [ZC-RustGrep]
	PrototypeC.i	ZCSProtoFileName(*Search, iFile.i)												; [ZC-RustGrep]

	Global iZCSLib.i			; 0 = no DLL: the PureBasic search is used
	Global pZCSNew.ZCSProtoNew
	Global pZCSAddFile.ZCSProtoAddFile
	Global pZCSRun.ZCSProtoRun
	Global pZCSInfo.ZCSProtoInfo
	Global pZCSFileCount.ZCSProtoFileCount
	Global pZCSHit.ZCSProtoHit
	Global pZCSLine.ZCSProtoLine
	Global pZCSFree.ZCSProtoFree
	Global pZCSAddFolder.ZCSProtoAddFolder		; [ZC-RustGrep] 0 with an older DLL: Find in Files searches itself
	Global pZCSFileName.ZCSProtoFileName		; [ZC-RustGrep]

	; open ZCSearch.dll once (main thread). #True when it can be used.
	Procedure.i bZCS_Ready()
		Static bTried.i

		If bTried = #False
			bTried	= #True
			iZCSLib	= OpenLibrary(#PB_Any, GetPathPart(ProgramFilename()) + "ZCSearch.dll")

			If iZCSLib
				pZCSNew			= GetFunction(iZCSLib, "ZCS_New")
				pZCSAddFile		= GetFunction(iZCSLib, "ZCS_AddFile")
				pZCSRun			= GetFunction(iZCSLib, "ZCS_Run")
				pZCSInfo		= GetFunction(iZCSLib, "ZCS_Info")
				pZCSFileCount	= GetFunction(iZCSLib, "ZCS_FileCount")
				pZCSHit			= GetFunction(iZCSLib, "ZCS_Hit")
				pZCSLine		= GetFunction(iZCSLib, "ZCS_Line")
				pZCSFree		= GetFunction(iZCSLib, "ZCS_Free")

				If pZCSNew = 0 Or pZCSAddFile = 0 Or pZCSRun = 0 Or pZCSInfo = 0 Or pZCSFileCount = 0 Or pZCSHit = 0 Or pZCSLine = 0 Or pZCSFree = 0
					CloseLibrary(iZCSLib)		; an old or wrong DLL
					iZCSLib = 0
				EndIf

				If iZCSLib								; [ZC-RustGrep] Find in Files (DLL 1.10 and later)
					pZCSAddFolder	= GetFunction(iZCSLib, "ZCS_AddFolder")
					pZCSFileName	= GetFunction(iZCSLib, "ZCS_FileName")
				EndIf

			EndIf

		EndIf

		ProcedureReturn Bool(iZCSLib <> 0)
	EndProcedure

	; the Find window's options as ZCS_Run() flags (iPBFlags = FindRegexFlags())
	Procedure.i iZCS_Flags(bRegex.i, iPBFlags.i, bCase.i, bWhole.i, bNoComments.i, bNoStrings.i)
		Protected iFlags.i

		If bRegex
			iFlags | #ZCS_Regex

			If iPBFlags & #PB_RegularExpression_MultiLine	: iFlags | #ZCS_MultiLine	: EndIf
			If iPBFlags & #PB_RegularExpression_AnyNewLine	: iFlags | #ZCS_AnyNewLine	: EndIf
			If iPBFlags & #PB_RegularExpression_DotAll		: iFlags | #ZCS_DotAll		: EndIf
			If iPBFlags & #PB_RegularExpression_Extended	: iFlags | #ZCS_Extended	: EndIf
		EndIf

		If bCase		: iFlags | #ZCS_Case		: EndIf
		If bWhole		: iFlags | #ZCS_Whole		: EndIf
		If bNoComments	: iFlags | #ZCS_NoComments	: EndIf
		If bNoStrings	: iFlags | #ZCS_NoStrings	: EndIf

		ProcedureReturn iFlags
	EndProcedure

	; Find All in the project through the DLL: the same totals and log rows as iSearchProject().
	; Returns the number of matches, or -9 when the PureBasic search has to do it.
	; [ZC-Progress] added 10/12/2026 - the DLL's search in a thread of its own, so the progress bar can move while it works
	Structure ZCSRunJob
		*Search
		sFind.s
		iFlags.i
		bFolder.i
		sFolder.s
		sTypes.s
		bSub.i
		iTotal.i
	EndStructure

	Procedure ZCS_RunThread(*Job.ZCSRunJob)

		If *Job\bFolder
			pZCSAddFolder(*Job\Search, *Job\sFolder, *Job\sTypes, *Job\bSub, 0, 0)
		EndIf

		*Job\iTotal = pZCSRun(*Job\Search, *Job\sFind, *Job\iFlags, 0, 0)
	EndProcedure

	Procedure.i iZCS_SearchProject(bRows.i)
		Protected *Search
		Protected iTotal.i
		Protected iFile.i
		Protected iCount.i
		Protected iHit.i
		Protected iLine.i
		Protected iCol.i
		Protected iLen.i
		Protected iLastLine.i
		Protected iWidth.i
		Protected *Line
		Protected sLine.s
		Protected sRow.s
		Protected sText.String
		Protected iFlags.i			; [ZC-FindIn]
		Protected iFiles.i			; [ZC-FindIn]
		Protected sFile.s			; [ZC-FindIn]
		Protected stRun.ZCSRunJob	; [ZC-Progress]
		Protected iRunThread.i		; [ZC-Progress]

		If bZCS_Ready() = #False
			ProcedureReturn -9
		EndIf

		*Search = pZCSNew()

		If *Search = 0
			ProcedureReturn -9
		EndIf

		If bFindFolderCount													; [ZC-FindIn] Search in: Folder

			If pZCSAddFolder = 0 Or pZCSFileName = 0
				pZCSFree(*Search)
				ProcedureReturn -9
			EndIf

			stRun\bFolder	= #True												; [ZC-Progress] the folder is read in the thread too
			stRun\sFolder	= sFindBaseFolder
			stRun\sTypes	= GetGadgetText(#GADGET_Find_Types)
			stRun\bSub		= GetGadgetState(#GADGET_Find_SubFolders)
			iFlags = #ZCS_NoCache											; [ZC-FindIn] any folder: not kept in the project cache
		Else

			ForEach ProjectFiles()

				If ProjectFiles()\Source And ProjectFiles()\Source\IsForm = 0 And ProjectFiles()\Source\EditorGadget And bFindEditorText(ProjectFiles()\Source, @sText)
					pZCSAddFile(*Search, ProjectFiles()\FileName$, @sText\s, Len(sText\s))	; open in the IDE: the editor's text
				Else
					pZCSAddFile(*Search, ProjectFiles()\FileName$, 0, 0)					; read from disk by the DLL
				EndIf

			Next

		EndIf

		stRun\Search	= *Search											; [ZC-Progress] was one call here: nothing moved until it was done
		stRun\sFind	= FindSearchString$
		stRun\iFlags	= iFlags | iZCS_Flags(FindRegex, FindRegexFlags(), FindCaseSensitive, FindWholeWord, FindNoComments, FindNoStrings)
		iRunThread	= CreateThread(@ZCS_RunThread(), @stRun)

		If iRunThread

			While WaitThread(iRunThread, 40) = 0		; (nothing is shown for a search quicker than this)
				ZC_Progress(sZC_Tr("Searching"), 0, 0)
			Wend

		Else
			ZCS_RunThread(@stRun)
		EndIf

		ZC_Progress_Done(sZC_Tr("Searching"))
		iTotal = stRun\iTotal

		If iTotal < 0
			pZCSFree(*Search)
			ProcedureReturn -9
		EndIf

		iFindProjectFiles		= pZCSInfo(*Search, 0)
		iFindProjectFilesHit	= pZCSInfo(*Search, 1)
		iFindSkipped			= pZCSInfo(*Search, 2)

		If bRows
			iFiles = pZCSInfo(*Search, 3)	; [ZC-FindIn] changed: every file of the job (project or folder)

			For iFile = 0 To iFiles - 1
				iCount = pZCSFileCount(*Search, iFile)

				If iCount > 0

					If bFindFolderCount		; [ZC-FindIn] the folder's files come from the DLL
						*Line = pZCSFileName(*Search, iFile)
						sFile = PeekS(*Line)
					Else
						SelectElement(ProjectFiles(), iFile)	; the files were added in this order
						sFile = ProjectFiles()\FileName$
					EndIf

					AddElement(FindProjectRows())
					FindProjectRows() = sFindProjectName(sFile) + "  -  " + Str(iCount) + " " + Language("Find","CountMatches")

					; the lines of this file, each line once (the first match on it is selected on a jump)

					pZCSHit(*Search, iFile, iCount - 1, @iLine, @iCol, @iLen)
					iWidth		= Len(Str(iLine + 1))		; widest line number, so the numbers line up
					iLastLine	= -1

					For iHit = 0 To iCount - 1
						pZCSHit(*Search, iFile, iHit, @iLine, @iCol, @iLen)

						If iLine <> iLastLine
							iLastLine	= iLine
							*Line		= pZCSLine(*Search, iFile, iLine)

							If *Line
								sLine = PeekS(*Line)
							Else
								sLine = ""
							EndIf

							sRow = "    " + Language("Find","FindAllLine") + " " + RSet(Str(iLine + 1), iWidth) + ":  " + ReplaceString(sLine, #TAB$, "    ")

							AddElement(FindProjectRows())
							FindProjectRows() = sRow

							AddElement(FindAllRows())
							FindAllRows()\sText	= sRow
							FindAllRows()\sFile	= sFile		; [ZC-FindIn] was ProjectFiles()\FileName$
							FindAllRows()\iRow	= ListSize(FindProjectRows())	; row 0 is the summary line
							FindAllRows()\iLine	= iLine
							FindAllRows()\iCol	= iCol
							FindAllRows()\iLen	= iLen
						EndIf

						ZC_FindMarkAdd(sRow, sLine, iCol, iLen)	; [ZC-FindMark2] added 10/12/2026 - every match coloured (the fast search left this out)

					Next

				EndIf

			Next

		EndIf

		pZCSFree(*Search)
		ProcedureReturn iTotal
	EndProcedure

CompilerEndIf
; [ZC-RustSearch] end --------------------------------------------------------------------------


; [ZC-FindProject] search every file of the project with the Find window's options.
; Returns the number of matches (-1 = nothing to search for, or an invalid expression) and
; sets iFindProjectFiles, iFindProjectFilesHit and iFindSkipped. With bRows the log rows are
; made too (FindProjectRows() and FindAllRows(), for a double-click).
Procedure.i iSearchProject(bRows.i)
	Protected iRegex.i
	Protected iTotal.i
	Protected iCount.i
	Protected iLastLine.i
	Protected iWidth.i
	Protected sRow.s
	Protected sText.String
	Protected NewList lHits.FindProjectHit()
	Protected NewList lFolder.s()			; [ZC-FindIn] the folder's files (when the DLL isn't there)
	Protected qStart.q = ElapsedMilliseconds()	; [ZC-FindTime]
	Dim aLine.s(0)

	FindCaseSensitive		= GetGadgetState(#GADGET_Find_Case)
	FindWholeWord			= GetGadgetState(#GADGET_Find_WholeWord)
	FindNoComments			= GetGadgetState(#GADGET_Find_NoComments)
	FindNoStrings			= GetGadgetState(#GADGET_Find_NoStrings)
	ReadFindRegexOptions()
	FindSearchString$		= GetGadgetText(#GADGET_Find_FindWord)
	iFindSkipped			= 0
	iFindProjectFiles		= 0
	iFindProjectFilesHit	= 0
	bFindFolderCount		= Bool(giFindSearchIn() = #ZC_FindIn_Folder)	; [ZC-FindIn]
	sFindBaseFolder			= sFindFolderPath()							; [ZC-FindIn]

	If bRows
		ClearList(FindProjectRows())
		ClearList(FindAllRows())
		ClearMap(gmp_ZCFindMark())				; [ZC-FindMark]
		*FindAllSource = 0
	EndIf

	If FindSearchString$ = "" Or (bFindFolderCount And (sFindBaseFolder = "" Or FileSize(sFindBaseFolder) <> -2))	; [ZC-FindIn] a folder must be there
		ProcedureReturn -1
	EndIf

	If FindRegex
		iRegex = CreateRegularExpression(#PB_Any, FindSearchString$, FindRegexFlags())

		If iRegex = 0													; invalid: the red error is already shown
			ProcedureReturn -1
		EndIf

	EndIf

	CompilerIf #CompileWindows And #PB_Compiler_Processor = #PB_Processor_x64	; [ZC-RustSearch] the DLL first, all files at once
		iTotal = iZCS_SearchProject(bRows)

		If iTotal >= 0

			If iRegex
				FreeRegularExpression(iRegex)
			EndIf

			FreeList(lHits())
			FreeList(lFolder())											; [ZC-FindIn]
			FreeArray(aLine())
			iFindTimeMs = ElapsedMilliseconds() - qStart				; [ZC-FindTime]
			ProcedureReturn iTotal
		EndIf

		iTotal = 0																; [ZC-RustSearch] no DLL / an expression it can't use: searched below as before
	CompilerEndIf

	; [ZC-FindIn] Search in: Folder without the DLL - the files read from disk, not cached (any folder)

	If bFindFolderCount
		bZC_FolderFiles(sFindBaseFolder, GetGadgetText(#GADGET_Find_Types), GetGadgetState(#GADGET_Find_SubFolders), lFolder(), 0)

		ForEach lFolder()
			ZC_Progress(sZC_Tr("Searching"), ListIndex(lFolder()), ListSize(lFolder()))	; [ZC-Progress]

			If bFindReadDiskText(lFolder(), @sText)
				sText\s = ReplaceString(ReplaceString(sText\s, #CRLF$, #LF$), #CR$, #LF$)
				iFindProjectFiles + 1
				iCount = iFindInProjectText(sText\s, iRegex, lHits(), @iFindSkipped, aLine(), FindSearchString$, FindCaseSensitive, FindWholeWord, FindNoComments, FindNoStrings)

				If iCount > 0
					iFindProjectFilesHit + 1
					iTotal + iCount

					If bRows
						ZC_FindAddRows(lFolder(), iCount, lHits(), aLine())
					EndIf

				EndIf

			EndIf

		Next

	EndIf

	ForEach ProjectFiles()

		If bFindFolderCount			; [ZC-FindIn] done above
			Break
		EndIf

		ZC_Progress(sZC_Tr("Searching"), ListIndex(ProjectFiles()), ListSize(ProjectFiles()))	; [ZC-Progress]

		If bFindProjectFileText(@ProjectFiles(), @sText)
			iFindProjectFiles + 1
			; [ZC-SpeedProjCache] the text comes with LF line ends already (bFindProjectFileText), so lines and
			; positions agree - the two ReplaceString() here ran on every file of every search
			iCount	= iFindInProjectText(sText\s, iRegex, lHits(), @iFindSkipped, aLine(), FindSearchString$, FindCaseSensitive, FindWholeWord, FindNoComments, FindNoStrings)	; [ZC-FindThread] options passed in

			If iCount > 0
				iFindProjectFilesHit + 1
				iTotal + iCount

				If bRows
					ZC_FindAddRows(ProjectFiles()\FileName$, iCount, lHits(), aLine())	; [ZC-FindIn] changed: the rows are made there now
				EndIf

			EndIf

		EndIf

	Next

	If iRegex
		FreeRegularExpression(iRegex)
	EndIf

	ZC_Progress_Done(sZC_Tr("Searching"))								; [ZC-Progress]
	FreeList(lHits())
	FreeList(lFolder())							; [ZC-FindIn]
	FreeArray(aLine())
	iFindTimeMs = ElapsedMilliseconds() - qStart	; [ZC-FindTime]
	ProcedureReturn iTotal
EndProcedure

; [ZC-FindThread] ------------------------------------------------------------------------------
; Counting every project file on each pause in typing made the Find window unresponsive for a while
; in a big project. Now the main thread only collects what is needed (the options, the file names
; and the text of files open in the IDE) and a thread does the counting. Each new count gets a new
; number (iZCCountGen): an older thread sees that and stops, and only the newest result is shown.
; Find All still searches straight away (it is pressed, not typed).

Structure ZCCountFile
	sFile.s			; full file name
	bOpen.i			; open in the IDE: sText is the editor's text
	sText.s
EndStructure

Structure ZCCountJob
	iGen.i
	sFind.s
	bRegex.i
	iFlags.i
	bCase.i
	bWhole.i
	bNoComments.i
	bNoStrings.i
	List Files.ZCCountFile()
	bFolder.i		; [ZC-FindIn] Search in: Folder (Files() is filled by the thread)
	sFolder.s		; [ZC-FindIn]
	sTypes.s		; [ZC-FindIn]
	bSub.i			; [ZC-FindIn]
	qStart.q		; [ZC-FindTime] when the count was started
EndStructure

Procedure ZC_FindCountThread(*Job.ZCCountJob)
	Protected iRegex.i
	Protected iCount.i
	Protected iTotal.i
	Protected iFiles.i
	Protected iHit.i
	Protected iSkipped.i
	Protected bText.i
	Protected sText.String
	Protected NewList lHits.FindProjectHit()
	Dim aLine.s(0)

	CompilerIf #CompileWindows And #PB_Compiler_Processor = #PB_Processor_x64	; [ZC-RustSearch] the DLL counts all files at once
		Protected *Search
		Protected bDone.i

		If iZCSLib								; opened by ZC_FindCountStart() in the main thread
			*Search = pZCSNew()

			If *Search And *Job\bFolder And pZCSAddFolder = 0	; [ZC-FindIn] an old DLL: the PureBasic count below
				pZCSFree(*Search)
				*Search = 0
			EndIf

			If *Search

				If *Job\bFolder								; [ZC-FindIn] the DLL reads the folder itself (stops when typing goes on)

					If pZCSAddFolder(*Search, *Job\sFolder, *Job\sTypes, *Job\bSub, @iZCCountGen, *Job\iGen) < 0
						bDone = #True
					EndIf

				EndIf

				ForEach *Job\Files()

					If *Job\Files()\bOpen
						pZCSAddFile(*Search, *Job\Files()\sFile, @*Job\Files()\sText, Len(*Job\Files()\sText))
					Else
						pZCSAddFile(*Search, *Job\Files()\sFile, 0, 0)
					EndIf

				Next

				; it watches iZCCountGen itself and stops as soon as a newer count is started
				If bDone									; [ZC-FindIn] stopped while reading the folder
					iTotal = #ZCS_Stopped
				Else
					iTotal = pZCSRun(*Search, *Job\sFind, iZCS_Flags(*Job\bRegex, *Job\iFlags, *Job\bCase, *Job\bWhole, *Job\bNoComments, *Job\bNoStrings) | #ZCS_CountOnly | (#ZCS_NoCache * *Job\bFolder), @iZCCountGen, *Job\iGen)	; [ZC-FindIn] folder: not cached
				EndIf

				If iTotal >= 0
					iFiles		= pZCSInfo(*Search, 0)
					iHit		= pZCSInfo(*Search, 1)
					iSkipped	= pZCSInfo(*Search, 2)
					bDone		= #True
				ElseIf iTotal = #ZCS_Stopped
					bDone		= #True			; a newer count is running: nothing to show (iGen is old)
				EndIf

				pZCSFree(*Search)
			EndIf

		EndIf

		If bDone

			If *Job\iGen = iZCCountGen
				LockMutex(iZCFindMutex)
				iZCCountTotal	= iTotal
				iZCCountFiles	= iFiles
				iZCCountHit		= iHit
				iZCCountSkipped	= iSkipped
				iZCCountMs		= ElapsedMilliseconds() - *Job\qStart	; [ZC-FindTime]
				UnlockMutex(iZCFindMutex)
				PostEvent(#ZC_Event_FindCount, #WINDOW_Find, 0, 0, *Job\iGen)
			EndIf

			FreeList(lHits())
			FreeArray(aLine())
			FreeStructure(*Job)
			ProcedureReturn
		EndIf

		iTotal = 0								; [ZC-RustSearch] no DLL / an expression it can't use: counted below as before
	CompilerEndIf

	If *Job\bRegex
		iRegex = CreateRegularExpression(#PB_Any, *Job\sFind, *Job\iFlags)	; its own: regex objects are not shared between threads
	EndIf

	If *Job\bFolder												; [ZC-FindIn] no DLL: the folder's files are listed here, in the thread
		NewList lZCFolder.s()

		If bZC_FolderFiles(*Job\sFolder, *Job\sTypes, *Job\bSub, lZCFolder(), *Job\iGen)

			ForEach lZCFolder()
				AddElement(*Job\Files())
				*Job\Files()\sFile = lZCFolder()
			Next

		EndIf

		FreeList(lZCFolder())
	EndIf

	If *Job\bRegex = #False Or iRegex

		ForEach *Job\Files()

			If *Job\iGen <> iZCCountGen		; a newer count was started: stop
				Break
			EndIf

			If *Job\Files()\bOpen
				sText\s	= *Job\Files()\sText
				bText	= #True
			ElseIf *Job\bFolder									; [ZC-FindIn] any folder: read, not kept in the cache
				bText = bFindReadDiskText(*Job\Files()\sFile, @sText)
				sText\s = ReplaceString(ReplaceString(sText\s, #CRLF$, #LF$), #CR$, #LF$)
			Else
				bText	= bFindCachedText(*Job\Files()\sFile, @sText)
			EndIf

			If bText
				iFiles + 1
				iCount = iFindInProjectText(sText\s, iRegex, lHits(), @iSkipped, aLine(), *Job\sFind, *Job\bCase, *Job\bWhole, *Job\bNoComments, *Job\bNoStrings)

				If iCount > 0
					iHit	+ 1
					iTotal	+ iCount
				EndIf

			EndIf

		Next

		If iRegex
			FreeRegularExpression(iRegex)
		EndIf

		If *Job\iGen = iZCCountGen		; still the newest: hand the result to the window
			LockMutex(iZCFindMutex)
			iZCCountTotal	= iTotal
			iZCCountFiles	= iFiles
			iZCCountHit		= iHit
			iZCCountSkipped	= iSkipped
			iZCCountMs		= ElapsedMilliseconds() - *Job\qStart		; [ZC-FindTime]
			UnlockMutex(iZCFindMutex)
			PostEvent(#ZC_Event_FindCount, #WINDOW_Find, 0, 0, *Job\iGen)
		EndIf

	EndIf

	FreeList(lHits())
	FreeArray(aLine())
	FreeStructure(*Job)		; the job was made by ZC_FindCountStart() for this thread
EndProcedure

; start a count of every project file in a thread (called instead of counting straight away)
Procedure ZC_FindCountStart()
	Protected *Job.ZCCountJob
	Protected iRegex.i
	Protected sText.String

	iZCCountGen + 1				; any count still running stops

	FindCaseSensitive	= GetGadgetState(#GADGET_Find_Case)
	FindWholeWord		= GetGadgetState(#GADGET_Find_WholeWord)
	FindNoComments		= GetGadgetState(#GADGET_Find_NoComments)
	FindNoStrings		= GetGadgetState(#GADGET_Find_NoStrings)
	ReadFindRegexOptions()
	FindSearchString$	= GetGadgetText(#GADGET_Find_FindWord)

	If FindSearchString$ = "" Or (bFindFolderCount And (sFindFolderPath() = "" Or FileSize(sFindFolderPath()) <> -2))	; [ZC-FindIn] a folder must be there
		ShowFindCount(-1)
		ProcedureReturn
	EndIf

	If FindRegex				; an invalid expression: the red error is shown already, no count
		iRegex = CreateRegularExpression(#PB_Any, FindSearchString$, FindRegexFlags())

		If iRegex = 0
			ShowFindCount(-1)
			ProcedureReturn
		EndIf

		FreeRegularExpression(iRegex)
	EndIf

	*Job = AllocateStructure(ZCCountJob)

	If *Job = 0
		ProcedureReturn
	EndIf

	*Job\iGen			= iZCCountGen
	*Job\sFind			= FindSearchString$
	*Job\bRegex			= FindRegex
	*Job\iFlags			= FindRegexFlags()
	*Job\bCase			= FindCaseSensitive
	*Job\bWhole			= FindWholeWord
	*Job\bNoComments	= FindNoComments
	*Job\bNoStrings		= FindNoStrings
	*Job\qStart		= ElapsedMilliseconds()			; [ZC-FindTime]

	If bFindFolderCount								; [ZC-FindIn] the thread reads the folder
		*Job\bFolder	= #True
		*Job\sFolder	= sFindFolderPath()
		*Job\sTypes		= GetGadgetText(#GADGET_Find_Types)
		*Job\bSub		= GetGadgetState(#GADGET_Find_SubFolders)
		sFindBaseFolder	= *Job\sFolder
	EndIf

	ForEach ProjectFiles()					; the list itself is only used here, in the main thread

		If *Job\bFolder						; [ZC-FindIn] not the project's files
			Break
		EndIf

		AddElement(*Job\Files())
		*Job\Files()\sFile = ProjectFiles()\FileName$

		If ProjectFiles()\Source And ProjectFiles()\Source\IsForm = 0 And ProjectFiles()\Source\EditorGadget

			If bFindEditorText(ProjectFiles()\Source, @sText)		; the editor can only be read here
				*Job\Files()\bOpen	= #True
				*Job\Files()\sText	= sText\s
			EndIf

		EndIf

	Next

	SetGadgetText(#GADGET_Find_CountInfo, Language("Find","Count") + ": ...")	; counting

	CompilerIf #CompileWindows And #PB_Compiler_Processor = #PB_Processor_x64
		bZCS_Ready()							; [ZC-RustSearch] opened here, in the main thread, before the thread uses it
	CompilerEndIf

	iZCCountThread = CreateThread(@ZC_FindCountThread(), *Job)		; [ZC-ZCFree] kept (was only tested)

	If iZCCountThread = 0
		FreeStructure(*Job)
	EndIf

EndProcedure

; [ZC-ZCFree] at shutdown (ZC_FreeAll()): stop a count still running, then free the mutex
Procedure ZC_FindFree()
	Protected bDone.b = #True

	iZCCountGen + 1									; a running count sees this and stops

	If iZCCountThread And IsThread(iZCCountThread)
		bDone = Bool(WaitThread(iZCCountThread, 3000))	; 0 = still running after 3 s

		If bDone = #False
			ProcedureReturn							; it may still lock the mutex: leave it (the program ends anyway)
		EndIf

	EndIf

	iZCCountThread = 0

	If iZCFindMutex
		FreeMutex(iZCFindMutex)
		iZCFindMutex = 0
	EndIf

EndProcedure

; the thread's result arrived (#ZC_Event_FindCount): show it, if it is still the newest
Procedure ZC_FindCountShow(iGen.i)
	Protected iTotal.i

	If iGen <> iZCCountGen Or IsWindow(#WINDOW_Find) = 0
		ProcedureReturn
	EndIf

	LockMutex(iZCFindMutex)
	iTotal					= iZCCountTotal
	iFindProjectFiles		= iZCCountFiles
	iFindProjectFilesHit	= iZCCountHit
	iFindSkipped			= iZCCountSkipped
	iFindTimeMs				= iZCCountMs		; [ZC-FindTime]
	UnlockMutex(iZCFindMutex)

	bFindProjectCount = #True
	ShowFindCount(iTotal)
EndProcedure
; [ZC-FindThread] end --------------------------------------------------------------------------


; [ZC-FindProject] Find All in every file of the project, written to the log panel
Procedure FindAllProject()
	Protected iTotal.i
	Protected sHeader.s

	bFindProjectCount	= #True
	iTotal				= iSearchProject(#True)

	ShowFindCount(iTotal)						; the count line shows the project total too

	If iTotal < 0
		ProcedureReturn
	EndIf

	UpdateFindComboBox(#GADGET_Find_FindWord)	; into the search history, as Find Next does

	; the summary line: Find All "x":  57 match(es) in 4 project file(s) (11 searched)

	sHeader = Language("Find","FindAll") + " " + Chr(34) + FindSearchString$ + Chr(34) + ":  " + FindCountText(iTotal)

	If iTotal > 0
		sHeader + "   (" + Language("Find","FindAllHint") + ")"
	EndIf

	; into the project log, so it stays there when switching between the project's files
	; [ZC-FindIn] a folder search goes into ZCFolderLog() too: shown for any file without messages of its own

	ClearList(ProjectLog())
	ClearList(ZCFolderLog())					; [ZC-FindIn]
	ClearGadgetItems(#GADGET_ErrorLog)

	AddElement(ProjectLog())
	ProjectLog() = sHeader
	AddGadgetItem(#GADGET_ErrorLog, -1, sHeader)

	If bFindFolderCount							; [ZC-FindIn]
		AddElement(ZCFolderLog())
		ZCFolderLog() = sHeader
		UpdateFindComboBox(#GADGET_Find_Folder)	; [ZC-FindIn] into their histories, as Find in Files did
		UpdateFindComboBox(#GADGET_Find_Types)
	EndIf

	ForEach FindProjectRows()
		AddElement(ProjectLog())
		ProjectLog() = FindProjectRows()
		AddGadgetItem(#GADGET_ErrorLog, -1, FindProjectRows())

		If bFindFolderCount						; [ZC-FindIn]
			AddElement(ZCFolderLog())
			ZCFolderLog() = FindProjectRows()
		EndIf

	Next

	; show the log panel (it may have been hidden)

	ProjectShowLog = 1

	If *ActiveSource And *ActiveSource <> *ProjectInfo And *ActiveSource\ProjectFile = 0
		*ActiveSource\ErrorLog = 1
	EndIf

	ErrorLog_SyncState()
	ZC_FindMarkShow()							; [ZC-FindMark] the matches coloured

	CompilerIf #ZC_LogTabs	; [ZC-LogJump] added 25/11/2026 - the Log tab brought forward to show the results

		If bZC_FindPage_Show(Language("Find","FindAll") + " " + Chr(34) + FindSearchString$ + Chr(34) + ":  " + FindCountText(iTotal)) = #False	; [ZC-ModernFind] the modern look: the Find results page instead
			ZC_LogTabs_Show(#ZC_LogTab_Log)
		EndIf																				; [ZC-ModernFind]

	CompilerEndIf

	SetWindowForeground(#WINDOW_Find)
EndProcedure

; [ZC-FindProject] double-click on a project row in the log panel: open the file, go to the match.
; Returns #True when it was one of our project rows.
Procedure.i bFindProjectJump(iRow.i)
	Protected iLineStart.i
	Protected iLineEnd.i
	Protected iStart.i
	Protected iEnd.i

	If iRow < 0
		ProcedureReturn #False
	EndIf

	ForEach FindAllRows()

		If FindAllRows()\sFile <> "" And FindAllRows()\iRow = iRow And FindAllRows()\sText = GetGadgetItemText(#GADGET_ErrorLog, iRow)

			If LoadSourceFile(FindAllRows()\sFile) And *ActiveSource And *ActiveSource\IsForm = 0

				If ListSize(ZCFolderLog()) > 0 And *ActiveSource\ProjectFile = 0 And *ActiveSource\ErrorLog = 0	; [ZC-FindIn] keep the folder results in view
					*ActiveSource\ErrorLog = 1
					ErrorLog_Refresh()
					ErrorLog_SyncState()
				EndIf

				ChangeActiveLine(FindAllRows()\iLine + 1, -5)

				; select the match too, if it is still on that line

				iLineStart	= SendEditorMessage(#SCI_POSITIONFROMLINE, FindAllRows()\iLine, 0)
				iLineEnd	= SendEditorMessage(#SCI_GETLINEENDPOSITION, FindAllRows()\iLine, 0)
				iStart		= SendEditorMessage(#SCI_POSITIONRELATIVECODEUNITS, iLineStart, FindAllRows()\iCol)
				iEnd		= SendEditorMessage(#SCI_POSITIONRELATIVECODEUNITS, iStart, FindAllRows()\iLen)

				If iLineStart >= 0 And iStart >= iLineStart And iStart <= iLineEnd And iEnd > iStart
					SendEditorMessage(#SCI_SETSEL, iStart, iEnd)
				EndIf

			EndIf

			ProcedureReturn #True
		EndIf

	Next

	ProcedureReturn #False
EndProcedure

; [ZC-FindProject] the checkbox can only be ticked while a project is open
Procedure UpdateFindProjectState()

	If IsWindow(#WINDOW_Find)						; [ZC-FindIn] changed: was the "Search all project files" checkbox
		UpdateFindInState()							; [ZC-FindIn] ("Project files" without a project searches the current file)
	EndIf

EndProcedure
; [ZC-FindProject] end ------------------------------------------------------------------------


; [ZC-FindAll] list every line with a match in the log panel: "Line   12:  the whole line"
Procedure FindAllMatches()
	Protected iCount.i
	Protected iLastLine.i = -1
	Protected iWidth.i
	Protected sLine.s
	Protected sRow.s
	Protected sWhere.s
	Protected sRaw.s					; [ZC-FindMark]
	Protected iLineStart.i				; [ZC-FindMark]

	; [ZC-FindProject] "Search all project files" ticked: every file of the project instead

	If giFindSearchIn() = #ZC_FindIn_Folder And FileSize(sFindFolderPath()) <> -2	; [ZC-FindIn] no folder (or not there)
		MessageRequester(Language("Find","Info"), Language("Find","NeedPath") + ".", #FLAG_WARNING)
		SetActiveGadget(#GADGET_Find_Folder)
		ProcedureReturn
	EndIf

	If giFindSearchIn() = #ZC_FindIn_Project Or giFindSearchIn() = #ZC_FindIn_Folder	; [ZC-FindProject] [ZC-FindIn] changed: from "Search in"
		FindAllProject()										; [ZC-FindProject]
		ProcedureReturn											; [ZC-FindProject]
	EndIf														; [ZC-FindProject]

	ClearList(ZCFolderLog())									; [ZC-FindIn] this file's results replace an old folder search

	iCount = CountFindMatches()

	If iCount < 0
		ProcedureReturn
	EndIf

	UpdateFindComboBox(#GADGET_Find_FindWord)		; into the search history, as Find Next does

	ClearList(FindAllRows())
	ClearMap(gmp_ZCFindMark())						; [ZC-FindMark]
	*FindAllSource = *ActiveSource

	If FindSelectionOnly
		sWhere = Language("Find","CountInSelection")
	Else
		sWhere = Language("Find","CountInFile")
	EndIf

	ClearGadgetItems(#GADGET_ErrorLog)
	AddGadgetItem(#GADGET_ErrorLog, -1, Language("Find","FindAll") + " " + Chr(34) + FindSearchString$ + Chr(34) + ":  " + FindCountText(iCount) + "   (" + Language("Find","FindAllHint") + ")")	; [ZC-FindSkip] changed: count text with the skipped ones

	If LastElement(FindAllHits())
		iWidth = Len(Str(FindAllHits()\iLine + 1))	; widest line number, so the numbers line up
	EndIf

	ForEach FindAllHits()

		If FindAllHits()\iLine <> iLastLine			; each line once (the first match on it is selected on a jump)
			iLastLine	= FindAllHits()\iLine
			sRaw		= GetLine(iLastLine)									; [ZC-FindMark] kept with its tabs
			sLine		= ReplaceString(sRaw, #TAB$, "    ")					; [ZC-FindMark] was GetLine(iLastLine)
			sRow		= Language("Find","FindAllLine") + " " + RSet(Str(iLastLine + 1), iWidth) + ":  " + sLine

			AddElement(FindAllRows())
			FindAllRows()\sText	= sRow
			FindAllRows()\iLine	= iLastLine
			FindAllRows()\iStart	= FindAllHits()\iStart
			FindAllRows()\iEnd		= FindAllHits()\iEnd

			AddGadgetItem(#GADGET_ErrorLog, -1, sRow)
		EndIf

		; [ZC-FindMark] every match of the row, coloured: its place in characters of the line
		iLineStart = SendEditorMessage(#SCI_POSITIONFROMLINE, iLastLine, 0)
		ZC_FindMarkAdd(sRow, sRaw, SendEditorMessage(#ZC_SCI_CountCharacters, iLineStart, FindAllHits()\iStart), SendEditorMessage(#ZC_SCI_CountCharacters, FindAllHits()\iStart, FindAllHits()\iEnd))

	Next

	; show the log panel (it may have been hidden), as the debugger does for its messages

	If *ActiveSource\ProjectFile
		ProjectShowLog = 1
	Else
		*ActiveSource\ErrorLog = 1
	EndIf

	ErrorLog_SyncState()
	ZC_FindMarkShow()							; [ZC-FindMark] the matches coloured

	CompilerIf #ZC_LogTabs	; [ZC-LogJump] added 25/11/2026 - the Log tab brought forward to show the results

		If bZC_FindPage_Show(Language("Find","FindAll") + " " + Chr(34) + FindSearchString$ + Chr(34) + ":  " + FindCountText(iCount)) = #False	; [ZC-ModernFind] the modern look: the Find results page instead
			ZC_LogTabs_Show(#ZC_LogTab_Log)
		EndIf																				; [ZC-ModernFind]

	CompilerEndIf

	SetWindowForeground(#WINDOW_Find)
EndProcedure

; [ZC-FindAll] double-click in the log panel: go to that line (only rows written by Find All)
Procedure FindAllJump(iRow.i)
	Protected sRow.s
	Protected iLength.i

	If bFindProjectJump(iRow)		; [ZC-FindProject] a row of "Search all project files": opens that file
		ProcedureReturn				; [ZC-FindProject]
	EndIf							; [ZC-FindProject]

	If iRow < 0 Or *ActiveSource = 0 Or *ActiveSource <> *FindAllSource
		ProcedureReturn
	EndIf

	sRow = GetGadgetItemText(#GADGET_ErrorLog, iRow)

	ForEach FindAllRows()

		If FindAllRows()\sText = sRow
			ChangeActiveLine(FindAllRows()\iLine + 1, -5)

			; select the match too, if the text has not changed since (still on that line)
			iLength = SendEditorMessage(#SCI_GETTEXTLENGTH, 0, 0)

			If FindAllRows()\iEnd <= iLength And SendEditorMessage(#SCI_LINEFROMPOSITION, FindAllRows()\iStart, 0) = FindAllRows()\iLine
				SendEditorMessage(#SCI_SETSEL, FindAllRows()\iStart, FindAllRows()\iEnd)
			EndIf

			Break
		EndIf

	Next

EndProcedure
; [ZC-FindCount] end --------------------------------------------------------------------------


; [ZC-FindStay] -------------------------------------------------------------------------------
; Like Notepad++: the Find window stays open after Find Next / Previous, and it can go
; see-through while you work in the code (window not active), solid again when you go back.
; Windows only: a layered window (WS_EX_LAYERED) with SetLayeredWindowAttributes().
CompilerIf #CompileWindows
  Procedure SetFindWindowOpacity(iPercent.i)
    Protected hWnd.i = WindowID(#WINDOW_Find), iStyle.i
    
    iStyle = GetWindowLongPtr_(hWnd, #GWL_EXSTYLE)
    
    If iPercent >= 100
      
      If iStyle & #WS_EX_LAYERED ; solid again: drop the layered style altogether
        SetWindowLongPtr_(hWnd, #GWL_EXSTYLE, iStyle & ~#WS_EX_LAYERED)
        RedrawWindow_(hWnd, 0, 0, #RDW_ERASE | #RDW_INVALIDATE | #RDW_FRAME | #RDW_ALLCHILDREN)
      EndIf
      
    Else
      
      If iStyle & #WS_EX_LAYERED = 0
        SetWindowLongPtr_(hWnd, #GWL_EXSTYLE, iStyle | #WS_EX_LAYERED)
      EndIf
      
      SetLayeredWindowAttributes_(hWnd, 0, iPercent * 255 / 100, #LWA_ALPHA)
    EndIf
  EndProcedure
  
  ; see-through only while another window (the IDE) is active and the option is ticked
  Procedure UpdateFindWindowOpacity(bActive.i)
    
    If FindTransparent And bActive = #False
      SetFindWindowOpacity(#FindOpacity) ; [ZC-FindStay] always 50 %
    Else
      SetFindWindowOpacity(100)
    EndIf
    
  EndProcedure
CompilerEndIf
; [ZC-FindStay] end ---------------------------------------------------------------------------

; [ZC-ModernFindWin] added 10/12/2026 - Zeb & Claude: the Find window's gadgets flat in the Modern look (ZC_FlatCtl.pb)
Procedure ZC_FindFlat()
	ZC_FlatCtl_Add(#GADGET_Find_FindNext,		#ZC_FlatCtl_Accent)
	ZC_FlatCtl_Add(#GADGET_Find_FindPrevious,	#ZC_FlatCtl_Push)
	ZC_FlatCtl_Add(#GADGET_Find_FindAll,		#ZC_FlatCtl_Push)
	ZC_FlatCtl_Add(#GADGET_Find_Replace,		#ZC_FlatCtl_Push)
	ZC_FlatCtl_Add(#GADGET_Find_ReplaceAll,		#ZC_FlatCtl_Push)
	ZC_FlatCtl_Add(#GADGET_Find_Close,			#ZC_FlatCtl_Push)
	ZC_FlatCtl_Add(#GADGET_Find_FolderBrowse,	#ZC_FlatCtl_Push)
	ZC_FlatCtl_Add(#GADGET_Find_PatternAdd,		#ZC_FlatCtl_Push)
	ZC_FlatCtl_Add(#GADGET_Find_PatternRemove,	#ZC_FlatCtl_Push)
	ZC_FlatCtl_Add(#GADGET_Find_FindWord,		#ZC_FlatCtl_Combo)
	ZC_FlatCtl_Add(#GADGET_Find_ReplaceWord,	#ZC_FlatCtl_Combo)
	ZC_FlatCtl_Add(#GADGET_Find_SearchIn,		#ZC_FlatCtl_Combo)
	ZC_FlatCtl_Add(#GADGET_Find_Folder,			#ZC_FlatCtl_Combo)
	ZC_FlatCtl_Add(#GADGET_Find_Types,			#ZC_FlatCtl_Combo)
	ZC_FlatCtl_Add(#GADGET_Find_Patterns,		#ZC_FlatCtl_Combo)
	ZC_FlatCtl_Add(#GADGET_Find_DoReplace,		#ZC_FlatCtl_Check)
	ZC_FlatCtl_Add(#GADGET_Find_SubFolders,		#ZC_FlatCtl_Check)
	ZC_FlatCtl_Add(#GADGET_Find_Case,			#ZC_FlatCtl_Check)
	ZC_FlatCtl_Add(#GADGET_Find_NoComments,		#ZC_FlatCtl_Check)
	ZC_FlatCtl_Add(#GADGET_Find_WholeWord,		#ZC_FlatCtl_Check)
	ZC_FlatCtl_Add(#GADGET_Find_NoStrings,		#ZC_FlatCtl_Check)
	ZC_FlatCtl_Add(#GADGET_Find_AutoWrap,		#ZC_FlatCtl_Check)
	ZC_FlatCtl_Add(#GADGET_Find_Regex,			#ZC_FlatCtl_Check)
	ZC_FlatCtl_Add(#GADGET_Find_MultiLine,		#ZC_FlatCtl_Check)
	ZC_FlatCtl_Add(#GADGET_Find_AnyNewLine,		#ZC_FlatCtl_Check)
	ZC_FlatCtl_Add(#GADGET_Find_DotAll,			#ZC_FlatCtl_Check)
	ZC_FlatCtl_Add(#GADGET_Find_Extended,		#ZC_FlatCtl_Check)

	CompilerIf #CompileWindows
		ZC_FlatCtl_Add(#GADGET_Find_Transparent, #ZC_FlatCtl_Check)
	CompilerEndIf

EndProcedure

Procedure OpenFindWindow(Replace = #False)	; [ZC-FindIn] Replace = 2: Find in files ("Search in: Folder")
  Protected i, LineEnd, LineStart, RowEnd, RowStart, Line$	; [ZC-Merge2] upstream #579
  Protected FindFromSelection
	Protected bInFolder.i = Bool(Replace = 2)	; [ZC-FindIn]
	Protected iItem.i							; [ZC-FindIn]

	If bInFolder								; [ZC-FindIn]
		Replace = #False
	EndIf

  If IsWindow(#WINDOW_Find) = 0

    If *ActiveSource <> *ProjectInfo
      
      FindWindowDialog = OpenDialog(?Dialog_Find, WindowID(#WINDOW_Main), @FindWindowPosition)
      If FindWindowDialog
        EnsureWindowOnDesktop(#WINDOW_Find)
        
        For i = 1 To FindHistorySize
          If FindSearchHistory(i) <> ""
            AddGadgetItem(#GADGET_Find_FindWord, -1, FindSearchHistory(i))
          EndIf
          
          If FindReplaceHistory(i) <> ""
            AddGadgetItem(#GADGET_Find_ReplaceWord, -1, FindReplaceHistory(i))
          EndIf
        Next i
        
        SetGadgetState(#GADGET_Find_Case,         FindCaseSensitive)
        SetGadgetState(#GADGET_Find_WholeWord,    FindWholeWord)
        SetGadgetState(#GADGET_Find_NoComments,   FindNoComments)
        SetGadgetState(#GADGET_Find_NoStrings,    FindNoStrings)
				; [ZC-FindIn] "Search in" (was the "Selection only" box), and the folder search with Find in Files' histories
				AddGadgetItem(#GADGET_Find_SearchIn, -1, Language("Find","InFile"))
				AddGadgetItem(#GADGET_Find_SearchIn, -1, Language("Find","InSelection"))
				AddGadgetItem(#GADGET_Find_SearchIn, -1, Language("Find","InProject"))
				AddGadgetItem(#GADGET_Find_SearchIn, -1, Language("Find","InFolder"))
				SetGadgetState(#GADGET_Find_SearchIn, giFindSearchIn)
				GadgetToolTip(#GADGET_Find_SearchIn, Language("Find","SearchInTip"))

				For iItem = 1 To FindHistorySize

					If GrepDirectoryHistory(iItem) <> ""
						AddGadgetItem(#GADGET_Find_Folder, -1, GrepDirectoryHistory(iItem))
					EndIf

					If GrepExtensionHistory(iItem) <> ""
						AddGadgetItem(#GADGET_Find_Types, -1, GrepExtensionHistory(iItem))
					EndIf

				Next

				If CountGadgetItems(#GADGET_Find_Types) = 0
					AddGadgetItem(#GADGET_Find_Types, -1, "*" + #SourceFileExtension + ", *.pbi")
				EndIf

				SetGadgetState(#GADGET_Find_Folder, 0)
				SetGadgetState(#GADGET_Find_Types, 0)
				SetGadgetState(#GADGET_Find_SubFolders, GrepRecurse)
        SetGadgetState(#GADGET_Find_AutoWrap,     FindAutoWrap)
        SetGadgetState(#GADGET_Find_Regex,        FindRegex)           ; [ZC-Regex]
        SetGadgetState(#GADGET_Find_MultiLine,    FindRegexMultiLine)  ; [ZC-Regex]
        SetGadgetState(#GADGET_Find_AnyNewLine,   FindRegexAnyNewLine) ; [ZC-Regex]
        SetGadgetState(#GADGET_Find_DotAll,       FindRegexDotAll)     ; [ZC-Regex]
        SetGadgetState(#GADGET_Find_Extended,     FindRegexExtended)   ; [ZC-Regex]
        ReadFindRegexOptions()                                         ; [ZC-Regex] greys out the flags when not used
        FillFindPatterns()                                             ; [ZC-Regex] the Patterns list
        
        CompilerIf #CompileWindows ; [ZC-FindStay] see-through option
          SetGadgetState(#GADGET_Find_Transparent, FindTransparent)
        CompilerEndIf
        
        UpdateFindProjectState()													; [ZC-FindProject] [ZC-FindIn] the folder gadgets on / off
        FindSelectionShown = -1													; [ZC-SpeedFindBox] set the "Selection only" box on the next caret move
        
        CompilerIf #CompileWindows ; [ZC-Regex] to colour the search text
          FindRegexSubclass()
          ZC_FindSmooth(WindowID(#WINDOW_Find))		; [ZC-FindSmooth] no flicker while the window is resized
          ZC_FindBlueCombo(#GADGET_Find_FindWord)		; [ZC-FindBlue] no blue flash while the window is resized
          ZC_FindBlueCombo(#GADGET_Find_ReplaceWord)	; [ZC-FindBlue]
          ZC_FindBlueCombo(#GADGET_Find_Folder)		; [ZC-FindBlue]
          ZC_FindBlueCombo(#GADGET_Find_Types)		; [ZC-FindBlue]
        CompilerEndIf
        
        ZC_FindFlat()		; [ZC-ModernFindWin] flat in the Modern look
        
        If Replace
          SetGadgetState(#GADGET_Find_DoReplace,  1)
          DisableGadget(#GADGET_Find_ReplaceWord, 0)
          DisableGadget(#GADGET_Find_Replace, 0)
          DisableGadget( #GADGET_Find_ReplaceAll, 0)
        Else
          SetGadgetState(#GADGET_Find_DoReplace,  0) ; doreplace should always be disabled when opening this window.
          DisableGadget(#GADGET_Find_ReplaceWord, 1)
          DisableGadget(#GADGET_Find_Replace, 1)
          DisableGadget( #GADGET_Find_ReplaceAll, 1)
        EndIf
        
        SetGadgetState(#GADGET_Find_FindWord, 0) ; select the last entry
        
        GetSelection(@LineStart, @RowStart, @LineEnd, @RowEnd)
        
        If LineStart = LineEnd
          If RowStart = RowEnd

						If GetGadgetState(#GADGET_Find_SearchIn) = #ZC_FindIn_Selection	; [ZC-FindIn] no selection: the current file
							SetGadgetState(#GADGET_Find_SearchIn, #ZC_FindIn_File)
						EndIf

          Else
            ; display the default selection in the box
            Line$ = Mid(GetLine(LineStart-1), RowStart, RowEnd-RowStart)
            SetGadgetText(#GADGET_Find_FindWord, Line$)
            FindFromSelection = #True
          EndIf
		Else															; [ZC-FindSel] added - more than one line selected:
			SetGadgetState(#GADGET_Find_SearchIn, #ZC_FindIn_Selection)	; [ZC-FindSel] "Search in: Selection" (as the old box did, like Notepad++)
			UpdateFindProjectState()									; [ZC-FindSel] the folder gadgets off
        EndIf
        
        UpdateFindRegexState() ; [ZC-Regex] check the text that is in the box now
      EndIf

    EndIf

  Else
    SetWindowForeground(#WINDOW_Find)
  EndIf

	; [ZC-FindIn] Find in files (menu / Ctrl+Shift+F): "Search in: Folder", the current file's folder when none is set yet
	If bInFolder And IsWindow(#WINDOW_Find)
		SetGadgetState(#GADGET_Find_SearchIn, #ZC_FindIn_Folder)

		If Trim(GetGadgetText(#GADGET_Find_Folder)) = ""

			If *ActiveSource And *ActiveSource <> *ProjectInfo And *ActiveSource\FileName$ <> ""
				SetGadgetText(#GADGET_Find_Folder, GetPathPart(*ActiveSource\FileName$))
			ElseIf IsProject
				SetGadgetText(#GADGET_Find_Folder, GetPathPart(ProjectFile$))
			EndIf

		EndIf

		UpdateFindInState()
	EndIf
  
  ; If replacement is requested from a selection, use that selection as the search word and select the last entry replacement word
  If GetGadgetState(#GADGET_Find_DoReplace)  And FindFromSelection
    SetGadgetState(#GADGET_Find_ReplaceWord, 0) ; select the last entry
    SelectComboBoxText(#GADGET_Find_ReplaceWord)
    SetActiveGadget(#GADGET_Find_ReplaceWord)
  Else
    SelectComboBoxText(#GADGET_Find_FindWord)
    SetActiveGadget(#GADGET_Find_FindWord)
  EndIf
  
  CountFindMatches() ; [ZC-FindAll] count straight away when the window opens
  
EndProcedure

Procedure UpdateFindWindow()
  
  While FindHistorySize < CountGadgetItems(#GADGET_Find_FindWord)
    RemoveGadgetItem(#GADGET_Find_FindWord, CountGadgetItems(#GADGET_Find_FindWord)-1)
  Wend
  
  While FindHistorySize < CountGadgetItems(#GADGET_Find_ReplaceWord)
    RemoveGadgetItem(#GADGET_Find_ReplaceWord, CountGadgetItems(#GADGET_Find_ReplaceWord)-1)
  Wend
  
  FindWindowDialog\GuiUpdate()
  
  If IsWindow(#WINDOW_Find) ; [ZC-Regex] the info text and Patterns list in the new language too
    UpdateFindRegexState()
    FillFindPatterns()
  EndIf
  
EndProcedure



Procedure FindWindowEvents(EventID)
  Protected GadgetID, Quit, Reverse, *Debugger.DebuggerData, i
  Protected iItem, sZCFolder.s	; [ZC-Explicit] 18/12/2026 were undeclared (EnableExplicit)
  
  If EventID = #PB_Event_Menu     ; Little wrapper to map the shortcut events (identified as menu)
    EventID  = #PB_Event_Gadget   ; to normal gadget events...
    GadgetID = EventMenu()
  Else
    GadgetID = EventGadget()
  EndIf
  
  Select EventID
    Case #PB_Event_CloseWindow
      Quit = 1
      
    Case #ZC_Event_FindCount			; [ZC-FindThread] the project count thread is done
      ZC_FindCountShow(EventData())	; [ZC-FindThread]
      
    CompilerIf #CompileWindows ; [ZC-FindStay] see-through while working in the code, solid when back
      
      Case #PB_Event_DeactivateWindow
        UpdateFindWindowOpacity(#False)
        
      Case #PB_Event_ActivateWindow
        UpdateFindWindowOpacity(#True)
        CountFindMatches()				; [ZC-FindAll] the code may have changed meanwhile
        UpdateFindProjectState()			; [ZC-FindProject] a project may have been opened or closed meanwhile
        
    CompilerEndIf
      
    Case #PB_Event_Timer						; [ZC-SpeedFindCount] typing has paused: count now
      
      If EventTimer() = #ZC_FindCountTimer		; [ZC-SpeedFindCount]
        RemoveWindowTimer(#WINDOW_Find, #ZC_FindCountTimer)	; [ZC-SpeedFindCount] once
        CountFindMatches()						; [ZC-SpeedFindCount]
      EndIf										; [ZC-SpeedFindCount]
      
    Case #PB_Event_Gadget
      Select GadgetID
          
        ; [ZC-Regex] check the search text again when it or one of these options changes
        Case #GADGET_Find_FindWord, #GADGET_Find_Regex, #GADGET_Find_Case,
             #GADGET_Find_MultiLine, #GADGET_Find_AnyNewLine, #GADGET_Find_DotAll, #GADGET_Find_Extended
          ReadFindRegexOptions()
          UpdateFindRegexState()
          
          ; [ZC-SpeedFindCount] changed: typing in the search box counts once, 250 ms after the last key
          ; (each key counted the whole file, or with "Search all project files" every project file)
          If GadgetID = #GADGET_Find_FindWord										; [ZC-SpeedFindCount]
            RemoveWindowTimer(#WINDOW_Find, #ZC_FindCountTimer)						; [ZC-SpeedFindCount] start again
            AddWindowTimer(#WINDOW_Find, #ZC_FindCountTimer, #ZC_FindCountDelay)	; [ZC-SpeedFindCount]
          Else																		; [ZC-SpeedFindCount]
            CountFindMatches()				; [ZC-FindAll] changed: count again straight away (was: clear the old count)
          EndIf																		; [ZC-SpeedFindCount]
          
				; [ZC-FindCount] these change what is found too
				Case #GADGET_Find_WholeWord, #GADGET_Find_NoComments, #GADGET_Find_NoStrings, #GADGET_Find_SubFolders	; [ZC-FindCount] [ZC-FindIn] SelectionOnly -> SubFolders
					CountFindMatches()				; [ZC-FindAll] changed: count again (was: clear the old count)

				Case #GADGET_Find_SearchIn			; [ZC-FindIn] remembered in the preferences
					giFindSearchIn = GetGadgetState(#GADGET_Find_SearchIn)
					UpdateFindInState()
					CountFindMatches()

				Case #GADGET_Find_Folder, #GADGET_Find_Types	; [ZC-FindIn] typed or picked: count when typing pauses

					If EventType() = #PB_EventType_Change
						RemoveWindowTimer(#WINDOW_Find, #ZC_FindCountTimer)
						AddWindowTimer(#WINDOW_Find, #ZC_FindCountTimer, #ZC_FindCountDelay)
					EndIf

				Case #GADGET_Find_FolderBrowse		; [ZC-FindIn]
					sZCFolder = PathRequester("", GetGadgetText(#GADGET_Find_Folder))	; [ZC-FindIn] .s: this procedure has no Protected strings [ZC-Explicit]

					If sZCFolder
						SetGadgetText(#GADGET_Find_Folder, sZCFolder)
						CountFindMatches()
					EndIf

				Case #GADGET_Find_FindAll			; [ZC-FindAll] was the Count button
					FindAllMatches()				; [ZC-FindAll]

				; [ZC-FindIn] (#GADGET_Find_ProjectFiles is gone: "Search in: Project files")

        Case #GADGET_Find_Patterns       ; [ZC-Regex]
          UseFindPattern()
          CountFindMatches()				; [ZC-FindAll] a pattern was put in the search box
          
        CompilerIf #CompileWindows
          
          Case #GADGET_Find_Transparent  ; [ZC-FindStay]
            FindTransparent = GetGadgetState(#GADGET_Find_Transparent)
            
        CompilerEndIf
          
        Case #GADGET_Find_PatternAdd     ; [ZC-Regex]
          AddFindPattern()
          
        Case #GADGET_Find_PatternRemove  ; [ZC-Regex]
          RemoveFindPattern()
          
        Case #GADGET_Find_DoReplace
          If GetGadgetState(#GADGET_Find_DoReplace)
            DisableGadget(#GADGET_Find_ReplaceWord, 0)
            DisableGadget(#GADGET_Find_Replace, 0)
            DisableGadget( #GADGET_Find_ReplaceAll, 0)
          Else
            DisableGadget(#GADGET_Find_ReplaceWord, 1)
            DisableGadget(#GADGET_Find_Replace, 1)
            DisableGadget( #GADGET_Find_ReplaceAll, 1)
          EndIf
          
        Case #GADGET_Find_FindNext,
             #GADGET_Find_FindPrevious
          If *ActiveSource <> *ProjectInfo
            FindCaseSensitive = GetGadgetState(#GADGET_Find_Case)
            FindWholeWord     = GetGadgetState(#GADGET_Find_WholeWord)
            FindNoComments    = GetGadgetState(#GADGET_Find_NoComments)
            FindNoStrings     = GetGadgetState(#GADGET_Find_NoStrings)
            FindSelectionOnly = Bool(GetGadgetState(#GADGET_Find_SearchIn) = #ZC_FindIn_Selection)
            FindAutoWrap      = GetGadgetState(#GADGET_Find_AutoWrap)
            FindDoReplace     = GetGadgetState(#GADGET_Find_DoReplace)
            ReadFindRegexOptions() ; [ZC-Regex]
            FindSearchString$ = GetGadgetText(#Gadget_Find_FindWord)
            FindReplaceString$= GetGadgetText(#GADGET_Find_ReplaceWord)
            UpdateFindComboBox(#Gadget_Find_FindWord)
            UpdateFindComboBox(#GADGET_Find_ReplaceWord)
            
            If GadgetID = #GADGET_Find_FindPrevious
              Reverse = #True
            EndIf
            
            ; [ZC-FindStay] the window stays open after a find (it used to close when something was found)
            FindText(1, Reverse)
            SetWindowForeground(#WINDOW_Find)
          EndIf
          
        Case #GADGET_Find_Replace
          If *ActiveSource <> *ProjectInfo
            *Debugger.DebuggerData = IsDebuggedFile(*ActiveSource)
            If *Debugger And *Debugger\CanDestroy = 0 And #SpiderBasic = 0 ; no error if the code finished executing. In SpiderBasic the file is never locked.
              MessageRequester(#ProductName$, Language("Debugger","EditError"), #FLAG_INFO)
            Else
              FindCaseSensitive = GetGadgetState(#GADGET_Find_Case)
              FindWholeWord     = GetGadgetState(#GADGET_Find_WholeWord)
              FindNoComments    = GetGadgetState(#GADGET_Find_NoComments)
              FindNoStrings     = GetGadgetState(#GADGET_Find_NoStrings)
              FindSelectionOnly = Bool(GetGadgetState(#GADGET_Find_SearchIn) = #ZC_FindIn_Selection)
              FindAutoWrap      = GetGadgetState(#GADGET_Find_AutoWrap)
              FindDoReplace     = GetGadgetState(#GADGET_Find_DoReplace)
              ReadFindRegexOptions() ; [ZC-Regex]
              FindSearchString$ = GetGadgetText(#Gadget_Find_FindWord)
              FindReplaceString$= GetGadgetText(#GADGET_Find_ReplaceWord)
              UpdateFindComboBox(#Gadget_Find_FindWord)
              UpdateFindComboBox(#GADGET_Find_ReplaceWord)
              FindText(2)
              CountFindMatches()			; [ZC-FindAll] one less (or more) now
            EndIf
            SetWindowForeground(#WINDOW_Find)
          EndIf
          
        Case #GADGET_Find_ReplaceAll
          If *ActiveSource <> *ProjectInfo
            *Debugger.DebuggerData = IsDebuggedFile(*ActiveSource)
            If *Debugger And *Debugger\CanDestroy = 0 And #SpiderBasic = 0 ; no error if the code finished executing. In SpiderBasic the file is never locked.
              MessageRequester(#ProductName$, Language("Debugger","EditError"), #FLAG_INFO)
            Else
              FindCaseSensitive = GetGadgetState(#GADGET_Find_Case)
              FindWholeWord     = GetGadgetState(#GADGET_Find_WholeWord)
              FindNoComments    = GetGadgetState(#GADGET_Find_NoComments)
              FindNoStrings     = GetGadgetState(#GADGET_Find_NoStrings)
              FindSelectionOnly = Bool(GetGadgetState(#GADGET_Find_SearchIn) = #ZC_FindIn_Selection)
              FindAutoWrap      = GetGadgetState(#GADGET_Find_AutoWrap)
              FindDoReplace     = GetGadgetState(#GADGET_Find_DoReplace)
              ReadFindRegexOptions() ; [ZC-Regex]
              FindSearchString$ = GetGadgetText(#Gadget_Find_FindWord)
              FindReplaceString$= GetGadgetText(#GADGET_Find_ReplaceWord)
              UpdateFindComboBox(#Gadget_Find_FindWord)
              UpdateFindComboBox(#GADGET_Find_ReplaceWord)
              SendEditorMessage(#SCI_BEGINUNDOACTION, 0, 0)
              FindText(3)
              SendEditorMessage(#SCI_ENDUNDOACTION, 0, 0)
              CountFindMatches()			; [ZC-FindAll]
            EndIf
            SetWindowForeground(#WINDOW_Find)
          EndIf
          
        Case #GADGET_Find_Close
          Quit = 1
          
      EndSelect
      
  EndSelect
  
  If Quit
    iZCCountGen + 1		; [ZC-FindThread] a count still running stops (nothing to show it in)

		; [ZC-FindIn] "Search in", and the folder search in Find in Files' settings / histories
		giFindSearchIn		= GetGadgetState(#GADGET_Find_SearchIn)
		FindProjectFiles	= Bool(giFindSearchIn = #ZC_FindIn_Project)
		GrepRecurse			= GetGadgetState(#GADGET_Find_SubFolders)

		For iItem = 1 To FindHistorySize

			If CountGadgetItems(#GADGET_Find_Folder) >= iItem
				GrepDirectoryHistory(iItem) = GetGadgetItemText(#GADGET_Find_Folder, iItem - 1, 0)
			Else
				GrepDirectoryHistory(iItem) = ""
			EndIf

			If CountGadgetItems(#GADGET_Find_Types) >= iItem
				GrepExtensionHistory(iItem) = GetGadgetItemText(#GADGET_Find_Types, iItem - 1, 0)
			Else
				GrepExtensionHistory(iItem) = ""
			EndIf

		Next
    
    ; get checkbox choices
    FindCaseSensitive = GetGadgetState(#GADGET_Find_Case)
    FindWholeWord     = GetGadgetState(#GADGET_Find_WholeWord)
    FindNoComments    = GetGadgetState(#GADGET_Find_NoComments)
    FindNoStrings     = GetGadgetState(#GADGET_Find_NoStrings)
    FindSelectionOnly = Bool(GetGadgetState(#GADGET_Find_SearchIn) = #ZC_FindIn_Selection)
    FindAutoWrap      = GetGadgetState(#GADGET_Find_AutoWrap)
    FindDoReplace     = GetGadgetState(#GADGET_Find_DoReplace)
    ReadFindRegexOptions() ; [ZC-Regex]
    
    ; save search strings
    For i = 1 To FindHistorySize
      If CountGadgetItems(#GADGET_Find_FindWord) >= i
        FindSearchHistory(i) = GetGadgetItemText(#GADGET_Find_FindWord, i-1, 0)
      Else
        FindSearchHistory(i) = ""
      EndIf
      
      If CountGadgetItems(#GADGET_Find_ReplaceWord) >= i
        FindReplaceHistory(i) = GetGadgetItemText(#GADGET_Find_ReplaceWord, i-1, 0)
      Else
        FindReplaceHistory(i) = ""
      EndIf
    Next i
    
		FindWindowDialog\Close(@FindWindowPosition.DialogPosition)	; [ZC-FindPrefs] always: its size is kept in the preferences ([FindWindow] Width / Height)
  EndIf
  
EndProcedure


DataSection
  DialogXml_Find:
  IncludeBinary "dialogs/Find.xml"
  DialogXml_Find_End:
EndDataSection
