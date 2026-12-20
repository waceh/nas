# 2026-12-20 DDNS가 사설 IP를 가리켜 앱 접속 불가

> 상태: 복구 완료. 원인은 확정하지 못했고, 같은 증상이 다시 생기면 그때 확인과 재발 방지 조치를 하기로 했다.

## 증상

- Immich, Amperfy, Swiftfin, Jellyseerr 앱 모두 접속 실패. 집 안과 밖 모두 같은 증상.
- 앱 4개 모두 `waceh.iptime.org`를 서버 주소로 쓴다.

## 점검 결과 (맥북, 집 Wi-Fi)

| 항목 | 결과 |
|---|---|
| 공유기, Proxmox, 헤놀로지, LXC 102~109 | 모두 핑 응답 |
| 서비스 응답 (내부 IP) | Immich `pong`, Jellyfin `Healthy`, Gonic·Jellyseerr·Homepage·Kuma·MeTube·qBittorrent 포트 응답 |
| 공인 IP로 2283, 4747, 8096, 5055 접속 | 모두 정상. 포트포워드와 Super DMZ는 문제없음 |
| `waceh.iptime.org` 조회 | **`192.168.55.39`**. 권한 DNS `ns1`, `ns2.iptime.org`도 같은 값. 이 주소는 응답 없음 |
| ipTIME DDNS 설정 화면 | "정상등록", 등록 IP는 공인 IP, 최종 등록 12/6 19:34, 다음 갱신 12/23 |

NAS와 서비스는 정상이었다. DDNS 서버의 기록만 사설 IP로 바뀌어 있었고, 공유기 화면에는 그 변경이 나타나지 않았다.

## 조치

1. ipTIME **고급 설정 → 특수기능 → DDNS 설정**에서 **적용**을 눌러 다시 등록 (12/20 20:04, 다음 갱신 2027-01-06).
2. 권한 DNS와 AdGuard에서 공인 IP 응답 확인.
3. 도메인으로 2283, 4747, 8096, 5055에 접속해 모두 HTTP 200 확인 (집 안 NAT 루프백). 외부(LTE) 시험은 하지 않았다.

## 원인 (미확정)

- **다른 기기가 덮어썼다는 가설: 기각.** ipTIME DDNS 관리서버에 이 이메일로 등록된 호스트는 `waceh.iptime.org` 하나이고, 기기는 이 BE3600P뿐이다.
- **유력한 가설:** U+ 공유기가 재부팅되거나 회선이 잠깐 끊기는 동안 ipTIME WAN이 Super DMZ 공인 IP 대신 사설 IP(`192.168.55.x`)를 받았을 수 있다. 공유기가 그 IP로 DDNS를 갱신했고, 공인 IP로 돌아온 뒤에는 다시 등록하지 않았다는 시나리오다.
- **남은 의문:** 그렇다면 DDNS 화면의 최종 등록 시각이 바뀌었어야 하는데 12/6 그대로였다. ipTIME 시스템 로그는 이번에 확인하지 않았다.
- 12/6 공유기 교체 때 처음 조회한 값도 `192.168.55.39`였다. 당시에는 공용 DNS 캐시로 판단했는데, 같은 원인이었을 가능성이 있다 ([12/6 패치 노트](2026-12-06-router-swap-asus-to-iptime.md)).

## 다시 생기면

1. DDNS 값과 공인 IP를 비교한다.
   ```bash
   dig +short waceh.iptime.org @ns1.iptime.org
   curl -s https://api.ipify.org; echo
   ```
2. 다르면 **다시 등록하기 전에** ipTIME **관리도구 → 시스템 로그**에서 WAN 끊김이나 IP 변경 기록을 확인해 원인을 확정한다.
3. DDNS 설정 화면에서 **적용**을 눌러 다시 등록하고, 위 명령으로 공인 IP가 나오는지 확인한다.
4. 앱이 계속 안 되면 앱을 완전히 종료했다가 다시 연다 (TTL 60초).

## 재발 방지 후보 (보류)

- Uptime Kuma에 `http://waceh.iptime.org:8096/health` HTTP 모니터를 추가해, DDNS가 틀어지면 텔레그램 알림을 받는다.
- 개인 도메인 + Cloudflare 전환 ([TODO](../TODO.md) 1번 외부 공개 방식 A).
