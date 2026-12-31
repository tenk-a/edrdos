param(
    [switch]$All2d,
    [switch]$Hd,
    [switch]$NoBios,
    [switch]$NoKernel,
    [string]$MsDos = '',
    [string]$ConsBin = ''
)
# Build Enhanced DR-DOS and the FM-11 disk images on Windows: fm11\diskimage\ed*.d77, ed11_hdd.img
#   build.ps1          (2D: ed10base ed10bas2 ed10dwbt only)      build.ps1 -All2d   also ed10xtdv ed10wddv ed10dsk2 ed10dsk3
#   build.ps1 -Hd      after build.ps1, without a new kernel: ed11hdbt.d77 (ed11xtdv with FMHDFMT.COM, the floppy that makes
#                      a hard disk a boot disk)
# In PATH: wmake wcc wasm (Open Watcom v2), jwasm, git; nasm and g++ for 86\fm11bios (not with -NoBios).
# Before: the MS-DOS 4.0 build (86\MS-DOS), 86\VZ-Misc, tools\dskimg (FM11),
# machine\fm-11\romsave (dos); 86\kkfep and 86\infozip are put on the disks when they are built.
$ErrorActionPreference = 'Stop'
$m = Split-Path $PSScriptRoot
$root = Split-Path $m
$top = (Resolve-Path "$root\..\..").Path
$fb = "$root\..\fm11bios"
if (-not $MsDos) { $MsDos = "$root\..\MS-DOS" }
if (-not $ConsBin) { $ConsBin = "$top\..\cons\bin" }

function Run {
    param([string]$Exe, [string[]]$A)
    & $Exe @A
    if ($LASTEXITCODE) { throw "$Exe $A : exit $LASTEXITCODE" }
}
function NewDir { param([string]$D) New-Item -ItemType Directory -Force $D | Out-Null }
function Put {
    param([string[]]$Files, [string]$Dir, [string]$As = '')
    foreach ($f in $Files) {
        if (-not (Test-Path $f -PathType Leaf)) { throw "no file $f" }
        $n = $As
        if (-not $n) { $n = (Split-Path $f -Leaf).ToUpper() }
        Copy-Item $f (Join-Path $Dir $n) -Force
    }
}
function Drop {
    param([string]$Dir, [string[]]$Names)
    foreach ($n in $Names) {
        $p = Join-Path $Dir $n
        if (Test-Path $p) { Remove-Item $p -Force -Confirm:$false }
    }
}
function Join2 {
    param([string[]]$Files, [string]$Out)
    $b = New-Object IO.MemoryStream
    foreach ($f in $Files) { $x = [IO.File]::ReadAllBytes($f); $b.Write($x, 0, $x.Length) }
    [IO.File]::WriteAllBytes($Out, $b.ToArray())
}
function Sjis {
    param([string]$From, [string]$To)
    $t = [IO.File]::ReadAllText($From, [Text.Encoding]::UTF8) -replace "`r?`n", "`r`n"
    [IO.File]::WriteAllText($To, $t, [Text.Encoding]::GetEncoding(932))
}
# License OUT PARTS: one text (Shift-JIS) with the list "NAME: LICENSE" and then every license text;
# a part = NAME, LICENSE, FILE [, 'sjis' | 'html']
function License {
    param([string]$Out, [object[]]$Parts)
    $sj = [Text.Encoding]::GetEncoding(932)
    $bar = '-' * 72
    $t = @('The software on this disk and its licenses', '')
    foreach ($p in $Parts) { $t += "  $($p[0]): $($p[1])" }
    foreach ($p in $Parts) {
        $e = [Text.Encoding]::UTF8
        if ($p.Count -gt 3 -and $p[3] -eq 'sjis') { $e = $sj }
        $b = [IO.File]::ReadAllText($p[2], $e)
        if ($p.Count -gt 3 -and $p[3] -eq 'html') {
            $b = [Net.WebUtility]::HtmlDecode(($b -replace '(?s)<head>.*?</head>', '' -replace '<[^>]+>', ''))
            $b = $b -replace '[ \t]+(\r?\n)', '$1' -replace '(\r?\n){3,}', "`r`n`r`n"
        }
        $t += @('', $bar, "$($p[0]): $($p[1])", $bar) + ($b.Trim() -split "`r?`n")
    }
    [IO.File]::WriteAllText($Out, (($t -join "`r`n") + "`r`n"), $sj)
}
function Sorted {
    param([string]$Dir)
    $l = [Collections.Generic.List[string]]::new()
    foreach ($f in (Get-ChildItem $Dir -File)) { $l.Add("$Dir/$($f.Name)") }
    $l.Sort([StringComparer]::Ordinal)
    $l.ToArray()
}

