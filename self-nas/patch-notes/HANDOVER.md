# Self-NAS 업그레이드 인수인계

**Proxmox, Debian LXC 6대 및 앱 패치를 적용했다. 사용자 결정에 따라 DSM은 빌드 90080을 유지한다. RR 로더는 별도 검토 항목이다.**

## 새 세션에 붙여 넣을 메시지

> `/Users/w/IdeaProjects/nas/self-nas/patch-notes/HANDOVER.md`와 연결된 업그레이드 계획을 읽어줘. DSM은 현재 빌드 90080을 유지하기로 했어. 남은 서비스 검증과 작업 기록을 확인해줘.

## 이어받을 상태

- [전체 작업 목록, 목표 버전 및 원복 절차](2026-11-29-security-upgrades.md)
- **Tailscale:** 이전 단계에서 Tailscale `1.102.3 → 1.104.7` 적용했다. 데몬 활성, tailnet 온라인, 기존 서브넷 광고를 확인했다. 별도 tailnet 클라이언트에서의 접속 확인은 남아 있다. 이전 DEB와 상태 사본은 Proxmox 호스트의 `/root/tailscale-prepatch.30Rx4rbd/`에 있다.
- **Proxmox:** 호스트 패키지 9.3.1 설치 및 재부팅 검증 완료. 구동 커널은 7.0.14-31-pve다.
- **LXC 및 앱:** Debian LXC 6대와 앱을 패치했다. 주요 서비스 응답과 Jellyfin iGPU를 검증했다. Telegram 수신과 Swiftfin·Amperfy·Immich 접속을 확인했다. 모바일 업로드와 Tailscale 경유는 별도 검증 없이 사용자 승인으로 작업을 종료했다.
- **DSM:** 현재 빌드 90080 유지. 업그레이드 대상에서 제외.
- **RR 로더:** 26.7.4 설치 상태. 별도 검토 항목.
- **백업 확인:** 일일·주간 예약 작업에서 DSM VM 101을 제외했다. NFS 3으로 전환한 뒤 LXC 6대 수동 백업과 압축 무결성 검사를 완료했다. 사용자 완료 승인 후 이번 업그레이드의 임시 원복 백업을 정리했다. 운영 백업은 남아 있다.
- **호스트 저장소:** Debian 13 호스트의 무료 Proxmox 저장소를 `trixie`로 정정했다. Debian 12 LXC 저장소에는 `bookworm`을 유지한다.

## 실행 요청을 받은 뒤

1. 맥북 직결 SSH(`root@10.10.10.1`)를 사용한다. 이전 세션의 SSH 소켓을 사용할 수 있는지는 새 세션에서 확인한다. 연결을 다시 열어야 하면 사용자가 맥 터미널에서 아래 명령을 실행하고 비밀번호를 직접 입력한 뒤 소켓 경로를 전달한다. 비밀번호, 키 내용 및 소켓 경로를 패치 노트에 저장하지 않는다.
   ```bash
   nas_ssh_dir=$(mktemp -d /tmp/nas-ssh.XXXXXXXX)
   printf 'SSH 소켓: %s/control\n' "$nas_ssh_dir"
   ssh -M -N -S "$nas_ssh_dir/control" root@10.10.10.1
   ```
2. NFS 백업을 열람하고 대상별 복구 수단을 검증한다.
3. 기존 실행 기록을 확인한 뒤 사용자 계정이 필요한 검증을 진행한다. 실제 버전과 결과를 기록한다.
