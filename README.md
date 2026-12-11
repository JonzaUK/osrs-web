# OSRS Web (experimental)

A self-hosted browser-streamed OSRS desktop based on LinuxServer.io Selkies and Jagex's **official Linux launcher beta**. The launcher downloads RuneLite through its normal flow. No Bolt, GoAT, credential injection, game modifications, or gameplay automation. Intended for personal use on an x86-64 Linux Docker host.

**Status:** initial source prototype; the image has not yet been built or tested with a live Jagex login. Jagex's Linux launcher is still beta; Docker and streaming are not officially supported by Jagex. The first goal is a successful login and game launch, not a production release.

## Build on Unraid

Extract this source somewhere outside existing RuneLite appdata (for example `/mnt/user/appdata/osrs-web-src`). Open a terminal in that source directory:

```bash
cp .env.example .env
nano .env
```

Choose a strong, unique `WEB_PASSWORD` for the browser interface (not your Jagex password). Adjust `APPDATA`, `PUID`, `PGID` and `WEB_PORT` if necessary. The default port 38444 and appdata path are deliberately separate from runelite-web.

```bash
docker compose config --quiet
docker compose up -d --build
```

Browse to `https://YOUR-SERVER:38444`. Accept the expected local self-signed certificate only if you are connecting to your own server. Log into the web interface using the configured credentials. The application should download the official launcher at first start, then display it. Sign into Jagex through the launcher's own UI, choose your character, and launch RuneLite. It should install the game as it would on a normal Linux desktop.

The download may take a minute. If the application viewport is blank, check the logs rather than repeatedly attempting login. Use Desktop mode or the right-click menu for a terminal if needed.

## Deployment and persistence

`/config` is the persistent home directory of the desktop user (`abc`). It contains the launcher download, official launcher settings and session, RuneLite settings/cache, and private logs. Back it up securely. Do not share it or connect two running containers to the same config directory.

On Debian or another Linux Docker host, set `PUID` and `PGID` to your own IDs and choose an appropriate `APPDATA` path. The compose file builds locally: there is no published prebuilt image.

## First test checklist

- [ ] Image builds and container starts without privileged mode.
- [ ] Browser password is required and the stream is responsive.
- [ ] Jagex login completes and the character list populates.
- [ ] RuneLite is installed and opens from the launcher.
- [ ] RuneLite runs with CPU rendering; plugins/audio/input work.
- [ ] Restart container; login and settings persist.
- [ ] Optionally add `/dev/dri` for Intel/AMD GPU and test acceleration separately.

## Updates

The launcher is downloaded from Jagex on first launch and stored in persistent appdata. Jagex may provide its own updates; the following explicitly refreshes the downloaded AppImage and restarts the container if necessary:

```bash
docker exec -u abc -e HOME=/config osrs-web jagex-download --force
docker restart osrs-web
```

The download is over HTTPS and checked for the expected AppImage format. No fixed hash is embedded because the official URL points to the latest release. Advanced use: pass a trusted independent SHA-256 via `JAGEX_SHA256` when running the downloader. Updating the base image and system dependencies is a separate step:

```bash
docker compose build --pull
docker compose up -d
```

RuneLite normally updates through its official launcher. We do not maintain a separate game binary.

## Troubleshooting

```bash
docker logs --tail 100 osrs-web
docker exec osrs-web tail -n 100 /config/logs/jagex-launcher.log
```

The Jagex log can contain sensitive data; never share raw login tokens, authorization codes, URLs with credentials, or account details. The launcher runs as the mapped desktop user, not root. If a dependency is missing, collect the error and add the dependency in the Dockerfile. If AppImage extract-and-run is unsupported, try manually extracting it from a desktop terminal and running `squashfs-root/AppRun` for diagnosis. If there is a suspected conflict with injected graphics/input shims, try `JAGEX_UNSET_LD_PRELOAD=true` and recreate the container.

Start with the CPU-only default. Do not add `--privileged`, `SYS_ADMIN`, Docker socket mounts, or disable application security features simply to get the game working. Some hosts may need additional sandbox/runtime configuration; investigate the actual error first.

## Security

The web interface is effectively a remote desktop with access to your account. Do not forward its port publicly. Use it on a trusted LAN or through an authenticated private remote-access path. Jagex does not endorse connecting to its services through hosting servers, proxies or VPNs, and its support may not cover this configuration. No Jagex credentials belong in `.env` or Docker environment variables.

## References

- Jagex Linux beta: https://support.runescape.com/hc/en-gb/articles/48552961415697-Jagex-Launcher-Linux-Beta-FAQs
- Official downloads: https://support.runescape.com/hc/en-gb/articles/360001313349-Recommended-specifications
- Selkies custom images: https://docs.linuxserver.io/selkies/developer-guide/building-images/
- Selkies security: https://docs.linuxserver.io/selkies/user-guide/security/
- AppImage FUSE fallback: https://docs.appimage.org/user-guide/troubleshooting/fuse.html

Not affiliated with Jagex, RuneLite or LinuxServer.io. No Jagex or RuneLite binaries or artwork are distributed in this source package.
