# E-PBIde - to-do list (Zeb & Claude)
Started 19/12/2026 00:50 UK. Tick items off ([x]) as they're done; add new ones at the end of their section.
Repo: `Z:\programming\rust\Merged\E-PBIde-dev` (the only E-PBIde folder - branches main / hybrid / original / upstream).

## 1. Finish the upstream merge (branch merge-a4b341b)
- [x] Syntax check clean with EnableExplicit on (19/12/2026 00:39, 202,036 lines) - fixes logged in `_ZCTest\Explicit-Compiler.txt`
- [x] Point the Builder at `E-PBIde-dev\PureBasic` (a PureBasic 6.50 copy there; git ignores it) and build - done 19/12/2026 20:53. Use the Builder that lives in E-PBIde-dev (`Setup.cmd` / its ZC_BuildSetup): each Builder builds the source folder it sits in, so the hybrid one builds the hybrid source
- [ ] Delete the stray `PureBasic.exe` in the root of E-PBIde-dev
- [ ] Test: Linter, Code Styler, regex Find, Find Count, Variable Viewer, Preferences, Debugger (new View String tab), Flow Chart, RunOnce (start a 2nd copy)
- [ ] Commit the merge on `merge-a4b341b`, then merge it into `main`
- [ ] Version 1.2.6; `CHANGES-DarkMode.txt` ("Merged with the official PureBasic source of 11 Dec 2026"); `E-PBIde-Additions.md`
- [ ] Copy the merge + [ZC-Explicit] fixes into the `hybrid` branch
- [ ] Copy the 19/12/2026 closing fixes too: [ZC-VarShutdown] (closing crash), [ZC-ExitClose] (closing 26 s -> 2.9 s), [ZC-StopTime] - see CHANGES-DarkMode.txt 1.2.6
- [ ] Why `maketheme.exe` makes no `DefaultTheme.zip` in the new repo (theme source folder missing from git?) - Zeb copied the old one in for now

## 2. Linter (the Linter must be correct)
- [ ] In the IDE's own space-indented files the Linter skips every line without "[ZC-" (`ZC_Rules_Check()` ~line 2808): keep skipping style notes there, but always run the "won't compile" checks (undeclared variables etc.)
- [ ] New: Tools > Lint whole project (Ctrl+Shift+Alt+L) - every project file in a hidden Scintilla, notes grouped by file in the Linter tab, double-click opens file + line, progress + Stop, timing per file (~2-3 sessions)
- [ ] EnableExplicit misses to catch (all in `_ZCTest\Explicit-Compiler.txt`):
  - [ ] `name.type = x` is not a declaration
  - [ ] `@name` (address of a variable) counts as a use
  - [ ] a variable with the same name as a Structure, or as a Procedure, still needs declaring
  - [ ] main-code Define / Dim / NewList does not count inside procedures
  - [ ] a Global used before its declaration line (in include / compile order)
- [ ] Flag included files that can't be found (XIncludeFile / IncludeFile / IncludeBinary) [ZC-LintInclude] (parked 13/12/2026)
- [ ] "This can never run" false positives on multi-line statements: join continuation lines first (11/12/2026)

## 3. Bugs found by the EnableExplicit work (declared only, behaviour unchanged)
- [ ] `ZC_CS_RealignEditor()` (ZC_CodeStyle.pb): `iT` is never set - that Code Styler timing step always counts from 0
- [x] `sZC_CSP_ProjectMain()` (ZC_CodeStyleProject.pbi): `sZCToolProject` is never filled (always "") - fixed 19/12/2026: it is the tools' Global (ZC_ToolShim.pbi); the Protected copy of 18/12 hid it and stopped the Code Styler tool building

## 4. Upstream (Fred / fantaisie-software)
- [ ] Follow-up PR for #595: official devel can't build on Windows - `RunOnce_Startup()` needs `Protected InstallationID, Done, GiveUp.q, NoAnswer.q`

## 5. Tidy-up: one folder for everyone
- [ ] Rename the old copies to *_OLD: `Z:\...\purebasic-devel-merged`, `Z:\...\purebasic-dev-hybrid`, `C:\Users\Test\Documents\programming\rust\Merged\purebasic-devel-merged`
- [ ] Re-open Claude Code on `E-PBIde-dev` (it was on the C: copy)
- [ ] One CLAUDE.md for the repo, tracked by git (the one there now is the hybrid one, and .gitignore leaves it out), with "only E-PBIde-dev, never the _OLD folders" at the top
- [ ] Check the E-PBIde-dev branches are pushed to the private GitHub repo `sZebuddi/E-PBIde-dev`