if ($Hd) { $NoKernel = $true }
if (-not $NoBios) { & "$fb\bld\build.ps1" | Out-Null }
Set-Location $root
if (-not $NoKernel) {
    $rev = (& git rev-parse --short HEAD)
    cmd.exe /c 'wmake -h clean >nul 2>&1'
    cmd.exe /c "wmake -h COMPRESSED=0 VERSION=$(Get-Date -Format yyyyMMdd) GIT_REV=$rev >nul"
    if ($LASTEXITCODE) { throw 'wmake failed' }
}
Set-Location $m
$mk = "$fb\cmds\mkfm11dos.exe"
foreach ($f in $mk, "$root\bin\kernel.sys", "$root\bin\command.com", "$root\bin\country.sys") {
    if (-not (Test-Path $f)) { throw "no $f" }
}
$si = "$MsDos\v4.0-FM11\src\image"
# HdFmt OUT: FMHDFMT.COM, the program of 86\fm11bios and the first sectors of a hard disk that boots
$hb = @('--stage0', "$fb\bin\unified\fmboothd.bin", '--msboot', "$fb\bin\boot\edrboot.bin", '--shim', "$fb\bin\unified\fmbios.bin")
function HdFmt { param([string]$Out) Run $mk (@('hdfmt', $Out, '--prog', "$fb\bin\dos\FMHDFMT.STB") + $hb) }
if ($Hd) {
    $i = 'bin\image'
    if (-not (Test-Path "$i\ed11xtdv\IO.SYS")) { throw "no $i\ed11xtdv (run build.ps1 without -Hd first)" }
    if (Test-Path "$i\ed11hdbt") { Remove-Item "$i\ed11hdbt" -Recurse -Force -Confirm:$false }
    Copy-Item "$i\ed11xtdv" "$i\ed11hdbt" -Recurse
    HdFmt 'build/FMHDFMT.COM'
    Put @('build\FMHDFMT.COM') "$i\ed11hdbt"
    Run $mk @('build', 'build/ed11hdbt.img', '--sector1024', '--stage0', "$fb\bin\unified\fmboot.bin", '--msboot', "$fb\bin\boot\edrboot.bin",
              '--shim', "$fb\bin\unified\fmbios.bin", '--tree', 'bin/image/ed11hdbt')
    Run $mk @('d77', 'build/ed11hdbt.img', 'diskimage/ed11hdbt.d77')
    'edrdos: done'
    exit 0
}
$kk = "$root\..\kkfep\bin"
$iz = "$root\..\infozip\bin"
$haveKk = Test-Path "$kk\KKFEP.COM"
$haveIz = Test-Path "$iz\UNZIP.EXE"
$lowUse = 'APPEND.EXE COMP.COM DISKCOMP.COM EXE2BIN.EXE JOIN.EXE NLSFUNC.EXE PRINT.COM RECOVER.COM REPLACE.EXE RESTORE.COM SHARE.EXE SUBST.EXE FC.EXE MODE.COM VZ\VZUS.COM VZ\VZUS.DEF'.Split(' ')
foreach ($d in 'build', 'bin\image') { if (Test-Path $d) { Remove-Item $d -Recurse -Force -Confirm:$false } }
NewDir diskimage
Remove-Item diskimage\*.img, diskimage\*.d77 -Force -Confirm:$false -ErrorAction SilentlyContinue
$i = 'bin\image'
NewDir build
foreach ($d in 'base', 'tool', 'vz', 'host', 'hostdos', 'hostcmds', 'hostvz') { NewDir "$i\$d" }

