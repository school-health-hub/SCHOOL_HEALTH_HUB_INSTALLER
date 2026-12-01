function Read-InstallerProgress([string]$Path) {
    try {
        $file = Get-Item -LiteralPath $Path -ErrorAction Stop
        if ($file.Length -gt 8192) { throw 'invalid' }
        $record = Get-Content -LiteralPath $Path -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
        if ($record -isnot [pscustomobject] -or $record.project -isnot [string] -or
            $record.project -cnotmatch '^shh-signage-[a-f0-9]{16}$' -or $record.location -cne 'asia-northeast3' -or
            ($record.done -isnot [int] -and $record.done -isnot [long]) -or $record.done -lt 0 -or $record.done -gt 4 -or
            ($record.done -ge 2 -and ($record.app -isnot [string] -or $record.app -cnotmatch '^1:[0-9]+:web:[a-f0-9]+$'))) {
            throw 'invalid'
        }
        [pscustomobject]@{ project=$record.project; location=$record.location; done=[int]$record.done; app=[string]$record.app }
    } catch {
        throw '설치 기록을 읽을 수 없습니다. 기존 프로젝트를 보호하기 위해 자동 실행을 중단했습니다.'
    }
}
