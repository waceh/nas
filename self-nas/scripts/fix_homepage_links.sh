#!/usr/bin/env bash
# ==============================================================================
# Homepage 대시보드 링크 교정 (2026-12-06 공유기 교체 후속)
# ==============================================================================
# - 실행 위치: Proxmox 호스트 root
# - 대상: LXC 107의 /opt/homepage/config/services.yaml (링크 줄만 변경)
# - AdGuard 위젯 계정, auth-proxy 등 나머지 설정은 건드리지 않음
# - 외부 개방 포트(2283/4747/8096/5055)는 waceh.iptime.org,
#   닫힌 포트(PVE/DSM/Cockpit/Kuma/MeTube/qBit)는 내부 IP로 변경
# - 실행 전 services.yaml.bak-<시각> 백업 생성
# ==============================================================================
set -euo pipefail

CTID="${CTID:-107}"
F=/opt/homepage/config/services.yaml

if [ "$(id -u)" -ne 0 ]; then echo "[ERROR] Proxmox 호스트 root로 실행하세요."; exit 1; fi
if ! pct status "$CTID" &>/dev/null; then echo "[ERROR] LXC ${CTID} 없음"; exit 1; fi

pct exec "$CTID" -- bash -s <<'INNER'
set -euo pipefail
F=/opt/homepage/config/services.yaml
[ -f "$F" ] || { echo "[ERROR] $F 없음"; exit 1; }

BAK="$F.bak-$(date +%Y%m%d%H%M%S)"
cp "$F" "$BAK"
echo "[INFO] 백업: $BAK"

D='waceh\.(asuscomm\.com|iptime\.org)'
sed -i -E \
  -e "s#https?://${D}:8006#https://192.168.1.200:8006#g" \
  -e "s#https?://${D}:500[01]#http://192.168.1.132:5000#g" \
  -e "s#https?://${D}:9090#https://192.168.1.200:9090#g" \
  -e "s#https?://${D}:3001#http://192.168.1.107:3001#g" \
  -e "s#https?://${D}:8081#http://192.168.1.107:8081#g" \
  -e "s#https?://${D}:8080#http://192.168.1.109:8080#g" \
  -e "s#waceh\.asuscomm\.com#waceh.iptime.org#g" \
  "$F"

echo "[INFO] 변경 내역:"
diff "$BAK" "$F" || true
echo "[INFO] 현재 링크:"
grep -n "href:" "$F"

if grep -q "asuscomm" "$F"; then echo "[WARN] asuscomm 링크가 남아 있습니다."; fi

docker restart homepage >/dev/null && echo "[OK] homepage 재시작 완료"
echo "[INFO] 되돌리기: cp $BAK $F && docker restart homepage  (LXC ${HOSTNAME} 안에서)"
INNER
