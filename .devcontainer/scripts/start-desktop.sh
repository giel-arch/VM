#!/usr/bin/env bash
set -euo pipefail

# Remote desktop Codespace: Xtigervnc (X server + VNC) + KDE Plasma + noVNC (web UI)
# Pemakaian: start-desktop.sh [start|stop|restart|status|logs]

DISPLAY_NUM=1
VNC_PORT=5901
WEB_PORT=6080
GEOMETRY="${DESKTOP_GEOMETRY:-1600x900}"
COLOR_DEPTH=24
USER_NAME="$(id -un)"
RUNTIME_DIR="/tmp/runtime-${USER_NAME}"

XVNC_LOG="/tmp/desktop-xvnc.log"
KDE_LOG="/tmp/desktop-kde.log"
NOVNC_LOG="/tmp/desktop-novnc.log"

x_running() {
  pgrep -u "$USER_NAME" -x Xtigervnc >/dev/null 2>&1
}

kde_running() {
  pgrep -u "$USER_NAME" -f 'startplasma-x11' >/dev/null 2>&1 \
    && pgrep -u "$USER_NAME" -x kwin_x11 >/dev/null 2>&1 \
    && pgrep -u "$USER_NAME" -x plasmashell >/dev/null 2>&1
}

novnc_running() {
  pgrep -u "$USER_NAME" -f "websockify.*0\\.0\\.0\\.0:${WEB_PORT}" >/dev/null 2>&1
}

status_desktop() {
  echo "Xtigervnc :${DISPLAY_NUM} (127.0.0.1:${VNC_PORT}) : $(x_running && echo running || echo stopped)"
  echo "KDE Plasma (startplasma-x11 + kwin_x11 + plasmashell) : $(kde_running && echo running || echo stopped)"
  echo "noVNC / websockify (0.0.0.0:${WEB_PORT})    : $(novnc_running && echo running || echo stopped)"
}

stop_desktop() {
  pkill -u "$USER_NAME" -f "websockify.*0\\.0\\.0\\.0:${WEB_PORT}" 2>/dev/null || true
  pkill -u "$USER_NAME" -f 'startplasma-x11' 2>/dev/null || true
  sleep 0.5
  pkill -u "$USER_NAME" -x Xtigervnc 2>/dev/null || true
  pkill -u "$USER_NAME" -x kwin_x11 2>/dev/null || true
  pkill -u "$USER_NAME" -x plasmashell 2>/dev/null || true
  pkill -u "$USER_NAME" -x ksmserver 2>/dev/null || true
  pkill -u "$USER_NAME" -x plasma_session 2>/dev/null || true
  sleep 0.5
  rm -f "/tmp/.X${DISPLAY_NUM}-lock" "/tmp/.X11-unix/X${DISPLAY_NUM}" 2>/dev/null || true
}

start_desktop() {
  if x_running && kde_running && novnc_running; then
    echo "Desktop sudah berjalan."
    return 0
  fi

  # Bersihkan sisa proses / lock yang tidak lengkap
  stop_desktop
  mkdir -p "$RUNTIME_DIR"
  chmod 700 "$RUNTIME_DIR"

  echo "Menjalankan Xtigervnc :${DISPLAY_NUM} (${GEOMETRY})..."
  setsid Xtigervnc ":${DISPLAY_NUM}" \
    -geometry "$GEOMETRY" \
    -depth "$COLOR_DEPTH" \
    -rfbport "$VNC_PORT" \
    -localhost \
    -interface 127.0.0.1 \
    -SecurityTypes None \
    -AlwaysShared \
    -AcceptKeyEvents -AcceptPointerEvents -AcceptCutText -SendCutText \
    -desktop "KDE Plasma (VM)" -dpi 96 \
    </dev/null >"$XVNC_LOG" 2>&1 &

  local ready=0
  for _ in $(seq 1 50); do
    if DISPLAY=":${DISPLAY_NUM}" xdpyinfo >/dev/null 2>&1; then
      ready=1
      break
    fi
    sleep 0.2
  done
  if [ "$ready" -ne 1 ]; then
    echo "Gagal menjalankan Xtigervnc. Log:" >&2
    tail -n 30 "$XVNC_LOG" >&2 || true
    return 1
  fi

  # Matikan screensaver / DPMS di X server
  DISPLAY=":${DISPLAY_NUM}" xset s off s noblank -dpms >/dev/null 2>&1 || true

  echo "Menjalankan sesi KDE Plasma..."
  setsid env \
    DISPLAY=":${DISPLAY_NUM}" \
    XDG_RUNTIME_DIR="$RUNTIME_DIR" \
    XDG_SESSION_TYPE=x11 \
    XDG_CURRENT_DESKTOP=KDE \
    XDG_SESSION_DESKTOP=KDE \
    DESKTOP_SESSION=plasma \
    QT_QPA_PLATFORM=xcb \
    QT_QUICK_BACKEND=software \
    LIBGL_ALWAYS_SOFTWARE=1 \
    dbus-run-session -- /usr/bin/startplasma-x11 \
    </dev/null >"$KDE_LOG" 2>&1 &

  echo "Menjalankan noVNC / websockify di port ${WEB_PORT}..."
  setsid websockify --web=/usr/share/novnc "0.0.0.0:${WEB_PORT}" "127.0.0.1:${VNC_PORT}" \
    </dev/null >"$NOVNC_LOG" 2>&1 &

  local web_ready=0
  for _ in $(seq 1 50); do
    if (echo > /dev/tcp/127.0.0.1/"${WEB_PORT}") >/dev/null 2>&1; then
      web_ready=1
      break
    fi
    sleep 0.2
  done
  if [ "$web_ready" -ne 1 ]; then
    echo "Peringatan: port ${WEB_PORT} belum terbuka. Cek $NOVNC_LOG" >&2
  fi

  echo "Desktop dimulai. KDE biasanya butuh 10-30 detik untuk siap."
  echo "Buka: http://localhost:${WEB_PORT}/vnc.html?autoconnect=1&resize=scale"
}

case "${1:-start}" in
  start)
    start_desktop
    ;;
  stop)
    stop_desktop
    echo "Desktop dihentikan."
    ;;
  restart)
    stop_desktop
    start_desktop
    ;;
  status)
    status_desktop
    ;;
  logs)
    tail -n 60 "$XVNC_LOG" "$KDE_LOG" "$NOVNC_LOG" 2>/dev/null || true
    ;;
  *)
    echo "Pemakaian: $0 {start|stop|restart|status|logs}" >&2
    exit 2
    ;;
esac
