# Run C:\Users\Docker\job.ps1 in the interactive desktop session and print its log.
param([int]$Timeout = 900)
$log = "C:\Users\Docker\job.log"
Remove-Item $log -ErrorAction SilentlyContinue
$arg = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -Command `"& C:\Users\Docker\job.ps1 *> $log; Add-Content $log JOB-DONE`""
$action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument $arg -WorkingDirectory "C:\Users\Docker"
$who = New-ScheduledTaskPrincipal -UserId "Docker" -LogonType Interactive -RunLevel Highest
Register-ScheduledTask -TaskName "desktop-job" -Action $action -Principal $who -Force | Out-Null
Start-ScheduledTask -TaskName "desktop-job"
$end = (Get-Date).AddSeconds($Timeout)
while ((Get-Date) -lt $end) {
    if ((Test-Path $log) -and (Select-String -Path $log -Pattern "JOB-DONE" -Quiet)) { break }
    Start-Sleep -Seconds 3
}
Get-Content $log -Tail 60
