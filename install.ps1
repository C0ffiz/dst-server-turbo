# DST Server Turbo for Windows: puts one file, dbghelp.dll, in the bin64 folder of Don't Starve Together, and takes it out.
#   iwr -useb https://raw.githubusercontent.com/C0ffiz/dst-server-turbo/main/install.ps1 | iex
# Where it is already installed, it asks whether to update or to uninstall (with -Quiet, it updates).
# If there was another dbghelp.dll there, it is kept as dbghelp.dll.before-turbo and comes back when uninstalling.
# The file is the official StarveJIT, downloaded from its author's page. The program that sends crash reports stays out.
#   install.ps1 [-Folder "C:\...\Don't Starve Together"] [-Uninstall] [-Quiet] [-Language pt]
#               [-From https://github.com/f1sherb0y/StarveJIT/releases/download/v1.3.0]   another version of the engine
# Exit code: 0 done, 1 the person gave up or there is nothing to do, 2 error.
param([string]$Folder = '', [switch]$Uninstall, [switch]$Quiet, [string]$Language = '',
    [string]$From = 'https://github.com/f1sherb0y/StarveJIT/releases/latest/download')
# Everything runs inside this block: from the terminal, nothing is left in the person's session and the window stays open.
$turbo = {
$ErrorActionPreference = 'Stop'
# From the terminal: no windows, and in English.
$terminal = -not $PSCommandPath
if ($terminal) { $Quiet = $true; $Language = 'en' }
$name = 'dbghelp.dll'; $kept = 'dbghelp.dll.before-turbo'; $mark = 'dbghelp.dll.turbo'
$exes = 'dontstarve_steam_x64.exe', 'dontstarve_dedicated_server_nullrenderer_x64.exe'
$reportsOff = "$env:LOCALAPPDATA\StarveJIT\reporting.disabled"
$tmp = Join-Path $env:TEMP "dst-server-turbo-$PID"

$texts = @{
    en = @{
        ask = "This downloads the accelerated engine (StarveJIT) from its author's page and installs it in:`n`n{0}`n`nIt is a free, open source program. It is not affiliated with Klei Entertainment and comes with no warranty: you use it at your own risk. Make a copy of your worlds first.`n`nInstall?"
        running = "Close Don't Starve Together and any server on this PC, then try again."
        notfound = "I could not find the game. Drag the folder of the game or of the server onto install_windows.bat."
        later = "Installed. But this engine (StarveJIT {1}) does not seem to know your version of the game ({0}) yet. In that case it stays off by itself and the game runs as usual. Run this installer again in a few days."
        done = "Done. In the game, the panel's Server page should show the engine as On."
        removed = "Removed. Everything is as it was before."
        nothing = "It is not installed here."
        failed = "It did not work, and the game still runs as before.`n`n{0}"
        already = "The optimizations are already installed in:`n`n{0}"
        update = "Update"
        remove = "Uninstall"
        cancel = "Cancel"
    }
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
# Already installed: answers update, remove or cancel. In the terminal, Enter alone updates.
function Choose([string]$text) {
    Write-Host $text
    if ($terminal) {
        Write-Host "`n  1  $($t.update)`n  2  $($t.remove)`n  3  $($t.cancel)`n"
        while ($true) {
            try { $r = "$(Read-Host '1, 2 or 3 (Enter = 1)')".Trim() } catch { $r = '' }
            switch ($r) { '' { return 'update' } '1' { return 'update' } '2' { return 'remove' } '3' { return 'cancel' } }
        }
    }
    Add-Type -AssemblyName System.Windows.Forms, System.Drawing
    $f = New-Object System.Windows.Forms.Form -Property @{ Text = 'DST Server Turbo'; Font = [System.Drawing.SystemFonts]::MessageBoxFont; AutoSize = $true; AutoSizeMode = 'GrowAndShrink'
        FormBorderStyle = 'FixedDialog'; MaximizeBox = $false; MinimizeBox = $false; StartPosition = 'CenterScreen'; TopMost = $true; Padding = '12, 12, 12, 8' }
    $all = New-Object System.Windows.Forms.FlowLayoutPanel -Property @{ FlowDirection = 'TopDown'; AutoSize = $true; WrapContents = $false; Dock = 'Fill' }
    $all.Controls.Add((New-Object System.Windows.Forms.Label -Property @{ Text = $text; AutoSize = $true; MaximumSize = '560, 0'; Margin = '3, 3, 3, 16'; UseMnemonic = $false }))
    $row = New-Object System.Windows.Forms.FlowLayoutPanel -Property @{ AutoSize = $true; WrapContents = $false; Anchor = 'Right' }
    $buttons = foreach ($b in @($t.update, 'Yes'), @($t.remove, 'No'), @($t.cancel, 'Cancel')) {
        New-Object System.Windows.Forms.Button -Property @{ Text = $b[0]; DialogResult = $b[1]; AutoSize = $true; MinimumSize = '100, 28'; Margin = '4, 0, 4, 0' }
    }
    $row.Controls.AddRange($buttons); $all.Controls.Add($row); $f.Controls.Add($all)
    $f.AcceptButton = $buttons[0]; $f.CancelButton = $buttons[2]
    $r = $f.ShowDialog(); $f.Dispose()
    if ($r -eq 'Yes') { return 'update' }
    if ($r -eq 'No') { return 'remove' }
    return 'cancel'
}
function Hash([string]$file) { (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash }

# Leaves the engine in $tmp and answers its version.
function Get-Engine {
    [void](New-Item -ItemType Directory -Force -Path $tmp)
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    $web = New-Object Net.WebClient
    $m = [regex]::Match($web.DownloadString("$From/SHA256SUMS.txt"), '(?m)^([0-9a-f]{64}) [ *](StarveJIT-v([0-9.]+)-win64-dst\.zip)\r?$')
    if (-not $m.Success) { throw "$From" }
    $web.DownloadFile("$From/" + $m.Groups[2].Value, "$tmp\engine.zip")
    if ((Hash "$tmp\engine.zip") -ne $m.Groups[1].Value) { throw $m.Groups[2].Value }
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $z = [IO.Compression.ZipFile]::OpenRead("$tmp\engine.zip")
    try {
        $e = @($z.Entries | Where-Object { $_.Name -eq $name })
        if ($e.Count -ne 1) { throw $m.Groups[2].Value }
        [IO.Compression.ZipFileExtensions]::ExtractToFile($e[0], "$tmp\$name", $true)
    }
    finally { $z.Dispose() }
    return $m.Groups[3].Value
}
# The engine only turns on in the executables it knows, and carries the date stamp of each one.
function Knows([string]$dll, [string]$bin64) {
    $latin = [Text.Encoding]::GetEncoding(28591)
    $engine = $latin.GetString([IO.File]::ReadAllBytes($dll))
    foreach ($e in $exes | Where-Object { Test-Path -LiteralPath "$bin64\$_" }) {
        $b = [IO.File]::ReadAllBytes("$bin64\$e")
        if (-not $engine.Contains($latin.GetString($b, [BitConverter]::ToInt32($b, 0x3c) + 8, 4))) { return $false }
    }
    return $true
}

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
    if (-not $games.Count) { [void](Tell $t.notfound 'OK' 'Warning'); return 2 }

    $installed = @($games | Where-Object { Test-Path -LiteralPath "$_\bin64\$mark" })
    $choice = ''
    if ($installed.Count -and -not $Uninstall -and ($terminal -or -not $Quiet)) {
        $choice = Choose ($t.already -f ($installed -join "`n"))
        if ($choice -eq 'cancel') { return 1 }
        if ($choice -eq 'remove') { $Uninstall = $true }
    }
    if ($Uninstall) {
        $games = $installed
        if (-not $games.Count) { [void](Tell $t.nothing); return 1 }
    }
    else {
        if ($Quiet) { Write-Host ($games -join "`n") }
        elseif (($choice -ne 'update' -or $installed.Count -ne $games.Count) -and -not (Tell ($t.ask -f ($games -join "`n")) 'YesNo' 'Question')) { return 1 }
    }
    # Only what runs from these folders matters.
    while (@(Get-Process -Name dontstarve* -ErrorAction SilentlyContinue | Where-Object { $p = $_.Path; -not $p -or ($games | Where-Object { $p.StartsWith("$_\") }) }).Count) {
        if (-not (Tell $t.running 'RetryCancel' 'Warning') -or $Quiet) { return 1 }
    }
    if (-not $Uninstall) {
        Write-Host "$From ..."
        $engine = Get-Engine
        $dll = "$tmp\$name"
        $new = @($games | Where-Object { -not (Knows $dll "$_\bin64") } | ForEach-Object { Get-Content -LiteralPath "$_\version.txt" -TotalCount 1 -ErrorAction SilentlyContinue } | Sort-Object -Unique)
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
            # Reports go back to how they were.
            if (@(Get-Content -LiteralPath "$b\$mark") -contains 'reports') {
                Remove-Item -LiteralPath $reportsOff -Force -ErrorAction SilentlyContinue
                $d = Split-Path -Parent $reportsOff
                if ((Test-Path -LiteralPath $d) -and -not (Get-ChildItem -LiteralPath $d -Force)) { Remove-Item -LiteralPath $d -Force }
            }
            Remove-Item -LiteralPath "$b\$mark" -Force
            foreach ($log in "$b\starvejit_dst.log", "$env:TEMP\starvejit_dst.log") { Remove-Item -LiteralPath $log -Force -ErrorAction SilentlyContinue }
        }
        else {
            if ((Test-Path -LiteralPath $target) -and -not $ours) { Copy-Item -LiteralPath $target -Destination "$b\$kept" -Force }
            Copy-Item -LiteralPath $dll -Destination $target -Force
            Unblock-File -LiteralPath $target -ErrorAction SilentlyContinue
            if ((Hash $target) -ne (Hash $dll)) { throw "$target" }
            # Whoever already had the author's own package keeps its reporter: this turns the reports off there too.
            $lines = @(Hash $target)
            if (-not (Test-Path -LiteralPath $reportsOff)) { [void](New-Item -ItemType File -Force -Path $reportsOff); $lines += 'reports' }
            elseif ((Test-Path -LiteralPath "$b\$mark") -and @(Get-Content -LiteralPath "$b\$mark") -contains 'reports') { $lines += 'reports' }
            Set-Content -LiteralPath "$b\$mark" -Value $lines -Encoding ASCII
        }
    }
    if ($new) { [void](Tell ($t.later -f ($new -join ', '), $engine) 'OK' 'Warning') }
    else { [void](Tell $(if ($Uninstall) { $t.removed } else { "$($t.done)`n`nStarveJIT $engine" })) }
    if ($terminal -and -not $Uninstall) {
        Write-Host "`nThis is only the engine. The mods are on the Steam Workshop:"
        Write-Host "  for your own game:  https://steamcommunity.com/sharedfiles/filedetails/?id=3867550758"
        Write-Host "  for a server:       https://steamcommunity.com/sharedfiles/filedetails/?id=3866275545"
        Write-Host "`nTo update or uninstall, run the same command again."
    }
    return 0
}
catch {
    [void](Tell ($t.failed -f $_.Exception.Message) 'OK' 'Error')
    return 2
}
finally { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue }
}
$code = @(& $turbo)[-1]
if ($PSCommandPath) { exit $code }
Remove-Variable turbo, code, Folder, Uninstall, Quiet, Language, From -ErrorAction SilentlyContinue
