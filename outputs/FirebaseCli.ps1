$script:firebaseVersion = '15.37.0'
$script:firebaseHash = '56C87B28C656C0BFD01EE746FF30E72A021B4FFD90EDF2A269CB79D3E7416710'
$script:firebaseCache = Join-Path $env:LOCALAPPDATA "SchoolHealthHubInstaller/tools/$script:firebaseVersion"

function Find-VerifiedFirebase {
    $installed = Get-Command firebase.exe -CommandType Application -ErrorAction SilentlyContinue
    foreach ($path in @((Join-Path $script:firebaseCache 'firebase.exe'),(Join-Path $PSScriptRoot 'firebase.exe'),$installed.Source)) {
        if ($path -and (Test-Path -LiteralPath $path -PathType Leaf) -and (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash -ceq $script:firebaseHash) { return $path }
    }
}
