; --------------------------------------------------------------------------------------------
;  Copyright (c) Fantaisie Software. All rights reserved.
;  Dual licensed under the GPL and Fantaisie Software licenses.
;  See LICENSE and LICENSE-FANTAISIE in the project root for license information.
; --------------------------------------------------------------------------------------------
;  [ZC-Licence] MODIFIED FILE - changed by Zeb & Claude (unofficial dark-mode IDE fork, not by Fantaisie Software).
;  Based on fantaisie-software/purebasic, branch devel, commit d6bf109 of 2026-11-18. Last modified 2026-12-10 ([ZC-CrashCall] OnErrorCall() and a procedure, was OnErrorGoto(): built with the C compiler any crash started the whole IDE again inside itself until it ran out of stack, and no E-PBIde-Crash.txt was written); 2026-11-29 ([ZC-CrashLog] a crash is written to E-PBIde-Crash.txt in the settings folder, for Help > Report a Problem).
;  Every change is marked [ZC-...]; see CHANGES-DarkMode.txt. Changes released under the GPL v3.
;  [ZC-Credit] Extra term for these changes (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------

; Do not use OnError if the real debugger is present (for better debugging)
; Note: OnError() isn't supported on Windows arm64 for now so disable it
CompilerIf #PB_Compiler_Debugger = 0 And (#CompileWindows = 0 Or #PB_Compiler_Processor <> #PB_Processor_Arm64)
  
  Global ErrorHandler_Called = #False	; [ZC-Merge2] Global, not upstream's Define: ZC_ErrorHandler() is a procedure ([ZC-CrashCall]); Message$ is Protected in it
  
  ; [ZC-CrashCall] changed 10/12/2026 - was: Goto ErrorHandler_End / ErrorHandler: (a label for OnErrorGoto(): the C compiler doesn't keep its place)
  Procedure ZC_ErrorHandler()
  	Protected Message$, iZCCrashFile.i	; [ZC-Explicit] [ZC-Merge2] upstream #579 declares Message$ (it was a Define in the main code)
  
  If ErrorHandler_Called  ; avoid changed calls if something goes wrong in here too
    End
  EndIf
  ErrorHandler_Called = #True
  
  CompilerIf #DEBUG
    Message$ = "Error: " + ErrorMessage() + #NewLine
    Message$ + "File : " + ErrorFile() + #NewLine
    Message$ + "Line : " + Str(ErrorLine()) + #NewLine
  CompilerElse
    Message$ = "An Error has been detected in the IDE!" + #NewLine
    Message$ + "Error: " + ErrorMessage() + #NewLine
    If ErrorLine() <> -1
      Message$ + "File : " + ErrorFile() + #NewLine
      Message$ + "Line : " + Str(ErrorLine()) + #NewLine
    EndIf
  CompilerEndIf
  
  Message$ + #NewLine
  Message$ + "IDE build on " + FormatDate("%mm/%dd/%yyyy [%hh:%ii]", #PB_Compiler_Date) + " by " + #BUILDINFO_User + #NewLine
  Message$ + "Branch: " + #BUILDINFO_Branch + "  Revision: " + #BUILDINFO_Revision
  
  
	; [ZC-CrashLog] added 29/11/2026 - the crash kept in the settings folder, for Help > Report a Problem... (ZC_Report.pb)
	iZCCrashFile.i = OpenFile(#PB_Any, GetPathPart(PreferencesFile$) + "E-PBIde-Crash.txt", #PB_File_Append | #PB_UTF8)

	If iZCCrashFile
		WriteStringN(iZCCrashFile, "---- " + FormatDate("%dd/%mm/%yyyy %hh:%ii:%ss", Date()) + "  E-PBIde " + #ZC_EPBIdeVersion$)
		WriteStringN(iZCCrashFile, ReplaceString(Message$, #NewLine, #LF$))
		CloseFile(iZCCrashFile)
	EndIf

  MessageRequester("Error", Message$, #FLAG_Error)
  
  If (CompilerProgram)
    KillProgram(CompilerProgram)
    CloseProgram(CompilerProgram)
  EndIf
  
  ; delete temporary files to not leave them forever
  DeleteRegisteredFiles()
  CompilerCleanup()
  
  ; NOTE: We do not try to save sourcecodes here, as the reason for this
  ;   crash could have also messed them up. Better to loose the recent changes
  ;   than to loose the whole file, because it was corrupted here.
  ;
  ; A backup functionality should solve this sometime in the future... :)
  End
  
  EndProcedure	; [ZC-CrashCall]
  
  OnErrorCall(@ZC_ErrorHandler())	; [ZC-CrashCall] was OnErrorGoto(?ErrorHandler)
  
  
CompilerEndIf
