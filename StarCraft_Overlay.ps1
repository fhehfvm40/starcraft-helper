Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="스타 단축키 &amp; 빌드 가이드"
        Height="560" Width="380"
        WindowStyle="None"
        AllowsTransparency="True"
        Background="#F00B0F19"
        Topmost="True"
        ShowInTaskbar="True"
        BorderBrush="#38BDF8"
        BorderThickness="1"
        WindowStartupLocation="Manual">
    <Grid>
        <Grid.RowDefinitions>
            <RowDefinition Height="36"/>
            <RowDefinition Height="34"/>
            <RowDefinition Height="40"/>
            <RowDefinition Height="32"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="28"/>
        </Grid.RowDefinitions>

        <!-- 상단 헤더 / 드래그 영역 -->
        <Border Name="headerBorder" Grid.Row="0" Background="#1E293B" Cursor="SizeAll">
            <Grid Margin="10,0,6,0">
                <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                    <TextBlock Text="⚡ 스타 가이드 (밀리 &amp; 빨무)" Foreground="#38BDF8" FontWeight="Bold" FontSize="13"/>
                    <TextBlock Name="txtPinStatus" Text=" [상시 고정]" Foreground="#94A3B8" FontSize="11" Margin="6,2,0,0"/>
                </StackPanel>
                <StackPanel Orientation="Horizontal" HorizontalAlignment="Right" VerticalAlignment="Center">
                    <Button Name="btnPin" Content="📌" Width="26" Height="24" Background="Transparent" BorderThickness="0" Foreground="White" FontSize="12" ToolTip="상시 고정 켜기/끄기"/>
                    <Button Name="btnClose" Content="✕" Width="26" Height="24" Background="Transparent" BorderThickness="0" Foreground="#F87171" FontWeight="Bold" FontSize="13" ToolTip="닫기"/>
                </StackPanel>
            </Grid>
        </Border>

        <!-- 메인 모드 탭 (단축키 vs 정석 빌드 vs 빨무 빌드) -->
        <Border Grid.Row="1" Background="#111827" Padding="4,2">
            <UniformGrid Columns="3">
                <Button Name="btnModeKeys" Content="⌨️ 단축키" Margin="2" Background="#1F2937" Foreground="#9CA3AF" BorderThickness="0" FontSize="11" FontWeight="Bold"/>
                <Button Name="btnModeBuilds" Content="📋 정석(밀리)" Margin="2" Background="#1F2937" Foreground="#9CA3AF" BorderThickness="0" FontSize="11" FontWeight="Bold"/>
                <Button Name="btnModeFast" Content="🔥 빠른무한(빨무)" Margin="2" Background="#DC2626" Foreground="White" BorderThickness="0" FontSize="11" FontWeight="Bold"/>
            </UniformGrid>
        </Border>

        <!-- 검색창 -->
        <Border Grid.Row="2" Background="#0F172A" Padding="8,5">
            <TextBox Name="txtSearch" Height="28" Background="#1E293B" Foreground="White" 
                     BorderBrush="#334155" BorderThickness="1" Padding="6,4" FontSize="12"
                     VerticalContentAlignment="Center" ToolTip="검색 (예: 마린, 질럿, 3넥, 4팩, 뮤탈)"/>
        </Border>

        <!-- 종족 필터 탭 버튼 -->
        <Border Grid.Row="3" Background="#0F172A" Padding="6,2">
            <UniformGrid Columns="5">
                <Button Name="tabAll" Content="전체" Margin="2" Background="#334155" Foreground="White" BorderThickness="0" FontSize="11" FontWeight="SemiBold"/>
                <Button Name="tabTerran" Content="테란" Margin="2" Background="#1E293B" Foreground="#60A5FA" BorderThickness="0" FontSize="11" FontWeight="SemiBold"/>
                <Button Name="tabProtoss" Content="토스" Margin="2" Background="#1E293B" Foreground="#FACC15" BorderThickness="0" FontSize="11" FontWeight="SemiBold"/>
                <Button Name="tabZerg" Content="저그" Margin="2" Background="#1E293B" Foreground="#C084FC" BorderThickness="0" FontSize="11" FontWeight="SemiBold"/>
                <Button Name="tabCommon" Content="공통" Margin="2" Background="#1E293B" Foreground="#38BDF8" BorderThickness="0" FontSize="11" FontWeight="SemiBold"/>
            </UniformGrid>
        </Border>

        <!-- 리스트 컨테이너 -->
        <ScrollViewer Grid.Row="4" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled" Margin="4">
            <StackPanel Name="listContainer" Margin="4"/>
        </ScrollViewer>

        <!-- 하단 투명도 조절바 -->
        <Border Grid.Row="5" Background="#1E293B" Padding="10,2">
            <Grid>
                <TextBlock Text="창 투명도" Foreground="#94A3B8" FontSize="10" VerticalAlignment="Center"/>
                <Slider Name="sliderOpacity" Width="120" HorizontalAlignment="Right" Minimum="0.3" Maximum="1.0" Value="0.95" VerticalAlignment="Center"/>
            </Grid>
        </Border>
    </Grid>
</Window>
"@

$reader = [System.Xml.XmlReader]::Create([System.IO.StringReader]::new($xaml))
$window = [System.Windows.Markup.XamlReader]::Load($reader)

# 컨트롤 바인딩
$headerBorder = $window.FindName("headerBorder")
$txtPinStatus = $window.FindName("txtPinStatus")
$btnPin = $window.FindName("btnPin")
$btnClose = $window.FindName("btnClose")
$btnModeKeys = $window.FindName("btnModeKeys")
$btnModeBuilds = $window.FindName("btnModeBuilds")
$btnModeFast = $window.FindName("btnModeFast")
$txtSearch = $window.FindName("txtSearch")
$listContainer = $window.FindName("listContainer")
$sliderOpacity = $window.FindName("sliderOpacity")
$tabAll = $window.FindName("tabAll")
$tabTerran = $window.FindName("tabTerran")
$tabProtoss = $window.FindName("tabProtoss")
$tabZerg = $window.FindName("tabZerg")
$tabCommon = $window.FindName("tabCommon")

