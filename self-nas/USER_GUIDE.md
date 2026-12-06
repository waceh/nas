# 📖 waceh NAS 사용 설명서

이 문서는 처음 쓰는 사람도 따라 할 수 있게 정리한 사용법입니다.

- **1부: 사용자용** (가족, 친구 등 계정을 받은 사람): 사진 백업, 음악, 영상, 영화 요청 방법
  - 웹 페이지: `http://waceh.iptime.org:8088` (원본 `family_guide.html`, 설치 `scripts/setup_family_guide_pve.sh`)
- **2부: 관리자용**: NAS 켜고 끄기, 관리 화면, 문제 해결

> 계정(아이디/비밀번호)은 이 문서에 적지 않습니다. 관리자에게 받으세요.

---

# 1부. 사용자용 사용법

## 먼저 알아둘 것

- 아래 주소는 **집 Wi-Fi에서도, 밖(LTE/5G)에서도 똑같이** 쓸 수 있습니다.
- NAS는 항상 켜져 있지 않습니다. 앱이 서버에 연결되지 않으면 **NAS가 꺼져 있을 수 있으니** 관리자에게 알려 주세요.
- 주소는 반드시 **`http://`**로 시작합니다. `https://`로 입력하면 열리지 않습니다.

| 하고 싶은 것 | 앱 | 서버 주소 |
| :--- | :--- | :--- |
| 📸 사진·동영상 자동 백업 | **Immich** | `http://waceh.iptime.org:2283` |
| 🎵 음악 듣기 | **Amperfy** (아이폰) / Ultrasonic (안드로이드) | `http://waceh.iptime.org:4747` |
| 🎬 영화·드라마 보기 | **Swiftfin** (아이폰) / Jellyfin (안드로이드·TV) / Infuse | `http://waceh.iptime.org:8096` |
| 🍿 보고 싶은 영화·드라마 요청 | 웹 브라우저 (Jellyseerr) | `http://waceh.iptime.org:5055` |

---

## 📸 사진 백업: Immich

**처음 설정**
1. App Store / Play 스토어에서 **Immich**를 설치합니다.
2. 서버 주소에 `http://waceh.iptime.org:2283`을 입력하고 **다음**을 누릅니다.
3. 관리자에게 받은 이메일과 비밀번호로 로그인합니다.
4. 오른쪽 위 **구름 아이콘(백업)** ➔ 백업할 앨범(보통 "최근 항목")을 선택하고 **백업 시작**을 누릅니다.
5. 사진 접근 권한은 **전체 허용**으로 해야 빠짐없이 백업됩니다.

**권장 설정: 집에서는 더 빠르게**
- 프로필 아이콘 ➔ **설정 ➔ 네트워크 ➔ 자동 URL 전환** 켜기
  - 로컬 네트워크: 집 Wi-Fi 이름, 주소 `http://192.168.1.103:2283`
  - 외부 네트워크: `http://waceh.iptime.org:2283`

**서버 주소를 바꿔야 할 때**
- 로그인 상태에서는 주소를 고칠 수 없습니다. 프로필 아이콘 ➔ **로그아웃** ➔ 새 주소로 다시 로그인합니다.
- 로그아웃해도 서버의 사진은 지워지지 않습니다. 다시 로그인한 뒤 백업 앨범 선택만 확인하세요.

---

## 🎵 음악: Amperfy (아이폰)

**처음 설정**
1. App Store에서 **Amperfy**를 설치합니다.
2. 서버 주소 `http://waceh.iptime.org:4747`, 관리자에게 받은 아이디와 비밀번호를 입력합니다.
3. 처음 접속하면 **Initial Sync**(라이브러리 불러오기)가 진행됩니다. 100%가 될 때까지 기다립니다.

**특정 곡만 재생이 안 될 때**
- **Settings ➔ Library ➔ Delete downloaded songs and podcast episodes**를 누릅니다.
  - 폰에 저장된 임시 파일(캐시)만 지워집니다. 서버의 음악은 그대로입니다.
- ⚠️ **Download all songs in library**는 누르지 마세요. 모든 곡을 폰에 내려받아 용량을 많이 차지합니다.

**새로 넣은 곡이 안 보일 때**
- 서버는 약 **1시간마다** 새 곡을 찾습니다. 바로 보고 싶으면 관리자에게 스캔을 요청하세요.

---

## 🎬 영화·드라마: Swiftfin / Jellyfin

