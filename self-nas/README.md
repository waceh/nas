# 🚀 My Home Server Infrastructure (MTK Studio)

개인 영상 편집(Final Cut Pro), 음악 작업(Suno AI) 및 미디어 스트리밍을 위한 고성능 10Gbps 홈 서버 구축 기록입니다.

> 📖 **[waceh NAS 사용 설명서 (사용자용 / 관리자용)](USER_GUIDE.md)** — 처음 쓰는 사람은 여기부터!
> 📋 **[🚀 작업 진행 현황 및 인수인계 노트 (00)](docs/00_progress_and_handover_notes.md)** — 다른 세션에서 작업 재개 시 필수 참조!
> 📘 **[Proxmox 설치 이후 전체 과정 한눈에 보기 (통합 가이드)](POST_PROXMOX_SETUP_GUIDE.md)**
> 📝 **[TODO (보류 및 남은 작업)](TODO.md)** — 웹서버·DB·실험 환경 구상, 남은 검증 항목

[운영 패치 노트 및 원복 절차](patch-notes/README.md)
- [2026-12-06 공유기 교체 (ASUS ➔ ipTIME BE3600plus)](patch-notes/2026-12-06-router-swap-asus-to-iptime.md)
- [2026-11-29 보안 업데이트 및 버전 점검](patch-notes/2026-11-29-security-upgrades.md)

## 🖥️ 1. Hardware Specifications
| 부품              | 모델명                                  | 비고                         |
|:----------------|:-------------------------------------|:---------------------------|
| **CPU**         | Intel Core i5-9500T (6 Cores)        | 저전력 고효율 (T모델, UHD 630 iGPU) |
| **RAM**         | DDR4 8GB x 2 (16GB)                  | 듀얼 채널                    |
| **Storage**     | Intel 710 SSD 100GB (MLC, Non-Disk)<br/>Intel 530 SSD 120GB (MLC, Non-Disk)<br/>WD Gold 4TB (7200RPM Enterprise)<br/>WD White 8TB (`WD80EMAZ-00WJTA0`, CMR)<br/>WD White 18TB (`WUH721818ALE604`, Ultrastar) | 4-Tier 스토리지 (OS / 고속앱 / 작업+사진 / NAS+미디어) |
| **CPU Cooler**  | TDP <= 200W, 120mm, PWM              | XUANFENG 가성비 CPU 쿨러        |
| **Motherboard** | Server(NAS) Board Vpro C246          | 서버급 안정성, 확장성(SATAX8, LANX4) |
| **Case**        | Fractal Design Node 304 (Black)      | 미니 ITX, 쿨링 최적화 구조          |
| **Power**       | Cooler Master MWE 550 V3 80plus GOLD | HDB 저소음 팬 (자동 팬 조절)        |
| **Network**     | Onboard Multi-NIC (3 Physical Ports)<br/>1x Intel I219-LM (1GbE vPro) + 2x Intel I226-V (2.5GbE) | 슬롯 1(공유기 메인) / 슬롯 2(공유기 2차선 토렌트 전용) / 슬롯 3(맥북 1:1 직결 ~0.7ms) |

## 💾 2. Storage Architecture
디스크의 성격과 데이터의 용도에 따라 역할을 완벽히 분리한 4-Tier 스토리지 구성입니다.

- **`HOST OS 전용 (Non-Disk)` Intel 710 SSD (MLC 100GB, Non-Disk):** Proxmox VE 베이스 OS 및 부팅 전용 (안정성 최우선, eMLC 초고내구성, 시스템 로그/RRD I/O)
- **`상시 고속 서비스 (Non-Disk)` Intel 530 SSD (MLC 120GB, Non-Disk):** 24/7 상시 무소음 서비스 (AdGuard Home, Immich DB/벡터검색/썸네일, Gonic DB, Jellyfin 메타데이터/캐시)
- **`홈 & 라이프 허브 (Home & Life Hub)` WD Gold 4TB (7200RPM Enterprise):**
  - 📸 **사진 전체**: 개인 스마트폰 자동동기화(빈번 쓰기/조회) + 가족여행/기념일 사진(가족 공유)
  - 🎥 **라이프 영상**: 스마트폰 일상 영상 + 가족 기념행사/여행 홈비디오
  - 🎵 **음악 라이브러리**: 무손실 음원 전체 (Gonic 폴더 기반 스트리밍)
  - 📦 **Proxmox 백업 금고**: VM/LXC 일일 자동 백업 (3-2-1 핵심 백업 대상)