# 화면 우측 상단에 배치
$screenWidth = [System.Windows.SystemParameters]::PrimaryScreenWidth
$window.Left = [Math]::Max(10, $screenWidth - 400)
$window.Top = 40

# --- 단축키 데이터 ---
$keyItems = @(
    # 공통
    @{ Race="공통"; Cat="명령"; Name="어택 (공격 이동)"; Key="A" },
    @{ Race="공통"; Cat="명령"; Name="정지 (Stop)"; Key="S" },
    @{ Race="공통"; Cat="명령"; Name="홀드 (위치 고수)"; Key="H" },
    @{ Race="공통"; Cat="명령"; Name="패트롤 (순찰)"; Key="P" },
    @{ Race="공통"; Cat="제어"; Name="부대 지정"; Key="Ctrl + 1~0" },
    @{ Race="공통"; Cat="제어"; Name="부대 호출 (2번 점프)"; Key="1~0" },
    @{ Race="공통"; Cat="제어"; Name="화면 지정 / 이동"; Key="Shift+F2~F4 / F2~F4" },

    # 테란
    @{ Race="테란"; Cat="건물(B)"; Name="커맨드 센터"; Key="B → C" },
    @{ Race="테란"; Cat="건물(B)"; Name="서플라이 디포"; Key="B → S" },
    @{ Race="테란"; Cat="건물(B)"; Name="배럭스"; Key="B → B" },
    @{ Race="테란"; Cat="건물(B)"; Name="리파이너리 (가스)"; Key="B → R" },
    @{ Race="테란"; Cat="건물(B)"; Name="엔지니어링 베이"; Key="B → E" },
    @{ Race="테란"; Cat="건물(B)"; Name="미사일 터렛"; Key="B → T" },
    @{ Race="테란"; Cat="건물(B)"; Name="벙커"; Key="B → U" },
    @{ Race="테란"; Cat="건물(B)"; Name="아카데미"; Key="B → A" },
    @{ Race="테란"; Cat="건물(V)"; Name="팩토리"; Key="V → F" },
    @{ Race="테란"; Cat="건물(V)"; Name="스타포트"; Key="V → S" },
    @{ Race="테란"; Cat="건물(V)"; Name="사이언스 퍼실리티"; Key="V → I" },
    @{ Race="테란"; Cat="건물(V)"; Name="아머리"; Key="V → A" },
    @{ Race="테란"; Cat="유닛"; Name="SCV (일꾼)"; Key="S" },
    @{ Race="테란"; Cat="유닛"; Name="마린"; Key="M" },
    @{ Race="테란"; Cat="유닛"; Name="메딕"; Key="C" },
    @{ Race="테란"; Cat="유닛"; Name="벌처"; Key="V" },
    @{ Race="테란"; Cat="유닛"; Name="시즈 탱크"; Key="T" },
    @{ Race="테란"; Cat="유닛"; Name="골리앗"; Key="G" },
    @{ Race="테란"; Cat="유닛"; Name="레이스"; Key="W" },
    @{ Race="테란"; Cat="유닛"; Name="드랍쉽"; Key="D" },
    @{ Race="테란"; Cat="유닛"; Name="사이언스 베슬"; Key="V" },
    @{ Race="테란"; Cat="유닛"; Name="배틀크루저"; Key="B" },
    @{ Race="테란"; Cat="기술"; Name="시즈 모드 (복귀:D)"; Key="O" },
    @{ Race="테란"; Cat="기술"; Name="스파이더 마인"; Key="I" },
    @{ Race="테란"; Cat="기술"; Name="스팀팩"; Key="T" },
    @{ Race="테란"; Cat="기술"; Name="스캔 (컴샛)"; Key="S" },
    @{ Race="테란"; Cat="기술"; Name="이레디에이트"; Key="I" },
    @{ Race="테란"; Cat="기술"; Name="EMP 충격파"; Key="E" },

    # 프로토스
    @{ Race="토스"; Cat="건물(B)"; Name="넥서스"; Key="B → C" },
    @{ Race="토스"; Cat="건물(B)"; Name="파일런"; Key="B → P" },
    @{ Race="토스"; Cat="건물(B)"; Name="게이트웨이"; Key="B → G" },
    @{ Race="토스"; Cat="건물(B)"; Name="어시밀레이터 (가스)"; Key="B → A" },
    @{ Race="토스"; Cat="건물(B)"; Name="포지"; Key="B → F" },
    @{ Race="토스"; Cat="건물(B)"; Name="포톤 캐논"; Key="B → C" },
    @{ Race="토스"; Cat="건물(B)"; Name="사이버네틱스 코어"; Key="B → B" },
    @{ Race="토스"; Cat="건물(V)"; Name="로보틱스"; Key="V → R" },
    @{ Race="토스"; Cat="건물(V)"; Name="스타게이트"; Key="V → S" },
    @{ Race="토스"; Cat="건물(V)"; Name="시타델 오브 아둔"; Key="V → C" },
    @{ Race="토스"; Cat="건물(V)"; Name="로보틱스 서포트"; Key="V → B" },
    @{ Race="토스"; Cat="건물(V)"; Name="템플러 아카이브"; Key="V → A" },
    @{ Race="토스"; Cat="유닛"; Name="프로브 (일꾼)"; Key="P" },
    @{ Race="토스"; Cat="유닛"; Name="질럿"; Key="Z" },
    @{ Race="토스"; Cat="유닛"; Name="드라군"; Key="D" },
    @{ Race="토스"; Cat="유닛"; Name="하이 템플러"; Key="T" },
    @{ Race="토스"; Cat="유닛"; Name="다크 템플러"; Key="K" },
    @{ Race="토스"; Cat="유닛"; Name="셔틀"; Key="S" },
    @{ Race="토스"; Cat="유닛"; Name="리버"; Key="V" },
    @{ Race="토스"; Cat="유닛"; Name="옵저버"; Key="O" },
    @{ Race="토스"; Cat="유닛"; Name="커세어"; Key="O" },
    @{ Race="토스"; Cat="유닛"; Name="캐리어"; Key="C" },
    @{ Race="토스"; Cat="유닛"; Name="아비터"; Key="A" },
    @{ Race="토스"; Cat="기술"; Name="사이오닉 스톰"; Key="T" },
    @{ Race="토스"; Cat="기술"; Name="아칸 합체"; Key="C" },
    @{ Race="토스"; Cat="기술"; Name="스캐럽 충전 (리버)"; Key="O" },
    @{ Race="토스"; Cat="기술"; Name="인터셉터 (캐리어)"; Key="I" },
    @{ Race="토스"; Cat="기술"; Name="스테이시스 (얼리기)"; Key="T" },
    @{ Race="토스"; Cat="기술"; Name="리콜"; Key="R" },

    # 저그
    @{ Race="저그"; Cat="건물(B)"; Name="해처리"; Key="B → H" },
    @{ Race="저그"; Cat="건물(B)"; Name="크립 콜로니"; Key="B → C" },
    @{ Race="저그"; Cat="건물(B)"; Name="스포닝 풀"; Key="B → S" },
    @{ Race="저그"; Cat="건물(B)"; Name="익스트랙터 (가스)"; Key="B → E" },
    @{ Race="저그"; Cat="건물(B)"; Name="에볼루션 챔버"; Key="B → V" },
    @{ Race="저그"; Cat="건물(B)"; Name="성큰 콜로니 변태"; Key="U" },
    @{ Race="저그"; Cat="건물(V)"; Name="히드라리스크 덴"; Key="V → D" },
    @{ Race="저그"; Cat="건물(V)"; Name="스파이어"; Key="V → S" },
    @{ Race="저그"; Cat="건물(V)"; Name="퀸즈 네스트"; Key="V → Q" },
    @{ Race="저그"; Cat="건물(V)"; Name="디파일러 마운드"; Key="V → D" },
    @{ Race="저그"; Cat="건물(V)"; Name="울트라리스크 케이번"; Key="V → U" },
    @{ Race="저그"; Cat="라바(S)"; Name="드론 (일꾼)"; Key="S → D" },
    @{ Race="저그"; Cat="라바(S)"; Name="오버로드"; Key="S → O" },
    @{ Race="저그"; Cat="라바(S)"; Name="저글링"; Key="S → Z" },
    @{ Race="저그"; Cat="라바(S)"; Name="히드라리스크"; Key="S → H" },
    @{ Race="저그"; Cat="라바(S)"; Name="뮤탈리스크"; Key="S → M" },
    @{ Race="저그"; Cat="라바(S)"; Name="스커지"; Key="S → S" },
    @{ Race="저그"; Cat="라바(S)"; Name="울트라리스크"; Key="S → U" },
    @{ Race="저그"; Cat="라바(S)"; Name="디파일러"; Key="S → F" },
    @{ Race="저그"; Cat="기술"; Name="럴커 변태 (히드라)"; Key="L" },
    @{ Race="저그"; Cat="기술"; Name="버로우 (땅파기)"; Key="U" },
    @{ Race="저그"; Cat="기술"; Name="다크 스웜"; Key="W" },
    @{ Race="저그"; Cat="기술"; Name="플레이그"; Key="G" },
    @{ Race="저그"; Cat="기술"; Name="컨슘 (마나 회복)"; Key="C" }
)

