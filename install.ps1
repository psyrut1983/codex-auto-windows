$ErrorActionPreference = 'Stop'
$target = Join-Path $env:LOCALAPPDATA 'CodexAuto'
$node = Join-Path $env:ProgramFiles 'nodejs\node.exe'
if (!(Test-Path -LiteralPath $node)) { throw "Install Node.js in $env:ProgramFiles\nodejs" }
$desktop = [Environment]::GetFolderPath('Desktop')
$shortcut = Join-Path $desktop 'Codex Auto.lnk'
$existing = (Test-Path -LiteralPath $target) -or (Test-Path -LiteralPath $shortcut)
if ($existing -and (Get-Process -Name ChatGPT,chatgpt-desktop -ErrorAction SilentlyContinue)) {
    throw 'Exit ChatGPT from the system tray before installing.'
}
if (!(Test-Path -LiteralPath "$env:LOCALAPPDATA\Microsoft\WindowsApps\chatgpt-desktop.exe")) {
    throw 'Enable the chatgpt-desktop.exe app execution alias before installing.'
}
if (!(Get-AppxPackage OpenAI.Codex)) { throw 'OpenAI.Codex is missing. Use Windows PowerShell under your desktop account.' }
$status = & $node "$PSScriptRoot\src\desktop.js" --check --router luna
if ($LASTEXITCODE -ne 0) { throw 'Codex preflight failed. Check the installed desktop package and CLI.' }
if (!($status | ConvertFrom-Json).compiler) { throw 'Missing 64-bit .NET Framework C# compiler.' }
$project = Join-Path $env:USERPROFILE 'Documents\Codex'
New-Item -ItemType Directory -Force -Path $project, "$target\src" | Out-Null
if ($PSScriptRoot -ne $target) {
    Copy-Item -LiteralPath "$PSScriptRoot\Auto.cmd", "$PSScriptRoot\package.json", "$PSScriptRoot\codex-auto.ico" -Destination $target
    Get-ChildItem "$PSScriptRoot\src" -File |
        Where-Object { $_.Extension -in '.js','.cs','.ps1' -and $_.Name -notlike '*.test.js' } |
        Copy-Item -Destination "$target\src"
}
& $node "$target\src\desktop.js" --prepare --project $project
if ($LASTEXITCODE -ne 0) { throw 'Launcher build failed.' }
$shell = New-Object -ComObject WScript.Shell
$link = $shell.CreateShortcut($shortcut)
$link.TargetPath = Join-Path $target 'Auto.cmd'
$link.WorkingDirectory = $target
$link.Description = 'Codex Auto - Luna, Sol, Astra'
$link.IconLocation = (Join-Path $target 'codex-auto.ico') + ',0'
$link.Save()
if ($shell.CreateShortcut($shortcut).TargetPath -ne (Join-Path $target 'Auto.cmd')) {
    throw 'Shortcut verification failed.'
}
Write-Output "Installed: $shortcut"
Write-Output 'Exit the desktop app from the tray, then launch Codex Auto.'
