$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'Progress.ps1')
$root = Join-Path ([IO.Path]::GetTempPath()) ('shh-test-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $root | Out-Null
try {
    $script:folder = $root
    $script:stateFile = Join-Path $root 'progress.json'
    $script:state = [pscustomobject]@{project='shh-signage-0123456789abcdef';location='asia-northeast3';done=0;app=''}
    $tokens=$null; $errors=$null
    $ast=[Management.Automation.Language.Parser]::ParseFile((Join-Path $PSScriptRoot 'Installer.ps1'),[ref]$tokens,[ref]$errors)
    if ($errors) { throw 'Installer parser errors' }
    foreach ($node in $ast.FindAll({ param($n) $n -is [Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -in 'Save-State','Run-Step' },$false)) {
        . ([scriptblock]::Create($node.Extent.Text))
    }
    Save-State
    Run-Step 1 {}
    if ((Read-InstallerProgress $script:stateFile).done -ne 1) { throw 'Checkpoint lost' }
    Run-Step 1 { throw 'Completed step was replayed' }
    try { Run-Step 2 { throw 'synthetic ambiguous operation' } } catch { if($_.Exception.Message -ne 'synthetic ambiguous operation'){throw} }
    $script:ran=$false
    $blocked=$false
    try { Run-Step 2 { $script:ran=$true } } catch { $blocked=$true }
    if (!$blocked -or $script:ran -or (Read-InstallerProgress $script:stateFile).done -ne 1) { throw 'Ambiguous operation was not protected' }
    foreach ($bad in @('{broken','{"project":"unrelated-example-project","location":"asia-northeast3","done":0}','{"project":"shh-signage-0123456789abcdef","location":"asia-northeast3","done":2}')) {
        Set-Content -LiteralPath $script:stateFile -Value $bad
        $blocked=$false
        try { $null=Read-InstallerProgress $script:stateFile } catch { $blocked=$true }
        if (!$blocked) { throw 'Malformed or foreign progress accepted' }
    }
    'SIMULATED PASS: checkpoint replacement, replay protection, ambiguous failure, malformed and foreign records'
} finally {
    Get-ChildItem -LiteralPath $root -File | Remove-Item
    Remove-Item -LiteralPath $root
}
