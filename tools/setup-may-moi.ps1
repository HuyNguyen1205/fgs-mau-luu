# Cài tự đồng bộ trên một máy (chạy lại an toàn, kể cả sau khi chuyển thư mục dự án).
#   powershell -ExecutionPolicy Bypass -File <thư mục dự án>\tools\setup-may-moi.ps1
# Yêu cầu: đã cài Git for Windows và đã clone repo (xem HANDOFF.md).
$ErrorActionPreference = 'Stop'
$Script = Join-Path $PSScriptRoot 'autosync.ps1'
$Repo   = Split-Path -Parent $PSScriptRoot
if (-not (Test-Path (Join-Path $Repo '.git'))) { throw "Không thấy .git trong $Repo – hãy git clone repo trước." }

# 1. Dừng bản autosync đang chạy (nếu có), kể cả bản ở thư mục cũ
Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" |
  Where-Object { $_.CommandLine -match 'autosync\.ps1' } |
  ForEach-Object { Stop-Process -Id $_.ProcessId -Force; Write-Host "Đã dừng autosync cũ (PID $($_.ProcessId))" }

# 2. Lối tắt trong Startup → tự chạy mỗi khi đăng nhập Windows
$ps  = Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe'
$arg = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$Script`""
$lnk = Join-Path ([Environment]::GetFolderPath('Startup')) 'fgs-mau-luu autosync.lnk'
$s = (New-Object -ComObject WScript.Shell).CreateShortcut($lnk)
$s.TargetPath = $ps; $s.Arguments = $arg; $s.WorkingDirectory = $PSScriptRoot; $s.WindowStyle = 7
$s.Description = 'Tu dong dong bo fgs-mau-luu voi GitHub'; $s.Save()
Write-Host "Đã tạo lối tắt khởi động: $lnk"

# 3. Chạy ngay
Start-Process -FilePath $ps -ArgumentList '-NoProfile','-ExecutionPolicy','Bypass','-WindowStyle','Hidden','-File',"`"$Script`"" -WindowStyle Hidden
Write-Host "Autosync đang chạy cho $Repo"
Write-Host "Log: $(Join-Path $env:LOCALAPPDATA 'fgs-mau-luu-autosync\autosync.log')"
