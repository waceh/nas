# 2026-12-06 공유기 교체 (ASUS ➔ ipTIME BE3600plus)

> 상태: 완료. 내부망, 외부 접속, 보안 점검, 앱 재설정, WOL(집 안, 외부 VPN 경유)까지 확인했다. 사용자용 웹 페이지(:8088)는 범용 웹서버 구성 시 함께 진행하기로 보류했다. 절차와 재발 방지 체크리스트는 [`02_network_setup.md`](../docs/02_network_setup.md) 8장에 있다.

## 작업 목록

- [x] ipTIME 내부 IP를 `192.168.1.1/24`로 변경 (기본값 `192.168.0.1`), DHCP `192.168.1.10~99`, 임대 2시간
- [x] LG U+ Super DMZ를 ipTIME **WAN MAC**으로 재등록, ipTIME 외부 IP가 공인 IP인지 확인
- [x] ipTIME DDNS 등록: `waceh.iptime.org` (권한 DNS `ns1/ns2.iptime.org`에서 공인 IP 응답 확인)
- [x] 헤놀로지 LAN 1을 DHCP ➔ 정적 IP `192.168.1.132`로 변경, NFS 사용 LXC 재시작
- [x] 포트포워드 5개 등록: 2283, 4747, 8096, 5055, 6881 TCP/UDP
- [x] DSM 라우터 구성(UPnP) 규칙 전부 삭제, 공인 IP에서 의도한 포트만 열린 것 확인
- [x] DHCP DNS를 AdGuard(`192.168.1.102`)로, 보조 DNS는 U+ DNS 유지
- [x] DSM 보안 점검: SSH, Telnet 끄기, 자동 차단, 로그인 기록 확인 (사용자 수행)
- [x] ipTIME 국가별 접속 제한 적용 (사용자 수행)
- [x] DSM의 `waceh.asuscomm.com` Let's Encrypt 인증서와 오타 도메인 `waceh.asuscom.com` 항목 삭제
- [x] WOL 등록 및 집 안에서 실제 부팅 확인, 부팅 후 약 3분 내 전체 서비스 기동
- [x] 외부 WOL 경로: ipTIME WireGuard 서버 + 아이폰 WireGuard 앱으로 공유기 WOL 화면 접속 확인
- [ ] 외부(LTE)에서 꺼진 NAS를 실제로 켜는 시험
- [x] 앱 주소 교체 (Immich, Amperfy, Swiftfin, Jellyseerr) 및 재생 확인
- [x] Homepage 대시보드 링크 교정 (`fix_homepage_links.sh`)
- [x] Gonic 색인에서 `@eaDir`, `#recycle`, `.DS_Store` 제외
- [x] 레포 문서·스크립트의 도메인과 공유기 설명 교체
- [ ] 사용자용 웹 페이지 공개 (:8088, 예정)

## 이전(ASUS)과 현재(ipTIME) 구성 비교

ASUS 모델명과 공유기 내부 설정 화면은 교체 시점에 확인하지 못했다. ASUS 열은 레포 문서와 교체 과정에서 관찰한 동작을 근거로 적었다.

| 항목 | ASUS (교체 전) | ipTIME BE3600plus (현재) |
|---|---|---|
| LAN 게이트웨이 | `192.168.1.1/24` | `192.168.1.1/24` (기본 `192.168.0.1`에서 변경) |
| U+ Super DMZ 대상 | ASUS WAN MAC | ipTIME WAN MAC |
| DDNS | `waceh.asuscomm.com` (ASUS 무료 DDNS) | `waceh.iptime.org` (ipTIME 무료 DDNS) |
| 헤놀로지 `.132` | DSM은 DHCP. ASUS가 매번 `.132`를 내줌 (DHCP 예약으로 추정) | DSM 정적 IP `.132`. 공유기 설정과 무관 |
| 포트포워드 | 문서상 2283, 4747, 8096 (+5055) | 2283, 4747, 8096, 5055, 6881 TCP/UDP |
| UPnP 자동 개방 | DSM 라우터 구성으로 다수 포트가 열려 있었을 가능성 높음. 교체 후에도 같은 규칙이 DSM에 남아 있었고, `asuscomm` 인증서가 80번 경유로 갱신된 흔적이 있음 | DSM 규칙 삭제. UPnP 규칙에는 Tailscale 2개만 남음 |
| DHCP DNS | AdGuard `192.168.1.102` + `1.1.1.1` | AdGuard `192.168.1.102` + U+ DNS |
| WOL | ASUS Router 앱 | 집 안 `http://192.168.1.1/ui/wol`, 외부는 WireGuard 경유 |
| 원격 VPN | Tailscale (NAS 켜져 있을 때만) | Tailscale + ipTIME WireGuard (NAS 꺼져 있을 때 WOL용) |
| DSM 인증서 | `waceh.asuscomm.com` Let's Encrypt | `synology.com` 자체 서명 (DSM은 외부 비공개) |

