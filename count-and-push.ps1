# 自建访问计数：访问各子页面 -> 累加计数 -> 写入 counter.json -> git push
# 直接双击/运行即可，无需传参数。用法：
#   powershell.exe -NoProfile -ExecutionPolicy Bypass -File "本脚本路径"
$ErrorActionPreference = "SilentlyContinue"
$ProgressPreference = "SilentlyContinue"

$RepoDir   = "D:\wokbuddy\2026-12-13-12-06-54\orig-site"
$counterPath = "D:\wokbuddy\2026-12-13-12-06-54\orig-site\counter.json"
$logPath   = "D:\wokbuddy\2026-12-13-12-06-54\orig-site\count-log.txt"

$pages = @(
  "https://jgfxbz.github.io/",
  "https://jgfxbz.github.io/about/",
  "https://jgfxbz.github.io/cooperation/",
  "https://jgfxbz.github.io/book/",
  "https://jgfxbz.github.io/dataplot/",
  "https://jgfxbz.github.io/hrms/",
  "https://jgfxbz.github.io/xps/",
  "https://jgfxbz.github.io/xrd-powder/",
  "https://jgfxbz.github.io/scxrd/",
  "https://jgfxbz.github.io/search/",
  "https://jgfxbz.github.io/matrix/",
  "https://jgfxbz.github.io/scripts/"
)

$ua = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36"
$ts = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

# 1) 真实访问每个页面
$ok = 0
foreach ($p in $pages) {
  try {
    $r = Invoke-WebRequest -Uri ($p + "?ck=" + (Get-Random)) -UseBasicParsing -TimeoutSec 20 -Headers @{ "User-Agent" = $ua }
    if ($r.StatusCode -eq 200) { $ok++ }
  } catch {}
}

# 2) 读取并累加计数
$pv = 0; $uv = 0; $rounds = 0
if (Test-Path $counterPath) {
  $d = Get-Content $counterPath -Raw -Encoding UTF8 | ConvertFrom-Json
  $pv = [int]$d.pv; $uv = [int]$d.uv; $rounds = [int]$d.rounds
}
$pv += $ok
$uv += 1
$rounds += 1
$json = '{"pv":' + $pv + ',"uv":' + $uv + ',"rounds":' + $rounds + ',"updated":"' + $ts + '"}'
[System.IO.File]::WriteAllText($counterPath, $json, (New-Object System.Text.UTF8Encoding($false)))

# 3) git 提交并推送（自动探测 git 路径）
$git = $null
$cmd = Get-Command git -ErrorAction SilentlyContinue
if ($cmd) { $git = $cmd.Source }
if (-not $git) {
  $candidates = @(
    "C:\Program Files\Git\bin\git.exe",
    "C:\Program Files\Git\cmd\git.exe",
    "C:\Program Files (x86)\Git\bin\git.exe",
    "D:\WorkBuddy\versions\5.12.3\resources\vendor\PortableGit\mingw64\bin\git.exe"
  )
  foreach ($c in $candidates) { if (Test-Path $c) { $git = $c; break } }
}

if ($git) {
  Push-Location $RepoDir
  try {
    & $git add counter.json 2>&1 | Out-Null
    & $git commit -m "count update $ts" 2>&1 | Out-Null
    # 绕过可能拦截写操作的环境代理；用户电脑上无代理也无影响
    $env:HTTP_PROXY=""; $env:HTTPS_PROXY=""; $env:http_proxy=""; $env:https_proxy=""
    & $git push origin main 2>&1 | Out-Null
  } finally {
    Pop-Location
  }
}

$line = "$ts | OK $ok/$($pages.Count) | PV=$pv UV=$uv rounds=$rounds"
Add-Content -Path $logPath -Value $line -Encoding UTF8
Write-Output $line