# --- 밀리(정석) 빌드 ---
$meleeBuilds = @(
    @{
        Race = "테란"
        Title = "1배럭 더블 (대 저그전/토스전 정석)"
        Desc = "안정적으로 앞마당을 먹으며 빠르게 자원을 활성화하는 대표 국밥 빌드"
        Steps = @(
            "9/10 : 서플라이 디포",
            "11/18 : 배럭스 건설",
            "12/18 : 정찰 (SCV 파견)",
            "14/18 : 마린 1기 생산",
            "15/18 : 커맨드 센터 (앞마당 앞마당)",
            "16/18 : 벙커 건설 (앞마당 입구 수비)",
            "16/18 : 2번째 서플라이 디포",
            "17/18 : 리파이너리 (가스 채취)",
            "이후 : 팩토리 → 아카데미 또는 스타포트 연계"
        )
    },
    @{
        Race = "테란"
        Title = "원팩 원스타 (대 토스전 / 게릴라)"
        Desc = "빠른 드랍쉽과 탱크/벌처로 상대 진영을 흔들거나 수송 기습을 노리는 빌드"
        Steps = @(
            "9/10 : 서플라이 디포",
            "11/18 : 배럭스 건설",
            "12/18 : 가스 (리파이너리)",
            "15/18 : 팩토리 건설 & 서플라이 디포",
            "팩토리 완성 즉시 : 스타포트 건설 + 애드온(머신샵)",
            "머신샵 완성 : 마인 / 속업 연구, 시즈모드",
            "스타포트 완성 : 드랍쉽 생산",
            "탱크 2기 + 벌처 탑승 후 상대 본진/앞마당 기습 드랍"
        )
    },
    @{
        Race = "테란"
        Title = "투팩토리 타이밍 러시 (대 토스전 공격형)"
        Desc = "앞마당 전 빠른 2팩토리에서 탱크 마인 벌처를 모아 앞마당 토스를 압박"
        Steps = @(
            "9/10 : 서플라이 디포",
            "11/18 : 배럭스 & 12 가스",
            "15/18 : 팩토리 1개 건설",
            "17/18 : 서플라이 디포",
            "팩토리 완성 즉시 : 2번째 팩토리 + 1머신샵",
            "마인 개발 완료 및 시즈 탱크 2~3기 타이밍에 진출"
        )
    },
    @{
        Race = "토스"
        Title = "원게이트 더블 (대 테란전 정석)"
        Desc = "드라군으로 입구를 수비하며 앞마당 넥서스를 빠르게 올리는 정석 빌드"
        Steps = @(
            "8/9 : 파일런",
            "10/18 : 게이트웨이",
            "11/18 : 어시밀레이터 (가스)",
            "13/18 : 사이버네틱스 코어",
            "14/18 : 질럿 1기 생산 (정찰 겸 수비)",
            "15/18 : 2번째 파일런",
            "코어 완성 즉시 : 드라군 생산 + 사거리 사업 연구",
            "20/26 : 앞마당 넥서스 소환",
            "23/26 : 로보틱스 퍼실리티 건설 (옵저버 테크)"
        )
    },
    @{
        Race = "토스"
        Title = "포지 더블넥서스 (대 저그전 국민 빌드)"
        Desc = "앞마당에 포지와 캐논을 지어 저글링을 막고 안전하게 멀티를 활성화"
        Steps = @(
            "8/9 : 파일런 (앞마당 입구 부근 심시티)",
            "9/10 : 프로브 정찰",
            "10/18 : 포지 건설",
            "12/18 : 앞마당 넥서스 소환",
            "13/18 : 포톤 캐논 1~2개 소환 (저글링 난입 차단)",
            "14/18 : 게이트웨이 & 15 파일런",
            "16/18 : 가스(어시밀레이터) → 코어 → 스타게이트 (커세어)"
        )
    },
    @{
        Race = "토스"
        Title = "다크 템플러 기습 (전 종족전 깜짝 카드)"
        Desc = "빠른 아둔-템플러 아카이브로 탐지기가 없는 상대를 찌르는 날빌/전략"
        Steps = @(
            "8/9 : 파일런",
            "10/18 : 게이트웨이 & 11 가스 (일꾼 3기)",
            "13/18 : 사이버네틱스 코어",
            "15/18 : 파일런 & 드라군 1기",
            "코어 완성 : 시타델 오브 아둔",
            "아둔 완성 : 템플러 아카이브 건설",
            "아카이브 완성 즉시 : 다크 템플러 2기 동시 생산 후 상대 본진 침투"
        )
    },
    @{
        Race = "저그"
        Title = "12앞마당 (12앞 해처리 - 만능 정석)"
        Desc = "초반 미네랄을 모아 앞마당에 2번째 해처리를 펴는 저그의 기본이자 핵심"
        Steps = @(
            "9/9 : 오버로드 생산",
            "12/18 : 앞마당 해처리 건설",
            "11/18 : 스포닝 풀 건설",
            "11/18 : 가스 (익스트랙터)",
            "풀 완성 시점 : 저글링 4~6기 생산 (정찰 & 입구 수비)",
            "가스 100 : 레어(Lair) 업그레이드 또는 발업",
            "레어 완성 : 스파이어(뮤탈리스크) 테크"
        )
    },
    @{
        Race = "저그"
        Title = "9드론 스포닝풀 (대 저그전/초반 공격형)"
        Desc = "빠른 저글링으로 상대방 일꾼을 잡거나 초반 허를 찌르는 속도전 빌드"
        Steps = @(
            "9/9 : 스포닝 풀 즉시 건설 (드론 9기 상태)",
            "8/9 : 드론 1기 추가",
            "9/9 : 오버로드 생산",
            "풀 완성 즉시 : 저글링 6기(3알) 동시 생산",
            "저글링 달려서 상대 기지 압박",
            "이후 상황 보며 앞마당 해처리 또는 가스 채취"
        )
    },
    @{
        Race = "저그"
        Title = "5뮤탈/9뮤탈 올인 및 짤짤이 (대 테란/토스)"
        Desc = "빠른 스파이어 후 뮤탈리스크 컨트롤로 SCV 및 마린을 갉아먹는 빌드"
        Steps = @(
            "12/18 : 앞마당 해처리",
            "11/18 : 스포닝 풀",
            "11/18 : 익스트랙터",
            "스포닝풀 완성 : 저글링 4기 + 레어 업그레이드",
            "레어 50% 진행 : 3번째 해처리 추가",
            "레어 완성 즉시 : 스파이어 건설 + 라바 모으기",
            "스파이어 완성 즉시 : 뮤탈리스크 6~9기 한 번에 부화 후 짤짤이 공격"
        )
    }
)