# base: the EDR-DOS files, the MS-DOS 4.0 commands, FM11MODE FMNLS, CONFIG.SYS (the configurations as comments), README, licenses
$f = "$i\base"
Put @("$root\bin\kernel.sys") $f 'IO.SYS'
[IO.File]::WriteAllBytes("$m\$f\MSDOS.SYS", [Text.Encoding]::ASCII.GetBytes("EDR-DOS placeholder`r`n"))
Put @("$root\bin\command.com", "$root\bin\country.sys", "$root\license.htm", "$MsDos\LICENSE",
      "$fb\bin\dos\FM11MODE.COM", "$fb\bin\dos\FMNLS.SYS",
      'src\image\base\CONFIG.SYS', 'src\image\base\README.TXT') $f
$s = "$MsDos\v4.0\src\CMD"
foreach ($d in 'APPEND ASSIGN ATTRIB CHKDSK COMP DEBUG DISKCOMP EXE2BIN FC FIND JOIN LABEL MEM MODE MORE NLSFUNC PRINT RECOVER REPLACE RESTORE SHARE SORT SUBST TREE XCOPY'.Split(' ')) {
    if (Test-Path "$s\$d\$d.COM") { Put @("$s\$d\$d.COM") $f } else { Put @("$s\$d\$d.EXE") $f }
}

# VZ Editor (VZ\ on 2HD, the second disk on 2D)
$v = "$root\..\VZEditor"
$vm = "$root\..\VZ-Misc"
$z = "$i\vz"
foreach ($n in 'VZUS.COM', 'VZIBMAX.COM', 'VZIBMJ.COM', 'VMAP.COM', 'ZCOPY.COM') { Put @("$vm\bin\$n") $z }
Put @("$v\VZ-IBM\VZIBM.DEF") $z 'VZUS.DEF'
Join2 @("$v\VZ-IBM\VZIBMJ.DEF", "$vm\src\AXFM.DEF") "$m\$z\VZIBMAX.DEF"
Join2 @("$v\VZ-IBM\VZIBMJ.DEF", "$vm\src\AXFM.DEF") "$m\$z\VZIBMJ.DEF"
Put @("$v\VZ-IBM\VZFL.DEF", "$v\LICENSE") $z
Sjis "$v\README.md" "$m\$z\README.MD"

# tool: the files that xtdv / wddv add to the base: DriveWire, the hard disk tools, dskimg with FORMAT SYS, Info-ZIP and
# kkfep (when they are built)
$f = "$i\tool"
foreach ($n in 'FMDW.SYS', 'FMANSI.SYS', 'DWTIME.COM', 'FMHD.SYS') { Put @("$fb\bin\dos\$n") $f }
HdFmt 'build/FMHDFMT.COM'
Put @('build\FMHDFMT.COM') $f
foreach ($n in 'DSKIMG_R', 'DSKIMG_W', 'DSKCPY', 'DSKFMT', 'FORMAT', 'SYS') { Put @("$top\tools\dskimg\bin\FM11\$n.exe") $f }
if ($haveKk) { Put @("$kk\KKFEP.COM", "$kk\KKFEP.SYS", "$kk\KKFEP.TXT", "$kk\KKDIC.TXT") $f }
if ($haveIz) { Put @("$iz\UNZIP.EXE", "$iz\UNZIP.LIC", "$iz\ZIP.EXE", "$iz\ZIP.LIC") $f }
Put @('src\image\xtdv\README.TXT') $f

