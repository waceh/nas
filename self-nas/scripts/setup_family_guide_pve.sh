#!/usr/bin/env bash
# ==============================================================================
# 사용자용 NAS 사용법 페이지(family_guide.html)를 LXC 107에서 서비스
# - 상태: 예정(미적용). 범용 웹서버(LXC 106 후보)를 정하면 그쪽으로 옮길 수 있음
# - 외부 공개 시: ipTIME 포트포워드 8088 -> 192.168.1.107:8088 (계정/비밀번호 없는 안내 페이지)
# ==============================================================================
# - 실행 위치: Proxmox 호스트 root
# - LXC 107에 nginx:alpine 컨테이너(family-guide)를 띄워 :8088로 정적 페이지 제공
# - 페이지는 GitHub raw에서 REF(커밋 해시)로 받음 (캐시 오염 방지)
#
# 사용:
#   curl -fsSL https://raw.githubusercontent.com/waceh/nas/<hash>/self-nas/scripts/setup_family_guide_pve.sh | REF=<hash> bash
# 페이지만 갱신할 때도 같은 명령을 새 커밋 해시로 다시 실행
# ==============================================================================
set -euo pipefail

CTID="${CTID:-107}"
PORT="${PORT:-8088}"
REF="${REF:-}"

if [ "$(id -u)" -ne 0 ]; then echo "[ERROR] Proxmox 호스트 root로 실행하세요."; exit 1; fi
if [ -z "$REF" ]; then echo "[ERROR] REF=<커밋 해시>를 지정하세요."; exit 1; fi
if ! pct status "$CTID" &>/dev/null; then echo "[ERROR] LXC ${CTID} 없음"; exit 1; fi

URL="https://raw.githubusercontent.com/waceh/nas/${REF}/self-nas/family_guide.html"

pct exec "$CTID" -- env URL="$URL" PORT="$PORT" bash -s <<'INNER'
set -euo pipefail
DIR=/opt/family-guide
mkdir -p "$DIR/html"

echo "[INFO] 페이지 다운로드: $URL"
curl -fsSL "$URL" -o "$DIR/html/index.html.new"
grep -q "<title>" "$DIR/html/index.html.new" || { echo "[ERROR] 받은 파일이 HTML이 아닙니다"; exit 1; }
mv "$DIR/html/index.html.new" "$DIR/html/index.html"
chmod 644 "$DIR/html/index.html"

cat > "$DIR/docker-compose.yml" <<COMPOSE
services:
  family-guide:
    image: nginx:1.27-alpine
    container_name: family-guide
    restart: unless-stopped
    ports:
      - ${PORT}:80
    volumes:
      - /opt/family-guide/html:/usr/share/nginx/html:ro
COMPOSE

cd "$DIR"
docker compose up -d
sleep 2
code=$(curl -s -o /dev/null -w "%{http_code}" "http://127.0.0.1:${PORT}/")
if [ "$code" = "200" ]; then
  echo "[OK] 사용법 페이지: http://192.168.1.107:${PORT} (외부: http://waceh.iptime.org:${PORT})"
else
  echo "[ERROR] 응답 코드 $code"; docker logs --tail 20 family-guide || true; exit 1
fi
INNER