## 6. ZC_MCP (Claude's tools on Zeb's PC)
- [ ] Build `ZC_MCP_Server.exe` v1.1.0 (Console format; the exe name must be ZC_MCP_Server.exe)
- [ ] App config `%APPDATA%\Claude\claude_desktop_config.json`: new exe path on Z:, roots "Z:\programming;C:\Users\Test\Documents\programming", git.exe, repo path; check the pbcompiler path; restart the app
- [ ] First real test of zc_move / zc_git on Windows
- [ ] `pb_lint` (v1.0.4, 11/12/2026) is in neither copy of ZC_MCP_Server.pb - find it or add it again

## 7. Speed (19/12/2026)
- [x] Progress bar while a large project opens (Zeb's idea) - done 19/12/2026 [ZC-ProjProgress]; loading can be stopped (close / Esc) [ZC-LoadStop]
- [ ] Loading a project: ~3 s per file is spent in the FlushEvents() after each file (the file itself ~240 ms) - find the slow event with the [ZC-LoadEvents] log and fix it
- [ ] Project > Close Files... (Zeb's idea): a Dialog window listing the open project files with tick boxes (All / None / Invert, Close ticked); the kept ones become the "last open" set. Also on the file tabs' right-click menu: Close others, Close tabs to the right
- [x] Window resize flicker / white flashes (21/12/2026): outline resize option + dark fills + canvases held while redrawn - see CHANGES 1.2.6 [ZC-OutlineSize], [ZC-ResizeWhite]
- [ ] Tab bar rows (21/12/2026): with many files open (76) and a narrow window the file tabs take so many rows that the editor gets no room (blank under the tab bar). Cap the rows (e.g. 4) and scroll, or a "more tabs" list
- [x] ZC_Scope_Gather (21/12/2026): 3.6 s on the VM was the VMware shared folder - 341 ms on a local NVMe; include list cached [ZC-IncFast]
- [x] ResizeMainWindow once per file while a project loads (21/12/2026): held off until the end [ZC-LoadResize2] - files load ~44% faster
- [ ] Live check gives false errors in include files, e.g. "line 76 - Constant not found: #CompileLinuxGtk" in VariableGadget.pb: it runs the compiler's syntax check (/CHECK) on the file in front ON ITS OWN, so constants, structures etc. that come from other files of the program (here CompilerFlags.pb) are "not found" - though the program compiles fine. Fix in ZC_LiveAssist.pb (ZC_Live_Start): for a project file, check the project's main file / the main file it is included from (the error then mapped back to this file), or leave out "not found" errors for files that are only included (noted 19/12/2026)
- [ ] Standalone linter (21/12/2026): ZC_Tools\ZC_LintTool.pb + ZC_ToolShim.pbi, as the Code Styler / Translate tools - the rules
      in ZC_Rules.pb unchanged; the file loaded into a hidden ScintillaGadget (GetLine + HighlightingEngine.pb styles), a stand-in
      *ActiveSource, notes written as a report (window or text output) instead of editor markers; includes read from disk
      ([ZC-IncFast]) for the unused-procedure check. Medium job (~a day), after the release
- [ ] Starting takes 20-30 s to the window ("window shown" in ZC_StartStop.log) - measure where it goes
- [ ] Watch for the closing "Memory page error" again - [ZC-VarShutdown] is the likely fix, not yet proven
- [ ] Switch the start/stop log off when done: delete `E-PBIde-dev\PureBasic\ZC_StartStop.log`

## 8. Linter: asked for on the forum (23/12/2026, viewtopic.php?t=90146) - after 1.2.7

- [ ] E-PBIde: a colour for each kind of note in Preferences (AZJIO: the green [Style] notes look like his green comments).
      The colours are hard-coded in iZC_Rules_TagColour() (ZC_Rules.pb); ZC_Minimap.pb has its own copy; check the Linter list and status bar too
- [ ] Standalone Linter, only if there is enough interest:
  - [ ] Started from the normal IDE's Tools menu, the file on the command line (pf shadoko); %TEMPFILE for code not saved yet
  - [ ] All messages in a separate text file, to translate; notes can be selected and copied (AZJIO)
  - [ ] Settings file: 0 / 1 for each kind of note, and a colour for each (AZJIO)
