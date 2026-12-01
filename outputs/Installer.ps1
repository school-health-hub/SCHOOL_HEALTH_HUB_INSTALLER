param([switch]$Check, [switch]$FromWindow)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
. (Join-Path $PSScriptRoot 'FirebaseCli.ps1')
. (Join-Path $PSScriptRoot 'Progress.ps1')

function Invoke-Firebase([string[]]$Arguments) {
    $result = & $script:cli @Arguments --json 2>$null
    if ($LASTEXITCODE -ne 0) {
        throw 'Firebase 작업을 확인하지 못했습니다. 계정 권한과 프로젝트 상태를 콘솔에서 확인해 주세요.'
    }
    $response = ($result -join "`n") | ConvertFrom-Json
    if ($response.status -ne 'success') { throw 'Firebase 응답을 확인하지 못했습니다.' }
    return $response.result
}

function Copy-Value($Value, [string]$Label) {
    Set-Clipboard -Value $Value
    Write-Host "$Label 값이 복사되었습니다."
}

function Run-Step([int]$Number, [scriptblock]$Action) {
    if ($script:state.done -ge $Number) { return }
    $pending = Join-Path $script:folder "pending-$Number"
    if (Test-Path -LiteralPath $pending) {
        throw '이전 요청의 결과가 불확실합니다. 중복 생성을 막기 위해 자동 재실행을 멈췄습니다. Firebase 콘솔에서 같은 프로젝트의 상태를 확인하세요.'
    }
    New-Item -ItemType File -Path $pending -ErrorAction Stop | Out-Null
    & $Action
    $script:state.done = $Number
    Save-State
}

function Save-State {
    $temp = "$script:stateFile.tmp"
    $script:state | ConvertTo-Json | Set-Content -LiteralPath $temp -Encoding UTF8
    if (Test-Path -LiteralPath $script:stateFile) {
        [IO.File]::Replace($temp, $script:stateFile, [NullString]::Value)
    } else {
        [IO.File]::Move($temp, $script:stateFile)
    }
}

if ($Check) {
    Get-Command firebase.exe, firebase.cmd -ErrorAction SilentlyContinue | Select-Object Name, Source
    return
}

