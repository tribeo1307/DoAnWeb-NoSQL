# 05_backup_restore.ps1 - Backup / restore Neo4j Community (minh chứng mục 5.6).
# Neo4j Community chỉ dump/load được khi database đang dừng (bản Enterprise mới có online backup).
#   powershell -ExecutionPolicy Bypass -File .\05_backup_restore.ps1 -Mode Demo
#     Demo: đếm node demo -> dừng -> dump -> chạy lại -> xóa dataset demo -> đếm (0) -> dừng -> load dump -> chạy lại -> đếm
#   -Mode Backup                 : chỉ tạo file .dump
#   -Mode Restore -DumpFile x    : nạp lại file .dump (ghi đè database neo4j)
# Ngoài dump/load: dữ liệu có thể xuất CSV ngay trong Neo4j Browser (nút Download CSV) và nạp lại bằng LOAD CSV.
param(
    [ValidateSet('Backup', 'Restore', 'Demo')][string]$Mode = 'Demo',
    [string]$DumpFile,
    [string]$Password = $env:NEO4J_PASSWORD,   # mật khẩu trong connection string Neo4j ở Web.config
    [string]$OutDir = (Join-Path $PSScriptRoot 'backup')
)
$ErrorActionPreference = 'Stop'
$artifacts = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../../../../../.task-artifacts/neo4j'))
$runtime = Join-Path $artifacts 'runtime/neo4j-community-5.26.32'
$admin = Join-Path $runtime 'bin/neo4j-admin.bat'
$shell = Join-Path $runtime 'bin/cypher-shell.bat'
if (!(Test-Path $admin)) { throw "Không thấy Neo4j runtime tại $runtime" }
$env:NEO4J_HOME = $runtime

function Cypher([string]$q) { & $shell -a bolt://127.0.0.1:7687 -u neo4j -p $Password --format plain $q }
function CountDemo { (Cypher "MATCH (n {dataset:'demo'}) RETURN count(n) AS n;" | Select-Object -Last 1).Trim() }
function Wait-Bolt([bool]$up) {
    for ($i = 0; $i -lt 90; $i++) {
        $c = [Net.Sockets.TcpClient]::new()
        try { $c.Connect('127.0.0.1', 7687); $ok = $true } catch { $ok = $false } finally { $c.Dispose() }
        if ($ok -eq $up) { if ($up) { Start-Sleep -Seconds 3 }; return }
        Start-Sleep -Seconds 1
    }
    throw "Neo4j không $(if($up){'khởi động'}else{'dừng'}) kịp"
}
function Stop-Neo4j {
    $pidFile = Join-Path $artifacts 'server-process-id.txt'
    if (Test-Path $pidFile) {
        $hostPid = [int](Get-Content $pidFile)
        # dừng cả tiến trình java con do Start-LocalNeo4j.ps1 tạo
        Get-CimInstance Win32_Process | Where-Object { $_.ParentProcessId -eq $hostPid } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
        Stop-Process -Id $hostPid -Force -ErrorAction SilentlyContinue
    }
    Get-CimInstance Win32_Process -Filter "Name='java.exe'" | Where-Object { $_.CommandLine -like "*neo4j-community-5.26.32*" } |
        ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
    Wait-Bolt $false
    Write-Host 'Đã dừng Neo4j.'
}
function Start-Neo4j {
    & (Join-Path $PSScriptRoot 'Start-LocalNeo4j.ps1') | Write-Host
    Wait-Bolt $true
    Write-Host 'Neo4j đã chạy lại.'
}
function Backup-Neo4j {
    $dir = Join-Path $OutDir ('dump-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
    $null = New-Item -ItemType Directory -Force -Path $dir
    Stop-Neo4j
    & $admin database dump neo4j --to-path="$dir" --overwrite-destination=true
    if ($LASTEXITCODE -ne 0) { Start-Neo4j; throw 'neo4j-admin dump thất bại' }
    Start-Neo4j
    $file = Join-Path $dir 'neo4j.dump'
    Write-Host "Đã backup: $file ($((Get-Item $file).Length) bytes)" -ForegroundColor Green
    return $file
}
function Restore-Neo4j([string]$file) {
    Stop-Neo4j
    & $admin database load neo4j --from-path="$(Split-Path $file)" --overwrite-destination=true
    if ($LASTEXITCODE -ne 0) { Start-Neo4j; throw 'neo4j-admin load thất bại' }
    Start-Neo4j
    Write-Host 'Đã khôi phục database neo4j.' -ForegroundColor Green
}

if (!$Password -and $Mode -eq 'Demo') { throw 'Cần -Password (hoặc biến môi trường NEO4J_PASSWORD) để đếm node.' }
switch ($Mode) {
    'Backup'  { Backup-Neo4j | Out-Null }
    'Restore' { if (!$DumpFile) { throw 'Cần -DumpFile' }; Restore-Neo4j $DumpFile }
    'Demo' {
        Write-Host "Node demo trước backup: $(CountDemo)"
        $file = Backup-Neo4j
        Write-Host 'Giả lập sự cố: xóa toàn bộ dataset demo' -ForegroundColor Yellow
        Cypher "MATCH (n {dataset:'demo'}) DETACH DELETE n;" | Out-Null
        Write-Host "Node demo sau khi xóa: $(CountDemo)"
        Restore-Neo4j $file
        Write-Host "Node demo sau khi restore: $(CountDemo)" -ForegroundColor Green
    }
}
