param([int]$Port = 6379)
$ErrorActionPreference = 'Stop'
$runtimeRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../../../../../.task-artifacts/redis/runtime'))
$executable = Get-ChildItem -LiteralPath $runtimeRoot -Filter 'redis-server.exe' -File -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName
if (!$executable) {
    $null = New-Item -ItemType Directory -Force -Path $runtimeRoot
    $archive = Join-Path $runtimeRoot 'redis-portable.zip'
    $url = 'https://github.com/redis-windows/redis-windows/releases/download/8.10.2/Redis-8.10.2-Windows-x64-msys2.zip'
    Invoke-WebRequest -Uri $url -OutFile $archive
    if ((Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash -ne '7c8cebd50347eaa1d9e784da842ed47a4f33394637835531d6614777b950ee85') {
        throw 'Redis archive checksum does not match the published GitHub release.'
    }
    Expand-Archive -LiteralPath $archive -DestinationPath $runtimeRoot -Force
    $executable = Get-ChildItem -LiteralPath $runtimeRoot -Filter 'redis-server.exe' -File -Recurse | Select-Object -First 1 -ExpandProperty FullName
    if (!$executable) { throw 'Redis executable missing from archive.' }
}
$null = New-Item -ItemType Directory -Force -Path (Join-Path $runtimeRoot 'data')
$configuration = Join-Path $runtimeRoot 'doanweb-redis.conf'
@"
bind 127.0.0.1
protected-mode yes
port $Port
dir ./data
appendonly yes
appendfsync everysec
maxmemory 256mb
maxmemory-policy noeviction
save 900 1
"@ | Set-Content -LiteralPath $configuration -Encoding ascii
if (Get-NetTCPConnection -State Listen -LocalPort $Port -ErrorAction SilentlyContinue) {
    Write-Output "Port $Port is already in use. Existing server was left running."
    exit 0
}
$process = Start-Process -FilePath $executable -ArgumentList @('doanweb-redis.conf') -WorkingDirectory $runtimeRoot -WindowStyle Hidden -PassThru `
    -RedirectStandardOutput (Join-Path $runtimeRoot 'redis-output.log') -RedirectStandardError (Join-Path $runtimeRoot 'redis-errors.log')
$process.Id | Set-Content -LiteralPath (Join-Path $runtimeRoot 'redis-process-id.txt')
Write-Output "Started portable Redis on 127.0.0.1:$Port (PID $($process.Id))."
