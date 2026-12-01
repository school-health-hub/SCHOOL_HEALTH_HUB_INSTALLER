param([string]$CaptureDirectory)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase
. (Join-Path $PSScriptRoot 'FirebaseCli.ps1')
. (Join-Path $PSScriptRoot 'Progress.ps1')
$programs = (Import-PowerShellDataFile (Join-Path $PSScriptRoot 'Programs.psd1')).Programs
$program = $programs[0]
$titles = @('설치 준비','GitHub 복제','Firebase 설정','웹사이트 배포 (Vercel)','관리자 등록','설치 확인','설치 완료')
$headings = @('설치를 시작해 볼까요?','학교 전용 복제본을 만드세요','학교 Firebase를 연결하세요','웹사이트를 배포하세요','최초 관리자를 승인하세요','학교 웹사이트를 확인하세요','설치 확인을 마쳤습니다')
$descriptions = @(
    '우리 학교만의 전자게시판을 설치합니다.',
    '템플릿에서 Use this template을 선택해 본인 소유의 비공개 저장소를 만드세요.',
    '학교 설치용 Google 계정으로 로그인하면 신규 프로젝트, 웹 앱, 서울 Firestore와 규칙을 준비합니다.',
    '비공개 복제본을 가져와 Production 환경 변수를 등록하세요. 배포 후 Firebase 승인 도메인에 운영 주소의 호스트를 추가하세요.',
    '운영 사이트에서 Google 로그인 후 Firebase 사용자의 이메일과 UID를 대조하고, 설치 안내에 따라 신뢰된 담당자만 승인하세요.',
    '공개 설정과 플레이어 응답을 점검합니다. 로그인, 미승인 계정 차단, 서버 기능, 장치 연결과 첫 송출은 운영 화면에서 확인하세요.',
    '직접 확인한 항목도 함께 기록됩니다. 완료 후 Firebase CLI 로그인 정보와 클립보드를 정리하세요.'
)
$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml" Title="School Health Hub · 간편 설치 도우미" Width="1150" Height="770" MinWidth="460" MinHeight="540" Background="#FAFAFD" Foreground="#142347" FontFamily="Malgun Gothic" FontSize="15" WindowStartupLocation="CenterScreen" UseLayoutRounding="True">
  <Window.Resources>
    <Style TargetType="Button"><Setter Property="Padding" Value="17,9"/><Setter Property="Margin" Value="0,0,8,8"/><Setter Property="Background" Value="#EEF1F8"/><Setter Property="Foreground" Value="#142347"/><Setter Property="BorderThickness" Value="0"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button"><Border x:Name="Surface" CornerRadius="11" Background="{TemplateBinding Background}" Padding="{TemplateBinding Padding}"><ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/></Border><ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Surface" Property="Opacity" Value=".82"/></Trigger><Trigger Property="IsEnabled" Value="False"><Setter TargetName="Surface" Property="Opacity" Value=".5"/></Trigger><Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="Surface" Property="BorderBrush" Value="#984467"/><Setter TargetName="Surface" Property="BorderThickness" Value="2"/></Trigger></ControlTemplate.Triggers></ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style TargetType="TextBox"><Setter Property="MinHeight" Value="42"/><Setter Property="Padding" Value="11,8"/><Setter Property="Margin" Value="0,0,0,12"/><Setter Property="Template"><Setter.Value><ControlTemplate TargetType="TextBox"><Border x:Name="InputBorder" CornerRadius="10" Background="White" BorderBrush="#C8CFDF" BorderThickness="1"><ScrollViewer x:Name="PART_ContentHost" Margin="{TemplateBinding Padding}"/></Border><ControlTemplate.Triggers><Trigger Property="IsKeyboardFocusWithin" Value="True"><Setter TargetName="InputBorder" Property="BorderBrush" Value="#984467"/></Trigger></ControlTemplate.Triggers></ControlTemplate></Setter.Value></Setter></Style>
  </Window.Resources>
  <DockPanel>
    <Border DockPanel.Dock="Top" Background="#F2F1FA" Padding="25,14">
      <DockPanel><Button Name="Help" DockPanel.Dock="Right" Content="?  사용 안내"/><Border DockPanel.Dock="Left" Background="#19345A" CornerRadius="10" Width="44" Height="44" Margin="0,0,14,0"><TextBlock Text="✚" Foreground="White" FontSize="23" HorizontalAlignment="Center" VerticalAlignment="Center"/></Border><StackPanel><TextBlock Text="School Health Hub" FontWeight="Bold" FontSize="23"/><TextBlock Text="간편 설치 도우미" FontSize="14"/></StackPanel></DockPanel>
    </Border>
    <Border DockPanel.Dock="Bottom" Background="#F2F1FA" Padding="24,14">
      <DockPanel><WrapPanel DockPanel.Dock="Right"><Button Name="Back" Content="←  이전"/><Button Name="Next" Content="다음  →" Background="#19345A" Foreground="White"/></WrapPanel><TextBlock Name="Footer" TextWrapping="Wrap" VerticalAlignment="Center"/></DockPanel>
    </Border>
    <Grid Margin="22,20">
      <Grid.ColumnDefinitions><ColumnDefinition Name="SideColumn" Width="252"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
      <Border Name="Sidebar" Background="#F2F3F9" CornerRadius="19" Padding="16" Margin="0,0,20,0">
        <StackPanel><TextBlock Text="BOGUNON SIGNAGE 설치" FontWeight="Bold" Margin="4,2,0,18"/><StackPanel Name="Nav"/><Border Background="#F7E9F1" CornerRadius="12" Padding="12" Margin="0,18,0,0"><TextBlock Text="학교 전자게시판 관리" FontSize="13"/></Border></StackPanel>
      </Border>
      <ScrollViewer Grid.Column="1" VerticalScrollBarVisibility="Auto">
        <StackPanel Margin="4,0,8,4">
          <TextBlock Name="StepLabel" Foreground="#984467" FontWeight="Bold"/>
          <UniformGrid Name="Progress" Rows="1" Margin="0,9,0,25"/>
          <DockPanel Margin="0,0,0,19"><Border DockPanel.Dock="Left" Width="54" Height="54" Background="#F5E2ED" CornerRadius="15" Margin="0,0,14,0"><TextBlock Name="Icon" FontSize="25" Foreground="#984467" HorizontalAlignment="Center" VerticalAlignment="Center"/></Border><StackPanel><TextBlock Name="TitleText" FontSize="29" FontWeight="Bold" TextWrapping="Wrap"/><TextBlock Name="Summary" TextWrapping="Wrap" Margin="0,4,0,0"/></StackPanel></DockPanel>
          <Border CornerRadius="16" BorderBrush="#E0E3EE" BorderThickness="1" Background="White" Padding="18" Margin="0,0,0,14"><StackPanel Name="Fields"/></Border>
          <Border CornerRadius="16" BorderBrush="#E0E3EE" BorderThickness="1" Background="#F4F5FB" Padding="16" Margin="0,0,0,12"><StackPanel><TextBlock Name="StatusTitle" FontSize="17" FontWeight="Bold"/><TextBlock Name="Status" TextWrapping="Wrap" Margin="0,8,0,7"/><WrapPanel Name="Actions"/></StackPanel></Border>
          <Expander Header="상세 작업 상태" Padding="10"><TextBlock Name="Details" TextWrapping="Wrap"/></Expander>
        </StackPanel>
      </ScrollViewer>
    </Grid>
  </DockPanel>
