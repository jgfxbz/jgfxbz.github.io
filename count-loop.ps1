# 循环巡检：每轮间隔随机 8~12 分钟（480~720秒），避免卡死整点
# 停止方式：关闭本窗口，或按 Ctrl+C
param(
  [string]$RepoDir = "D:\wokbuddy\2026-12-13-12-06-54\orig-site"
)
$script = Join-Path $RepoDir "count-and-push.ps1"

while ($true) {
  try {
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $script -RepoDir $RepoDir
  } catch {
    Write-Output ("出错: " + $_.Exception.Message)
  }
  # 随机等待 8~12 分钟 = 480~720 秒
  $delay = Get-Random -Minimum 480 -Maximum 721
  $mins = [math]::Round($delay / 60, 1)
  Write-Output ("下次巡检在 $mins 分钟后（随机间隔 8~12 分钟）")
  Start-Sleep -Seconds $delay
}
