$ErrorActionPreference='Stop'
$scriptFile=Join-Path $PSScriptRoot 'start-cassandra.sh'
$linuxScript=(& wsl --distribution DoAnWebCassandra --user root --exec wslpath -a $scriptFile).Trim()
if($LASTEXITCODE -ne 0 -or !$linuxScript) { throw 'The dedicated DoAnWebCassandra WSL distribution must be prepared first. See README.md.' }
$logs=[IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../../../../../.task-artifacts/cassandra'))
$null=New-Item -ItemType Directory -Force -Path $logs
if(Get-NetTCPConnection -State Listen -LocalPort 9042 -ErrorAction SilentlyContinue) { 'Cassandra port 9042 is already listening.'; exit 0 }
$process=Start-Process -FilePath 'wsl.exe' -ArgumentList @('--distribution','DoAnWebCassandra','--user','root','--exec','/bin/sh',('"'+$linuxScript+'"')) -WindowStyle Hidden -PassThru `
    -RedirectStandardOutput (Join-Path $logs 'wsl-output.log') -RedirectStandardError (Join-Path $logs 'wsl-errors.log')
$process.Id | Set-Content -LiteralPath (Join-Path $logs 'wsl-process-id.txt')
"Started Cassandra WSL host (Windows PID $($process.Id)). Check .task-artifacts/cassandra/wsl-output.log for readiness."
