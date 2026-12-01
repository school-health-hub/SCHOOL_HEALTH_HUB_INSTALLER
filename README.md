# School Health Hub 간편 설치 도우미

학교 전자게시판 **BOGUNON SIGNAGE**를 교직원 본인의 계정으로 설치하는 Windows 설치 마법사입니다. School Health Hub · 제작 **쑤캥T**.

![Windows 설치 준비 화면](outputs/Stability-Captures/Step-1.png)

## 설치하기

1. [v1.0.0-beta.1 배포 페이지](https://github.com/school-health-hub/SCHOOL_HEALTH_HUB_INSTALLER/releases/tag/v1.0.0-beta.1)에서 Portable ZIP과 SHA-256 파일을 받습니다.
2. Windows PC에서 ZIP을 모두 풀고 `Start-Installer.cmd`를 더블클릭합니다. 학교 정책이 실행을 제한하면 학교 IT 담당자에게 문의하세요. 이 베타는 코드 서명된 Windows 설치 프로그램이 아니므로 Windows 경고가 나타날 수 있습니다.
3. 화면을 따라 GitHub 개인 비공개 복제본을 만들고 Google 계정으로 로그인합니다. 도우미는 공식 Firebase CLI의 무결성을 확인하고 전용 프로젝트, 웹 앱, Firestore와 보안 규칙을 준비합니다.
4. Vercel 배포, 서버 인증, 최초 관리자 승인과 첫 송출은 [설치 매뉴얼](outputs/Wizard-Guide.md) 및 [SIGNAGE 설치 안내](https://github.com/school-health-hub/BOGUNON_SIGNAGE_TEMPLATE/blob/main/INSTALL.md)를 따라 확인합니다.

Windows PowerShell과 WPF를 사용하는 Portable 베타입니다. 인터넷 연결과 GitHub·Google·Vercel 계정이 필요합니다. 신규 학교 전체 설치는 **NOT VERIFIED**입니다.

Firestore 무료 할당량은 프로젝트당 데이터베이스 한 개에 적용됩니다. Vercel Hobby는 개인·비상업 용도 제한과 사용량 한도가 있으며 학교 운영에 적합한지는 학교 담당자와 확인하세요. [Firebase 요금제](https://firebase.google.com/pricing) · [Vercel Hobby](https://vercel.com/docs/plans/hobby)

설치 문의는 School Health Hub를 소개한 블로그의 문의 채널을 이용해 주세요. 오류를 공유할 때 학교명, 학생 정보, 서비스 계정 키, 토큰, 운영 주소는 가려 주세요.