# B11 NAME: the 2HD boot disk (1024-byte sectors) of bin\image\NAME; B10: the 2D boot disk; D10: a 2D data disk
function B11 {
    param([string]$Name)
    Run $mk @('build', "build/$Name.img", '--stage0', "$fb\bin\unified\fmboot.bin", '--msboot', "$fb\bin\boot\edrboot.bin",
              '--shim', "$fb\bin\unified\fmbios.bin", '--sector1024', '--tree', "bin/image/$Name")
    Run $mk @('d77', "build/$Name.img", "diskimage/$Name.d77") | Out-Null
}
# (on the 2D boot disks but ed10dwbt there is room only for FMHDFMT without the boot code)
function B10 {
    param([string]$Name)
    $h = "bin/image/$Name/FMHDFMT.COM"
    if ($Name -ne 'ed10dwbt' -and (Test-Path $h)) { Copy-Item "$fb\bin\dos\FMHDFMT.STB" $h -Force }
    Run $mk @('build', "build/$Name.2d", '--2d', '--stage0', "$fb\bin\unified\fmboot2d.bin", '--msboot',
              "$fb\bin\boot\edrboot.bin", '--shim', "$fb\bin\unified\fmbios.bin", '--tree', "bin/image/$Name")
    Run $mk @('d77', "build/$Name.2d", "diskimage/$Name.d77") | Out-Null
}
function D10 {
    param([string]$Name)
    Run $mk (@('blank2d', "build/$Name.2d") + (Sorted "bin/image/$Name"))
    Run $mk @('d77', "build/$Name.2d", "diskimage/$Name.d77") | Out-Null
}

Copy-Item "$i\base" "$i\ed11base" -Recurse
B11 ed11base

# ed11xtdv / ed11wddv: base + tool + VZ\ + the 96KB dictionary
foreach ($p in @(@('ed11xtdv', 'xtdv'), @('ed11wddv', 'wddv'))) {
    $f = "$i\$($p[0])"
    Copy-Item "$i\base" $f -Recurse
    Copy-Item "$i\tool\*" $f -Force
    Put @("$si\xtdv\AUTOEXEC.BAT", "src\image\$($p[1])\CONFIG.SYS") $f
    NewDir "$f\VZ"
    Copy-Item "$i\vz\*" "$f\VZ"
    if ($haveKk) { Put @("$kk\KKD96.DIC") $f 'KKDIC.DIC' }
    if ($haveIz) { Drop $f $lowUse }
    B11 $p[0]
}

# 2D: ed10xtdv / ed10wddv (the DOS, DriveWire, DSKIMG_R / DSKIMG_W, KKFEP) + ed10dsk2 (B:: VZ and the 64KB dictionary)
# + ed10dsk3 (FORMAT SYS DSKCPY DSKFMT UNZIP)
if ($All2d) {
    foreach ($p in @(@('ed10xtdv', 'ed11xtdv'), @('ed10wddv', 'ed11wddv'))) {
        $f = "$i\$($p[0])"
        NewDir $f
        foreach ($n in 'IO.SYS MSDOS.SYS COMMAND.COM COUNTRY.SYS CONFIG.SYS README.TXT LICENSE LICENSE.HTM FM11MODE.COM FMNLS.SYS FMDW.SYS FMANSI.SYS DWTIME.COM FMHD.SYS FMHDFMT.COM DSKIMG_R.EXE DSKIMG_W.EXE KKFEP.COM KKFEP.TXT'.Split(' ')) {
            if (Test-Path "$i\$($p[1])\$n") { Put @("$i\$($p[1])\$n") $f }
        }
        Put @("$si\xtdv2d\AUTOEXEC.BAT") $f
        B10 $p[0]
    }
    $f = "$i\ed10dsk2"
    NewDir $f
    Copy-Item "$i\vz\*" $f
    if ($haveKk) { Put @("$kk\KKDIC.TXT") $f; Put @("$kk\KKD64.DIC") $f 'KKDIC.DIC' }
    D10 ed10dsk2
    $f = "$i\ed10dsk3"
    NewDir $f
    Put @("$i\tool\FORMAT.EXE", "$i\tool\SYS.EXE", "$i\tool\DSKCPY.EXE", "$i\tool\DSKFMT.EXE") $f
    if ($haveIz) { Put @("$iz\UNZIP.EXE", "$iz\UNZIP.LIC") $f }
    D10 ed10dsk3
}

