; --------------------------------------------------------------------------------------------
;  Copyright (c) Fantaisie Software. All rights reserved.
;  Dual licensed under the GPL and Fantaisie Software licenses.
;  See LICENSE and LICENSE-FANTAISIE in the project root for license information.
; --------------------------------------------------------------------------------------------
;  [ZC-Licence] MODIFIED FILE - changed by Zeb & Claude (unofficial E-PBIde fork, not by Fantaisie Software).
;  Based on fantaisie-software/purebasic, branch devel, commit d6bf109 of 2026-11-18. Last modified 2026-12-09 ([ZC-ModernAbout] the
;  Modern look's About: dark, an E-PBIde header with the PureBasic logo, the E-PBIde credit, a short build line, a teal Ok).
;  Every change is marked [ZC-...]; see CHANGES-DarkMode.txt. Changes released under the GPL v3.
;  [ZC-Credit] Extra term for these changes (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------

Global giZCAboutHead.i		; [ZC-ModernAbout] the Modern look's header image (made each time the window opens)

CompilerIf #CompileWindows

	; [ZC-ModernAbout] added 09/12/2026 - the header: the PureBasic logo (smaller), "E-PBIde 1.2.5 Beta", "based on PureBasic ... IDE", a teal rule
	Procedure.i iZC_About_Header()
		Protected iImg.i, iLogo.i, iBig.i, iSmall.i, iW.i, iH.i, iLogoW.i, iLogoH.i, iX.i, iY.i, sTitle.s, sBased.s

		iW		= ImageWidth(#IMAGE_PureBasiclogo)
		iH		= DesktopScaledY(84)
		sTitle	= "E-PBIde " + #ZC_EPBIdeVersion$
		sBased	= "based on " + RemoveString(DefaultCompiler\VersionString$, "Windows - ") + " IDE"

		If iW < DesktopScaledX(420)
			iW = DesktopScaledX(420)
		EndIf

		iImg	= CreateImage(#PB_Any, iW, iH, 24, gstZCTheme\lPanel)
		iBig	= LoadFont(#PB_Any, "Segoe UI", 16, #PB_Font_Bold)
		iSmall	= LoadFont(#PB_Any, "Segoe UI", 9)
		iLogo	= CopyImage(#IMAGE_PureBasiclogo, #PB_Any)

		If iLogo		; the logo at about half its size
			iLogoH = iH - DesktopScaledY(26)
			iLogoW = ImageWidth(iLogo) * iLogoH / ImageHeight(iLogo)

			If iLogoW > iW * 2 / 5		; [ZC-ModernAll] room for the words beside it
				iLogoW	= iW * 2 / 5
				iLogoH	= ImageHeight(iLogo) * iLogoW / ImageWidth(iLogo)
			EndIf

			ResizeImage(iLogo, iLogoW, iLogoH)
		EndIf

		If iImg And StartDrawing(ImageOutput(iImg))
			iX = DesktopScaledX(4)

			If iLogo
				DrawingMode(#PB_2DDrawing_AlphaBlend)
				DrawAlphaImage(ImageID(iLogo), iX, (iH - DesktopScaledY(2) - iLogoH) / 2)	; [ZC-ModernAll] in the middle
				iX + iLogoW + DesktopScaledX(14)
			EndIf

			DrawingMode(#PB_2DDrawing_Transparent)

			If iBig : DrawingFont(FontID(iBig)) : EndIf
			iY = DesktopScaledY(12)
			DrawText(iX, iY, sTitle, gstZCTheme\lText)
			iY + TextHeight(sTitle) + DesktopScaledY(2)

			If iSmall : DrawingFont(FontID(iSmall)) : EndIf
			DrawText(iX, iY, sBased, gstZCTheme\lTextDim)

			Box(0, iH - DesktopScaledY(2), iW, DesktopScaledY(2), gstZCTheme\lAccent)		; the teal rule
			StopDrawing()
		EndIf

		If iLogo	: FreeImage(iLogo)	: EndIf
		If iBig		: FreeFont(iBig)	: EndIf
		If iSmall	: FreeFont(iSmall)	: EndIf

		ProcedureReturn iImg
	EndProcedure

	; [ZC-ModernAbout] the rest of the window dark and flat (after its text is set)
	Procedure ZC_About_Style()
		Protected hWnd.i = GadgetID(#GADGET_About_Editor)

		SetWindowColor(#WINDOW_About, gstZCTheme\lPanel)
		SetGadgetColor(#GADGET_About_Editor, #PB_Gadget_BackColor, gstZCTheme\lPanel)
		SetGadgetColor(#GADGET_About_Editor, #PB_Gadget_FrontColor, gstZCTheme\lText)
		SetWindowLongPtr_(hWnd, #GWL_EXSTYLE, GetWindowLongPtr_(hWnd, #GWL_EXSTYLE) & ~#WS_EX_CLIENTEDGE)	; no light border
		SetWindowLongPtr_(hWnd, #GWL_STYLE, GetWindowLongPtr_(hWnd, #GWL_STYLE) & ~#WS_BORDER)
		SetWindowPos_(hWnd, 0, 0, 0, 0, 0, #SWP_NOMOVE | #SWP_NOSIZE | #SWP_NOZORDER | #SWP_NOACTIVATE | #SWP_FRAMECHANGED)
		ZC_FlatCtl_Add(#GADGET_About_Ok, #ZC_FlatCtl_Accent)
	EndProcedure

CompilerEndIf

Procedure OpenAboutWindow()
  Protected ProductQuote$, FormerDevelopers$, Text$
  
  If IsWindow(#WINDOW_About) = 0
    
    AboutWindowDialog = OpenDialog(?Dialog_About, WindowID(#WINDOW_Main), @AboutWindowPosition)
    If AboutWindowDialog
      EnsureWindowOnDesktop(#WINDOW_About)
      
      ; Image
      If IsImage(#IMAGE_PureBasiclogo) = 0
        CatchImage(#IMAGE_PureBasiclogo, ?Image_AboutWindow)
        
        ; Image is HDPI with twice the wanted size. So resize it according to current screen DPI
        ;
        ResizeImage(#IMAGE_PureBasiclogo, DesktopScaledX(ImageWidth(#IMAGE_PureBasiclogo)/2), DesktopScaledY(ImageHeight(#IMAGE_PureBasiclogo)/2))
      EndIf
      SetGadgetState(#GADGET_About_Image, ImageID(#IMAGE_PureBasiclogo))

			CompilerIf #CompileWindows		; [ZC-ModernAbout] the Modern look: its own header in place of the logo

				If giZCModern

					If giZCAboutHead And IsImage(giZCAboutHead)
						FreeImage(giZCAboutHead)
					EndIf

					giZCAboutHead = iZC_About_Header()

					If giZCAboutHead
						SetGadgetState(#GADGET_About_Image, ImageID(giZCAboutHead))
					EndIf

				EndIf

			CompilerEndIf
      
      CompilerIf #SpiderBasic
        ProductQuote$ = "..- a Basic to master the Web -.."
        
      CompilerElse
        FormerDevelopers$ =  "Former Team Members :" + #NewLine +
                             "Richard Andersson"     + #NewLine +
                             "Benny 'Berikco' Sels"  + #NewLine +
                             "Danilo Krahn"          + #NewLine + #NewLine
        
        ProductQuote$ = "Feel the ..Pure.. Power"
      CompilerEndIf
      
      ; Text
      Text$ = DefaultCompiler\VersionString$ + #NewLine +
              ProductQuote$ + #NewLine +
              #NewLine +
              "Team Members :" + #NewLine +
              "Frederic 'AlphaSND' Laboureur" + #NewLine +
              "Andre Beer" + #NewLine +
              "Timo 'fr34k' Harter" + #NewLine +
              #NewLine +
              FormerDevelopers$ +
              #ProductName$ + ", all the provided tools and components" + #NewLine +
              "are copyright © 1998-2026 Fantaisie Software" + #NewLine +
              #NewLine +
              #ProductWebSite$ + #NewLine +
              #NewLine +
              "Special thanks to all " + #ProductName$ + " users and beta-testers !" + #NewLine +
              #NewLine +
              "Thanks to Gary Willoughby (Kale) for designing the original" + #NewLine +
              "Toolbar icons for this IDE." + #NewLine +
              #NewLine +
              "Thanks to Mark James for the 'silk icon set'." + #NewLine +
              "http://www.famfamfam.com/lab/icons/silk/" + #NewLine +
              #NewLine +
              "Thanks to Neil Hodgson for the scintilla" + #NewLine +
              "editing component." + #NewLine +
              #NewLine +
              "Scintilla © 1998-2026 Neil Hodgson <neilh@scintilla.org> " + #NewLine +
              #NewLine +
              "Thanks to Wimer Hazenberg for Monokai color palette." + #NewLine +
              "http://www.monokai.nl/"
      
      ; For better debugging
      ;
      Text$ + #NewLine + #NewLine

			If giZCModern		; [ZC-ModernAbout] the E-PBIde credit, a short build line, Branch / Revision only when known
				Text$ + "E-PBIde additions by Zebuddi & Claude - GPL v3" + #NewLine + #NewLine
				Text$ + "Build " + FormatDate("%dd/%mm/%yyyy %hh:%ii", #PB_Compiler_Date) + #NewLine

				If #BUILDINFO_Branch <> "" Or #BUILDINFO_Revision <> ""
					Text$ + "Branch: " + #BUILDINFO_Branch + "  Revision: " + #BUILDINFO_Revision + #NewLine
				EndIf

			Else
      Text$ + "IDE build on " + FormatDate("%mm/%dd/%yyyy [%hh:%ii]", #PB_Compiler_Date) + " by " + #BUILDINFO_User + #NewLine
      Text$ + "Branch: " + #BUILDINFO_Branch + "  Revision: " + #BUILDINFO_Revision + #NewLine
			EndIf
      
      CompilerIf #CompileWindows
        Protected Format.PARAFORMAT
        ; Let's have a cool centered text box on Windows
        ; must be before the SetGadgetText!
        ;
        SendMessage_(GadgetID(#GADGET_About_Editor), #EM_SETTEXTMODE, #TM_RICHTEXT, 0)
        Format.PARAFORMAT\cbSize = SizeOf(PARAFORMAT)
        Format\dwMask     = #PFM_ALIGNMENT
        Format\wAlignment = #PFA_CENTER
        SendMessage_(GadgetID(#GADGET_About_Editor), #EM_SETPARAFORMAT, 0, Format)
      CompilerEndIf
      
      CompilerIf #CompileMacCocoa
        PB_Gadget_CenterEditorGadget(GadgetID(#GADGET_About_Editor))
      CompilerEndIf
      
      SetGadgetText(#GADGET_About_Editor, Text$)

			CompilerIf #CompileWindows
				If giZCModern : ZC_About_Style() : EndIf		; [ZC-ModernAbout] after the text, so its colour takes
			CompilerEndIf
      
      CompilerIf #CompileLinuxGtk
        gtk_text_view_set_justification_(GadgetID(#GADGET_About_Editor), #GTK_JUSTIFY_CENTER)
        gtk_text_view_set_wrap_mode_(GadgetID(#GADGET_About_Editor), #GTK_WRAP_WORD) ; set autowrap, as the version line is a bit long
      CompilerEndIf
      
      CompilerIf #CompileLinuxQt
        QT_CenterEditor(GadgetID(#GADGET_About_Editor))
      CompilerEndIf
      
      CompilerIf #CompileMacCocoa
        PB_Gadget_CenterEditorGadget(GadgetID(#GADGET_About_Editor))
      CompilerEndIf
      
      AboutWindowDialog\GuiUpdate() ; needed because of the image change since creation
      HideWindow(#WINDOW_About, #False)
      
      ; fix required for the centereing of non-resizable windows in the dialog manager
      ; (works only if window is visible)
      CompilerIf #CompileLinuxGtk
        If AboutWindowPosition\x = -1 And AboutWindowPosition\y = -1
          While WindowEvent(): Wend
          gtk_window_set_position_(WindowID(#WINDOW_About), #GTK_WIN_POS_CENTER)
        EndIf
      CompilerEndIf
    EndIf
    
  Else
    SetWindowforeground(#WINDOW_About)
  EndIf
  
EndProcedure


Procedure AboutWindowEvents(EventID)
  Protected GadgetID, Quit
  
  If EventID = #PB_Event_Menu     ; Little wrapper to map the shortcut events (identified as menu)
    EventID  = #PB_Event_Gadget   ; to normal gadget events...
    GadgetID = EventMenu()
  Else
    GadgetID = EventGadget()
  EndIf
  
  Select EventID
    Case #PB_Event_CloseWindow
      Quit = 1
      
    Case #PB_Event_Gadget
      If GadgetID = #GADGET_About_Ok
        Quit = 1
      EndIf
      
  EndSelect
  
  If Quit
    If MemorizeWindow
      AboutWindowDialog\Close(@AboutWindowPosition)
    Else
      AboutWindowDialog\Close()
    EndIf

		If giZCAboutHead And IsImage(giZCAboutHead)		; [ZC-ModernAbout] the header image goes with the window
			FreeImage(giZCAboutHead)
		EndIf

		giZCAboutHead = 0
  EndIf
  
EndProcedure

DataSection
  
  Image_AboutWindow:
    CompilerIf #SpiderBasic
      IncludeBinary "data/SpiderBasic/About_hdpi.png"
    CompilerElse
      IncludeBinary "data/purebasiclogo_hdpi.png"
    CompilerEndIf

EndDataSection


DataSection
  DialogXml_About:
  IncludeBinary "dialogs/About.xml"
  DialogXml_About_End:
EndDataSection