1. **Swiftfin**(아이폰) 또는 **Jellyfin**(안드로이드, 스마트 TV)을 설치합니다.
2. 서버 추가 ➔ `http://waceh.iptime.org:8096`
3. 관리자에게 받은 아이디와 비밀번호로 로그인합니다.

**재생이 안 될 때**
- 목록과 포스터는 보이는데 재생만 안 되면 서버의 영상 저장소 연결이 끊긴 경우가 많습니다. 관리자에게 알려 주세요.

---

## 🍿 영화·드라마 요청: Jellyseerr

1. 브라우저에서 `http://waceh.iptime.org:5055`에 접속합니다.
2. Jellyfin과 같은 계정으로 로그인합니다.
3. 보고 싶은 작품을 검색해 **요청(Request)**을 누릅니다.
4. 준비가 끝나면 Swiftfin / Jellyfin에 자동으로 나타납니다.

---

# 2부. 관리자용 사용법

## 🔌 NAS 켜기

**집 안에서**
1. 브라우저에서 `http://192.168.1.1/ui/wol` (ipTIME 공유기, 로그인 필요)
2. `NAS` 줄의 **PC 켜기**를 누릅니다.
3. **약 3분** 뒤 모든 서비스가 올라옵니다. 헤놀로지가 먼저 켜지고 나머지가 순서대로 켜지며, Immich는 2분쯤 더 걸립니다.

**밖에서 (NAS가 꺼져 있을 때)**
1. 폰 **WireGuard 앱 ➔ `home` 켜기**
2. `http://192.168.1.1/ui/wol` ➔ **PC 켜기**
3. 3분 뒤 **WireGuard 끄기 ➔ Tailscale 켜기**

> 아이폰은 VPN을 하나만 켤 수 있습니다. WireGuard는 NAS를 켤 때만, 평소 관리 접속은 Tailscale을 씁니다.

## 🔌 NAS 끄기

Proxmox 웹 화면 ➔ 왼쪽 `waceh` ➔ **Shell**에서 실행합니다.
```bash
bash /root/nas_power.sh shutdown-host
```
서비스와 헤놀로지를 안전하게 내린 뒤 본체 전원까지 끕니다. **전원 버튼을 길게 눌러 끄지 마세요.** 데이터가 손상될 수 있습니다.

| 명령 | 용도 |
| :--- | :--- |
| `bash /root/nas_power.sh status` | 현재 VM과 컨테이너 상태 |
| `bash /root/nas_power.sh disk` | 디스크 사용량과 상태 |
| `bash /root/nas_power.sh up` / `down` | 헤놀로지와 서비스만 순서대로 켜기 / 끄기 (본체 전원은 유지) |
| `bash /root/nas_power.sh reboot-host` | 안전하게 재부팅 |

---

## 🖥️ 관리 화면 주소

이 서비스들은 인터넷에 열려 있지 않습니다. **밖에서는 Tailscale 앱을 켠 뒤** 같은 주소로 접속합니다.

| 서비스 | 주소 | 아이디 | 용도 |
| :--- | :--- | :--- | :--- |
| 🏠 Homepage 대시보드 | `http://192.168.1.107:3000` | 없음 (로그인 보호를 켰다면 기본 `waceh`) | 모든 서비스 바로가기와 상태 |
| 🖥️ Proxmox | `https://192.168.1.200:8006` | `root` (Realm: `Linux PAM`) | VM과 컨테이너 관리, Shell |
| 💾 헤놀로지 DSM | `http://192.168.1.132:5000` | `waceh` | 파일과 공유 폴더 관리 |
| 🌡️ Cockpit | `https://192.168.1.200:9090` | `root` (Proxmox와 같은 계정) | 디스크 온도와 건강 상태 |
| 🛡️ AdGuard Home | `http://192.168.1.102` | 초기 설정 때 만든 계정 | 광고 차단과 DNS |
| 📊 Uptime Kuma | `http://192.168.1.107:3001` | 초기 설정 때 만든 계정 | 장애 감시 (텔레그램 알림) |
| 📹 MeTube | `http://192.168.1.107:8081` | 없음 | 유튜브 영상·음원 다운로드 |
| ⚡ qBittorrent | `http://192.168.1.109:8080` | `admin` | 다운로드 현황 |
| 🎵 Gonic 관리 | `http://192.168.1.104:4747` | `admin` | 음악 스캔 (`scan` / `scan slow`) |
| 🌐 ipTIME 공유기 | `http://192.168.1.1` | 공유기 초기 설정 때 만든 계정 | 포트포워딩, DDNS, WOL, VPN |
| 📸 Immich 관리 | `http://192.168.1.103:2283` | 처음 만든 관리자 **이메일** | 사용자 추가, 저장소 설정 |
| 🎬 Jellyfin 관리 | `http://192.168.1.105:8096` | 초기 설정 때 만든 관리자 계정 | 사용자 추가, 라이브러리 |