# ed10base + ed10bas2: the base on 2D, the boot disk with the files below, the rest on the second disk
Copy-Item "$i\base" "$i\ed10bas2" -Recurse
NewDir "$i\ed10base"
foreach ($n in 'IO.SYS MSDOS.SYS COMMAND.COM COUNTRY.SYS CONFIG.SYS README.TXT LICENSE LICENSE.HTM FM11MODE.COM FMNLS.SYS ASSIGN.COM CHKDSK.COM DEBUG.COM FIND.EXE LABEL.COM MEM.EXE MODE.COM MORE.COM SORT.EXE TREE.COM'.Split(' ')) {
    Move-Item "$i\ed10bas2\$n" "$i\ed10base\$n"
}
B10 ed10base
D10 ed10bas2

# dwbt: the boot disk for the DriveWire disk C: (REM FM11=... FD2); ed11_hdd.img has the rest
$f = "$i\ed10dwbt"
NewDir $f
Put (@('IO.SYS', 'MSDOS.SYS', 'COMMAND.COM', 'COUNTRY.SYS', 'LICENSE', 'LICENSE.HTM', 'FM11MODE.COM', 'FMNLS.SYS' |
       ForEach-Object { "$i\base\$_" }) +
     @("$i\tool\FMHD.SYS", "$i\tool\FMHDFMT.COM", "$i\tool\FMDW.SYS", "$i\tool\DWTIME.COM", "$si\dwbt\AUTOEXEC.BAT", 'src\image\dwbt\CONFIG.SYS', 'src\image\dwbt\README.TXT')) $f
Copy-Item $f "$i\ed11dwbt" -Recurse
B11 ed11dwbt
B10 ed10dwbt

# ed11_hdd.img: a hard disk (M2242B, volumes of 30MB and 10MB) that boots, also the DriveWire disk of the others
# the root: the DOS, CONFIG.SYS AUTOEXEC.BAT README.TXT, LICENSE.TXT; DOS\: COMMAND.COM, COUNTRY.SYS, the MS-DOS 4.0 commands;
# CMDS\: the added commands, their notes (Shift-JIS); VZ\
$f = "$i\host"
Put @("$i\base\IO.SYS", "$i\base\MSDOS.SYS", "$i\base\COMMAND.COM", 'src\image\hd\CONFIG.SYS', "$si\hd\AUTOEXEC.BAT", 'src\image\hd\README.TXT') $f
$lic = @(@('Enhanced DR-DOS (COMMAND.COM, COUNTRY.SYS)', 'license.htm of EDR-DOS', "$root\license.htm", 'html'),
         @('the MS-DOS 4.0 commands (DOS\)', 'MIT License', "$MsDos\LICENSE"),
         @('FM11MODE FMNLS FMDW DWTIME FMHD FMHDFMT FMC (86/fm11bios)', 'zlib License', "$fb\LICENSE"),
         @('FORMAT SYS DSKIMG_R DSKIMG_W DSKCPY DSKFMT (tools/dskimg)', 'zlib License', "$top\tools\LICENSE"))