## 교체 중 발견한 문제

| 문제 | 영향 | 조치 |
|---|---|---|
| ipTIME 기본 대역 `192.168.0.x` | NAS 전체(정적 `192.168.1.x`)가 인터넷 단절 | 공유기 내부 IP를 `192.168.1.1`로 변경 |
| 헤놀로지 LAN 1이 DHCP | `.132` 대신 `192.168.1.12`를 받아 LXC의 NFS 마운트 실패. Immich, Gonic 기동 실패, Jellyfin·Gonic은 목록만 보이고 재생 실패 | DSM에서 정적 IP 지정 후 NFS 사용 LXC 재시작. 다음 부팅부터 정상 |
| DSM 라우터 구성(UPnP) | 공인 IP에서 SSH(22➔51499), Telnet(23), SMB(137-139, 445), NFS(111, 892, 2049), AFP(548), FTP, rsync, iSCSI, DSM(5000/5001, 80, 443) 개방 | DSM 규칙 전부 삭제, 외부 포트 재검사. 사용자가 DSM 로그와 자동 차단 확인 |
| WireGuard 접속 후 공유기 화면이 "공유기 정보를 가져오고 있습니다"에서 멈춤 | VPN 대역(`10.170.163.x`)에서 온 관리 요청을 공유기가 거부 | WireGuard 서버 설정의 **VPN 내부 통신: NAT 켜짐** |
| Amperfy에서 특정 곡 재생 실패 | NFS 단절 중에 깨진 캐시 파일이 폰에 남음 | Amperfy 캐시 삭제 |
| DDNS 조회가 처음에 `192.168.55.39` | 당시에는 공용 DNS 캐시에 남은 이전 기록으로 판단. 12/20 권한 DNS에서 같은 값이 다시 나와 공유기가 사설 IP를 등록했을 가능성이 생김 ([12/20 패치 노트](2026-12-20-ddns-private-ip.md)) | 권한 DNS에서 정상 확인. TTL 60초 후 해소 |

## ASUS로 되돌릴 때 (원복 절차)

1. ASUS를 U+ 공유기 LAN 포트에 연결하고 NAS 랜선 2개(nic0, nic1)를 ASUS LAN 포트로 옮긴다.
2. ASUS LAN IP가 `192.168.1.1/24`인지 확인한다. 헤놀로지는 이제 정적 IP라 DHCP 예약은 필요 없다.
3. U+ Super DMZ를 **ASUS WAN MAC**으로 다시 등록하고, ASUS WAN IP가 공인 IP인지 확인한다.
4. ASUS DDNS `waceh.asuscomm.com`을 다시 활성화한다. 오래 쓰지 않았다면 호스트 이름이 해제되었을 수 있다.
5. ASUS에 포트포워드 5개를 등록하고, **UPnP를 끄거나 DSM 라우터 구성이 비어 있는지** 확인한다.
6. 앱 주소, Homepage 링크(`fix_homepage_links.sh`의 도메인 치환 방향 반대로), 레포 문서의 도메인을 되돌린다.
7. 공인 IP에서 의도한 포트만 열려 있는지 [`02_network_setup.md`](../docs/02_network_setup.md) 8장의 `nc` 반복문으로 확인한다.

## 검증 결과

- 맥북 `192.168.1.11` 할당, 게이트웨이 `192.168.1.1`, DNS `192.168.1.102` / U+ DNS 수신 확인.
- AdGuard에서 `doubleclick.net`이 `0.0.0.0`으로 차단되는 것 확인.
- 헤놀로지 `.132`의 DSM(5000/5001), NFS(2049), SMB(445) 응답, SSH(22)와 Telnet(23) 닫힘 확인.
- Immich `/api/server/ping` 응답 `pong`, Jellyfin `/health` 200, Gonic·Jellyseerr·qBittorrent·Kuma·MeTube 포트 응답 확인.
- `waceh.iptime.org`로 2283, 4747, 8096, 5055 응답 확인 (집 안 NAT 루프백). 공인 IP에서 22, 23, 139, 445, 2049, 5000, 5001, 8006, 8080 닫힘 확인.
- WOL로 NAS 부팅 후 179초에 전체 서비스 응답 확인.
- 사용자가 Swiftfin, Amperfy 재생, 앱 주소 교체, WireGuard 경유 공유기 접속을 확인.

## 남은 항목

- 외부(LTE)에서 꺼진 NAS를 WireGuard + WOL로 실제로 켜는 시험.
- 사용자용 웹 페이지 공개: 범용 웹서버(LXC 106 후보)를 정할 때 함께 진행.
- ipTIME DDNS도 공유기 브랜드에 묶여 있다. 다시 교체할 가능성이 있으면 개인 도메인 + Cloudflare DDNS 전환을 검토한다.
