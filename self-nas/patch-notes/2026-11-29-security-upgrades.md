# 2026-11-29 보안 업데이트 및 버전 점검

> 상태: 사용자 승인으로 작업을 종료했다. Proxmox와 LXC 6대, 앱 업그레이드를 완료했다. 사용자 결정에 따라 DSM은 현재 빌드 90080을 유지하며 업그레이드 대상에서 제외한다. RR 로더는 26.7.4가 설치되어 있으며 별도 검토 항목이다. 적용 버전과 원복 위치는 아래 작업 기록을 확인한다.

## 작업 목록

- [x] Tailscale 이전 패키지와 상태 파일 확보, 1.104.7 단독 업데이트 및 서비스 상태 확인
- [ ] 별도 tailnet 클라이언트에서 서브넷 경유 접속 검증
- [x] `nas-backups` 연결과 LXC 백업 확인, 맥북에 별도 사본 및 격리 복구 검증
- [x] Proxmox 9용 `trixie` 저장소로 정정, 변경 후 APT 시뮬레이션과 패치 검토
- [x] Proxmox 패치 적용 및 재부팅 후 네트워크·스토리지·VM/LXC 기동 검증
- [x] Jellyfin iGPU 인코딩 및 서비스 상태 검증
- [x] 재부팅에서 DSM NFS 선행 준비 및 LXC 서비스 자동 기동 확인
- [x] Proxmox 스케줄러 자동 백업과 생성 아카이브 무결성 확인
- [x] LXC 102, 103, 104, 105, 107, 109의 Debian 12 패치 적용 및 기본 서비스 확인
- [x] Jellyfin 실제 스트림 및 MeTube 샘플 다운로드 확인
- [x] Uptime Kuma 시험 알림 전송 및 Telegram 서버 성공 응답 확인
- [x] 사용자 기기에서 Telegram 시험 알림 수신 확인
- [x] Swiftfin(Jellyfin) 및 Amperfy(Gonic) 앱 접속 확인
- [x] Immich 모바일 앱 접속 확인
- [ ] Immich 모바일 사진 업로드 확인
- [x] Seerr 요청부터 다운로드·가져오기 및 Jellyfin 스트림까지 검증
- [x] 앱별 공식 릴리스, 이전 데이터 및 패키지를 확인하고 업그레이드 및 기본 서비스 검증
- [x] DSM 빌드 및 Xpenology 로더 버전 확인
- **DSM 버전 유지:** 빌드 90080 유지. 이번 업그레이드 대상에서 제외.

## 현재 버전과 목표 후보

2026-11-29 기준 앱 및 로더 후보 14개는 각 공식 GitHub Releases의 최신 릴리스와 대조했다. Proxmox 9.3.1은 공식 패키지 변경 이력에서 확인했다. 현재 열은 이전 운영 점검 기록이며, 이 문서 검토에서 운영 서버의 버전을 다시 조회하지 않았다. 배포 전에 운영 플랫폼과 일치하는 패키지·아키텍처를 확인하고, Docker 이미지는 버전 태그와 실제 digest를 기록한다. 현재 버전이 미확인인 항목은 실행 전에 읽기 전용으로 확인한다.