# --- 빠른무한(빨무) 빌드 ---
$fastBuilds = @(
    # 프로토스 빨무
    @{
        Race = "토스"
        Title = "⭐ 인피쉰식 정석 4게이트 → 8게이트 하이템플러"
        Desc = "빨무 최고봉 인피쉰의 프로토스 메인 정석! 초반 4게이트 질럿 수비 후 빠른 발업+공업, 8게이트 확장과 스톰/셔틀 견제로 게임을 지배"
        Steps = @(
            "8/9 : 파일런 (넥서스와 살짝 거리 두고 심시티 고려)",
            "10/18 : 1게이트 + 2번째 파일런",
            "12/18 : 2게이트 추가 (총 4게이트웨이 체제 완성)",
            "4게이트 완성 즉시 질럿 4기 연속 생산 + 파일런/포지(캐논 1~2개 입구 수비)",
            "질럿으로 중앙 압박 & 수비하며 가스 채취 → 코어 → 아둔 소환",
            "아둔 완성 : 질럿 발업(속업) + 템플러 아카이브 + 포지 공1업",
            "미네랄 모이는 대로 게이트웨이 8개까지 폭발적 증설",
            "하이템플러(스톰) + 발업질럿 대부대 폭격 + 로보틱스(속업셔틀 2질럿 2템플러 드랍)"
        )
    },
    @{
        Race = "토스"
        Title = "빨무 3넥서스 운영 (안정형 토스 정석)"
        Desc = "프로브 펌핑과 자원력을 극대화하여 중후반 물량전을 압도하는 국밥 운영"
        Steps = @(
            "8/9 : 파일런 1개 소환",
            "9/18 : 프로브 1기 생산 즉시 미네랄 400 모으기",
            "13/18 : 2번째 넥서스 소환 (본진 미네랄 뒤편)",
            "16/18 : 3번째 넥서스 소환 (트리플 넥서스)",
            "17/18 : 파일런 추가 + 포지 1개 건설 (입구 캐논 2~3개 방어)",
            "포지 완성 : 게이트웨이 4~6개 동시 증설 + 가스 채취",
            "이후 코어 → 아둔/로보틱스 올리며 질럿/드라군 쏟아내기"
        )
    },
    @{
        Race = "토스"
        Title = "빨무 4게이트 질럿 러시 (초반 압박형)"
        Desc = "초반 빠른 4게이트웨이에서 질럿을 쏟아부어 상대 일꾼을 털거나 한 명 아웃"
        Steps = @(
            "8/9 : 파일런",
            "9/18 : 1게이트웨이",
            "10/18 : 2게이트웨이",
            "11/18 : 3게이트, 4게이트웨이 연속 소환",
            "12/18 : 파일런 2개 연속 추가 (인구 막힘 방지)",
            "게이트 완성 즉시 질럿 4기 동시 펌핑 후 팀원과 함께 1명 집중 공격",
            "공격 성공 후 2~3번째 넥서스 올리며 운영 전환"
        )
    },
    @{
        Race = "토스"
        Title = "빨무 패스트 다크 / 리버 드랍 (전략형)"
        Desc = "탐지기가 늦는 테란이나 해처리 위주 저그 본진을 단숨에 초토화"
        Steps = @(
            "8/9 : 파일런 & 10 게이트웨이",
            "11/18 : 가스 (어시밀레이터 일꾼 3마리)",
            "13/18 : 코어 & 파일런",
            "코어 완성 즉시 : 시타델 오브 아둔 (또는 로보틱스)",
            "아둔 완성 : 템플러 아카이브 건설 + 2게이트 추가",
            "다크 템플러 4기 생산하여 상대 방어 없는 기지 난입"
        )
    },

    # 테란 빨무
    @{
        Race = "테란"
        Title = "⭐ 인피쉰식 3배럭 바이오닉 → 메카닉(탱크) 전환"
        Desc = "인피쉰 테란의 교과서! 초반 3배럭 마메로 아군 지원 및 센터를 굳히고, 폭발적인 팩토리 전환으로 시즈탱크 라인을 형성해 한타를 끝내는 빌드"
        Steps = @(
            "8/10 : 서플라이 디포",
            "9/18 : 1배럭스 건설",
            "11/18 : 2배럭, 3배럭스 연속 추가 (총 3배럭)",
            "12/18 : 가스(리파이너리) 채취 + 아카데미 건설",
            "아카데미 완성 : 스팀팩 & 사업 연구 + 마린 1부대 & 메딕 2~4기 동시 생산",
            "마린 메딕으로 초반 저글링/질럿 완벽 방어 및 센터 주도권 장악",
            "자원 남는 대로 팩토리 4~6개 단숨에 늘리며 애드온(시즈모드)",
            "탱크 6~8기 이상 모이면 아군 토스 질럿/스톰과 합세해 센터 고속 전진"
        )
    },
    @{
        Race = "테란"
        Title = "빨무 4팩토리 골탱 (테란 대표 국민 빌드)"
        Desc = "빠른 4팩토리에서 골리앗과 시즈탱크를 모아 단단하게 진출하는 표준 빌드"
        Steps = @(
            "9/10 : 서플라이 디포",
            "11/18 : 배럭스 & 12 가스 채취",
            "15/18 : 팩토리 건설",
            "팩토리 완성 즉시 : 머신샵(애드온) + 팩토리 3개 추가 (총 4팩토리)",
            "서플라이 2개씩 미리 건설 (인구수 트이기)",
            "머신샵 완성 : 탱크 시즈모드 & 마인 업그레이드",
            "아머리 2개 건설하여 공/방 더블 업그레이드 가동",
            "시즈탱크 4~6기 + 골리앗 1부대 조합으로 전진 라인 구축"
        )
    },
    @{
        Race = "테란"
        Title = "빨무 2커맨드 패스트 배틀크루저 (공중전)"
        Desc = "초반 입구를 벙커와 탱크로 단단히 걸어잠그고 빠른 야마토 배틀로 제공권 장악"
        Steps = @(
            "9/10 : 서플라이 & 11 배럭스",
            "13/18 : 2번째 커맨드 센터 (자원 펌핑용)",
            "14/18 : 가스 2개(빨무 맵 특성상) 모두 채취",
            "16/18 : 팩토리 1개 → 완성 즉시 스타포트 3개 동시 건설",
            "사이언스 퍼실리티 + 피직스 랩(물리실) 건설",
            "스타포트 3개에서 배틀크루저 동시 생산 + 야마토 포 연구",
            "입구는 벙커 2개 + 시즈탱크 2~3기로 절대 방어"
        )
    },

    # 저그 빨무
    @{
        Race = "저그"
        Title = "⭐ 인피쉰식 노저글링 째기 (9드론 2해처리 → 6해처리 폭발)"
        Desc = "초반 저글링을 생략하고 9드론 2해처리-스포닝-3해처리-최소 성큰으로 극단적 자원 펌핑 후 히드라/뮤탈을 쓰나미처럼 쏟아내는 인피쉰 저그 정석"
        Steps = @(
            "9/9 : 9드론까지 일꾼만 생산",
            "인구수 9 : 2번째 해처리 본진에 건설 (오버로드보다 해처리 우선!)",
            "인구수 9~10 : 오버로드 1기 생산 + 스포닝 풀 건설",
            "인구수 10~11 : 3번째 해처리 건설 + 크립 콜로니(성큰 1~2개 최소 수비)",
            "저글링은 전혀 안 뽑거나 1알만 생산하고 드론 20기까지 풀 펌핑",
            "인구수 23 : 가스 3개 동시 채취 시작",
            "미네랄 300원 모일 때마다 해처리 6~7개까지 증설",
            "가스 모이면 2히드라덴 + 2챔버(공방업)로 땡히드라 폭격 or 스파이어 뮤탈 전환"
        )
    },
    @{
        Race = "저그"
        Title = "빨무 3해처리 스파이어 (뮤탈리스크 폭격)"
        Desc = "빨무 저그의 꽃. 빠른 가스와 3해처리 라바에서 뮤탈을 뽑아 공중 장악"
        Steps = @(
            "9/9 : 오버로드",
            "12/18 : 2번째 해처리 (본진 자원 근처)",
            "13/18 : 스포닝 풀 & 익스트랙터(가스)",
            "14/18 : 3번째 해처리 추가 (총 3해처리)",
            "스포닝 풀 완성 즉시 : 레어(Lair) 업그레이드 + 저글링 4기(수비용)",
            "레어 완성 즉시 : 스파이어 건설 + 가스 일꾼 풀 채취",
            "스파이어 완성 타이밍 : 라바를 모아뒀다가 뮤탈 9~11기 한번에 생산",
            "적 일꾼 짤짤이 및 팀원과 합세해 공중 제압"
        )
    },
    @{
        Race = "저그"
        Title = "빨무 5해처리 땡히드라 물량 (지상 압도)"
        Desc = "뮤탈 대신 빠르게 5~7해처리를 늘려 끊임없이 쏟아지는 히드라 물량전"
        Steps = @(
            "9/9 : 오버로드",
            "12/18 : 2해처리 & 13 스포닝 풀",
            "14/18 : 3해처리 & 15 가스 채취",
            "16/18 : 히드라리스크 덴 건설",
            "18/26 : 4번째, 5번째 해처리 연속 추가",
            "히드라 덴 완성 : 사업(사거리) & 발업(이속) 연구",
            "해처리마다 오버로드와 히드라를 쉬지 않고 찍어내어 지상군 진출"
        )
    }
)

