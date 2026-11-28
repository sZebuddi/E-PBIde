E-PBIde standalone tools - Code Styler, Translate, Flow Chart, Garbage Inspector
=================================================================================
By Zeb & Claude (github.com/sZebuddi). GNU GPL v3 with an extra credit term (see ZC-NOTICE.txt in the source root).
Not made or supported by Fantaisie Software.
[ZC-NCLicence] 26/11/2026: ZC Icon Maker (ZC_IconMaker.pb / .xml) is NOT GPL - it uses the Zeb & Claude Non-Commercial Licence
(ZC-NC-LICENCE.txt): free for non-commercial use with credit, commercial use only with Zeb's written permission.
Last updated: 14/11/2026 08:40 UK  ([ZC-GIProgress] progress bar, project includes; [ZC-GIFollow] Garbage Inspector follows handed-on / returned handles; [ZC-GIAmber] amber "lives until End")

Three of E-PBIde's extras, and a free checker, as tools for the Tools menu of ANY PureBasic IDE (the official one too).
They are built from the same source files as E-PBIde itself, so they work the same way.

  ZC_CodeStyler        renames variables to the type-prefix + camelCase style, spacing, blank lines,
                       then indents the code - with a list to check first (Edit > Code Styler in E-PBIde)
  ZC_Translate         collects the strings and comments of the source, its includes and the project,
                       sends the ticked ones to Google Translate / FreeTranslations.org in the browser,
                       and puts the translations back
  ZC_FlowChart         a flow chart of the project or the source (procedures, includes, a map of the calls)
  ZC_GarbageInspector  lists what the source makes that must be freed again (NewList, NewMap, Dim, AllocateMemory,
                       CreateImage, LoadFont, ReadFile, API brushes / DCs / handles ...) and whether it is freed


SETTING THEM UP  (Tools > Configure Tools > New, once for each)
------------------------------------------------------------
  Command line : the .exe in this folder (Linux: the program of the same name)
  Arguments    : "%TEMPFILE" "%FILE"          (with the quotes)
                 ZC_FlowChart can also take "%TEMPFILE" "%FILE" "%WORD": on a call to a procedure,
                 it then opens on that procedure (Back returns to the one the cursor is in)
  Name         : what the Tools menu shows, e.g. Code Styler
  Event to trigger the tool : Menu Or Shortcut   (a shortcut too, if you like)

                       Wait until tool quits     Reload Source after the tool has finished
  ZC_CodeStyler        [x]                       [x]  into the current source
  ZC_Translate         [x]                       [x]  into the current source
  ZC_FlowChart         [ ]  (stays open)         [ ]
  ZC_GarbageInspector  [ ]  (stays open)         [ ]


GOOD TO KNOW
------------
  - The tools work on the source as it is in the editor, saved or not (%TEMPFILE).
  - Code Styler / Translate: what they change in that source comes back into the editor when the
    tool closes. Translate writes the OTHER files it changes on the disk, each with a Name.bak copy
    first; if one is open in the IDE, the IDE sees the change and offers to reload it.
  - Double-clicking a line (Translate) or a shape (Flow Chart) shows it in the editor. On Windows
    the line gets a light blue box round it. Another file is opened by the IDE at that line.
  - Flow Chart: Refresh (F5) charts it again; on Windows from the editor as it is now.
    Following the debugger only works in E-PBIde itself.
  - Code Styler: its options are kept in ZC_CodeStyler.prefs in the PureBasic settings folder
    (the first time, E-PBIde's own Code Styler options are used, when there are any).
    "Show differences" opens the styled copy in the IDE (File > Compare Files ... compares them).
  - Garbage Inspector: it reads the text, it doesn't run anything - a free done some other way (a macro, a
    procedure that frees what it is handed) shows as "not freed": check those by eye. Put a comment with
    [Freed] on such a line (e.g. "; [Freed] by FreeAll()") and it shows green. Local lists, maps
    and arrays (Protected) are freed by PureBasic when the procedure ends, so they don't count as not freed.
    [ZC-GIAmber] Amber = not freed, but it lives until End and doesn't pile up: global / Static lists, maps
    and arrays, numbered objects (#Image - made again it replaces the old one), anything made in the main
    code, or made inside an "If x = 0" / "If Not x" guard on its own variable. Red is left for the real
    suspects (made in a procedure or macro, kept with no guard or not kept, never freed). "Hide what lives
    until End" (on at first) shows the red ones only.
    [ZC-GIFollow] It also follows, inside the same procedure: "y = x" (handed on - green when y is freed),
    a free through another path to the same field (e.g. FreeMutex(*This\StackMutex) - green, "probably"),
    ProcedureReturn x (handed to the caller - amber) and a Static variable (amber).
    [ZC-GIProgress] The window opens first and a progress bar shows how far it has got (closing the
    window stops it). With a project open, the files the project's files include are looked at too.
    Double-click a line to see it in the editor; F5 looks again. "Save log..." writes everything it
    found into a text file (by default <source>_GarbageInspector.log beside the source).
  - Dark: when E-PBIde's Preferences > General > "Enable Dark Mode appearance" is on, the tools
    are dark too (Windows).