- **`엔터테인먼트 COLD 스토리지` WD White 8TB (`WD80EMAZ`) + WD White 18TB (`WUH721818ALE604`) (총 26TB):**
  - 🎬 **소비성 미디어**: 4K/1080p 영화, 국내외 TV 드라마 시리즈, 예능, 애니메이션
  - 💤 **완전 절전 (Spin-down)**: 평소 모터 정지(무소음/초절전), 시청 시에만 스핀업

> 📘 **상세 아키텍처 문서**: [`08_storage_tiering_and_media_separation.md`](docs/08_storage_tiering_and_media_separation.md)

## 🏗️ 3. Virtualization (Proxmox VE)
| 가상 머신 (VM) / 컨테이너 | 할당 자원 | 스토리지 (위치) | 주요 역할 |
| :--- | :--- | :--- | :--- |
| **VM 101: 헤놀로지**<br/>*(Pure Storage Core)* | 2 Core / 4GB | WD Gold 4TB, WD White 8TB, WD White 18TB (Raw Passthrough) | **순수 NAS 스토리지 코어** (Samba / NFS 파일 공유 데몬 전용, LAN 1 `192.168.1.132` + LAN 2 `10.10.10.101` 맥북 직결) |
| **LXC 102: AdGuard Home** | 1 Core / 512MB | Intel 530 SSD (`local-530`) | **네트워크 광고 차단 & 로컬 DNS** (`nas.home`, `photo.home`) |
| **LXC 103: Immich Server** | 2 Core / 4GB | Intel 530 SSD (DB/앱) + WD Gold 4TB (사진/영상 원본) | AI 기반 사진 백업 백엔드 + PostgreSQL + Vector Search DB |
| **LXC 104: Gonic Music Server** | 1 Core / 512MB | Intel 530 SSD (루트/DB) + WD Gold 4TB (음원 라이브러리) | 초경량 Go 기반 **폴더(디렉토리) 기반 고음질 음악 스트리밍 서버** (Subsonic API) |
| **LXC 105: Jellyfin Server** | 2 Core / 2GB | Intel 530 SSD (루트/캐시) + WD Gold 4TB (홈비디오) + WD White 26TB (영화/드라마) | Intel UHD 630 iGPU QuickSync HW 가속 미디어 스트리밍 |
| **LXC 107: Homepage + Kuma + MeTube** | 1 Core / 1GB | Intel 530 SSD (`local-530`) | **올인원 포털 대시보드 (4단 대칭 레이아웃) & Uptime Kuma 24H 장애 관제 & MeTube 유튜브 4K/음원 한글 다운로더** |
| **LXC 109: Full *Arr Media Stack** | 2 Core / 2GB | Intel 530 SSD + WD Gold Temp 버퍼 + 26TB White | **Jellyseerr(요청) + Radarr(영화) + Sonarr(드라마) + Prowlarr(인덱서) + FlareSolverr(우회) + qBittorrent(다운로더) 완전 무인 자동화 스택 (26TB 스핀다운 보호, 2.5G vmbr1 전용선)** |
| **Host: Cockpit Web GUI** | PVE Host | Debian 13 호스트 (`:9090`) | **5대 물리 디스크 실시간 온도 & S.M.A.R.T 건강도 웹 콘솔** |
| **LXC 106: Dev Web Server** | 2 Core / 2GB | Intel 530 SSD (MLC, Non-Disk) | Spring Boot / Node.js / Nginx 개인 프로젝트 개발 & 테스트 웹 서버 |
| *(선택 확장) Windows VM* | *2~4 Core / 4GB* | *Intel 530 SSD or WD Gold 4TB* | *추후 필요 시에만 최소 리소스로 On-Demand 생성 예정* |

## ⚡ 4. Services Architecture (Proxmox Native LXC 격리 구동)
헤놀로지 내부에서 무겁게 도커를 돌리지 않고, **Proxmox 하이퍼바이저 레벨의 초경량 Native LXC 컨테이너**로 각 서비스를 완전 분리하여 초고속 SSD(Intel 530) 위에서 구동합니다:

* **DNS & Adblock Security**: `LXC 102 (AdGuard Home)` — 24/7 무소음 DNS 필터링/캐시 & 로컬 도메인 (`nas.home`)
* **AI Photo Cloud**: `LXC 103 (Immich)` — 초고속 PostgreSQL/벡터 DB는 SSD에서 구동, 대용량 원본 사진은 4TB Gold NFS로 저장
* **Folder-based Music Streaming**: `LXC 104 (Gonic)` — 폴더/디렉토리 구조 그대로 스트리밍, 완전 무료 Subsonic 클라이언트(Amperfy/Ultrasonic/Substreamer) 및 CarPlay/Android Auto 연동
* **Media Streaming**: `LXC 105 (Jellyfin)` — iGPU 하드웨어 가속, 4TB Gold & 26TB White NFS 미디어 라이브러리 연동
* **Dashboard & Monitoring Stack**: `LXC 107 (Homepage + Uptime Kuma)` — 4단 5열 대칭 포털 & 텔레그램 봇 실시간 장애 알림
* **Full Media Automation**: `LXC 109 (*Arr Stack)` — 미디어 검색/요청부터 2.5G 전용선 초고속 다운로드 및 HDD 스핀다운 보호
* **Hardware Health Console**: `Proxmox Host (Cockpit)` — 5대 물리 디스크 S.M.A.R.T 건강도 및 실시간 온도(°C) 관제
* **Development Web Server**: `LXC 106 (Dev Web)` — 개인 웹 애플리케이션 개발/배포 환경

## 🌐 5. Multi-NIC 3-포트 분리 및 토폴로지
```
[ipTIME BE3600plus 메인 공유기 (192.168.1.1)]
    ├── (LAN 1번) ──▶ NAS 1번 슬롯 (nic0 1G)   ── ⚡ vmbr0 (192.168.1.200 Proxmox 관리 & 상시 서비스망)
    ├── (LAN 2번) ──▶ NAS 2번 슬롯 (nic1 2.5G) ── 🚀 vmbr1 (LXC 109 토렌트 다운로드 2.5G 전용선)
    ├── (유선)   ──▶ 데스크톱 PC
    └── (Wi-Fi)  ──▶ 스마트폰 / 스마트 TV

[내 맥북 (MacBook Dock)]
    └── (유선)   ──▶ NAS 3번 슬롯 (nic2 2.5G) ── ⚡ vmbr2 (10.10.10.x 맥북 1:1 직통 작업실 ~0.7ms)
                                                     - Proxmox 웹 콘솔: https://10.10.10.1:8006
                                                     - 헤놀로지 SMB 직결: smb://10.10.10.101
```
LG U+ 공유기의 **Super DMZ**(ipTIME WAN MAC 등록)로 이중 NAT를 해소한 상태(2026-12-06 ASUS ➔ ipTIME BE3600plus 교체). 내부 대역 설정, DDNS(`waceh.iptime.org`), 포트포워딩, UPnP 점검, 공유기 교체 체크리스트는 [`02_network_setup.md`](docs/02_network_setup.md) 참고. 아래 브리지 모드 전환은 Super DMZ 대신 쓸 수 있는 대안이다.

### LG U+ 공유기 브리지 모드 전환 절차
1. 브라우저에서 공유기 관리 페이지 접속: `http://192.168.219.1` (LG U+ 기본 게이트웨이 IP)
2. 관리자 로그인 — 기본 계정은 보통 `admin` / 공유기 하단 스티커에 적힌 비밀번호 (초기화 안 했으면 그대로 사용)
3. **고급설정 → 네트워크 설정 → 인터넷 설정(또는 WAN 설정)** 메뉴 진입 (임대 장비 모델에 따라 메뉴명 다를 수 있음)
4. "브리지 모드" 또는 "AP 모드" 항목 선택 후 적용 — 일부 구형 모델은 이 옵션이 아예 없을 수 있음
5. **MAC 주소 클론 필수 확인**: LG U+는 회선에 MAC 주소 인증을 거는 경우가 많음 → 공유기 교체/브리지 전환 시 인터넷 끊길 수 있음
   - ipTIME 관리 페이지 → 네트워크 관리 → 인터넷 설정 정보 → MAC 주소 변경 기능으로 기존 LG U+ 공유기의 WAN MAC 주소 복사해서 등록
   - 기존 MAC 주소는 브리지 전환 전 LG U+ 공유기 관리 페이지의 상태/정보 메뉴에서 미리 확인해 둘 것