> 비밀번호는 적지 않습니다. 비밀번호 관리자(아이폰 암호 등)에 저장해 두세요. Proxmox `root` 비밀번호를 잊으면 NAS에 모니터와 키보드를 연결해 콘솔에서 재설정해야 합니다.

**맥북을 NAS에 직접 연결했을 때 (3번 랜 포트)**
- Proxmox: `https://10.10.10.1:8006`
- 헤놀로지 DSM: `http://10.10.10.101:5000`
- 파일 복사(SMB): Finder ➔ **이동 ➔ 서버에 연결** ➔ `smb://10.10.10.101`

---

## 📥 자주 하는 작업

**유튜브 음원·영상 받기 (MeTube)**
1. `http://192.168.1.107:8081`에 유튜브 주소를 붙여넣습니다.
2. 포맷을 고릅니다.
   - 음원: **음원 추출 (MP3/FLAC)** ➔ 음악 폴더(`music/downloads`)에 저장되고 Gonic에 나타납니다.
   - 영상: **동영상 (최고화질)** ➔ 영상 폴더(`video/downloads`)에 저장됩니다.
3. **다운로드 추가**를 누릅니다.

**새 음악을 바로 보이게 하기**
- Gonic 관리 화면 ➔ **scan**을 누르고, 끝나면 Amperfy에서 다시 엽니다.

---

## 🧯 문제 해결

| 증상 | 확인할 것 / 해결 |
| :--- | :--- |
| 앱이 서버에 연결되지 않음 | NAS가 켜져 있는지 확인합니다. 켜져 있다면 `http://192.168.1.107:3000` 대시보드에서 빨간 서비스가 있는지 봅니다 |
| 목록은 보이는데 재생만 안 됨 | 미디어 저장소(NFS) 연결이 끊긴 경우가 많습니다. 헤놀로지가 `192.168.1.132`로 떠 있는지 확인한 뒤 Proxmox에서 해당 컨테이너(103, 104, 105, 107, 109)를 재시작하거나 NAS를 재부팅합니다 |
| 특정 곡만 재생 안 됨 (Amperfy) | 앱 캐시를 삭제합니다 (1부 음악 참고) |
| 집 인터넷은 되는데 광고 차단이 안 됨 | AdGuard(`192.168.1.102`)가 꺼져 있으면 보조 DNS로 넘어간 것입니다. NAS를 켜면 돌아옵니다 |
| NAS를 끄면 집 인터넷이 느려짐 | 정상입니다. AdGuard가 꺼지고 보조 DNS로 바뀌면서 생기는 잠깐의 지연입니다 |
| 밖에서 공유기 WOL 화면이 "공유기 정보를 가져오고 있습니다"에서 멈춤 | WireGuard 서버 설정의 **VPN 내부 통신**이 `NAT 켜짐`인지 확인합니다 |

---

## 📌 꼭 지킬 것

- **공유기의 UPnP 규칙 목록**에 Tailscale 외 항목이 생기면 확인합니다. 헤놀로지 DSM의 **외부 액세스 ➔ 라우터 구성**은 비워 둡니다.
- 관리 화면(DSM, Proxmox 등)은 **포트포워딩으로 열지 않습니다.** 밖에서는 Tailscale로 접속합니다.
- 공유기를 바꿀 때는 [`docs/02_network_setup.md`](docs/02_network_setup.md) **8장 체크리스트**를 따릅니다.
- 폰을 잃어버리면 공유기 **WireGuard 서버 설정**에서 해당 피어를 삭제하고, Tailscale 관리 콘솔에서도 기기를 제거합니다.

---

### 더 자세한 문서
- 전체 구성과 진행 현황: [`docs/00_progress_and_handover_notes.md`](docs/00_progress_and_handover_notes.md)
- 네트워크와 외부 접속: [`docs/02_network_setup.md`](docs/02_network_setup.md)
- 전원 관리: [`docs/10_graceful_power_management_and_jellyfin_guide.md`](docs/10_graceful_power_management_and_jellyfin_guide.md)
- Tailscale 원격 접속: [`docs/15_tailscale_hybrid_security_and_remote_access_guide.md`](docs/15_tailscale_hybrid_security_and_remote_access_guide.md)
