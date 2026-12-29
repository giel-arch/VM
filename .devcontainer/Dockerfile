FROM mcr.microsoft.com/devcontainers/base:ubuntu

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8

# KDE Plasma (X11) + aplikasi harian + remote control server (TigerVNC + noVNC)
RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates curl wget gnupg \
      kde-plasma-desktop plasma-session-x11 kwin-x11 \
      kde-config-screenlocker polkit-kde-agent-1 \
      libkf6config-bin \
      dolphin konsole kate ark gwenview okular kcalc kde-spectacle \
      breeze-icon-theme fonts-noto-core fonts-noto-color-emoji fonts-dejavu-core fonts-liberation \
      libreoffice-writer libreoffice-calc libreoffice-impress libreoffice-kf6 \
      vlc vlc-plugin-access-extra vlc-plugin-video-splitter vlc-plugin-visualization vlc-plugin-notify \
      tigervnc-standalone-server tigervnc-common novnc websockify \
      dbus-x11 dbus-user-session x11-xserver-utils x11-utils xauth xdotool xdg-utils xclip scrot \
      libgl1-mesa-dri libglx-mesa0 libegl-mesa0 \
      htop tree zip unzip p7zip-full \
    && rm -rf /var/lib/apt/lists/*

# Firefox resmi (paket .deb dari repo Mozilla; paket firefox di repo Ubuntu hanya snap)
RUN install -d -m 0755 /etc/apt/keyrings \
    && wget -q https://packages.mozilla.org/apt/repo-signing-key.gpg -O /etc/apt/keyrings/packages.mozilla.org.asc \
    && printf '%s\n' \
       'Types: deb' \
       'URIs: https://packages.mozilla.org/apt' \
       'Suites: mozilla' \
       'Components: main' \
       'Signed-By: /etc/apt/keyrings/packages.mozilla.org.asc' \
       > /etc/apt/sources.list.d/mozilla.sources \
    && printf '%s\n' \
       'Package: *' \
       'Pin: origin packages.mozilla.org' \
       'Pin-Priority: 1000' \
       > /etc/apt/preferences.d/mozilla \
    && printf '%s\n' \
       'Package: firefox' \
       'Pin: release o=Ubuntu' \
       'Pin-Priority: -1' \
       > /etc/apt/preferences.d/mozilla-firefox-ubuntu \
    && apt-get update \
    && apt-get install -y --no-install-recommends firefox \
    && rm -rf /var/lib/apt/lists/*

COPY scripts/init-desktop.sh /usr/local/bin/init-desktop.sh
COPY scripts/start-desktop.sh /usr/local/bin/start-desktop.sh
RUN chmod +x /usr/local/bin/init-desktop.sh /usr/local/bin/start-desktop.sh