6. PPPoE 방식 회선이면 ipTIME 인터넷 설정 정보에서 PPPoE 계정(아이디/비밀번호) 직접 입력 필요 — 모르면 LG U+ 고객센터(101) 문의
7. 브리지 모드 메뉴가 안 보이거나 전환 후에도 인터넷이 안 되면 고객센터에 **"공유기 브리지 모드 전환"** 요청 (기사 방문 없이 원격으로 처리되는 경우 많음)
8. 전환 완료 후 ipTIME 공유기가 공인 IP를 직접 받는지 확인:
   ```
   ipTIME 관리 페이지 → 네트워크 관리 → 인터넷 설정 정보 → 외부 IP 주소가 공인 IP(사설 IP 대역 192.168.x.x, 10.x.x.x, 172.16~31.x.x가 아님)인지 확인
   ```

## ⚙️ 6. Build & Setup Checklist (빌드 순서)
- [x] 1. 모든 하드웨어 1차 조립 완료 (Node 304 쿨링 터널 최적화)
- [x] 2. Intel 710 SSD에 Proxmox VE 8.x 설치 및 OS 파티션 100GB 온라인 확장 (`merge_pve_root_storage.sh`)
- [x] 3. Proxmox 네트워크 설정 (관리용 `vmbr0`)
- [x] 4. Intel 530 SSD(상시 고속 LXC 컨테이너 스토리지) Proxmox `local-530` LVM-Thin 스토리지 등록
- [x] 5. HDD 3대(White 8TB, White 18TB, Gold 4TB) 헤놀로지 Raw Passthrough 설정
- [x] 6. 헤놀로지 VM(101) 부팅 및 순수 NAS 4TB 5대 공유폴더(`photo`, `video`, `music`, `temp`, `backups`) & NFS 구성
- [x] 7. Intel 530 SSD 위에 Proxmox Native LXC 컨테이너 순차 구축 완료:
  - [x] 7-1. `LXC 102 (AdGuard Home)` DNS 캐시 & 광고 차단 구축 (`13_adguard_home_dns_setup.md`)
  - [x] 7-2. `LXC 103 (Immich Photo Server)` 구축 (4TB Gold 실시간 백업 + 10GB+ 사진 인덱싱 완료)
  - [x] 7-3. `LXC 104 (Gonic Music Server)` 구축 (4TB 음악 라이브러리 연동 & 폴더 브라우징 / CarPlay 연동)
  - [x] 7-4. `LXC 105 (Jellyfin Media Server)` 구축 (26TB 미디어 연동 & iGPU QSV 가속 & RAM 캐시 영구화)
  - [x] 7-5. `LXC 107 (Homepage + Uptime Kuma + MeTube)` 구축 (4단 대칭 포털 & 24H 장애 관제 & YouTube 4K/음원 한글 추출)
  - [x] 7-6. `LXC 109 (Full *Arr Media Stack)` 구축 (Jellyseerr + Radarr + Sonarr + Prowlarr + FlareSolverr + qBit 완전 무인 자동화)
  - [x] 7-7. `Proxmox Host (Cockpit)` 구축 (5대 디스크 실시간 온도 & S.M.A.R.T 건강도 관제)
  - [ ] 7-8. `LXC 106 (Dev Web Server)` Spring Boot / Node.js 개발 서버 구축 (선택 대기)

- [ ] 10. (선택 확장) Windows VM 필요 시 Intel 530 SSD or WD Gold에 On-Demand 생성
- [x] 11. (상시 전원 관리) NAS Graceful 순차 기동·종료 자동화 (`nas_power.sh` + 5대 디스크 통합 모니터) → [`docs/10_graceful_power_management_and_jellyfin_guide.md`](docs/10_graceful_power_management_and_jellyfin_guide.md)
- [x] 12. (백업 및 재해 복구) Proxmox 자동 백업 스토리지(`nas-backups`) 500GB 등록 및 주간 정기 백업(`mon 01:00`) 스케줄 활성화 → [`docs/11_proxmox_backup_and_disaster_recovery_guide.md`](docs/11_proxmox_backup_and_disaster_recovery_guide.md)
- [ ] 13. (참고/검토) 향후 확장 서비스 후보군 및 대시보드 검토 → [`docs/98_candidate_services_and_architecture_review.md`](docs/98_candidate_services_and_architecture_review.md)