if ($haveKk) {
    $lic += , @('KKFEP', 'zlib License', "$kk\KKFEP.TXT")
    $lic += , @('KKDIC.DIC (the dictionary of KKFEP)', 'the notice of Pubdic+', "$kk\KKDIC.TXT", 'sjis')
}
if ($haveIz) {
    $lic += , @('UnZip 6.0 (UNZIP.EXE)', 'Info-ZIP license', "$iz\UNZIP.LIC")
    $lic += , @('Zip 3.0 (ZIP.EXE)', 'Info-ZIP license', "$iz\ZIP.LIC")
}
$lic += , @('VZ Editor (VZ\)', 'BSD 3-Clause License', "$v\LICENSE")
if (Test-Path "$ConsBin\watcom-pcat-dos16-s\mines.exe") {
    $lic += , @('the samples of cons (P_*.EXE V_*.EXE)', 'Boost Software License 1.0', "$top\tools\drivewire-svr\LICENSE_1_0.txt")
}
License "$m\$f\LICENSE.TXT" $lic
$f = "$i\hostdos"
Copy-Item "$i\base\*" $f
Drop $f @('IO.SYS', 'MSDOS.SYS', 'CONFIG.SYS', 'README.TXT', 'LICENSE', 'LICENSE.HTM', 'FM11MODE.COM', 'FMNLS.SYS')
$f = "$i\hostcmds"
Put (@("$i\base\FM11MODE.COM", "$i\base\FMNLS.SYS", "$i\tool\FMHD.SYS", "$i\tool\FMHDFMT.COM", "$i\tool\FMDW.SYS", "$i\tool\FMANSI.SYS", "$i\tool\DWTIME.COM") +
     @(Get-ChildItem "$i\tool\*.EXE" | ForEach-Object FullName)) $f
if ($haveKk) { Put @("$kk\KKFEP.COM", "$kk\KKFEP.SYS", "$kk\KKFEP.TXT", "$kk\KKDIC.TXT") $f }
if ($haveIz) { Put @("$iz\UNZIP.LIC", "$iz\ZIP.LIC") $f }
$docs = @(@('FM11BIOS', "$fb\doc\usage.md"), @('DSKIMG', "$top\tools\dskimg\README.md"),
          @('ROMSAVE', "$top\machine\fm-11\romsave\README.md"))
if ($haveKk) { $docs += , @('KKFEP', "$root\..\kkfep\README.md") }
if ($haveIz) { $docs += , @('INFOZIP', "$root\..\infozip\README.md") }
foreach ($d in $docs) { Sjis $d[1] "$m\$f\$($d[0]).MD" }
Put @("$fb\bin\test\FMC.COM") $f
foreach ($n in 'SAVESUB.COM', 'SAVEBIOS.COM', 'RS232T.COM') { Put @("$top\machine\fm-11\romsave\bin\dos\$n") $f }
foreach ($p in @(@('mines', 'MINES'), @('klondike', 'KLONDI'))) {
    foreach ($w in @(@('pcat', 'P'), @('dosv', 'V'))) {
        $c = "$ConsBin\watcom-$($w[0])-dos16-s\$($p[0]).exe"
        if (Test-Path $c) { Put @($c) $f "$($w[1])_$($p[1]).EXE" }
    }
}
foreach ($n in 'KKDIC.DIC', 'KKD96.DIC') { if (Test-Path "$kk\$n") { Put @("$kk\$n") $f } }
Sjis "$si\msdos\MEMO.TXT" "$m\$i\hostvz\MEMO.TXT"
Copy-Item "$i\host" "$i\ed11_hdd" -Recurse
Copy-Item "$i\hostdos" "$i\ed11_hdd\DOS" -Recurse
Copy-Item "$i\hostcmds" "$i\ed11_hdd\CMDS" -Recurse
Copy-Item "$i\vz" "$i\ed11_hdd\VZ" -Recurse
Copy-Item "$i\hostvz\*" "$i\ed11_hdd\VZ"
Run $mk (@('build', 'diskimage/ed11_hdd.img', '--hd=M2242B,30') + $hb + @('--tree', 'bin/image/ed11_hdd'))

Get-ChildItem diskimage\*.d77, diskimage\*.img | ForEach-Object { '{0,9} {1}' -f $_.Length, $_.Name }
'edrdos: done'