| 대상 | 현재 | 목표 후보 및 적용 조건 |
|---|---|---|
| Tailscale | 1.104.7 | 1.104.7 적용 완료. 작업 재개 시 공식 stable 후보 재확인 |
| Proxmox | 9.2.2 / 7.0.2-6-pve | [9.3.1](https://metadata.cdn.proxmox.com/download/changelogs/pve/dists/trixie/pve-no-subscription/p/pve-manager/) 후보. 호스트의 Proxmox 저장소만 `trixie`로 정정한 뒤 APT에서 커널·QEMU·LXC·ZFS 의존성 버전 확정 |
| 호스트 시스템 패키지 | Debian 13 | `trixie` 및 `trixie-security` 후보. Cockpit, OpenSSL, SSH 등은 호스트 패키지 목록에서 버전 확정 |
| LXC 운영체제 6대 | Debian 12 | `bookworm` 보안·유지보수 패키지를 우선 반영. Debian 13은 서비스별 패키지 지원과 격리 복구 검증 후 별도 단계 |
| AdGuard Home · 102 | v0.107.79 | [v1.0.0](https://github.com/AdguardTeam/AdGuardHome/releases/tag/v1.0.0). 메이저 전환, DNS 설정과 데이터 보존 검증 |
| Immich · 103 | v3.1.0 | [v3.4.2](https://github.com/immich-app/immich/releases/tag/v3.4.2). 서버·ML 동일 버전 적용, 모바일 호환성 확인 |
| Immich 종속성 · 103 | PostgreSQL 14 / VectorChord 0.4.3, Valkey 9 | v3.4.2 공식 Compose에서 지정하는 PostgreSQL·VectorChord·Valkey 태그 및 digest 확인. 변경 시 DB 복구 시험 포함 |
| Gonic · 104 | 미확인 | [v0.23.0](https://github.com/sentriz/gonic/releases/tag/v0.23.0). 현재 바이너리 설치 경로와 DB 확인 |
| Jellyfin · 105 | 10.11.11 | [12.4](https://github.com/jellyfin/jellyfin/releases/tag/v12.4). Debian 12 패키지 제공 여부와 중간 업그레이드 경로 확인. 패키지 호환이 안 되면 복제 LXC에서 먼저 검증 |
| Homepage · 107 | v2.0.0 | [v2.8.0](https://github.com/gethomepage/homepage/releases/tag/v2.8.0) |
| Uptime Kuma · 107 | `:1`, 정확한 버전 미확인 | [2.5.12](https://github.com/louislam/uptime-kuma/releases/tag/2.5.12). [1→2 DB 마이그레이션](https://github.com/louislam/uptime-kuma/wiki/Migration-From-v1-To-v2) 포함 |
| MeTube · 107 | `:latest`, 정확한 버전 미확인 | [2026.11.24](https://github.com/alexta69/metube/releases/tag/2026.11.24). 한글 커스텀 패치와 다운로드 경로 확인 |
| Jellyseerr · 109 | `:latest`, 정확한 버전 미확인 | [Seerr v3.5.2](https://github.com/seerr-team/seerr/releases/tag/v3.5.2)로 [마이그레이션](https://docs.seerr.dev/migration-guide/). 기존 설정 복제, UID 1000 접근 권한 및 `init: true` 확인 |
| Sonarr · 109 | 4.0.19.2979 | [4.0.20.3014](https://github.com/Sonarr/Sonarr/releases/tag/v4.0.20.3014) |
| Radarr · 109 | 6.3.0.10514 | [7.0.3.10918](https://github.com/Radarr/Radarr/releases/tag/v7.0.3.10918) |
| Prowlarr · 109 | 2.5.2.5491 | [3.1.0.5799](https://github.com/Prowlarr/Prowlarr/releases/tag/v3.1.0.5799) |
| qBittorrent · 109 | 5.2.3 | [5.3.1](https://github.com/qbittorrent/qBittorrent/releases/tag/release-5.3.1) |
| FlareSolverr · 109 | 3.5.0 | [3.5.2](https://github.com/FlareSolverr/FlareSolverr/releases/tag/v3.5.2) |
| Docker Engine·Compose, Caddy 및 기타 실행 서비스 | 정확한 운영 버전 미확인 | 설치된 패키지, systemd 서비스, Docker 전체 컨테이너를 조회해 사용 중인 저장소의 안정 후보 확정. 앱과 별도 단계로 반영 |
| DSM · VM 101 | DS920+, 7.4 계열 빌드 90080 (업데이트 0) | 사용자 결정으로 현재 빌드 유지 |
| RR 로더 · VM 101 | 26.7.4 | 별도 검토 항목 |

## 실행 순서와 중단 기준

0. **읽기 전용 인벤토리.** 작업 창을 잡고 운영 CT의 패키지, Compose 파일 경로, 실제 이미지 ID와 마운트, DSM 모델·빌드·로더를 기록한다. 공개 릴리스와 실제 APT·레지스트리 후보를 비교한다. 패치 직전과 원복 후 버전 및 기능을 비교할 기준을 남긴다.
1. **백업 검증.** `nas-backups` 조회 시간 초과와 예약 작업의 `keep-last` 설정을 진단한다. 예약 잡의 보관 옵션은 `prune-backups keep-last=3`로 확인한다. 복구 대상별로 백업 파일·생성 시각·저장 위치를 기록하고, 최소 한 건의 CT 격리 복원과 마이그레이션 대상별 DB 복원을 확인한다. 복구용 CT는 별도 네트워크에서 운영 IP·DNS·알림 및 쓰기 가능한 운영 마운트와 충돌하지 않게 한다. NFS가 복구될 때까지 DSM과 별개인 저장소에 검증된 백업을 확보한다. [Proxmox 백업 문서](https://github.com/proxmox/pve-docs/blob/master/vzdump.adoc)
2. **호스트.** 직결 SSH와 로컬 콘솔을 확보한다. APT 설정 수정 전 파일을 복사하고, 수정 후 `apt-get update` 및 `apt-get -s dist-upgrade`로 정확한 후보와 제거 목록을 확인한다. 기존 커널과 부팅 항목을 보존하고, 재부팅 후 직결 네트워크·Tailscale·DSM·NFS·LXC·iGPU를 확인한다.
3. **LXC와 앱.** CT별 OS 패치와 앱 업데이트를 각각 검증한다. DNS를 담당하는 CT 102 작업 시 검증에 사용할 대체 DNS를 확보한다. CT 107의 MeTube를 교체할 때 한글 패치 재적용을 별도 단계로 진행한다. 운영 Compose와 바인드 마운트를 백업한 뒤 컨테이너를 한 서비스씩 교체한다. DNS 응답, Immich 업로드, Jellyfin 재생·트랜스코딩, Kuma 알림, MeTube 테스트 다운로드, Seerr 요청부터 미디어 가져오기까지 확인한다.
4. **DSM 서비스 확인.** 기존 빌드에서 스토리지 풀, SMB/NFS 및 백업 작업 상태를 확인한다.
5. **중단.** 백업을 읽거나 복구할 수 없거나, APT에서 예상 밖 제거 또는 서비스 기능 검증 실패가 발생하면 다음 단계로 넘어가지 않는다. 해당 단계의 원복 절차를 적용하고 원인과 검증 결과를 기록한다.

## 원복 절차

| 대상 | 적용 전 확보 | 이상 발생 시 |
|---|---|---|
| Tailscale | 직결 SSH, 이전 버전 DEB, 권한을 제한한 상태 파일 사본 | 직결 SSH에서 이전 DEB를 `apt-get install --allow-downgrades /경로/이전패키지.deb`로 설치하고 `tailscaled` 상태와 서브넷 경로 확인. 상태 파일은 인증이나 설정 복구가 필요할 때만 데몬을 정지한 뒤 복원 |
| Proxmox | APT 설정과 패키지 목록, 부팅 가능한 기존 커널, 호스트 구성과 게스트 백업 | 저장소만 변경했다면 원본 파일 복원 후 `apt-get update`. 새 커널에서 장애가 나면 로컬 콘솔 부팅 메뉴에서 기존 커널 선택. 사용자 공간 패키지 장애는 호스트 구성 및 검증된 백업으로 복구 |
| LXC/APT | 대상별 `vzdump` 백업, 외부 마운트 데이터 별도 확인 | 가능하면 격리된 임시 CTID에서 복원 검증 후 운영 CT 교체. 바인드 마운트 데이터는 별도 백업에서 복원 |
| Docker 앱 | 운영 Compose, 환경 설정, DB·볼륨 백업, 현재 이미지 ID | 기존 이미지와 Compose로 재배포. DB 스키마가 바뀌었으면 패치 전 DB와 볼륨도 함께 복원 |
| DSM | 로더 이미지, VM 설정, DSM 설정과 공유 데이터의 별도 백업 | 로더·VM 설정 복원으로 복구 가능한 범위는 부팅 구성까지다. Raw Passthrough 디스크의 DSM 시스템 파티션과 공유 데이터는 별도 복구 대상이다. 해당 모델·빌드에서 지원되는 복구 절차를 확인하고, 필요하면 격리 환경에 DSM을 재구축해 설정과 공유 데이터를 복원한다. |

## 서비스별 백업과 원복 확인

운영 Compose와 서비스 설정에서 실제 경로를 확인한다. 아래 경로는 저장소 스크립트 기준이다. DB 마이그레이션 전에는 쓰기 작업을 멈추고, 원복 직전에는 업데이트 후 생성된 데이터도 별도로 보존한다. 패치 전 백업으로 돌아가면 그 이후 생성된 업로드·요청·설정 변경은 복원본에 포함되지 않는다.

| 대상 | 패치 전 확보 및 원복 단위 | 복구 후 확인 |
|---|---|---|
| AdGuard Home · 102 | 기존 바이너리, `AdGuardHome.yaml`, 작업 데이터와 서비스 설정을 같은 시점으로 복원 | 로컬 DNS 레코드, 외부 DNS 질의, 차단 규칙 |
| Immich · 103 | `/opt/immich`의 Compose·환경 설정, DB 덤프, 업로드·외부 라이브러리를 별도 보존. 이전 서버·ML·DB 이미지와 호환되는 DB를 복원. [Immich 백업 가이드](https://docs.immich.app/administration/backup-and-restore/) | 모바일 로그인, 테스트 업로드, 기존 자산 열기 |
| Gonic · 104 | `/opt/gonic/gonic`, 서비스 유닛·환경 설정, `/var/lib/gonic`의 DB·재생목록 복원. 설치 스크립트의 v0.22.0은 운영 버전 확인 자료로만 사용 | 음악 목록, 기존 재생목록, 클라이언트 재생 |
| Jellyfin · 105 | 기존 APT 후보 패키지 또는 CT 백업, 설정·DB, iGPU 매핑 보존. 마이그레이션 실패 시 구버전과 패치 전 데이터 쌍을 복원. [Jellyfin 백업 가이드](https://jellyfin.org/docs/general/administration/backup-and-restore/) | 직접 재생, iGPU 트랜스코딩, 기존 라이브러리 |
| Homepage·Kuma·MeTube · 107 | `/opt/homepage`, `/opt/metube` 및 각 컨테이너 실제 마운트 보존. Kuma는 v1 이미지와 v1 데이터 디렉터리를 함께 복원. MeTube는 기존 이미지·데이터와 한글 패치 복구 | 포털·위젯, Kuma 알림, 한글 파일명으로 테스트 다운로드 |
| Jellyseerr·*arr·qBittorrent·FlareSolverr · 109 | `/opt/media-stack`의 Compose와 각 `*_config`를 서비스별로 보존. Seerr에는 Jellyseerr 설정 복제본을 연결하고 원복 시 기존 이미지와 설정을 재연결. qBittorrent 설정과 재개 데이터를 실제 다운로드 경로와 함께 확인 | 서비스 로그인, 앱 연동 및 테스트 요청·가져오기, qBittorrent 대기열 |
| Docker·Compose·Caddy·Cockpit | 패키지 출처와 이전 패키지 후보, 데몬·프록시 설정 및 관련 앱 데이터 보존. 장애 시 패치 전 패키지와 설정을 복원하거나 해당 호스트·CT 복구 절차 적용 | Compose 재기동, HTTPS 라우팅, Cockpit 접근 |

`latest` 또는 메이저 태그를 쓰는 Docker 서비스는 현재 이미지 ID와 digest를 기록하고, 이전 이미지를 원복 시점까지 보관한다. 초기 설치·설정 재생성 스크립트는 Compose를 덮어쓸 수 있으므로 운영 파일을 백업한 뒤 서비스별 버전과 digest를 확정한다.

## 작업 기록

- Proxmox 호스트의 무료 저장소가 8.x용 `bookworm`을 가리키는 것을 확인했다. LXC의 Debian 12 저장소에는 `bookworm`을 유지한다.
- Tailscale 1.104.7 적용 후 데몬 활성, tailnet 온라인, 상태 경고 없음, 기존 IPv4 서브넷 경로 광고를 확인했다. 패치 전 DEB와 상태 파일은 호스트의 `/root/tailscale-prepatch.30Rx4rbd/`에 보관했다.
- DSM의 NFS 포트는 응답하고 마운트 항목도 보이지만, Proxmox에서 `nas-backups` 활성화와 백업 목록 조회가 시간 초과됐다. 일일 백업 작업의 `keep-last` 필드도 파싱 경고가 발생했다. 백업의 열람과 복구 경로를 확인할 때까지 호스트·게스트의 광범위한 패치와 재부팅을 보류한다.
- [Tailscale 공식 보안 공지](https://tailscale.com/security-bulletins)
- [Proxmox 운영 가이드](https://pve.proxmox.com/pve-docs/pve-admin-guide.pdf)


### 2026-11-29 실행 준비

- 직결 SSH로 Proxmox 9.2.2 및 구동 커널 `7.0.2-6-pve`, VM 101과 LXC 6대를 확인했다. 기존 무료 Proxmox 저장소를 `trixie`로 수정했다. APT 시뮬레이션에서 `pve-manager 9.3.1`과 커널 `7.0.14-31-pve`, 업그레이드 267개, 신규 설치 10개, 제거 0개를 확인했다. 후보 패키지는 다운로드했다.
- `nas-backups`는 다시 응답했으나 최초 조회 당시 백업은 0개였다. CT 102 백업의 NFS 쓰기 및 원본과의 바이트 일치, Proxmox 목록 표시를 확인했다. 일일 예약 잡은 `prune-backups keep-last=3`으로 수정했으며 API에서 반영을 확인했다.
- 호스트 설정·부팅 구성, LXC 102·103·104·105·107·109의 스냅샷 백업, VM 101 설정과 RR 로더 이미지를 호스트의 `/var/lib/vz/self-nas-preupgrade.FVU746Bn/`에 보관했다. CT 102는 CT 100으로 복원하고 네트워크 장치 제거 및 정지 상태를 확인했다. Immich PostgreSQL 덤프는 네트워크를 차단한 임시 PostgreSQL에 복원하여 사용자 테이블 66개를 확인했다.
- Immich는 패치 전에 사진 NFS 마운트 시간 초과로 재시작을 반복했다. 기존 `/mnt/photo` NFS를 마운트하고 원본 데이터 위치의 무결성 마커를 확인한 뒤 기존 이미지로 서버를 재시작했다. 내부 및 LAN에서 API `pong`을 확인했다.
- CT 107 루트 볼륨은 4 GiB 중 약 205 MiB가 남아 있었다. 이미지 교체에 필요한 공간을 산정하고 확보한 뒤 진행한다.
- LXC 6대가 상속한 Tailscale DNS에서 패키지 도메인 조회가 실패했다. 각 CT의 기존 `resolv.conf`를 보관하고 LAN 게이트웨이 DNS(`192.168.1.1`)를 지정해 Debian 도메인 조회를 검증했다. 호스트의 Tailscale 설정은 유지했다.
- 호스트와 별개인 맥북 저장소 `~/NAS-backups/self-nas-2026-11-29/`에 CT 백업 6개, 호스트 설정·부팅 구성, VM 설정·RR 로더, Immich DB 덤프를 복사했다. 모든 사본의 SHA-256이 일치했고 LXC 압축 파일 6개의 전체 압축 해제를 검사했다. Immich 사진 NFS는 별도 아카이브로 보관하고 압축 검증을 완료했다.
- Proxmox APT 적용 종료 코드 0, `pve-manager 9.3.1`, 미적용 APT 업데이트 0개, `dpkg --audit` 출력 없음, PVE 핵심 서비스 활성 상태를 확인했다. GRUB에는 새 커널 `7.0.14-31-pve`와 기존 `7.0.2-6-pve` 부팅 항목이 있다. 로컬 콘솔 및 SSH 재접속 가능 확인을 받고 재부팅했다.
- VM 101의 DSM 검색 응답은 DS920+ 모델, 7.4 계열 빌드 90080, 업데이트 번호 0을 보고했다. 사용자 결정에 따라 확인한 빌드를 유지한다.
- 재부팅 후 직결 SSH에서 `pve-manager 9.3.1`, 구동 커널 `7.0.14-31-pve`, PVE 핵심 서비스와 `tailscaled` 활성 상태, VM 101·LXC 6대 기동, `/dev/dri` 노출, DSM 웹·NFS 백업 목록 및 주요 앱 HTTP 응답을 확인했다. VM 콘솔에서 RR `26.7.4`와 DS920+ 구성을 확인했다. PDS1에 약 6.8 TiB가 사용 중이며 별도 복구 사본은 확인되지 않았다.
- DSM이 LXC보다 늦게 기동하면서 Immich 서버가 사진 NFS를 다시 인식하도록 기존 서버를 재시작했다. API `pong`을 확인한 뒤 VM 101의 LXC 기동 전 지연을 30초에서 150초로 조정했다. 다음 호스트 재부팅에서 지연 조정 효과를 확인한다.
- CT 107은 롤백 이미지 보존 및 신규 이미지 다운로드 공간 확보를 위해 루트 볼륨을 4 GiB에서 8 GiB로 확장했다. 확장 후 여유 공간은 4.0 GiB다.
- CT 109는 기존 Docker 이미지와 신규 이미지를 함께 보관하기 위해 루트 볼륨을 8 GiB에서 12 GiB로 확장했다. 확장 후 여유 공간은 5.8 GiB였다.
- CT 102는 Debian 패키지 70개 적용 후 DNS를 확인했다. AdGuard Home 1.0.0 설정 검사에서 운영 YAML이 스키마 34에서 35로 바뀌었고, 첫 원복에서 구버전이 해당 스키마를 읽지 못해 DNS가 일시 중단됐다. CT 백업에서 스키마 34 YAML을 복구하고 DNS 응답을 확인했다. 설정 파일 복제본으로 재검사하고 패치 전 바이너리·데이터를 다시 보관한 뒤 1.0.0을 적용했다. 외부 도메인 A 레코드 질의에 정상 응답했다.
- CT 103은 Debian 패키지 72개와 Docker Engine `29.10.1`·Compose `5.8.1`을 적용했다. Immich 서버·ML을 `3.4.2`로 교체하고 공식 Compose의 Valkey 9 digest를 적용했다. PostgreSQL 14·VectorChord 이미지는 대상 공식 Compose와 동일했다. 마이그레이션 후 버전 API가 `3.4.2`로 응답했다. 이전 DB 덤프·물리 사본·Compose는 CT의 서비스별 원복 디렉터리에 있다. 시작 로그에 스키마 차이 경고가 있었지만 마이그레이션 완료 뒤 읽기 전용 `immich-admin schema-check`가 미적용 마이그레이션 및 스키마 차이 없음으로 종료했다.
- CT 104는 Debian 패키지 81개와 Gonic `0.23.0`을 적용했다. 이전 바이너리와 DB 디렉터리를 보관했고 서비스 HTTP 응답을 확인했다.
- 호스트의 Cockpit은 `337-1+deb13u2`이며 소켓은 활성 상태다. 확인한 호스트 및 CT에서 Caddy 활성 서비스는 발견되지 않았다.
- CT 107은 구버전 이미지와 신버전 이미지 다운로드 뒤 여유 공간이 68 MiB로 떨어져 Docker 패키지 설치가 시작 전에 중지됐다. 루트 디스크를 8 GiB에서 12 GiB로 추가 확장하고 여유 3.9 GiB를 확인한 뒤 재시도했다.
- Debian 12 패키지 적용 대수는 6대다. 대상별 패키지 수는 CT 102/103/104/105/107/109 순서로 70/72/81/71/72/71개다.
- CT 107은 Docker Engine `29.10.1`·Compose `5.8.1`, Homepage `2.8.0`, Uptime Kuma `2.5.12`, MeTube `2026.11.24`를 적용했다. Kuma SQLite 검사 결과 정상이며 마이그레이션 전후 모니터 6개를 확인했다. MeTube 한글 패치를 재적용하고 UI 및 오디오·영상 저장 디렉터리 쓰기 권한을 확인했다.
- CT 105는 Jellyfin 12.4+deb12와 FFmpeg 8을 적용했다. 새 커널의 렌더 장치 그룹을 Jellyfin 서비스가 사용할 수 있게 CT에 그룹과 systemd 설정을 추가했다. 그룹 등록 뒤 서비스가 시작됐고, DB 마이그레이션 완료 후 HTTP 상태 Healthy와 iGPU H.264 인코딩을 확인했다.
- CT 109는 Docker Engine `29.10.1`·Compose `5.8.1`, FlareSolverr `3.5.2`, qBittorrent `5.3.1`, Prowlarr `3.1.0.5799`, Radarr `7.0.3.10918`, Sonarr `4.0.20.3014`, Seerr `3.5.2`를 적용했다. 서비스별 HTTP 및 Seerr 상태 API를 확인했다. Seerr는 기존 Jellyseerr 설정을 `/opt/media-stack/seerr_config`로 복제해 마이그레이션했다. 원복용 Jellyseerr 설정은 기존 경로에 보관했다. 두 SQLite DB에서 무결성 확인 및 사용자·미디어·요청 건수 일치를 검증했다.
- 복원 검사에 쓴 격리 CT 100은 데이터 확인 후 정리했다. 검사에 사용한 원본 CT 102 백업은 호스트·NFS·맥북에 보관돼 있다.

#### 적용 로그와 원복 자료 위치

- 호스트의 패치 전 백업 및 적용 로그는 `/var/lib/vz/self-nas-preupgrade.FVU746Bn/`에 있다. `app-<CTID>.log`에서 서비스별 원복 디렉터리와 적용 digest를, `guest-os-*.log`에서 Debian 적용 결과를 확인할 수 있다.
- LXC 앱의 원복 디렉터리는 해당 LXC의 `/root` 아래에 있다. 이전 Docker 이미지는 `self-nas-rollback/<서비스>:2026-11-29` 태그로 남겼다. 데이터가 마이그레이션된 서비스는 이전 Compose·이미지와 같은 시점의 상태 데이터를 함께 복원한다.
- 맥북의 `~/NAS-backups/self-nas-2026-11-29/`에는 호스트 설정·부팅 구성과 LXC 백업, RR 로더 및 Immich DB·사진 사본이 있다.

### 후속 운영 검증

- 사용자 요청에 따라 일일 04:00 및 월요일 01:00 예약 백업에서 DSM VM 101을 제외했다. 두 잡의 API 설정에서 `exclude: 101`을 확인했다.
- `nas-backups`의 NFS 4.1 마운트에서 조회 시간 초과를 재현했다. 동일 공유의 NFS 3 읽기 테스트 성공 후 해당 스토리지만 `vers=3,nolock`으로 전환했다. LXC 6대 스냅샷 백업을 수동 실행해 성공했고, 생성된 아카이브 6개 모두 압축 무결성 검사를 통과했다. 예약 시각의 자동 실행과 다음 정기 재부팅에서의 DSM 기동 대기는 확인이 남았다.
- Jellyfin에 표준 인증 헤더로 접속해 기존 라이브러리 영상의 첫 64 KiB를 HTTP 206으로 읽었다. MeTube에 MDN 샘플 영상을 요청해 H.264/AAC 파일 다운로드를 확인하고 테스트 기록 및 파일을 정리했다.
- Uptime Kuma의 기존 활성 Telegram 대상으로 테스트 알림 1건을 보내 공급자의 전송 성공 응답을 받았다. 사용자 기기의 수신 확인은 남았다.
- Seerr에 설정된 Sonarr·Radarr 연동 API는 인증 요청에 응답했다. Sonarr에는 다운로드 클라이언트가 등록돼 있지 않고, 두 앱에서 Prowlarr 인덱서 장애가 보고돼 요청부터 가져오기까지의 검증은 미완료다.
- Tailscale 호스트에서 온라인 피어의 응답을 확인했다. 별도 클라이언트에서 NAS 서브넷에 접근하는 검증과 Immich 모바일 업로드는 남았다.
- 모바일 업로드·서브넷 원격 접속·Seerr 흐름 등 확인이 남아 있어 패치 전 임시 원복 백업을 보존한다.
- Sonarr에 qBittorrent를 연결했다. 사전 테스트가 공유 비율 도달 시 토렌트를 삭제하는 qBittorrent 설정을 감지해 해당 동작을 일시정지로 변경했다. Sonarr 전용 카테고리는 `sonarr`이며 완료·실패 자동 삭제는 비활성 상태다. 연결 테스트와 활성 등록을 확인했다. 인덱서 장애로 Seerr 요청부터 가져오기까지의 검증은 남았다.
- Prowlarr 로그에서 1337x의 HTTP 403과 Sonarr·Radarr의 재시도 제한 응답을 확인했다. 1337x만 비활성화했고, 연동 앱에 RSS·자동·수동 검색 비활성화가 반영됐다. 나머지 인덱서 5개의 Torznab 응답과 실제 공개 영화 검색을 확인했다.
- Seerr에서 Blender 공개 영화로 전체 흐름을 시험했다. Big Buck Bunny는 요청·승인·Radarr 등록에 성공했으나 시더·품질·용량 조건을 충족하는 결과가 없어 테스트 기록만 정리했다. Sintel은 Seerr 요청 8 → Radarr 영화 5 → qBittorrent 다운로드까지 확인했다. 마지막 확인 당시 시더 전송 속도가 낮아 다운로드가 진행 중이었으며 자동 가져오기는 미검증 상태다.
- 임시 원복 백업은 보존한다. 남은 항목은 Sintel 가져오기, Immich 모바일 업로드, 별도 tailnet 클라이언트 접속, Telegram 단말 수신, 예약 백업 자동 실행 및 정기 재부팅 확인이다.
- Sintel이 qBittorrent 다운로드를 완료했고 Radarr의 자동 가져오기 이벤트 `downloadFolderImported` 및 라이브러리 파일을 확인했다. Jellyfin에 해당 파일의 추가를 알린 뒤 TMDb 일치 및 실제 HTTP 206 스트림을 확인했다. Seerr에서 최근 추가 항목 동기화를 실행했고 테스트 요청의 상태가 시청 가능(5)으로 바뀌었다. 테스트 영상은 재생 확인용으로 남겨 두었다.
- 사용자 기기의 Immich 모바일 업로드·별도 tailnet 접속·Telegram 수신과 다음 예약 백업·정기 재부팅 확인이 남아 있어 임시 원복 백업을 보존한다.
- 별도 재부팅 검증에서 VM 101은 19:50:15에 기동했고 NFS 포트는 19:52:12에 응답했다. LXC 102는 19:52:46, LXC 103은 19:52:51에 시작했다. Immich 사진 NFS, 서버 재시작 0회 및 API pong, Jellyfin·DNS·CT 107·Seerr 응답을 확인했다.
- Proxmox 스케줄러가 19:55 일회성 CT 102 검증 잡을 자동 실행해 19:55:09에 성공했고 zstd 아카이브 무결성도 통과했다. 검증용 잡을 정리했다. 기존 일일·주간 예약 시간은 유지하고 두 잡 모두 VM 101 제외를 다시 확인했다.
- 서버 측 검증을 마쳤다. Immich 모바일 업로드, 별도 tailnet 클라이언트 접속, Telegram 단말 수신 확인이 남아 임시 원복 백업을 보존한다.
- 사용자가 Telegram 테스트 알림 수신과 Swiftfin·Amperfy 접속을 확인했다. Immich 모바일 업로드 및 별도 Tailscale 기기의 서브넷 경유 여부는 확인이 남았다.
- 사용자는 Swiftfin·Amperfy를 Wi-Fi 밖에서, Tailscale이 켜진 상태로 접속했다고 확인했다. 원격 앱 접속은 확인됐으며, 앱이 접속한 주소와 Tailscale 서브넷 경유 여부는 아직 확인하지 못했다.
- 사용자가 Immich 모바일 앱 접속을 확인했다. 모바일에서 새 사진을 업로드해 서버에 저장되는지 확인하는 항목은 남아 있다.

### 작업 종료 및 임시 백업 정리

- 사용자 승인으로 작업을 완료 처리했다. Immich 모바일 사진 업로드와 Tailscale 서브넷 경유는 별도 완료 확인 없이 종료했다.
- 맥북·Proxmox·NFS의 패치 전 임시 백업 사본, LXC 6대의 앱 원복 디렉터리, 원복용 Docker 태그 13개를 정리했다. 위 작업 기록의 원복 사본 위치는 당시 기록이다.
- 정리 후 NFS 운영 백업 7개가 LXC 6대에 대해 남아 있고, 두 예약 잡에서 DSM VM 101을 제외한 설정을 확인했다. VM 101 실행 상태 및 Immich·Jellyfin 응답도 확인했다.
