@{
    Programs = @(
        @{ Name = 'BOGUNON SIGNAGE'; Enabled = $true; Description = '학교 전자게시판 원격 관리'; Template = 'https://github.com/school-health-hub/BOGUNON_SIGNAGE_TEMPLATE'; Engine = 'Installer.ps1'; Player = '/player' }
        @{ Name = '온라인 보건실'; Enabled = $false }
        @{ Name = '교직원 교육센터'; Enabled = $false }
        @{ Name = '별도검사 도우미'; Enabled = $false }
    )
}