</Window>
'@
$window = [Windows.Markup.XamlReader]::Parse($xaml)
foreach ($name in @('SideColumn','Sidebar','Help','Back','Next','Nav','Progress','StepLabel','Icon','TitleText','Summary','Fields','StatusTitle','Status','Actions','Details','Footer')) {
    Set-Variable -Name $name -Value $window.FindName($name)
}
$script:step = 0
$script:passed = @($false,$false,$false,$false,$false,$false)
$script:school = ''
$script:origin = ''
$script:repository = ''
$script:proof = @{}
$script:autoChecks = @('미검증','미검증','미검증')
$script:internet = '미검증'
$script:messages = @{}
$root = $PSScriptRoot
$record = Join-Path $env:LOCALAPPDATA 'SchoolHealthHubInstaller-Signage/progress.json'
$guide = "$($program.Template)/blob/main/INSTALL.md"
function Get-Project {
    if (Test-Path -LiteralPath $record) {
        try { return (Read-InstallerProgress $record).project }
        catch { $Status.Text=$_.Exception.Message }
    }
}
function Has-Cli {
    [bool](Find-VerifiedFirebase)
}
function Set-Result([string]$Text, [bool]$Pass) {
    $script:messages[$script:step] = $Text
    $Status.Text = $Text
    if ($script:step -lt 6) { $script:passed[$script:step] = $Pass }
    Refresh-Navigation
}
function Refresh-Navigation {
    $Back.IsEnabled = $script:step -gt 0 -and !$timer.IsEnabled
    $Next.Content = if ($script:step -eq 6) { '닫기' } else { '다음  →' }
    $Next.IsEnabled = ($script:step -eq 6 -or $script:passed[[Math]::Min(5,$script:step)]) -and !$timer.IsEnabled
}
function Add-Action([string]$Label,[scriptblock]$Handler) {
    $button = New-Object Windows.Controls.Button
    $button.Content = $Label
    if ($Actions.Children.Count -eq 0) { $button.Background='#19345A'; $button.Foreground='White' }
    $button.Add_Click($Handler)
    [void]$Actions.Children.Add($button)
}
function Add-Card([string]$Title,[string]$Text,[string]$Label,[scriptblock]$Action) {
    $border = New-Object Windows.Controls.Border
    $border.Background='#F2F3F9'; $border.CornerRadius='12'; $border.Padding='12'; $border.Margin='0,0,0,10'
    $stack = New-Object Windows.Controls.StackPanel
    $heading = New-Object Windows.Controls.TextBlock
    $heading.Text=$Title; $heading.FontWeight='Bold'
    $copy = New-Object Windows.Controls.TextBlock
    $copy.Text=$Text; $copy.TextWrapping='Wrap'; $copy.Margin='0,4,0,9'
    $button = New-Object Windows.Controls.Button
    $button.Content=$Label; $button.HorizontalAlignment='Left'; $button.Add_Click($Action)
    foreach($control in @($heading,$copy,$button)){ [void]$stack.Children.Add($control) }
    $border.Child=$stack
    [void]$Fields.Children.Add($border)
}
function Get-Origin {
    if($script:origin -cmatch '^https://[a-z0-9][a-z0-9-]{0,62}\.vercel\.app/?$'){ return $script:origin.TrimEnd('/') }
}
function Copy-Text([string]$Text) {
    [Windows.Clipboard]::SetText($Text)
    $Status.Text='복사했습니다.'
}
function Update-Checks {
    $automatic = $script:autoChecks -notcontains '미검증' -and $script:autoChecks -notcontains '실패'
    $manual = @('관리자 로그인','관리자 승인','장치 연결','첫 이미지 송출').Where({ !$script:proof[$_] }).Count -eq 0
    Set-Result ("배포 주소: {0}   프로젝트 일치: {1}   플레이어: {2}" -f $script:autoChecks) ($automatic -and $manual)
}
function Add-FieldText([string]$Text,[bool]$Emphasis=$false) {
    $label = New-Object Windows.Controls.TextBlock
    $label.Text = $Text
    $label.TextWrapping = 'Wrap'
    $label.Margin = '0,0,0,8'
    if ($Emphasis) { $label.FontWeight = 'Bold' }
    [void]$Fields.Children.Add($label)
}
function Add-Input([string]$Label,[string]$Value,[scriptblock]$Handler) {
    Add-FieldText $Label $true
    $entry = New-Object Windows.Controls.TextBox
    $entry.Text = $Value
    $entry.Padding = '9'
    $entry.MaxLength = 100
    $entry.Add_TextChanged($Handler)
    [void]$Fields.Children.Add($entry)
}
function Add-Confirmation([string]$Label) {
    $box = New-Object Windows.Controls.CheckBox
    $caption = New-Object Windows.Controls.TextBlock
    $caption.Text = $Label
    $caption.TextWrapping = 'Wrap'
    $box.Content = $caption
    $box.IsChecked = $script:passed[$script:step]
    $box.Add_Checked({
        param($sender)
        if($script:step -eq 3 -and !(Get-Origin)){
            $sender.IsChecked=$false
            Set-Result '확인 필요 · 올바른 Vercel Production 주소를 먼저 입력하세요.' $false
            return
        }
        Set-Result '직접 확인 · 담당자가 완료를 기록했습니다.' $true
    })
    $box.Add_Unchecked({ Set-Result '직접 설정 필요' $false })
    [void]$Fields.Children.Add($box)
}
function Open-Auth {
    $id = Get-Project
    if ($id) { Start-Process "https://console.firebase.google.com/project/$id/authentication/providers" }
}
function Run-Firebase {
    if(Test-Path -LiteralPath $record){
        try { $null=Read-InstallerProgress $record }
        catch { Set-Result $_.Exception.Message $false; return }
    }
    if (!(Has-Cli)) { Set-Result '직접 설정 필요 · 공식 Firebase CLI를 준비하세요.' $false; return }
    if ([Windows.MessageBox]::Show('학교 설치용 계정과 서울 리전을 사용해 신규 프로젝트를 만들거나 이 PC의 설치를 재개합니다.','Firebase 설치','YesNo') -ne 'Yes') { return }
    $path = Join-Path $root $program.Engine
    $script:workerKind = 'firebase'
    $script:worker = Start-Process (Join-Path $PSHOME 'powershell.exe') -ArgumentList "-NoProfile -STA -File `"$path`" -FromWindow" -WindowStyle Hidden -PassThru
    $Actions.IsEnabled = $false
    $timer.Start()
    Set-Result '진행 중 · 브라우저가 열리면 Google 로그인을 완료하세요.' $false
}
$timer = New-Object Windows.Threading.DispatcherTimer
$timer.Interval = [TimeSpan]::FromMilliseconds(450)
$timer.Add_Tick({
    if (!$script:worker.HasExited) {
        if($script:workerKind -eq 'firebase' -and (Test-Path -LiteralPath $record)){
            try {
                $done=[int](Get-Content -LiteralPath $record -Raw | ConvertFrom-Json).done
                for($n=1;$n -le 4;$n++){
                    $phase=if($n -le $done){'저장된 완료 단계'}elseif($n -eq $done+1){'진행 대기 또는 실행 중'}else{'미검증'}
                    $script:firebaseRows[$n].Text="$($script:firebaseRows[$n].Tag) · $phase"
                }
            } catch { }
        }
        return
    }
    $timer.Stop()
    $Actions.IsEnabled = $true
    if ($script:workerKind -eq 'download') {
        if ($script:worker.ExitCode -eq 0 -and (Has-Cli)) { Set-Result '확인 완료 · 공식 Firebase CLI 버전과 SHA-256을 확인했습니다.' $true }
        elseif ($script:worker.ExitCode -eq 2) { Set-Result '실패 · 파일 무결성이 일치하지 않아 실행하지 않았습니다.' $false }
        else { Set-Result '실패 · 네트워크를 확인하고 다시 시도하거나 공식 릴리스에서 직접 받으세요.' $false }
    }
    elseif ($script:worker.ExitCode -eq 0) { Set-Result '자동 설정 확인 완료 · 아래 안내에 따라 로그인 제공업체와 서버 인증을 설정하세요.' $false; $script:firebaseReady=$true; Show-Step }
    else { Set-Result '확인 필요 · 계정 권한과 콘솔 상태를 확인한 뒤 다시 시도하세요. 결과가 불확실한 생성 작업은 재실행되지 않습니다.' $false }
    $script:worker.Dispose()
})
function Show-Step {
    $i = $script:step
    $StepLabel.Text = "STEP $($i+1) / 7   $($titles[$i])"
    $TitleText.Text = $headings[$i]
    $Summary.Text = $descriptions[$i]
    $Icon.Text = @('▣','↗','◇','⇧','✓','◎','✓')[$i]
    $Footer.Text = 'School Health Hub  |  학교 보건업무를 위한 디지털 도구'
    $StatusTitle.Text = if ($i -eq 0) { '설치 환경 확인' } else { '작업 상태' }
    $Status.Text = if ($script:messages.ContainsKey($i)) { $script:messages[$i] } else { '미검증 · 아직 확인하지 않았습니다.' }
    $Details.Text = '작업 결과만 표시합니다. Firebase 인증 정보와 비밀값은 여기에 표시하지 않습니다.'
    foreach ($panel in @($Nav,$Progress,$Fields,$Actions)) { $panel.Children.Clear() }
    for ($n=0; $n -lt 7; $n++) {
        $pill = New-Object Windows.Controls.Border
        $pill.CornerRadius = '14'
        $pill.Padding = '10'
        $pill.Margin = '0,0,0,4'
        $row = New-Object Windows.Controls.TextBlock
        $row.Text = "$($n+1)   $($titles[$n])"
        if ($n -eq $i) { $pill.Background = '#984467'; $row.Foreground = 'White'; $row.FontWeight = 'Bold' }
        $pill.Child = $row
        [void]$Nav.Children.Add($pill)
        $segment = New-Object Windows.Controls.Border
        $segment.Height = 10
        $segment.Margin = '0,0,4,0'
        $segment.CornerRadius = '5'
        $segment.Background = if ($n -le $i) { '#984467' } else { '#E2E5EF' }
        [void]$Progress.Children.Add($segment)
    }
    switch ($i) {
        0 {
            Add-FieldText "$($program.Name)  ·  설치 지원" $true
            Add-FieldText (($programs | Where-Object { !$_.Enabled } | ForEach-Object { "$($_.Name) (준비 중)" }) -join ' · ')
            Add-Input '학교 이름 (필수)' $script:school { param($sender) $script:school=$sender.Text; Set-Result '확인 대기 · 설치 환경 확인을 눌러 주세요.' $false }
            Add-FieldText '학교 이름은 완료 화면과 설치 결과에 표시합니다. Firebase 프로젝트 이름은 자동 생성됩니다.'
            Add-FieldText "Windows 실행 환경 · 확인 완료"
            $script:internetRow = New-Object Windows.Controls.TextBlock
            $script:internetRow.Text = "인터넷 연결 · $script:internet"
            [void]$Fields.Children.Add($script:internetRow)
            Add-FieldText ("Firebase CLI · " + $(if(Has-Cli){'무결성 확인 완료'}else{'준비 필요'}))
            Add-Action '설치 환경 확인' {
                if (!$script:school.Trim()) { Set-Result '학교 이름을 입력해 주세요.' $false; return }
                try { $null=Invoke-WebRequest 'https://github.com' -UseBasicParsing -TimeoutSec 4; $script:internet='확인 완료' }
                catch { $script:internet='연결 확인 필요' }
                $script:internetRow.Text="인터넷 연결 · $script:internet"
                if($script:internet -ne '확인 완료'){ Set-Result '실패 · GitHub에 연결할 수 없습니다. 학교 네트워크에서 다시 시도하세요.' $false; return }
                if (Has-Cli) { Set-Result '확인 완료 · Windows와 공식 Firebase CLI의 SHA-256을 확인했습니다.' $true }
                else {
                    $path = Join-Path $root 'PrepareFirebase.ps1'
                    $script:workerKind = 'download'
                    $script:worker = Start-Process (Join-Path $PSHOME 'powershell.exe') -ArgumentList "-NoProfile -File `"$path`"" -WindowStyle Hidden -PassThru
                    $Actions.IsEnabled = $false
                    $timer.Start()
                    Set-Result '진행 중 · 공식 Firebase CLI를 내려받고 무결성을 확인합니다.' $false
                }
            }
            Add-Action '공식 릴리스 열기' { Start-Process "https://github.com/firebase/firebase-tools/releases/tag/v$script:firebaseVersion" }
        }
        1 {
            Add-FieldText 'GitHub에 로그인한 뒤 템플릿에서 Owner를 개인 계정으로 선택하고 Private을 선택하세요.'
            Add-FieldText '템플릿이 열리지 않으면 로그인 계정을 확인한 후 저장소 담당자에게 접근 권한을 요청하세요.'
            Add-Input '생성한 저장소 주소' $script:repository { param($sender) $script:repository=$sender.Text.Trim(); Set-Result '확인 대기 · 저장소 주소를 확인하세요.' $false }
            Add-Action '템플릿으로 복제' { Start-Process "$($program.Template)/generate" }
            Add-Action '추천 이름 복사' { Copy-Text 'bogunon-signage' }
            Add-Action '로그인' { Start-Process 'https://github.com/login' }
            Add-Action '회원가입' { Start-Process 'https://github.com/signup' }
            Add-Action '주소 확인' {
                if($script:repository -cnotmatch '^https://github\.com/(?!school-health-hub/)[A-Za-z0-9-]+/[A-Za-z0-9_.-]+/?$'){
                    Set-Result '실패 · 개인 계정의 GitHub 저장소 주소를 입력하세요.' $false; return
                }
                Start-Process $script:repository
                $confirmed=[Windows.MessageBox]::Show('브라우저에서 본인 계정과 Private 표시를 확인했나요?','비공개 복제 확인','YesNo')
                Set-Result '주소 형식 확인 · 소유권과 비공개 여부는 담당자 확인 기준입니다.' ($confirmed -eq 'Yes')
            }
        }
        2 {
            Add-FieldText '새 프로젝트와 서울 리전만 사용합니다.' $true
            $completed=0
            if(Test-Path -LiteralPath $record){
                try { $completed=(Read-InstallerProgress $record).done }
                catch { $Status.Text=$_.Exception.Message }
            }
            $labels=@('Google 계정 연결','프로젝트 생성','웹 앱 등록','Firestore 생성','보안 규칙 적용','웹 설정값 준비')
            $script:firebaseRows=@()
            for($index=0;$index -lt $labels.Count;$index++){
                $row=New-Object Windows.Controls.TextBlock
                $row.Tag=$labels[$index]
                $row.Text=$labels[$index] + ' · ' + $(if($script:firebaseReady){'확인 완료'}elseif($index -gt 0 -and $index -le $completed){'이전 실행 기록 · 재확인 필요'}else{'미검증'})
                $row.Margin='0,0,0,5'
                $script:firebaseRows+= $row
                [void]$Fields.Children.Add($row)
            }
            Add-FieldText '1. Authentication에서 Google을 켜고 지원 이메일을 선택한 뒤 저장하세요.'
            Add-FieldText '2. Google Cloud IAM에서 이 프로젝트 전용 서비스 계정을 만들고 다음 두 역할을 부여하세요.'
            Add-Card '서비스 계정 이름' '기존 운영 계정과 분리합니다.' 'signage-runtime 복사' { Copy-Text 'signage-runtime' }
            Add-Card 'Cloud Datastore User' 'Firestore 서버 접근 역할입니다.' 'roles/datastore.user 복사' { Copy-Text 'roles/datastore.user' }
            Add-Card 'Firebase Authentication Viewer' '사용자 확인 역할입니다.' 'roles/firebaseauth.viewer 복사' { Copy-Text 'roles/firebaseauth.viewer' }
            Add-FieldText '3. 서비스 계정 → 키 → 키 추가 → 새 키 만들기 → JSON. 학교 정책이 차단하면 승인된 서버 인증을 IT 담당자에게 문의하세요.'
            if($script:firebaseReady){ Add-Confirmation 'Google 로그인 제공업체와 전용 서비스 계정 준비를 확인했습니다.' }
            Add-Action 'Firebase 실행 / 재시도' { Run-Firebase }
            Add-Action '로그인 제공업체 설정' { Open-Auth }
            Add-Action '서버 인증 설정' { $id=Get-Project; if($id){ Start-Process "https://console.cloud.google.com/iam-admin/serviceaccounts?project=$id" } }
        }
        3 {
            Add-Card 'FIREBASE_WEB_CONFIG' 'Firebase가 발급한 공개 웹 설정을 Production에 붙여넣으세요.' '웹 설정값 복사' {
                $path=Join-Path (Split-Path $record) 'public-web-config.json'
                if(!(Test-Path -LiteralPath $path)){ $Status.Text='Firebase 설정을 다시 실행해 주세요.'; return }
                $value=Get-Content -LiteralPath $path -Raw
                if(($value | ConvertFrom-Json).projectId -cne (Get-Project)){ $Status.Text='프로젝트가 일치하지 않습니다.'; return }
                Copy-Text $value.Trim()
            }
            Add-Card 'FIREBASE_SERVICE_ACCOUNT_JSON' '이 프로젝트의 JSON 파일을 확인한 뒤 로컬 편집기에서 열어 Vercel Production에 직접 붙여넣으세요.' 'JSON 파일 확인' {
                $dialog=New-Object Microsoft.Win32.OpenFileDialog
                $dialog.Filter='JSON (*.json)|*.json'
                if(!$dialog.ShowDialog()){ return }
                try {
                    $info=Get-Item -LiteralPath $dialog.FileName
                    if($info.Length -gt 65536){ throw 'invalid' }
                    $key=Get-Content -LiteralPath $dialog.FileName -Raw | ConvertFrom-Json
                    if($key.type -cne 'service_account' -or $key.project_id -cne (Get-Project) -or !$key.private_key){ throw 'invalid' }
                    $Status.Text='프로젝트 ID와 파일 형식 확인 · 내용은 화면이나 로그에 표시하지 않습니다.'
                } catch { $Status.Text='실패 · 이 프로젝트의 서비스 계정 JSON 파일인지 확인하세요.' }
                finally { $key=$null }
            }
            Add-Card 'CRON_SECRET' '생성한 값을 Production에 붙여넣고 클립보드를 비우세요.' '생성 및 복사' {
                $bytes=New-Object byte[] 32
                $random=[Security.Cryptography.RandomNumberGenerator]::Create()
                try { $random.GetBytes($bytes) } finally { $random.Dispose() }
                Copy-Text ([BitConverter]::ToString($bytes).Replace('-','').ToLowerInvariant())
            }
            Add-Input 'Production 주소' $script:origin { param($sender) $script:origin=$sender.Text.Trim(); $script:autoChecks=@('미검증','미검증','미검증'); $script:proof=@{}; $script:passed[4]=$false; $script:passed[5]=$false; Set-Result '확인 대기 · 배포와 승인 도메인을 확인하세요.' $false }
            Add-Confirmation 'Production 배포와 Firebase 승인 도메인 설정을 확인했습니다.'
            Add-Action 'Vercel 가져오기' { Start-Process 'https://vercel.com/new' }
            Add-Action '승인 도메인 설정' { $id=Get-Project; if($id){ Start-Process "https://console.firebase.google.com/project/$id/authentication/settings" } }
            Add-Action '승인 도메인 복사' { $url=Get-Origin; if($url){ Copy-Text ([uri]$url).Host } else { $Status.Text='Vercel Production 주소를 입력하세요.' } }
        }
        4 {
            Add-FieldText '1. 관리자 화면에서 승인할 학교 Google 계정으로 로그인하세요.'
            Add-FieldText '2. Firebase 사용자 목록에서 방금 로그인한 이메일을 대조하고 UID를 복사하세요.'
            Add-FieldText '3. Firestore 데이터에서 컬렉션 admins를 열고 문서 ID로 UID를 입력하세요.'
            Add-Card '컬렉션 ID' 'admins' '복사' { Copy-Text 'admins' }
            Add-Card '승인 필드' 'active · boolean · true' 'active 복사' { Copy-Text 'active' }
            Add-Card '이메일 필드' 'verifiedEmail · string · 로그인 이메일과 정확히 일치' 'verifiedEmail 복사' { Copy-Text 'verifiedEmail' }
            Add-Confirmation '관리자 계정에서 다시 시도 후 화면이 열리고, 미승인 계정은 차단됨을 확인했습니다.'
            Add-Action '관리자 로그인 열기' { $url=Get-Origin; if($url){ Start-Process "$url/admin" } }
            Add-Action '사용자 목록' { $id=Get-Project; if($id){ Start-Process "https://console.firebase.google.com/project/$id/authentication/users" } }
            Add-Action 'Firestore 데이터' { $id=Get-Project; if($id){ Start-Process "https://console.firebase.google.com/project/$id/firestore/databases/-default-/data" } }
        }
        5 {
            Add-FieldText "자동 검사 대상 · $script:origin" $true
            Add-FieldText '담당자 직접 확인' $true
            foreach($label in @('관리자 로그인','관리자 승인','장치 연결','첫 이미지 송출')){
                $box=New-Object Windows.Controls.CheckBox
                $box.Content=$label; $box.Tag=$label; $box.IsChecked=[bool]$script:proof[$label]; $box.Margin='0,0,0,9'
                $box.Add_Checked({ param($sender) $script:proof[$sender.Tag]=$true; Update-Checks })
                $box.Add_Unchecked({ param($sender) $script:proof[$sender.Tag]=$false; Update-Checks })
                [void]$Fields.Children.Add($box)
            }
            Add-Action '운영 주소 검사 / 재시도' {
                $id=Get-Project
                $url=Get-Origin
                $script:autoChecks=@('미검증','미검증','미검증')
                if(!$id -or !$url){ Set-Result '확인 필요 · 4단계에서 올바른 Vercel 주소를 입력하세요.' $false; return }
                try {
                    $null=Invoke-WebRequest $url -UseBasicParsing -TimeoutSec 5 -MaximumRedirection 0
                    $script:autoChecks[0]='성공'
                } catch { $script:autoChecks[0]='실패' }
                try {
                    $cfg=Invoke-RestMethod "$url/api/config" -TimeoutSec 5 -MaximumRedirection 0
                    if($cfg.projectId -cne $id -or $cfg.authDomain -cne "$id.firebaseapp.com"){ throw '프로젝트 불일치' }
                    $script:autoChecks[1]='성공'
                } catch { $script:autoChecks[1]='실패' }
                try {
                    $null=Invoke-WebRequest "$url$($program.Player)" -UseBasicParsing -TimeoutSec 5 -MaximumRedirection 0
                    $script:autoChecks[2]='성공'
                } catch { $script:autoChecks[2]='실패' }
                Update-Checks
            }
        }
        6 {
            $ready=$script:passed -notcontains $false
            if(!$ready){ $TitleText.Text='설치 확인이 남아 있습니다.'; Add-FieldText '모든 필수 확인을 마치면 설치 결과를 저장할 수 있습니다.'; break }
            $Status.Text='완료 · 자동 검사와 담당자 확인을 마쳤습니다.'
            Add-FieldText $script:school $true
            Add-Card '관리자 주소' "$script:origin/admin" '주소 복사' { Copy-Text "$(Get-Origin)/admin" }
            Add-Card '플레이어 주소' "$script:origin/player" '주소 복사' { Copy-Text "$(Get-Origin)/player" }
            Add-FieldText '공개 응답은 자동 검사 결과이며 관리자 승인과 첫 송출은 담당자 확인 결과입니다.'
            Add-Action '관리자 화면' { Start-Process "$($script:origin.TrimEnd('/'))/admin" }
            Add-Action '플레이어 화면' { Start-Process "$($script:origin.TrimEnd('/'))/player" }
            Add-Action '설치 결과 저장' {
                $save=New-Object Microsoft.Win32.SaveFileDialog
                $save.FileName='SIGNAGE-설치결과.txt'; $save.Filter='텍스트 (*.txt)|*.txt'
                if($save.ShowDialog()){
                    @("학교: $script:school","관리자: $(Get-Origin)/admin","플레이어: $(Get-Origin)/player",'자동 검사: 배포 응답, 프로젝트 일치, 플레이어 응답 확인','담당자 확인: 관리자 로그인과 승인, 장치 연결, 첫 이미지 송출') | Set-Content -LiteralPath $save.FileName -Encoding UTF8
                    $Status.Text='설치 결과를 저장했습니다.'
                }
            }
            Add-FieldText '작업이 끝나면 클립보드를 비우고, 내려받은 키 파일은 학교 보안 지침에 따라 정리하세요.'
            Add-Action '클립보드 지우기' { [Windows.Clipboard]::Clear(); $Status.Text = '클립보드를 비웠습니다.' }
        }
    }
    Refresh-Navigation
}
$Help.Add_Click({ Start-Process $guide })
$Back.Add_Click({ if ($script:step -gt 0) { $script:step--; Show-Step } })
$Next.Add_Click({ if($script:step -eq 6){ $window.Close() } elseif($script:passed[$script:step]){ $script:step++; Show-Step } })
$window.Add_SizeChanged({
    $wide = $window.ActualWidth -ge 820
    $Sidebar.Visibility = if ($wide) { 'Visible' } else { 'Collapsed' }
    $SideColumn.Width = if ($wide) { '252' } else { '0' }
})
$window.Add_Closing({ param($sender,$eventArgs) if ($timer.IsEnabled) { $eventArgs.Cancel=$true } })
Show-Step
if ($CaptureDirectory) {
    $window.Show()
    if($Next.IsEnabled){ throw 'Setup navigation should start locked.' }
    $Actions.Children[0].RaiseEvent([Windows.RoutedEventArgs]::new([Windows.Controls.Button]::ClickEvent))
    if($Status.Text -notlike '*학교 이름*' -or $Next.IsEnabled){ throw 'Empty school name must block progression.' }
    $script:step=3
    Show-Step
    $confirmation=$Fields.Children | Where-Object { $_ -is [Windows.Controls.CheckBox] } | Select-Object -First 1
    $confirmation.IsChecked=$true
    if($confirmation.IsChecked -or $Next.IsEnabled){ throw 'Invalid production address must block progression.' }
    $script:step=5
    Show-Step
    foreach($box in $Fields.Children){ if($box -is [Windows.Controls.CheckBox]){ $box.IsChecked=$true } }
    if($Next.IsEnabled){ throw 'Manual checks cannot replace automatic results.' }
    $script:proof=@{}
    $script:messages=@{}
    for ($index=0; $index -lt 7; $index++) {
        $script:step=$index
        Show-Step
        $window.UpdateLayout()
        $bitmap=[Windows.Media.Imaging.RenderTargetBitmap]::new([int]$window.ActualWidth,[int]$window.ActualHeight,96,96,[Windows.Media.PixelFormats]::Pbgra32)
        $bitmap.Render($window)
        $encoder=New-Object Windows.Media.Imaging.PngBitmapEncoder
        $encoder.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($bitmap))
        $stream=[IO.File]::Create((Join-Path $CaptureDirectory "Step-$($index+1).png"))
        try { $encoder.Save($stream) } finally { $stream.Dispose() }
    }
    $window.Close()
} else { [void]$window.ShowDialog() }
