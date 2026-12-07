# Fix the ARTEX shortcut chain:
#   1. diagnose the broken shortcut
#   2. clear MotW (SmartScreen) marks on launcher files
#   3. rebuild the shortcut targeting system cmd.exe (immune to "app can't run"
#      and to broken .bat file associations; ASCII-only target paths)
$desk = [Environment]::GetFolderPath("Desktop")
$ws = New-Object -ComObject WScript.Shell
$root = "C:\Users\21560\Desktop\ARTEX-original"

Write-Output "=== diagnose ==="
Write-Output "OS arch         : $env:PROCESSOR_ARCHITECTURE"
$batAssoc = (cmd /c "assoc .bat" 2>$null)
$batFtype = (cmd /c "ftype batfile" 2>$null)
Write-Output ".bat assoc      : $batAssoc"
Write-Output ".bat ftype      : $batFtype"

$old = "$desk\ARTEX.lnk"
if (Test-Path $old) {
    $l = $ws.CreateShortcut($old)
    Write-Output "OLD Target      : $($l.TargetPath)"
    Write-Output "OLD Args        : $($l.Arguments)"
    Write-Output "OLD WorkDir     : $($l.WorkingDirectory)"
    Remove-Item $old -Force
    Write-Output "OLD shortcut removed."
}

Write-Output "=== unblock (MotW) ==="
Get-ChildItem "$root\*.bat","$root\*.ico","$root\*.ps1" -ErrorAction SilentlyContinue | ForEach-Object {
    Unblock-File $_.FullName -ErrorAction SilentlyContinue
    Write-Output "unblocked: $($_.Name)"
}

Write-Output "=== rebuild ==="
$new = $ws.CreateShortcut("$desk\ARTEX.lnk")
$new.TargetPath = "C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe"
$new.Arguments = '-NoProfile -ExecutionPolicy Bypass -File "' + $root + '\start-artex.ps1"'
$new.WorkingDirectory = $root
$new.IconLocation = "$root\artex-icon.ico,0"
$new.Description = "ARTEX desktop launcher"
$new.WindowStyle = 1
$new.Save()

$chk = $ws.CreateShortcut("$desk\ARTEX.lnk")
Write-Output "NEW Target      : $($chk.TargetPath)"
Write-Output "NEW Args        : $($chk.Arguments)"
Write-Output "NEW WorkDir     : $($chk.WorkingDirectory)"
Write-Output "NEW Icon        : $($chk.IconLocation)"
Write-Output "cmd.exe exists  : $(Test-Path $chk.TargetPath)"
Write-Output "ps1 exists      : $(Test-Path ($root + '\start-artex.ps1'))"
