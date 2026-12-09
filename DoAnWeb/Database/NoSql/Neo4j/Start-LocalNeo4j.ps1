param([switch]$Foreground)
$ErrorActionPreference='Stop'
$artifacts=[IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../../../../../.task-artifacts/neo4j'))
$runtime=Join-Path $artifacts 'runtime/neo4j-community-5.26.32'
if(!(Test-Path -LiteralPath (Join-Path $runtime 'bin/neo4j.bat'))) { throw 'Neo4j runtime is missing. See README.md.' }
if($Foreground) {
    $env:NEO4J_HOME=$runtime
    Push-Location -LiteralPath $runtime
    try { & (Join-Path $runtime 'bin/neo4j.bat') console; exit $LASTEXITCODE } finally { Pop-Location }
}
$probe=[Net.Sockets.TcpClient]::new()
try { $probe.Connect('127.0.0.1',7687); 'Port 7687 is already listening.'; exit 0 } catch { } finally { $probe.Dispose() }
$process=Start-Process -FilePath 'powershell.exe' -ArgumentList @('-NoProfile','-ExecutionPolicy','Bypass','-File',('"'+$PSCommandPath+'"'),'-Foreground') -WindowStyle Hidden -PassThru `
    -RedirectStandardOutput (Join-Path $artifacts 'server-output.log') -RedirectStandardError (Join-Path $artifacts 'server-errors.log')
$process.Id | Set-Content -LiteralPath (Join-Path $artifacts 'server-process-id.txt')
"Started Neo4j host (PID $($process.Id)). Browser: http://localhost:7474; Bolt: 127.0.0.1:7687. See server-output.log for readiness."
