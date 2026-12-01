$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'FirebaseCli.ps1')
try {
    if (Find-VerifiedFirebase) { exit 0 }
    New-Item -ItemType Directory -Path $script:firebaseCache -Force | Out-Null
    $temp = Join-Path $script:firebaseCache ([guid]::NewGuid().ToString('N') + '.download')
    $ProgressPreference = 'SilentlyContinue'
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $url = "https://github.com/firebase/firebase-tools/releases/download/v$script:firebaseVersion/firebase-tools-win.exe"
    Invoke-WebRequest $url -UseBasicParsing -OutFile $temp -TimeoutSec 180
    if ((Get-FileHash -LiteralPath $temp -Algorithm SHA256).Hash -cne $script:firebaseHash) { exit 2 }
    Move-Item -LiteralPath $temp -Destination (Join-Path $script:firebaseCache 'firebase.exe') -Force
    exit 0
} catch { exit 1 }
finally { if ($temp -and (Test-Path -LiteralPath $temp)) { Remove-Item -LiteralPath $temp -ErrorAction SilentlyContinue } }
