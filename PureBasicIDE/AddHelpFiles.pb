; --------------------------------------------------------------------------------------------
;  Copyright (c) Fantaisie Software. All rights reserved.
;  Dual licensed under the GPL and Fantaisie Software licenses.
;  See LICENSE and LICENSE-FANTAISIE in the project root for license information.
; --------------------------------------------------------------------------------------------
;  [ZC-Licence] MODIFIED FILE - changed by Zeb & Claude (unofficial dark-mode IDE fork, not by Fantaisie Software).
;  Based on fantaisie-software/purebasic, branch devel, commit d6bf109 of 2026-11-18. Last modified 2026-11-29 ([ZC-HelpPdf]
;  Help > Help Files: a .pdf / .html / .htm opens in the system's own viewer, not the IDE's file viewer).
;  Every change is marked [ZC-...]; see CHANGES-DarkMode.txt. Changes released under the GPL v3.
;  [ZC-Credit] Extra term for these changes (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------


Procedure AddHelpFiles_Init()
  Protected Type$
  
  AddHelpFiles_Count = 0
  
  ; all extensions are now accepted as help files (unknown ones are opened in the fileviewer)
  ;
  If ExamineDirectory(0, PureBasicPath$+#DEFAULT_HelpPath, "*")
    While NextDirectoryEntry(0)
      If DirectoryEntryType(0) = 1
        Type$ = UCase(GetExtensionPart(DirectoryEntryName(0)))
        If Type$ <> "GID" And Type$ <> "CNT"  And Type$ <> "CHW" And Left(DirectoryEntryName(0), 1) <> "." ; hide hidden files (mac and linux)
          
          AddHelpFiles_Count + 1
          HelpFiles(AddHelpFiles_Count-1) = DirectoryEntryName(0)
          
        EndIf
        
      EndIf
    Wend
    
    FinishDirectory(0)
  EndIf
  
  SortArray(HelpFiles(), 0, 0, AddHelpFiles_Count-1)
  
EndProcedure

Procedure AddHelpFiles_AddMenuEntries()
  Protected i
  
  For i = 0 To AddHelpFiles_Count-1
    MenuItem(#MENU_AddHElpFiles_Start + i, ReplaceString(HelpFiles(i), "&", "&&")) ; escape the "help underline char"
                                                                                   ;     If GetExtensionPart(HelpFiles(i)) = "" ; files without extension
                                                                                   ;       MenuItem(#MENU_AddHElpFiles_Start + i, HelpFiles(i))
                                                                                   ;     Else
                                                                                   ;       MenuItem(#MENU_AddHElpFiles_Start + i, Left(HelpFiles(i), Len(HelpFiles(i))-Len(GetExtensionPart(HelpFiles(i)))-1))
                                                                                   ;     EndIf
  Next i
  
EndProcedure

Procedure AddHelpFiles_Display(MenuID)
  Protected File$
  
  File$ = HelpFiles(MenuID - #MENU_AddHelpFiles_Start)
  
  CompilerIf #CompileWindows
    If LCase(GetExtensionPart(File$)) = "hlp" Or LCase(GetExtensionPart(File$)) = "chm" ; on windows, open these with the help lib.
      OpenHelp(PureBasicPath$+#DEFAULT_HelpPath+File$, "")
      ProcedureReturn
    EndIf
  CompilerEndIf
  
	; [ZC-HelpPdf] added 29/11/2026 - a PDF or a web page in the Help folder (e.g. ZCStudio_Designer_Guide.pdf) opens in the
	; system's own viewer: the IDE's file viewer can't show them (it showed a PDF as text / hex)
	Select LCase(GetExtensionPart(File$))
		Case "pdf", "html", "htm"

			CompilerIf #CompileWindows
				RunProgram(PureBasicPath$ + #DEFAULT_HelpPath + File$)
			CompilerElseIf #CompileMac
				RunProgram("open", #DQUOTE$ + PureBasicPath$ + #DEFAULT_HelpPath + File$ + #DQUOTE$, "")
			CompilerElse
				RunProgram("xdg-open", #DQUOTE$ + PureBasicPath$ + #DEFAULT_HelpPath + File$ + #DQUOTE$, "")
			CompilerEndIf

			ProcedureReturn
	EndSelect

  ; open any external help with the internal file viewer (or external tool if the user configured it like that)
  ;
  FileViewer_OpenFile(PureBasicPath$+#DEFAULT_HelpPath+File$)
  
EndProcedure