try {
    $script:cli = Find-VerifiedFirebase
    if (!$script:cli) {
        if ($FromWindow) { exit 1 }
        Write-Host '공식 Firebase CLI Windows 실행 파일을 내려받아 firebase.exe라는 이름으로 이 도구 옆에 저장한 뒤 다시 실행하세요.'
        Start-Process 'https://firebase.google.com/docs/cli#windows'
        return
    }
    $script:folder = Join-Path $env:LOCALAPPDATA 'SchoolHealthHubInstaller-Signage'
    New-Item -ItemType Directory -Path $script:folder -Force | Out-Null
    $lock = [IO.File]::Open((Join-Path $script:folder 'session.lock'), 'OpenOrCreate', 'ReadWrite', 'None')
    $script:stateFile = Join-Path $script:folder 'progress.json'
    $cliConfig = Join-Path $script:folder 'firebase-cli'
    $env:XDG_CONFIG_HOME = $cliConfig
    Remove-Item Env:FIREBASE_TOKEN, Env:GOOGLE_APPLICATION_CREDENTIALS -ErrorAction SilentlyContinue
    if (Test-Path -LiteralPath $script:stateFile) {
        $script:state = Read-InstallerProgress $script:stateFile
    } else {
        $location = if ($FromWindow) { 'asia-northeast3' } else { Read-Host 'Firestore 위치를 선택하세요. 서울은 asia-northeast3 (생성 후 변경할 수 없습니다)' }
        if ($location -cne 'asia-northeast3') { throw '이 버전은 서울 리전만 자동 지원합니다.' }
        $id = 'shh-signage-' + [guid]::NewGuid().ToString('N').Substring(0,16)
        if (!$FromWindow -and (Read-Host "새 프로젝트 $id 를 만들려면 YES를 입력하세요") -cne 'YES') { return }
        $script:state = [pscustomobject]@{ project = $id; location = $location; done = 0; app = '' }
        Save-State
    }
    $id = $script:state.project
    if ($id -cnotmatch '^shh-signage-[0-9a-f]{16}$' -or $script:state.location -cne 'asia-northeast3') {
        throw '설치 대상 기록을 확인할 수 없습니다.'
    }
    Write-Host "설치 대상: $id"
    if ($FromWindow) {
        & $script:cli login --reauth *> $null
    } else {
        & $script:cli login
    }
    if ($LASTEXITCODE -ne 0) { throw 'Google 로그인에 실패했습니다.' }
    if ($script:state.done -ge 1) {
        $projects = Invoke-Firebase @('projects:list','--non-interactive')
        if ($id -cnotin @($projects | ForEach-Object { $_.projectId })) {
            throw '현재 로그인 계정에서 이전 설치 프로젝트를 확인할 수 없습니다.'
        }
    }
    if ($script:state.done -ge 3) {
        $database = Invoke-Firebase @('firestore:databases:get','(default)','--project',$id,'--non-interactive')
        if ($database.locationId -cne $script:state.location) { throw '이전 설치의 Firestore 위치를 확인할 수 없습니다.' }
    }
    Run-Step 1 {
        $null = Invoke-Firebase @('projects:create', $id, '--display-name', 'School Health Signage', '--non-interactive')
    }
    Run-Step 2 {
        $app = Invoke-Firebase @('apps:create','WEB','BOGUNON SIGNAGE','--project',$id,'--non-interactive')
        if ($app.appId -notmatch '^1:[0-9]+:web:[a-f0-9]+$') { throw '웹 앱 식별자를 확인할 수 없습니다.' }
        $script:state.app = $app.appId
    }
    Run-Step 3 {
        $null = Invoke-Firebase @('firestore:databases:create','(default)','--location=asia-northeast3','--edition=standard','--project',$id,'--non-interactive')
    }
    Run-Step 4 {
        $config = Join-Path $PSScriptRoot 'firebase.json'
        $null = Invoke-Firebase @('deploy','--only','firestore:rules','--config',$config,'--project',$id,'--non-interactive')
    }
    $sdk = Invoke-Firebase @('apps:sdkconfig','WEB',$script:state.app,'--project',$id,'--non-interactive')
    $web = $sdk.sdkConfig
    if ($web -is [string]) { $web = $web | ConvertFrom-Json }
    if ($web.projectId -cne $id -or $web.authDomain -cne "$id.firebaseapp.com" -or
        $web.appId -cne $script:state.app -or !$web.apiKey) { throw '웹 설정이 설치 대상과 일치하지 않습니다.' }
    $publicConfig = $web | Select-Object projectId, authDomain, apiKey, appId | ConvertTo-Json -Compress
    if ($FromWindow) {
        $publicConfig | Set-Content -LiteralPath (Join-Path $script:folder 'public-web-config.json') -Encoding UTF8
    } else { Copy-Value $publicConfig 'FIREBASE_WEB_CONFIG' }
    Write-Host "Google 로그인 및 승인 도메인: https://console.firebase.google.com/project/$id/authentication/providers"
    Write-Host "서버 인증: https://console.cloud.google.com/iam-admin/serviceaccounts?project=$id"
    Write-Host '비공개 복제본 가져오기: https://vercel.com/new'
    if (!$FromWindow -and (Read-Host '공개 웹 설정을 붙여넣은 뒤 CRON_SECRET을 복사하려면 YES') -ceq 'YES') {
        $bytes = New-Object byte[] 32
        $random = [Security.Cryptography.RandomNumberGenerator]::Create()
        try { $random.GetBytes($bytes) } finally { $random.Dispose() }
        Copy-Value ([BitConverter]::ToString($bytes).Replace('-','').ToLowerInvariant()) 'CRON_SECRET'
        Write-Host 'Vercel Production에 붙여넣고 클립보드를 지우세요. 이미 배포한 경우 비밀값을 다시 생성할 필요가 없습니다.'
    }
} catch {
    if ($FromWindow) { exit 1 }
    Write-Host $_.Exception.Message
} finally {
    if ($lock) { $lock.Dispose() }
}
