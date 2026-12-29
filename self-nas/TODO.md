# 📝 TODO (보류 및 남은 작업)

> 마지막 갱신: 2026-12-06. 끝난 항목은 체크하고, 관련 문서나 패치 노트 링크를 남긴다.

---

## 1. 웹서버 + DB + 실험 환경 (보류)

**목표**: 직접 만든 웹앱(예: DB 없이 만든 GitHub Pages 게임 같은 것)에 DB를 붙여 기능을 확장하고 외부에 공개한다. 캐시, S3 같은 구성요소가 나중에 추가될 수 있다.

### 지금까지 정한 것
- **운영 / 실험 번호 분리**: `1xx`는 운영, `9xx`는 실험·PoC.
- **LXC 901 `lab`** (실험, 비공개)
  - IP `192.168.1.191` (9xx ➔ `.19x` 대역, DHCP `.10~.99`와 운영 대역과 겹치지 않음)
  - SSD `local-530`, 2코어 / 2~4GB, `onboot 0` (쓸 때만 켬)
  - 예약 백업에서 제외, 실험 전 `pct snapshot 901 <이름>`으로 대체
  - Docker compose, 서비스별 `/opt/lab/<서비스명>/`
  - 외부 공개 없음, 밖에서는 Tailscale
- **LXC 110 `web`** (공개 전용, 운영)
  - IP `192.168.1.110`
  - Docker compose: `caddy`(유일한 입구, HTTPS) + 앱들 + `postgres`(데이터는 이 LXC의 SSD)
  - **헤놀로지 공유 폴더 마운트 금지**
  - **Proxmox 방화벽으로 LAN(`192.168.1.0/24`) 방향 연결 차단**, 인터넷 방향만 허용
- **흐름**: 901에서 만들고 시험 ➔ 완성되면 110으로 옮겨 공개.
- **가용성**: NAS가 켜져 있을 때만 접속되는 구조로 확정 (24시간 가동은 고려하지 않음).
- **OCI**: 사용하지 않음 (deprecated 예정). 공개 서비스는 NAS에서 운영.

### Docker 운영 규칙 (두 LXC 공통)
- 서비스마다 폴더 하나에 데이터와 설정을 둔다.
- DB, 캐시 등 내부용은 `ports:` 없이 Docker 내부 네트워크로만 통신한다.
- 컨테이너마다 `mem_limit`을 건다.
- 이미지 태그는 `latest` 대신 버전으로 고정한다.
- 서비스 목록(이름, 내부 포트, 데이터 위치, 외부 공개 여부)을 문서에 기록한다.
- **DB는 NFS(헤놀로지) 위에 두지 않는다.**
- S3를 넣는다면 MinIO 외에 Garage, SeaweedFS도 검토한다. 메타데이터는 SSD, 파일은 WD Gold. 26TB 미디어 디스크는 스핀다운 때문에 피한다.

### 결정 대기
- [ ] **외부 공개 방식**
  - A. 개인 도메인 + Cloudflare Tunnel (추천): 공유기 포트 0개, 집 IP 숨김, 공유기 교체와 무관, 도메인 연 1~2만 원
  - B. `waceh.iptime.org` + 80/443 포트포워딩: 무료, 경로 방식(`/game`), 집 IP 노출
  - B로 시작해 A로 옮기는 것도 가능 (Caddy 설정 변경)
- [ ] 첫 대상 앱과 DB 종류 (Postgres 등)

### 결정 후 할 일
- [ ] LXC 901, 110 설계 문서와 설치 스크립트 작성
- [ ] 예약 백업에 `exclude 901` 반영 (`setup_backup_schedule_pve.sh`)
- [ ] 문서의 **LXC 106 (Dev Web Server, 예정)** 항목을 901 / 110 구성으로 대체
- [ ] 사용자용 사용법 페이지(`family_guide.html`)를 110의 Caddy 아래(예: `/guide`)로 이전, 8088 임시안 폐기
- [ ] `docs/97_oci_hybrid_ai_service_and_ollama_architecture.md`에 deprecated 표시

---

## 2. 공유기 교체 후속 ([패치 노트](patch-notes/2026-12-06-router-swap-asus-to-iptime.md))

- [ ] 외부(LTE)에서 꺼진 NAS를 ipTIME WireGuard + WOL로 실제로 켜는 시험
- [ ] 사용자용 웹 페이지 공개 (1번 웹서버 결정에 따름)
- [ ] 공유기 브랜드에 묶이지 않는 도메인 검토 (1번 공개 방식 A와 같이 결정)
- [ ] 사용자 설명서의 남은 아이디 채우기: AdGuard, Uptime Kuma, Jellyfin, ipTIME
- [ ] DDNS 사설 IP 재발 방지 (12/29 재발, 공유기 재시작 뒤 발생): 공유기를 멀티탭 스위치와 분리된 상시 전원으로 이동, Kuma 도메인 모니터 추가 ([12/20 패치 노트](patch-notes/2026-12-20-ddns-private-ip.md))

---

## 3. 2026-11-29 보안 패치 후속 ([패치 노트](patch-notes/2026-11-29-security-upgrades.md))

- [ ] 별도 tailnet 클라이언트에서 Tailscale 서브넷 경유 접속 검증
- [ ] Immich 모바일 사진 업로드 확인
- [ ] RR 로더 26.7.4 별도 검토
