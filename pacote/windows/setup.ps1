# DST Server Turbo for Windows: puts one file, dbghelp.dll, in the bin64 folder of Don't Starve Together, and takes it out.
# If there was another dbghelp.dll there, it is kept as dbghelp.dll.before-turbo and comes back when uninstalling.
#   setup.ps1 [-Folder "C:\...\Don't Starve Together"] [-Uninstall] [-Quiet] [-Language pt]
# Exit code: 0 done, 1 the person gave up or there is nothing to do, 2 error.
param([string]$Folder = '', [switch]$Uninstall, [switch]$Quiet, [string]$Language = '')
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$name = 'dbghelp.dll'; $kept = 'dbghelp.dll.before-turbo'; $mark = 'dbghelp.dll.turbo'
$exes = 'dontstarve_steam_x64.exe', 'dontstarve_dedicated_server_nullrenderer_x64.exe'

$texts = @{
#TEXTS#
}
if (-not $Language) {
    $c = (Get-UICulture).Name
    $Language = if ($c -match '^zh-(TW|HK|MO|Hant)') { 'zht' } else { $c.Substring(0, 2) }
    if ($Language -eq 'en' -or -not $texts.ContainsKey($Language)) {
        # Many people keep Windows in English and Steam in their own language.
        $s = (Get-ItemProperty 'HKCU:\Software\Valve\Steam' -ErrorAction SilentlyContinue).Language
        $l = @{ brazilian = 'pt'; portuguese = 'pt'; spanish = 'es'; latam = 'es'; french = 'fr'; german = 'de'; italian = 'it'; polish = 'pl'; russian = 'ru'; koreana = 'ko'; schinese = 'zh'; tchinese = 'zht' }
        if ($s -and $l[$s]) { $Language = $l[$s] }
    }
}
$t = if ($texts.ContainsKey($Language)) { $texts[$Language] } else { $texts['en'] }

# Answers $true to Yes or OK.
function Tell([string]$text, [string]$buttons = 'OK', [string]$icon = 'Information') {
    Write-Host $text
    if ($Quiet) { return $true }
    Add-Type -AssemblyName System.Windows.Forms
    $r = [System.Windows.Forms.MessageBox]::Show($text, 'DST Server Turbo', $buttons, $icon)
    return ($r -eq 'OK' -or $r -eq 'Yes' -or $r -eq 'Retry')
}
function Hash([string]$file) { (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash }

# The folder that has bin64, from what the person gave: the game's folder, bin64 itself or a file in it.
function Root([string]$p) {
    if (-not $p) { return $null }
    $p = $p.Trim().Trim('"').TrimEnd('\')
    foreach ($d in $p, (Split-Path -Parent $p), (Split-Path -Parent (Split-Path -Parent ($p + '\x\x')))) {
        if ($d -and ($exes | Where-Object { Test-Path -LiteralPath "$d\bin64\$_" })) { return (Get-Item -LiteralPath $d).FullName }
    }
    if ($exes | Where-Object { Test-Path -LiteralPath "$p\$_" }) { return (Get-Item -LiteralPath (Split-Path -Parent $p)).FullName }
    return $null
}
function Find-Games {
    $steam = @()
    foreach ($k in 'HKCU:\Software\Valve\Steam', 'HKLM:\SOFTWARE\WOW6432Node\Valve\Steam', 'HKLM:\SOFTWARE\Valve\Steam') {
        $v = Get-ItemProperty -Path $k -ErrorAction SilentlyContinue
        if ($v) { $steam += @($v.SteamPath, $v.InstallPath) | Where-Object { $_ } }
    }
    $libs = @($steam)
    foreach ($s in $steam) {
        $f = Join-Path $s 'steamapps\libraryfolders.vdf'
        if (Test-Path -LiteralPath $f) {
            $libs += [regex]::Matches([IO.File]::ReadAllText($f), '"path"\s+"([^"]+)"') | ForEach-Object { $_.Groups[1].Value.Replace('\\', '\') }
        }
    }
    $found = foreach ($l in $libs) {
        foreach ($g in "Don't Starve Together", "Don't Starve Together Dedicated Server") { Root (Join-Path $l "steamapps\common\$g") }
    }
    return @($found | Where-Object { $_ } | Sort-Object -Unique)
}

try {
    if ($Folder) { $games = @(Root $Folder | Where-Object { $_ }) } else { $games = @(Find-Games) }
    if (-not $games.Count) { [void](Tell $t.notfound 'OK' 'Warning'); exit 2 }

    if ($Uninstall) {
        $games = @($games | Where-Object { Test-Path -LiteralPath "$_\bin64\$mark" })
        if (-not $games.Count) { [void](Tell $t.nothing); exit 1 }
    }
    else {
        $dll = Join-Path $here $name
        $known = (Get-Content -LiteralPath (Join-Path $here 'game-versions.txt')) | Where-Object { $_ -match '^\d+$' }
        $versions = $games | ForEach-Object { (Get-Content -LiteralPath "$_\version.txt" -TotalCount 1 -ErrorAction SilentlyContinue) }
        $ok = @(for ($i = 0; $i -lt $games.Count; $i++) { if ($known -contains "$(@($versions)[$i])".Trim()) { $games[$i] } })
        if (-not $ok.Count) { [void](Tell ($t.version -f (@($versions) -join ', '), ($known -join ', ')) 'OK' 'Warning'); exit 2 }
        $games = $ok
        if (-not (Tell ($t.ask -f ($games -join "`n")) 'YesNo' 'Question')) { exit 1 }
    }

    # Only what runs from these folders matters.
    while (@(Get-Process -Name dontstarve* -ErrorAction SilentlyContinue | Where-Object { $p = $_.Path; -not $p -or ($games | Where-Object { $p.StartsWith("$_\") }) }).Count) {
        if ($Quiet -or -not (Tell $t.running 'RetryCancel' 'Warning')) { exit 1 }
    }

    foreach ($g in $games) {
        $b = "$g\bin64"; $target = "$b\$name"
        $ours = (Test-Path -LiteralPath "$b\$mark") -and (Test-Path -LiteralPath $target) -and ((Get-Content -LiteralPath "$b\$mark" -TotalCount 1) -eq (Hash $target))
        if ($Uninstall) {
            # Someone else's file, put there after ours, stays.
            if ($ours) {
                Remove-Item -LiteralPath $target -Force
                if (Test-Path -LiteralPath "$b\$kept") { Move-Item -LiteralPath "$b\$kept" -Destination $target }
            }
            Remove-Item -LiteralPath "$b\$mark" -Force
            foreach ($log in "$b\starvejit_dst.log", "$env:TEMP\starvejit_dst.log") { Remove-Item -LiteralPath $log -Force -ErrorAction SilentlyContinue }
        }
        else {
            if ((Test-Path -LiteralPath $target) -and -not $ours) { Copy-Item -LiteralPath $target -Destination "$b\$kept" -Force }
            Copy-Item -LiteralPath $dll -Destination $target -Force
            Unblock-File -LiteralPath $target -ErrorAction SilentlyContinue
            if ((Hash $target) -ne (Hash $dll)) { throw "$target" }
            Set-Content -LiteralPath "$b\$mark" -Value (Hash $target) -Encoding ASCII
        }
    }
    [void](Tell $(if ($Uninstall) { $t.removed } else { $t.done }))
    exit 0
}
catch {
    [void](Tell ($t.failed -f $_.Exception.Message) 'OK' 'Error')
    exit 2
}
