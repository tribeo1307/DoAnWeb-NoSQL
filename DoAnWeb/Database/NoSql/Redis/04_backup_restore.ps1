# 04_backup_restore.ps1 - Backup / restore Redis (minh chứng mục 5.6).
# Redis của đồ án bật cả AOF (appendonly yes) và RDB (save 900 1) - xem Start-LocalRedis.ps1 / docker-compose.yml.
#
#   Backup :  powershell -ExecutionPolicy Bypass -File .\04_backup_restore.ps1 -Mode Backup
#   Restore:  powershell -ExecutionPolicy Bypass -File .\04_backup_restore.ps1 -Mode Restore -RdbFile .\backup\redis-xxxx.rdb
#   Demo   :  powershell -ExecutionPolicy Bypass -File .\04_backup_restore.ps1 -Mode Demo
#             (đếm key demo -> backup -> xóa key demo -> restore -> đếm lại)
#
# Restore áp dụng cho Redis portable chạy bằng Start-LocalRedis.ps1 (thư mục .task-artifacts/redis/runtime).
# Với Docker: docker compose stop redis, chép file .rdb vào volume /data/dump.rdb, rồi làm tương tự bước 3-5.
param(
    [ValidateSet('Backup', 'Restore', 'Demo')][string]$Mode = 'Demo',
    [string]$RdbFile,
    [int]$Port = 6379,
    [string]$OutDir = (Join-Path $PSScriptRoot 'backup')
)
$ErrorActionPreference = 'Stop'
$runtimeRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../../../../../.task-artifacts/redis/runtime'))
$cli = Get-ChildItem -LiteralPath $runtimeRoot -Filter 'redis-cli.exe' -File -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName
if (!$cli) { $cli = 'redis-cli' }   # dùng redis-cli trong PATH nếu không có bản portable
function R { & $cli -p $Port @args }
function DemoKeyCount { (R --scan --pattern 'DoAnWeb:demo:*' | Measure-Object).Count }

function Backup-Redis {
    $null = New-Item -ItemType Directory -Force -Path $OutDir
    $file = Join-Path $OutDir ("redis-" + (Get-Date -Format 'yyyyMMdd-HHmmss') + '.rdb')
    Write-Host "Tổng số key (DBSIZE): $(R DBSIZE)"
    # redis-cli --rdb yêu cầu server tạo snapshot RDB và tải về máy, không làm gián đoạn server
    R --rdb $file | Out-Null
    if (!(Test-Path $file) -or (Get-Item $file).Length -eq 0) { throw 'Backup RDB thất bại' }
    Write-Host "Đã backup: $file ($((Get-Item $file).Length) bytes)" -ForegroundColor Green
    R INFO persistence | Select-String 'rdb_last_save_time|aof_enabled|aof_last_write_status'
    return $file
}

function Restore-Redis([string]$file) {
    if (!(Test-Path $file)) { throw "Không thấy file $file" }
    $config = Join-Path $runtimeRoot 'doanweb-redis.conf'
    $dataDir = Join-Path $runtimeRoot 'data'
    $server = Get-ChildItem -LiteralPath $runtimeRoot -Filter 'redis-server.exe' -File -Recurse | Select-Object -First 1 -ExpandProperty FullName
    if (!$server -or !(Test-Path $config)) { throw 'Không thấy Redis portable. Chạy Start-LocalRedis.ps1 trước.' }

    Write-Host '1) Dừng Redis (SHUTDOWN NOSAVE để không ghi đè file backup)' -ForegroundColor Cyan
    try { R SHUTDOWN NOSAVE | Out-Null } catch { }
    Start-Sleep -Seconds 2

    Write-Host '2) Thay dump.rdb và cất AOF cũ (vì khi bật AOF, Redis ưu tiên nạp AOF thay vì RDB)' -ForegroundColor Cyan
    Copy-Item -LiteralPath $file -Destination (Join-Path $dataDir 'dump.rdb') -Force
    $aofDir = Join-Path $dataDir 'appendonlydir'
    if (Test-Path $aofDir) { Move-Item -LiteralPath $aofDir -Destination ($aofDir + '.bak-' + (Get-Date -Format 'yyyyMMddHHmmss')) }

    Write-Host '3) Khởi động lại với appendonly no để nạp từ RDB' -ForegroundColor Cyan
    $p = Start-Process -FilePath $server -ArgumentList @('doanweb-redis.conf', '--appendonly', 'no') -WorkingDirectory $runtimeRoot -WindowStyle Hidden -PassThru
    $p.Id | Set-Content -LiteralPath (Join-Path $runtimeRoot 'redis-process-id.txt')
    for ($i = 0; $i -lt 30 -and (R PING) -ne 'PONG'; $i++) { Start-Sleep -Milliseconds 500 }

    Write-Host '4) Bật lại AOF ngay khi đang chạy: Redis tự viết AOF mới từ dữ liệu vừa nạp' -ForegroundColor Cyan
    R CONFIG SET appendonly yes | Out-Null
    Start-Sleep -Seconds 2
    Write-Host "5) Đã khôi phục. DBSIZE = $(R DBSIZE)" -ForegroundColor Green
}

switch ($Mode) {
    'Backup'  { Backup-Redis | Out-Null }
    'Restore' { if (!$RdbFile) { throw 'Cần tham số -RdbFile' }; Restore-Redis $RdbFile }
    'Demo' {
        $before = DemoKeyCount
        Write-Host "Số key demo trước backup: $before"
        $file = Backup-Redis
        Write-Host 'Giả lập sự cố: xóa toàn bộ key DoAnWeb:demo:*' -ForegroundColor Yellow
        R --scan --pattern 'DoAnWeb:demo:*' | ForEach-Object { R DEL $_ | Out-Null }
        Write-Host "Số key demo sau khi xóa: $(DemoKeyCount)"
        Restore-Redis $file
        $after = DemoKeyCount
        Write-Host "Số key demo sau khi restore: $after"
        Write-Host 'Lưu ý: key có TTL đã hết hạn trong lúc demo sẽ không còn (đúng thiết kế).'
        if ($after -gt 0) { Write-Host 'KHÔI PHỤC THÀNH CÔNG' -ForegroundColor Green }
    }
}
