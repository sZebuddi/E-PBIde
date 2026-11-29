; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-GUILink] New file - added by Zeb & Claude, 26/11/2026
;  Last updated : 28/11/2026 01:26 UK   (version 2 - [ZC-GUILink2] starts ZC Studio Designer (ZCStudio_Designer.exe):
;                 a saved path to the old ZC_GUIBuilder.exe moves to the new exe next to it by itself; names updated)
;                 26/11/2026 19:54 UK   (version 1)
;
;  Tools > ZC Studio GUI Designer...: starts ZC Studio Designer (its own program - programming\ZC_GUIBuilder) and tells it
;    -ide "<this IDE>"     so its Generate opens the new .pb here
;    -dir "<folder>"       the folder of the file being edited, where new designs and apps go
;  Where ZCStudio_Designer(.exe) is gets asked once and is kept in ZC_GUIBuilderLink.prefs (the IDE's
;  config folder). Only the program is started - none of the builder's code is in the IDE.
; --------------------------------------------------------------------------------------------

#ZC_GUILink_Prefs$ = "ZC_GUIBuilderLink.prefs"

; where ZC Studio Designer is - asked once, then kept ("" = not chosen)
Procedure.s sZC_GUILink_Exe(bAskAgain.b = #False)
	Protected sExe.s, sPattern.s

	If bAskAgain = #False And OpenPreferences(sZC_SettingsPath() + #ZC_GUILink_Prefs$)	; [ZC-Portable] beside the preferences (was PureBasicConfigPath())
		sExe = ReadPreferenceString("Exe", "")
		ClosePreferences()
	EndIf

	; [ZC-GUILink2] the old ZC GUI Builder (ZC_GUIBuilder.exe) was renamed ZC Studio Designer (ZCStudio_Designer.exe) -
	; if the new one is in the same folder, use it from now on
	If sExe <> "" And LCase(GetFilePart(sExe, #PB_FileSystem_NoExtension)) = "zc_guibuilder"
		CompilerIf #PB_Compiler_OS = #PB_OS_Windows
			sPattern = GetPathPart(sExe) + "ZCStudio_Designer.exe"
		CompilerElse
			sPattern = GetPathPart(sExe) + "ZCStudio_Designer"
		CompilerEndIf

		If FileSize(sPattern) >= 0
			sExe = sPattern

			If CreatePreferences(sZC_SettingsPath() + #ZC_GUILink_Prefs$)	; [ZC-Portable] beside the preferences (was PureBasicConfigPath())
				WritePreferenceString("Exe", sExe)
				ClosePreferences()
			EndIf

		EndIf

		sPattern = ""
	EndIf

	If sExe = "" Or FileSize(sExe) < 0

		CompilerIf #PB_Compiler_OS = #PB_OS_Windows
			sPattern = "ZC Studio Designer (ZCStudio_Designer.exe)|ZCStudio_Designer.exe|Programs (*.exe)|*.exe"	; [ZC-GUILink2]
		CompilerElse
			sPattern = "ZC Studio Designer|ZCStudio_Designer*|All files|*"					; [ZC-GUILink2]
		CompilerEndIf

		sExe = OpenFileRequester(sZC_Tr("Where is ZC Studio Designer (ZCStudio_Designer)?"), GetHomeDirectory(), sPattern, 0)

		If sExe <> "" And CreatePreferences(sZC_SettingsPath() + #ZC_GUILink_Prefs$)	; [ZC-Portable] beside the preferences (was PureBasicConfigPath())
			WritePreferenceString("Exe", sExe)
			ClosePreferences()
		EndIf

	EndIf

	ProcedureReturn sExe
EndProcedure

; Tools > ZC Studio GUI Designer...
Procedure ZC_GUIBuilderOpen()
	Protected sExe.s = sZC_GUILink_Exe(), sArgs.s, sDir.s

	If sExe = ""
		ProcedureReturn
	EndIf

	sArgs = "-ide " + #DQUOTE$ + ProgramFilename() + #DQUOTE$

	If *ActiveSource And *ActiveSource\FileName$ <> ""
		sDir	= RTrim(GetPathPart(*ActiveSource\FileName$), #PS$)			; no \ before the closing quote (Windows would read it as an escaped quote)
		sArgs	+ " -dir " + #DQUOTE$ + sDir + #DQUOTE$
	EndIf

	If RunProgram(sExe, sArgs, GetPathPart(sExe)) = 0
		MessageRequester("ZC Studio Designer", sZC_Tr("ZC Studio Designer could not be started - choose where it is again."), #PB_MessageRequester_Warning)	; [ZC-GUILink2]
		sExe = sZC_GUILink_Exe(#True)

		If sExe <> ""
			RunProgram(sExe, sArgs, GetPathPart(sExe))
		EndIf

	EndIf

EndProcedure
