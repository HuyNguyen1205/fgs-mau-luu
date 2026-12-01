# Tự động đồng bộ thư mục dự án với GitHub, hai chiều:
#  - File trên máy thay đổi → chờ 10 s không sửa thêm → commit + push (Cloudflare Pages tự deploy).
#  - Mỗi 60 s kéo thay đổi từ GitHub về (từ máy khác) → máy nào cũng có bản mới nhất.
# Thư mục repo = thư mục cha của thư mục tools chứa file này, nên chuyển thư mục không cần sửa script.
# Log: %LOCALAPPDATA%\fgs-mau-luu-autosync\autosync.log
$ErrorActionPreference = 'Continue'
$Repo   = Split-Path -Parent $PSScriptRoot
$Git    = Join-Path $env:LOCALAPPDATA 'Programs\Git\cmd\git.exe'
if (-not (Test-Path $Git)) { $Git = (Get-Command git.exe -ErrorAction SilentlyContinue).Source }
if (-not (Test-Path $Git)) { $Git = 'C:\Program Files\Git\cmd\git.exe' }
$LogDir = Join-Path $env:LOCALAPPDATA 'fgs-mau-luu-autosync'
New-Item -ItemType Directory -Force $LogDir | Out-Null
$Log    = Join-Path $LogDir 'autosync.log'
$Quiet  = 10   # giây không có thay đổi mới thì mới commit
$Every  = 5    # giây giữa hai lần kiểm tra
$PullEvery = 60

# Chỉ cho chạy 1 bản trên mỗi máy
$mutex = New-Object System.Threading.Mutex($false, 'Global\fgs-mau-luu-autosync')
if (-not $mutex.WaitOne(0)) { exit }

function Write-Log($m) {
  "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')  $m" | Out-File -FilePath $Log -Append -Encoding utf8
  if ((Get-Item $Log -ErrorAction SilentlyContinue).Length -gt 1MB) { Move-Item $Log "$Log.old" -Force }
}
function Invoke-Git { & $Git -C $Repo @args 2>&1 | ForEach-Object { "$_" } }
function Sync-Pull {
  Invoke-Git fetch -q origin main | Out-Null
  $behind = (Invoke-Git rev-list --count 'HEAD..@{u}') | Select-Object -First 1
  if ($behind -match '^\d+$' -and [int]$behind -gt 0) {
    $out = Invoke-Git pull --rebase --autostash -q origin main
    if ($LASTEXITCODE -eq 0) { Write-Log "pull OK ($behind commit từ máy khác)" }
    else { Invoke-Git rebase --abort | Out-Null; Write-Log "pull LỖI (xung đột?): $out" }
  }
}

Write-Log "autosync bắt đầu – repo $Repo – máy $env:COMPUTERNAME"
$lastSig = ''; $since = $null; $failCount = 0; $lastPull = [datetime]::MinValue
while ($true) {
  try {
    $sig = (Invoke-Git status --porcelain) -join "`n"
    if ($sig) {
      # chữ ký = danh sách file + thời điểm sửa mới nhất, để biết người dùng còn đang lưu hay không
      $stamp = (Get-ChildItem $Repo -Recurse -File -Force | Where-Object { $_.FullName -notmatch '\\\.git\\' } |
                Measure-Object -Property LastWriteTimeUtc -Maximum).Maximum
      $sig = "$sig|$stamp"
      if ($sig -ne $lastSig) { $lastSig = $sig; $since = Get-Date }
      elseif (((Get-Date) - $since).TotalSeconds -ge $Quiet) {
        $files = (Invoke-Git status --porcelain) -replace '^...','' -join ', '
        Invoke-Git add -A | Out-Null
        $out = Invoke-Git commit -q -m "Tự động cập nhật ($env:COMPUTERNAME): $files"
        Write-Log "commit: $files $out"
        $lastSig = ''
      }
    } elseif (((Get-Date) - $lastPull).TotalSeconds -ge $PullEvery) {
      Sync-Pull; $lastPull = Get-Date
    }
    # đẩy các commit chưa lên GitHub
    $ahead = (Invoke-Git rev-list --count '@{u}..HEAD') | Select-Object -First 1
    if ($ahead -match '^\d+$' -and [int]$ahead -gt 0) {
      $pull = Invoke-Git pull --rebase --autostash -q origin main
      if ($LASTEXITCODE -ne 0) { Invoke-Git rebase --abort | Out-Null }
      $push = Invoke-Git push -q origin main
      if ($LASTEXITCODE -eq 0) { Write-Log "push OK ($ahead commit)"; $failCount = 0; $lastPull = Get-Date }
      else { $failCount++; Write-Log "push LỖI: $pull $push"; Start-Sleep -Seconds ([Math]::Min(300, 15 * $failCount)) }
    }
  } catch { Write-Log "lỗi: $_" }
  Start-Sleep -Seconds $Every
}