$currentMode = "Fast" # Keys, Melee, Fast
$currentFilter = "전체"
$practiceCounts = @{}

function Update-Display {
    $listContainer.Children.Clear()
    $q = $txtSearch.Text.Trim().ToLower()

    if ($currentMode -eq "Keys") {
        # 단축키 리스트
        foreach ($it in $keyItems) {
            if ($currentFilter -ne "전체" -and $it.Race -ne $currentFilter) { continue }
            if ($q) {
                $match = ($it.Name.ToLower().Contains($q)) -or 
                         ($it.Key.ToLower().Contains($q)) -or 
                         ($it.Cat.ToLower().Contains($q)) -or
                         ($it.Race.ToLower().Contains($q))
                if (-not $match) { continue }
            }

            $border = New-Object System.Windows.Controls.Border
            $border.Background = New-Object System.Windows.Media.SolidColorBrush([System.Windows.Media.Color]::FromArgb(220, 21, 28, 44))
            $border.CornerRadius = New-Object System.Windows.CornerRadius(4)
            $border.Margin = New-Object System.Windows.Thickness(0, 0, 0, 4)
            $border.Padding = New-Object System.Windows.Thickness(8, 6, 8, 6)

            $dock = New-Object System.Windows.Controls.DockPanel

            $keyBorder = New-Object System.Windows.Controls.Border
            $keyBorder.Background = New-Object System.Windows.Media.SolidColorBrush([System.Windows.Media.Color]::FromArgb(255, 30, 41, 59))
            $keyBorder.BorderBrush = New-Object System.Windows.Media.SolidColorBrush([System.Windows.Media.Color]::FromArgb(255, 71, 85, 105))
            $keyBorder.BorderThickness = New-Object System.Windows.Thickness(1)
            $keyBorder.CornerRadius = New-Object System.Windows.CornerRadius(4)
            $keyBorder.Padding = New-Object System.Windows.Thickness(6, 2, 6, 2)
            [System.Windows.Controls.DockPanel]::SetDock($keyBorder, [System.Windows.Controls.Dock]::Right)

            $keyText = New-Object System.Windows.Controls.TextBlock
            $keyText.Text = $it.Key
            $keyText.Foreground = [System.Windows.Media.Brushes]::White
            $keyText.FontWeight = [System.Windows.FontWeights]::Bold
            $keyText.FontSize = 11
            $keyBorder.Child = $keyText
            [void]$dock.Children.Add($keyBorder)

            $sp = New-Object System.Windows.Controls.StackPanel
            $sp.Orientation = [System.Windows.Controls.Orientation]::Horizontal
            
            $badge = New-Object System.Windows.Controls.TextBlock
            $badge.Text = "[" + $it.Race + "] "
            $badge.FontSize = 11
            $badge.FontWeight = [System.Windows.FontWeights]::SemiBold
            if ($it.Race -eq "테란") { $badge.Foreground = [System.Windows.Media.Brushes]::CornflowerBlue }
            elseif ($it.Race -eq "토스") { $badge.Foreground = [System.Windows.Media.Brushes]::Gold }
            elseif ($it.Race -eq "저그") { $badge.Foreground = [System.Windows.Media.Brushes]::MediumOrchid }
            else { $badge.Foreground = [System.Windows.Media.Brushes]::SkyBlue }
            [void]$sp.Children.Add($badge)

            $title = New-Object System.Windows.Controls.TextBlock
            $title.Text = $it.Name
            $title.Foreground = [System.Windows.Media.Brushes]::WhiteSmoke
            $title.FontSize = 12
            $title.VerticalAlignment = [System.Windows.VerticalAlignment]::Center
            [void]$sp.Children.Add($title)

            [void]$dock.Children.Add($sp)
            $border.Child = $dock
            [void]$listContainer.Children.Add($border)
        }
    } else {
        # 빌드 리스트 (정석 또는 빨무)
        $targetList = if ($currentMode -eq "Fast") { $fastBuilds } else { $meleeBuilds }

        foreach ($b in $targetList) {
            if ($currentFilter -ne "전체" -and $b.Race -ne $currentFilter) { continue }
            if ($q) {
                $allText = ($b.Title + " " + $b.Desc + " " + ($b.Steps -join " ")).ToLower()
                if (-not $allText.Contains($q)) { continue }
            }

            $card = New-Object System.Windows.Controls.Border
            $card.Background = New-Object System.Windows.Media.SolidColorBrush([System.Windows.Media.Color]::FromArgb(235, 17, 24, 39))
            $card.BorderThickness = New-Object System.Windows.Thickness(1)
            if ($b.Race -eq "테란") { $card.BorderBrush = [System.Windows.Media.Brushes]::DodgerBlue }
            elseif ($b.Race -eq "토스") { $card.BorderBrush = [System.Windows.Media.Brushes]::Gold }
            else { $card.BorderBrush = [System.Windows.Media.Brushes]::MediumPurple }
            $card.CornerRadius = New-Object System.Windows.CornerRadius(6)
            $card.Margin = New-Object System.Windows.Thickness(0, 0, 0, 10)
            $card.Padding = New-Object System.Windows.Thickness(10, 8, 10, 8)

            $cardSp = New-Object System.Windows.Controls.StackPanel

            # 제목줄
            $titleSp = New-Object System.Windows.Controls.StackPanel
            $titleSp.Orientation = [System.Windows.Controls.Orientation]::Horizontal
            $raceBadge = New-Object System.Windows.Controls.TextBlock
            $raceBadge.Text = "[" + $b.Race + "] "
            $raceBadge.FontWeight = [System.Windows.FontWeights]::Bold
            $raceBadge.FontSize = 12
            if ($b.Race -eq "테란") { $raceBadge.Foreground = [System.Windows.Media.Brushes]::CornflowerBlue }
            elseif ($b.Race -eq "토스") { $raceBadge.Foreground = [System.Windows.Media.Brushes]::Gold }
            else { $raceBadge.Foreground = [System.Windows.Media.Brushes]::MediumOrchid }
            [void]$titleSp.Children.Add($raceBadge)

            $titleText = New-Object System.Windows.Controls.TextBlock
            $titleText.Text = $b.Title
            $titleText.FontWeight = [System.Windows.FontWeights]::Bold
            $titleText.FontSize = 12
            $titleText.Foreground = [System.Windows.Media.Brushes]::White
            [void]$titleSp.Children.Add($titleText)
            [void]$cardSp.Children.Add($titleSp)

            # 설명줄
            $descText = New-Object System.Windows.Controls.TextBlock
            $descText.Text = $b.Desc
            $descText.FontSize = 10.5
            $descText.Foreground = [System.Windows.Media.Brushes]::LightGray
            $descText.Margin = New-Object System.Windows.Thickness(0, 2, 0, 6)
            $descText.TextWrapping = [System.Windows.TextWrapping]::Wrap
            [void]$cardSp.Children.Add($descText)

            # 단계 리스트 (체크박스형)
            $stepBox = New-Object System.Windows.Controls.Border
            $stepBox.Background = New-Object System.Windows.Media.SolidColorBrush([System.Windows.Media.Color]::FromArgb(200, 15, 23, 42))
            $stepBox.CornerRadius = New-Object System.Windows.CornerRadius(4)
            $stepBox.Padding = New-Object System.Windows.Thickness(8, 6, 8, 6)
            $stepSp = New-Object System.Windows.Controls.StackPanel
            $checkBoxList = New-Object System.Collections.Generic.List[System.Windows.Controls.CheckBox]

            for ($i = 0; $i -lt $b.Steps.Count; $i++) {
                $chk = New-Object System.Windows.Controls.CheckBox
                $chk.Content = $b.Steps[$i]
                $chk.FontSize = 11
                $chk.Foreground = [System.Windows.Media.Brushes]::GhostWhite
                $chk.Margin = New-Object System.Windows.Thickness(0, 2, 0, 2)
                $chk.Cursor = [System.Windows.Input.Cursors]::Hand
                
                # 체크 시 취소선 효과
                $chk.Add_Checked({
                    $this.Foreground = [System.Windows.Media.Brushes]::Gray
                })
                $chk.Add_Unchecked({
                    $this.Foreground = [System.Windows.Media.Brushes]::GhostWhite
                })

                [void]$checkBoxList.Add($chk)
                [void]$stepSp.Children.Add($chk)
            }
            $stepBox.Child = $stepSp
            [void]$cardSp.Children.Add($stepBox)

            # 연습 횟수 바
            $bTitle = $b.Title
            if (-not $script:practiceCounts.ContainsKey($bTitle)) {
                $script:practiceCounts[$bTitle] = 0
            }

            $barDock = New-Object System.Windows.Controls.DockPanel
            $barDock.Margin = New-Object System.Windows.Thickness(0, 6, 0, 0)

            $btnGroup = New-Object System.Windows.Controls.StackPanel
            $btnGroup.Orientation = [System.Windows.Controls.Orientation]::Horizontal
            [System.Windows.Controls.DockPanel]::SetDock($btnGroup, [System.Windows.Controls.Dock]::Right)

            $btnPlus = New-Object System.Windows.Controls.Button
            $btnPlus.Content = "완료 +1"
            $btnPlus.Background = New-Object System.Windows.Media.SolidColorBrush([System.Windows.Media.Color]::FromArgb(255, 2, 132, 199))
            $btnPlus.Foreground = [System.Windows.Media.Brushes]::White
            $btnPlus.BorderThickness = New-Object System.Windows.Thickness(0)
            $btnPlus.FontSize = 10
            $btnPlus.FontWeight = [System.Windows.FontWeights]::Bold
            $btnPlus.Padding = New-Object System.Windows.Thickness(6, 2, 6, 2)
            $btnPlus.Margin = New-Object System.Windows.Thickness(0, 0, 4, 0)
            $btnPlus.Cursor = [System.Windows.Input.Cursors]::Hand

            $btnReset = New-Object System.Windows.Controls.Button
            $btnReset.Content = "초기화"
            $btnReset.Background = New-Object System.Windows.Media.SolidColorBrush([System.Windows.Media.Color]::FromArgb(255, 51, 65, 85))
            $btnReset.Foreground = [System.Windows.Media.Brushes]::LightGray
            $btnReset.BorderThickness = New-Object System.Windows.Thickness(0)
            $btnReset.FontSize = 10
            $btnReset.Padding = New-Object System.Windows.Thickness(6, 2, 6, 2)
            $btnReset.Cursor = [System.Windows.Input.Cursors]::Hand

            [void]$btnGroup.Children.Add($btnPlus)
            [void]$btnGroup.Children.Add($btnReset)
            [void]$barDock.Children.Add($btnGroup)

            $countTxt = New-Object System.Windows.Controls.TextBlock
            $countTxt.Text = "🎯 연습: " + $script:practiceCounts[$bTitle] + "회"
            $countTxt.FontSize = 11
            $countTxt.Foreground = [System.Windows.Media.Brushes]::SkyBlue
            $countTxt.FontWeight = [System.Windows.FontWeights]::Bold
            $countTxt.VerticalAlignment = [System.Windows.VerticalAlignment]::Center
            [void]$barDock.Children.Add($countTxt)

            # 이벤트 핸들러
            $cBoxes = $checkBoxList
            $cTxt = $countTxt
            $btnPlus.Add_Click({
                $script:practiceCounts[$bTitle] += 1
                $cTxt.Text = "🎯 연습: " + $script:practiceCounts[$bTitle] + "회"
                foreach ($c in $cBoxes) { $c.IsChecked = $false }
            })
            $btnReset.Add_Click({
                $script:practiceCounts[$bTitle] = 0
                $cTxt.Text = "🎯 연습: 0회"
                foreach ($c in $cBoxes) { $c.IsChecked = $false }
            })

            [void]$cardSp.Children.Add($barDock)

            $card.Child = $cardSp
            [void]$listContainer.Children.Add($card)
        }
    }
}

