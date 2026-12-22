# E-PBIde translations - pick-up note

Written by Zeb & Claude. Last updated: 26/11/2026 15:25 UK

Paused here on purpose. Everything below "Done" is built, compile-checked and working; nothing is half-finished.

## How it works

- **Languages:** English (built in) + Deutsch, Francais, Italian, Russian, Spanish.
- **Files:** `Catalogs\<Language>\Editor.catalog` - keep `Catalogs\` and `PureBasic\Catalogs\` the same (write both).
- **Menus / Preferences** (stage 1): keys in `Language.pb` Data$ groups, the translation under the same `[Group]` in each catalog (marked `; [ZC-Lang]`).
- **Dialog windows** (stage 2): the XML stays English; `iZC_DlgLang_CatchXML()` in `ZC_DialogLang.pb` swaps each `text="..."` before the window opens.
- **Texts in the code** (stage 3): `sZC_Tr("English")` and `sZC_TrF("text %1 %2", s1, s2 ...)` (up to %5), also in `ZC_DialogLang.pb`.
- Stages 2 and 3 share one group at the end of each catalog: `[ZC_Dialogs]`, one line each: `English text => translation`. A text with no line stays English.
- Keys are the exact English text: change the English in the code and the translation line must change too.
- `ZC_Strings.md` lists every string done, stage by stage.

## Done

- Stage 1 - menus, panels, Preferences, Find extras, Templates search, Trace / Flow Chart debugger texts (176).
- Stage 2 - all 13 dialog windows (170).
- Stage 3 (code texts), marks [ZC-Lang3] to [ZC-Lang5]: Replace in Files, Snippets, Extract Procedure, Spell check, the Linter list and quick-fix menu, log tab names, Navigate, Console, Garbage Cleaner, Call Map, Command Palette, XML Preview, live check, File header options, Module templates (197 + "Comment out this line").

## Left to do

1. **Code Styler** (`ZC_CodeStyle.pb`, `ZC_CodeStyleProject.pbi`) and **Translate** (`ZC_Translate.pb`).
   These are also compiled into the standalone tools (`ZC_Tools\ZC_CodeStylerTool.pb`, `ZC_TranslateTool.pb`), so FIRST add English
   stand-ins of `sZC_Tr()` / `sZC_TrF()` to `ZC_Tools\ZC_ToolShim.pbi` (as done for `iZC_DlgLang_CatchXML()`), then wrap the texts,
   then compile-check the IDE AND both tools.
2. **Flow Chart** (`ZC_FlowChart.pb`) - it is `Module ZCFlow`, which can't see global procedures. Do as `gpCatchXML`: add prototypes
   + globals to its DeclareModule (e.g. `gpTr`, `gpTrF`), set them in `PureBasic.pb` after `XIncludeFile "ZC_FlowChart.pb"`
   (`ZCFlow::gpTr = @sZC_Tr()` ...), and inside the module use them only when set (the tool leaves them 0 = English).
   Window title, "(whole program)", "Files" etc.
3. **Variable panel** (`VariableViewer.pb`, its [ZC-...] texts) and **Explorer search** (`ZC_ExpSearch.pb`, `ZC_ExpShellMenu.pb`).
4. **Linter notes** under the code (`ZC_Rules.pb`) - LAST. The quick fixes (`sZC_LintFix_Work()` in `ZC_LintView.pb`) read the
   English note text, so keep the notes English inside and translate only where they are shown (the EOL annotation and the
   Note column), or give each note a kind code the fixes use instead of its words.

## How to do each part (the routine that worked)

1. Stage the files; list the literals (status lines, MessageRequester, gadget texts, tooltips, menu items, columns).
2. Leave alone: PureBasic code / keywords, file names, prefs keys, XML / Dialog error boxes, anything compared or parsed later.
3. Wrap the whole sentence (not pieces) with `sZC_Tr` / `sZC_TrF`, parts as %1 %2 ... so each language can move them.
4. Mark every changed line `; [ZC-LangN] in the IDE's language` - but NOT after a line ending in `+` (put the mark on the next
   statement instead).
5. Bump the version (`ZC_Version.pbi` or the file's own constant) + the file's "Last updated" line.
6. Add the translations to all five catalogs (both folders) under a `; [ZC-LangN] ...` comment at the end of `[ZC_Dialogs]`;
   skip keys already there.
7. Close the IDE first; write; re-stage and compare (commits can land stale); compile-check `PureBasic.pb` and `ZC_FeatureTest.pb`
   (and the tools if their files changed).
8. Update `ZC_Strings.md` and `E-PBIde-Additions.md`.

## Known limits

- Changing the language in Preferences while running: our tab names and column titles keep the old language until a restart.
- Long German / French labels: check fixed-width buttons in the dialogs aren't cut off.
- The translations are Claude's; a native speaker should look each language over.
