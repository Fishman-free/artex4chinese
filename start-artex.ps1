# ARTEX desktop launcher (PowerShell; no cmd codepage pitfalls)
$root = "C:\Users\21560\Desktop\ARTEX-original"
Set-Location $root
$log = Join-Path $root "launcher.log"
"$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') run" | Set-Content $log -Encoding UTF8

Write-Host "[1/3] 检查 Docker..." -ForegroundColor Cyan
docker info 2>$null | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host "正在启动 Docker Desktop，请稍候..."
    "step1: starting Docker Desktop" | Add-Content $log
    Start-Process "C:\Program Files\Docker\Docker\Docker Desktop.exe"
    for ($i = 0; $i -lt 120; $i += 3) {
        Start-Sleep 3
        docker info 2>$null | Out-Null
        if ($LASTEXITCODE -eq 0) { break }
    }
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[错误] Docker Desktop 超过 2 分钟仍未就绪，请手动打开后重试。" -ForegroundColor Red
        "FATAL: docker desktop timeout" | Add-Content $log
        Read-Host "按回车键退出"
        exit 1
    }
}
"step1: docker ok" | Add-Content $log

Write-Host "[2/3] 启动 ARTEX 服务..." -ForegroundColor Cyan
"step2: compose up" | Add-Content $log
& docker compose -f docker-compose.yml -f docker-compose.desktop.yml up -d 2>&1 | Add-Content $log
if ($LASTEXITCODE -ne 0) {
    Write-Host "[错误] 服务启动失败，请查看 launcher.log。" -ForegroundColor Red
    "FATAL: compose up failed" | Add-Content $log
    Read-Host "按回车键退出"
    exit 1
}

Write-Host "[3/3] 打开 ARTEX 窗口..." -ForegroundColor Cyan
"step3: waiting for service" | Add-Content $log
# TCP probe, not Invoke-WebRequest: IWR honors the system proxy (Clash) and
# can hang on localhost; a raw TcpClient connect is proxy-free and instant.
for ($i = 0; $i -lt 30; $i += 2) {
    $tcp = New-Object System.Net.Sockets.TcpClient
    try {
        $tcp.Connect("127.0.0.1", 8877)
        $tcp.Close()
        break
    } catch {
        $tcp.Dispose()
        Start-Sleep 2
    }
}
$edge = "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
if (-not (Test-Path $edge)) { $edge = "C:\Program Files\Microsoft\Edge\Application\msedge.exe" }
Start-Process $edge -ArgumentList "--app=http://localhost:8877 --new-window --window-size=1440,900"
"step4: edge launched, done" | Add-Content $log
Write-Host "已打开 ARTEX 桌面窗口。" -ForegroundColor Green
Start-Sleep 2
exit 0