# 창 드래그 이동
$headerBorder.Add_MouseLeftButtonDown({
    param($s, $e)
    $window.DragMove()
})

$btnClose.Add_Click({ $window.Close() })

$btnPin.Add_Click({
    $window.Topmost = -not $window.Topmost
    if ($window.Topmost) {
        $btnPin.Content = "📌"
        $txtPinStatus.Text = " [상시 고정]"
        $txtPinStatus.Foreground = [System.Windows.Media.Brushes]::SkyBlue
    } else {
        $btnPin.Content = "📍"
        $txtPinStatus.Text = " [고정 해제]"
        $txtPinStatus.Foreground = [System.Windows.Media.Brushes]::Gray
    }
})

$sliderOpacity.Add_ValueChanged({
    $window.Opacity = $sliderOpacity.Value
})

$txtSearch.Add_TextChanged({ Update-Display })

function Set-ModeTab($mode) {
    $script:currentMode = $mode
    $btnModeKeys.Background = New-Object System.Windows.Media.SolidColorBrush([System.Windows.Media.Color]::FromArgb(255, 31, 41, 55))
    $btnModeKeys.Foreground = New-Object System.Windows.Media.SolidColorBrush([System.Windows.Media.Color]::FromArgb(255, 156, 163, 175))
    $btnModeBuilds.Background = New-Object System.Windows.Media.SolidColorBrush([System.Windows.Media.Color]::FromArgb(255, 31, 41, 55))
    $btnModeBuilds.Foreground = New-Object System.Windows.Media.SolidColorBrush([System.Windows.Media.Color]::FromArgb(255, 156, 163, 175))
    $btnModeFast.Background = New-Object System.Windows.Media.SolidColorBrush([System.Windows.Media.Color]::FromArgb(255, 31, 41, 55))
    $btnModeFast.Foreground = New-Object System.Windows.Media.SolidColorBrush([System.Windows.Media.Color]::FromArgb(255, 156, 163, 175))

    if ($mode -eq "Keys") {
        $btnModeKeys.Background = New-Object System.Windows.Media.SolidColorBrush([System.Windows.Media.Color]::FromArgb(255, 37, 99, 235))
        $btnModeKeys.Foreground = [System.Windows.Media.Brushes]::White
    } elseif ($mode -eq "Builds") {
        $btnModeBuilds.Background = New-Object System.Windows.Media.SolidColorBrush([System.Windows.Media.Color]::FromArgb(255, 37, 99, 235))
        $btnModeBuilds.Foreground = [System.Windows.Media.Brushes]::White
    } else {
        $btnModeFast.Background = New-Object System.Windows.Media.SolidColorBrush([System.Windows.Media.Color]::FromArgb(255, 220, 38, 38))
        $btnModeFast.Foreground = [System.Windows.Media.Brushes]::White
    }
    Update-Display
}

$btnModeKeys.Add_Click({ Set-ModeTab "Keys" })
$btnModeBuilds.Add_Click({ Set-ModeTab "Builds" })
$btnModeFast.Add_Click({ Set-ModeTab "Fast" })

# 종족 탭 클릭
$tabDict = @{
    $tabAll = "전체"
    $tabTerran = "테란"
    $tabProtoss = "토스"
    $tabZerg = "저그"
    $tabCommon = "공통"
}

foreach ($btn in $tabDict.Keys) {
    $btn.Add_Click({
        $script:currentFilter = $tabDict[$this]
        foreach ($b in $tabDict.Keys) {
            $b.Background = New-Object System.Windows.Media.SolidColorBrush([System.Windows.Media.Color]::FromArgb(255, 30, 41, 59))
        }
        $this.Background = New-Object System.Windows.Media.SolidColorBrush([System.Windows.Media.Color]::FromArgb(255, 51, 65, 85))
        Update-Display
    })
}

# 기본 빠른무한 빌드로 시작
Update-Display
[void]$window.ShowDialog()
