# --------------------------------------------------------------------------------------------
# [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
#              Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
#              see LICENSE in the project root. Not made or supported by Fantaisie Software.
#              [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
# [ZC-ReleasePkg] New file - not part of the official PureBasic source.
# Last updated:	2026-12-23 UK  ([ZC-SrcGitOnly] the source zip holds only the files in git; stops at PureBasic's own files);  2026-11-28 15:45 UK  ([ZC-SrcClean] the source zip leaves out the top folder's *.7z (the PureBasic install archive - not ours to share, 183 MB), *.log, HANDOVER-*.md and out.txt); 2026-11-04 17:20 UK  ([ZC-ReleasePkg] the guide is dated too)
# --------------------------------------------------------------------------------------------
# The zipping half of MakeReleasePackage.cmd (that file runs this one - start that one).
# PowerShell is used because it can leave folders out of a zip and keep the folder paths,
# and it is in every Windows; nothing else needs installing.
#
# Makes, with the build date (PureBasic.exe's date in the PureBasic folder):
#   Build\Package\E-PureBasicIDE-DD-MM-YYYY-SourceCode.zip         the source folder, without
#                                                                   the PureBasic install in it
#   Build\Package\E-PBIde-YYYY-MM-DD-Guide.pdf                      E-PBIde-Guide.pdf, copied with the date
#   Build\Package\E-PBIde-YYYY-MM-DD-PreCompiled-Binaries.zip       the install zip, renamed
#   Build\Package-YYYY-MM-DD.zip                                    the three above in one zip
# --------------------------------------------------------------------------------------------
param(
	[Parameter(Mandatory = $true)] [string] $Src,		# the purebasic-devel folder
	[Parameter(Mandatory = $true)] [string] $PbHome		# the PureBasic folder the build went into
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$Src	= $Src.Trim('"').TrimEnd('\')
$PbHome	= $PbHome.Trim('"').TrimEnd('\')
$PkgDir	= Join-Path $Src 'Build\Package'
$Exe	= Join-Path $PbHome 'PureBasic.exe'

if (-not (Test-Path -LiteralPath $Exe)) { Write-Host "  ****  No built IDE: $Exe"; exit 1 }
if (-not (Test-Path -LiteralPath $PkgDir)) { New-Item -ItemType Directory -Path $PkgDir | Out-Null }

# ---- the build date: when PureBasic.exe was built ------------------------------------------
$Built	= (Get-Item -LiteralPath $Exe).LastWriteTime
$Ymd	= $Built.ToString('yyyy-MM-dd')
$Dmy	= $Built.ToString('dd-MM-yyyy')
Write-Host "  Build date       : $Ymd  (PureBasic.exe)"

$SrcZip	= Join-Path $PkgDir "E-PureBasicIDE-$Dmy-SourceCode.zip"
$BinZip	= Join-Path $PkgDir "E-PBIde-$Ymd-PreCompiled-Binaries.zip"
$Guide	= Join-Path $PkgDir "E-PBIde-$Ymd-Guide.pdf"	# [ZC-ReleasePkg] dated like the zips
$AllZip	= Join-Path $Src "Build\Package-$Ymd.zip"

# ---- 1. the source zip -----------------------------------------------------------------------
# [ZC-SrcGitOnly] changed 23/12/2026 - only the files git holds go in (as they are on the disk now). It took the whole
# folder before, and with it PureBasic's own compilers, libraries and SDK (not ours to share) and private notes.
# Left out as well: the PureBasic install (when it is inside the source folder) and Build\.
$Skip = @('Build', '.git', '.vs')
if ($PbHome.StartsWith($Src + '\', [StringComparison]::OrdinalIgnoreCase)) {
	$Skip += $PbHome.Substring($Src.Length + 1).Split('\')[0]
}

if ($null -eq (Get-Command git -ErrorAction SilentlyContinue)) { Write-Host "  ****  git was not found - the source zip is made from git's list of files"; exit 1 }
$aRel = @(& git -C $Src -c core.quotepath=off ls-files)
if ($LASTEXITCODE -ne 0 -or $aRel.Count -eq 0) { Write-Host "  ****  git gave no list of files for $Src"; exit 1 }
$aRel = @($aRel | Where-Object { ($Skip -notcontains $_.Split('/')[0]) -and (Test-Path -LiteralPath (Join-Path $Src $_) -PathType Leaf) })
Write-Host "  Source files     : only those in git"

# new files not added to git yet would be missing from the zip: say so
$aNew = @(& git -C $Src -c core.quotepath=off ls-files --others --exclude-standard)
if ($aNew.Count -gt 0) {
	Write-Host "  ****  Not in git, so NOT in the source zip (git add them if they belong in it):"
	foreach ($sNew in $aNew) { Write-Host "          $sNew" }
}

# stops when something of PureBasic's own, a program / library, or a private note is in the list
$aBad = @($aRel | Where-Object { $_ -match '^(Compilers|PureLibraries|SDK|PureBasic)/' -or $_ -match '\.(exe|dll|lib|obj|res|7z)$' -or $_ -match '(^|/)(CLAUDE|AGENTS|HANDOVER[^/]*)\.md$' })
if ($aBad.Count -gt 0) {
	Write-Host "  ****  STOPPED - these must not be shared:"
	foreach ($sBad in $aBad) { Write-Host "          $sBad" }
	exit 1
}

if (Test-Path -LiteralPath $SrcZip) { Remove-Item -LiteralPath $SrcZip }
Write-Host "  Zipping the source ..."
$oZip	= [System.IO.Compression.ZipFile]::Open($SrcZip, 'Create')
$iCount	= 0
try {
	foreach ($sRel in $aRel) {
		[void][System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($oZip, (Join-Path $Src $sRel), $sRel, 'Optimal')
		$iCount++
	}
} finally {
	$oZip.Dispose()		# frees the zip (and writes it)
}
Write-Host "    +  $iCount files"

# ---- 2. the guide ------------------------------------------------------------------------------
$SrcGuide = Join-Path $Src 'E-PBIde-Guide.pdf'
if (-not (Test-Path -LiteralPath $SrcGuide)) { Write-Host "  ****  missing: $SrcGuide"; exit 1 }
Copy-Item -LiteralPath $SrcGuide -Destination $Guide -Force
Write-Host ("    +  " + (Split-Path $Guide -Leaf))

# ---- 3. the binaries: the install zip MakeInstallZip.cmd has just made, renamed -------------
$oInstall = Get-ChildItem -LiteralPath $PkgDir -Filter 'E-PBIde-*-install.zip' | Sort-Object LastWriteTime -Descending | Select-Object -First 1
if ($null -eq $oInstall) { Write-Host "  ****  No install zip in $PkgDir"; exit 1 }
if (Test-Path -LiteralPath $BinZip) { Remove-Item -LiteralPath $BinZip }
Move-Item -LiteralPath $oInstall.FullName -Destination $BinZip
Write-Host ("    +  " + (Split-Path $BinZip -Leaf) + "  (was " + $oInstall.Name + ")")

# ---- 4. all three in one zip, in Build\ ----------------------------------------------------------
if (Test-Path -LiteralPath $AllZip) { Remove-Item -LiteralPath $AllZip }
$oZip = [System.IO.Compression.ZipFile]::Open($AllZip, 'Create')
try {
	foreach ($sFile in @($SrcZip, $Guide, $BinZip)) {
		[void][System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($oZip, $sFile, (Split-Path $sFile -Leaf), 'Optimal')
	}
} finally {
	$oZip.Dispose()
}

Write-Host ""
Write-Host "  Done. Release package:"
Write-Host "    $AllZip"
Write-Host "  and the three parts in:"
Write-Host "    $PkgDir"
exit 0
