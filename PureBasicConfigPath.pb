; --------------------------------------------------------------------------------------------
;  Copyright (c) Fantaisie Software. All rights reserved.
;  Dual licensed under the GPL and Fantaisie Software licenses.
;  See LICENSE and LICENSE-FANTAISIE in the project root for license information.
;  [ZC-Licence] MODIFIED FILE - changed by Zeb & Claude (E-PBIde, an unofficial PureBasic IDE, not by Fantaisie Software).
;  Last modified 2026-11-29 15:05 UK ([ZC-Portable] sZC_SettingsPath(): E-PBIde's own extra files beside its preferences,
;  so /PORTABLE keeps them in the program folder too); 2026-11-28 15:25 UK ([ZC-OwnSettings] E-PBIde keeps its settings in its own folder - %APPDATA%\E-PBIde\
;  on Windows, ~/.e-pbide/ on Linux / Mac - so it never changes a normal PureBasic IDE's settings; the first
;  time, that folder starts as a copy of the PureBasic one). Every change is marked [ZC-...]; released under the GPL v3.
; --------------------------------------------------------------------------------------------


; -----------------------------------------------------------------
;
; Returns the Path where to store PureBasic specific config files
;   On Windows  : %UsersDir%\ApplicationData\PureBasic
;   On Linux/Mac: %home%\.purebasic\
;
; Also ensures that the returned path exists.
;
; This function should be used by all tools in the PureBasic package
; to ensure a consistent place where config files are stored.
;
; -----------------------------------------------------------------

CompilerIf Not Defined(SpiderBasic, #PB_Constant)
  #SpiderBasic = 0
CompilerEndIf


; [ZC-OwnSettings] added - the first time E-PBIde's own settings folder is made, it starts with a copy of the
; files in the normal PureBasic settings folder (PureBasic.prefs, Tools.prefs, Templates.prefs, History.db,
; E-PBIde.prefs, the ZC_*.prefs ...), so a tester's E-PBIde starts with their own settings - and from then on
; the two never touch each other. Files only, no sub-folders.
Procedure ZC_CopyOldSettings(sFrom.s, sTo.s)
	Protected iDir.i, sName.s

	If sFrom = "" Or FileSize(sFrom) <> -2 Or FileSize(sTo) <> -2
		ProcedureReturn
	EndIf

	iDir = ExamineDirectory(#PB_Any, sFrom, "*.*")

	If iDir

		While NextDirectoryEntry(iDir)

			If DirectoryEntryType(iDir) = #PB_DirectoryEntry_File
				sName = DirectoryEntryName(iDir)
				CopyFile(sFrom + sName, sTo + sName)
			EndIf

		Wend

		FinishDirectory(iDir)
	EndIf

EndProcedure

Procedure.s PureBasicConfigPath()
  Static ConfigPath$
  Protected sZCOld.s, bZCNew.b		; [ZC-OwnSettings] the normal PureBasic folder; E-PBIde's folder is new
  
  ; We cache the value for multiple uses within a program
  If ConfigPath$ <> ""
    ProcedureReturn ConfigPath$
  EndIf
  
  CompilerIf #PB_Compiler_OS = #PB_OS_Windows
    Protected pidl, Index
    
    #CSIDL_APPDATA = $001a
    ConfigPath$ = GetHomeDirectory() ; fallback option if the below fails (no IE4 present)
    
    If SHGetSpecialFolderLocation_(0, #CSIDL_APPDATA, @pidl) = #S_OK
      ConfigPath$ = Space(#MAX_PATH)
      If SHGetPathFromIDList_(pidl, @ConfigPath$)
        ConfigPath$ = PeekS(@ConfigPath$)
      Else
        ConfigPath$ = GetHomeDirectory()
      EndIf
    EndIf
    
    CompilerIf #SpiderBasic
      If Right(ConfigPath$, 1) <> "\"
        ConfigPath$ + "\SpiderBasic\"
      Else
        ConfigPath$ + "SpiderBasic\"
      EndIf
      
    CompilerElse
      ; [ZC-OwnSettings] E-PBIde's own folder (was ...\PureBasic\ - the normal IDE's, kept as the copy source)
      If Right(ConfigPath$, 1) <> "\"
        ConfigPath$ + "\"
      EndIf

      sZCOld		= ConfigPath$ + "PureBasic\"
      ConfigPath$	+ "E-PBIde\"
    CompilerEndIf

    bZCNew = Bool(FileSize(ConfigPath$) <> -2)		; [ZC-OwnSettings] made just now? then copy the old settings in
    
    ; Ensure that the path exists
    ; Must check all parents too, as CreateDirectory() fails else
    ;
    If FileSize(ConfigPath$) <> -2
      Index = 3 ; the drive surely exists
      While FindString(ConfigPath$, "\", Index+1) > 0
        Index = FindString(ConfigPath$, "\", Index+1)
        If FileSize(Left(ConfigPath$, Index)) <> -2
          If CreateDirectory(Left(ConfigPath$, Index)) = 0
            Break
          EndIf
        EndIf
      Wend
    EndIf

    If bZCNew
      ZC_CopyOldSettings(sZCOld, ConfigPath$)		; [ZC-OwnSettings]
    EndIf
    
  CompilerElse
    
    CompilerIf #SpiderBasic
      ConfigPath$ = GetHomeDirectory() + ".spiderbasic/"
      
    CompilerElse
      sZCOld		= GetHomeDirectory() + ".purebasic/"		; [ZC-OwnSettings] the normal IDE's folder - the copy source
      ConfigPath$	= GetHomeDirectory() + ".e-pbide/"			; [ZC-OwnSettings] E-PBIde's own (was .purebasic/)
    CompilerEndIf
    
    ; Note: no recursive creation needed here, as the home dir should
    ; be existent already and we go only one level below that.
    ;
    If FileSize(ConfigPath$) <> -2
      CreateDirectory(ConfigPath$)
      ZC_CopyOldSettings(sZCOld, ConfigPath$)		; [ZC-OwnSettings] the first time: start from the normal IDE's settings
    EndIf
    
  CompilerEndIf
  
  ProcedureReturn ConfigPath$
EndProcedure

; [ZC-Portable] added 29/11/2026 - where E-PBIde's own extra files go (snippets, spell list, Translate, Code Format,
; Flow Chart, Designer link): beside the IDE's preferences file. Normally that is PureBasicConfigPath() (%APPDATA%\E-PBIde\),
; with /PORTABLE or /LOCAL it is the program folder, with -p it is that file's folder - so nothing is written to %APPDATA%
; in portable mode. The standalone ZC tools have no PreferencesFile$: they keep PureBasicConfigPath().
Procedure.s sZC_SettingsPath()

	CompilerIf Defined(PreferencesFile$, #PB_Variable)

		If PreferencesFile$ <> ""
			ProcedureReturn GetPathPart(PreferencesFile$)
		EndIf

	CompilerEndIf

	ProcedureReturn PureBasicConfigPath()
EndProcedure
