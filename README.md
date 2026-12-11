# OSRS Web

[![Docker image](https://github.com/JonzaUK/osrs-web/actions/workflows/docker.yml/badge.svg)](https://github.com/JonzaUK/osrs-web/actions/workflows/docker.yml)

**Play Old School RuneScape through your browser, on your own Docker server.**

OSRS Web runs the official Jagex Linux launcher beta alongside RuneLite in a browser-streamed desktop powered by LinuxServer.io Selkies.

## Features

- Official Jagex account sign-in and RuneLite installation through the launcher.
- Browser access over HTTPS with keyboard, mouse and audio.
- Persistent launcher sessions, RuneLite settings and plugins.
- Optional Intel/AMD GPU acceleration for rendering and video encoding.
- Compatible with Unraid and other x86-64 Linux Docker hosts.

**Status:** Experimental; successfully tested on Unraid with an Intel UHD 630. Jagex's Linux launcher is still beta. Docker and remote streaming are not officially supported by Jagex.

## Quick start — Docker Compose

Save the following as `compose.yaml` (or use the [repository template](compose.yaml)):

```yaml
services:
  osrs-web:
    image: ghcr.io/jonzauk/osrs-web:latest
    platform: linux/amd64
    container_name: osrs-web
    shm_size: 1gb
    environment:
      PUID: ${PUID:-99}
      PGID: ${PGID:-100}
      TZ: ${TZ:-Europe/London}
      CUSTOM_USER: ${WEB_USER:-jagex}
      PASSWORD: ${WEB_PASSWORD:?Set WEB_PASSWORD in your .env file}
      SELKIES_FRAMERATE: "30,8-60"
      JAGEX_UNSET_LD_PRELOAD: ${JAGEX_UNSET_LD_PRELOAD:-false}
    ports:
      - "${WEB_PORT:-38444}:3001"
    volumes:
      - "${APPDATA:-/mnt/user/appdata/osrs-web}:/config"
    restart: unless-stopped
    # Optional Intel/AMD GPU after the CPU-only setup works:
    # devices:
    #   - /dev/dri:/dev/dri
    # GPU detection is automatic when /dev/dri is available.
```

Create a `.env` file in the same directory:

```dotenv
WEB_USER=jonza
WEB_PASSWORD=replace-with-a-strong-unique-password
PUID=99
PGID=100
TZ=Europe/London
WEB_PORT=38444
APPDATA=/mnt/user/appdata/osrs-web
```

Use your own user/group IDs and appdata path on non-Unraid hosts. Never use your Jagex password as the web password.

```bash
docker compose pull
docker compose up -d
```

Open **https://YOUR-SERVER:38444**. Your browser may warn about the local self-signed certificate. Sign in to the web interface, wait for the launcher to download, then sign in through Jagex and install RuneLite.

The GHCR image is built for linux/amd64. If the registry denies anonymous access, the package owner needs to make the package public or grant registry access. See [build status](https://github.com/JonzaUK/osrs-web/actions).

## Intel / AMD GPU acceleration

Check the host:

```bash
ls -l /dev/dri
```

Uncomment the devices section in Compose and recreate:

```yaml
    devices:
      - /dev/dri:/dev/dri
```

```bash
docker compose up -d
docker logs osrs-web 2>&1 | grep -Ei 'gpu|dri|vaapi|encoder'
```

Selkies automatically detects the GPU. Enable RuneLite's GPU plugin in-game. The Intel UHD 630 has been verified for desktop rendering and VAAPI encoder detection; individual plugins and performance may vary. No privileged mode required.

## Ports and reverse proxy

| Container port | Purpose |
| --- | --- |
| 3001 | Direct HTTPS (self-signed certificate) |
| 3000 | HTTP upstream behind a TLS-terminating reverse proxy |

With the default Compose mapping, configure an HTTPS upstream to your host on port 38444 and enable WebSocket support. Alternatively, map 38444 to container port 3000, select HTTP upstream and terminate TLS at the proxy. Keep external access HTTPS. See [Selkies reverse proxy documentation](https://docs.linuxserver.io/selkies/user-guide/reverse-proxy/).

## Updating

```bash
docker compose pull
docker compose up -d
```

Keep the same /config volume so settings persist. Stop any old container using that directory before starting a replacement.

## Build from source

```bash
docker build -t osrs-web:local https://github.com/JonzaUK/osrs-web.git#main
```

Set the Compose image to `osrs-web:local` and run `docker compose up -d` without pulling. The GitHub Actions workflow publishes latest and commit-specific SHA tags on changes to main (excluding documentation-only changes), and can also be run manually.

## Troubleshooting

- Garbled browser output: use HTTPS with the default port mapping.
- Blank launcher: allow time for the first download and inspect logs.
- GPU issues: remove the optional device mapping to test CPU rendering.

```bash
docker logs --tail 100 osrs-web
docker exec osrs-web tail -n 100 /config/logs/jagex-launcher.log
```

## Data and launcher maintenance

The persistent /config directory contains private session data and logs. Back it up securely. Do not share raw authentication logs or use the same directory in multiple running containers.

To refresh the official launcher download manually:

```bash
docker exec -u abc -e HOME=/config osrs-web jagex-download --force
docker restart osrs-web
```

The launcher is downloaded over HTTPS at runtime and checked for AppImage format. An independently trusted SHA-256 can be supplied via JAGEX_SHA256. For graphics shim conflicts, try JAGEX_UNSET_LD_PRELOAD=true.

## Security

The web interface is effectively a remote desktop with access to your account. Do not forward its port publicly. Use it on a trusted LAN or through an authenticated private remote-access path. Jagex does not endorse connecting to its services through hosting servers, proxies or VPNs, and its support may not cover this configuration. No Jagex credentials belong in `.env` or Docker environment variables.

## References

- Jagex Linux beta: https://support.runescape.com/hc/en-gb/articles/48552961415697-Jagex-Launcher-Linux-Beta-FAQs
- Official downloads: https://support.runescape.com/hc/en-gb/articles/360001313349-Recommended-specifications
- Selkies custom images: https://docs.linuxserver.io/selkies/developer-guide/building-images/
- Selkies security: https://docs.linuxserver.io/selkies/user-guide/security/
- AppImage FUSE fallback: https://docs.appimage.org/user-guide/troubleshooting/fuse.html

Not affiliated with Jagex, RuneLite or LinuxServer.io. No Jagex or RuneLite binaries or artwork are distributed in this source package.
