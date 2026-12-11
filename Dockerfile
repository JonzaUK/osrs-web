FROM ghcr.io/linuxserver/baseimage-selkies:debiantrixie

ENV TITLE="Jagex Launcher" \
    PIXELFLUX_WAYLAND=false \
    APPIMAGE_EXTRACT_AND_RUN=1 \
    RESTART_APP=true \
    SELKIES_FRAMERATE="30,8-60" \
    SELKIES_WEBCAM_ENABLED=false \
    SELKIES_MICROPHONE_ENABLED=false

# Runtime libraries for common Linux launcher/embedded-browser stacks and RuneLite.
# OpenJDK's post-install script creates manpage alternative links; slim images may omit man1.
RUN mkdir -p /usr/share/man/man1 && \
    apt-get update && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      ca-certificates curl util-linux file xdg-utils desktop-file-utils \
      libgtk-3-0t64 libwebkit2gtk-4.1-0 libnss3 libnspr4 libxss1 \
      libgbm1 libgl1 libegl1 libgl1-mesa-dri libasound2t64 \
      libx11-xcb1 libxcb1 libxcomposite1 libxdamage1 libxrandr2 \
      libxkbcommon0 libxtst6 libdbus-1-3 libatomic1 libfuse2t64 \
      fonts-dejavu-core fontconfig default-jre firefox-esr xterm && \
    rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/*

COPY --chmod=755 scripts/jagex-download /usr/local/bin/jagex-download
COPY --chmod=755 scripts/jagex-start /usr/local/bin/jagex-start
COPY --chmod=755 defaults/autostart /defaults/autostart
COPY --chmod=755 defaults/autostart /defaults/autostart_wayland
COPY defaults/menu.xml /defaults/menu.xml
COPY defaults/menu.xml /defaults/menu_wayland.xml

EXPOSE 3001
VOLUME /config
