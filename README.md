# Street Library Paint

A touch-friendly 3D colouring app for planning the paint scheme of a fence-mounted street library.
It was made for a five-year-old on an iPad, and works in any modern browser.

- Spin the library in any direction (Spin tool, or two fingers at any time) and pinch or scroll to zoom
- Fill a whole face, draw divider lines that split a face into separately fillable parts, or paint freehand
- Open and close the doors to paint the inside
- 12 bright colours plus a row of muted shades
- Colour ideas: 6 street-friendly and 3 bright presets, each using at most three paints
- Surprise me: random 2 or 3 colour designs, with optional split wall panels
- Undo (30 steps) and Clean to start again

Everything runs in the browser. It is a static site with no build step and no server-side code,
and three.js is bundled in `public/`, so it works without internet access.

## Run with Docker on Ubuntu

Install Docker Engine and the Compose plugin if you don't have them
(see https://docs.docker.com/engine/install/ubuntu/), then:

```bash
git clone https://github.com/jxg81/street-library-paint.git
cd street-library-paint
docker compose up -d --build
```

Open `http://<ubuntu-machine-ip>:8080` from any device on the same network.
`hostname -I` on the Ubuntu machine shows its address.

If the `ufw` firewall is enabled, allow the port:

```bash
sudo ufw allow 8080/tcp
```

The container restarts on its own after a reboot (`restart: unless-stopped`).

| Task | Command |
|---|---|
| Stop | `docker compose down` |
| Update to the latest code | `git pull && docker compose up -d --build` |
| Logs | `docker compose logs -f` |
| Use a different port | change `"8080:8080"` to e.g. `"8090:8080"` in `docker-compose.yml` |

Without Compose:

```bash
docker build -t street-library-paint .
docker run -d --name street-library-paint -p 8080:8080 --restart unless-stopped street-library-paint
```

The image is `nginxinc/nginx-unprivileged` (Alpine). It runs as a non-root user, the container
filesystem is read-only, and there's a health check.

## Run on a Mac without Docker

Double-click `scripts/start-mac.command`. It serves `public/` on port 8080 with Python and shows
the address to use from an iPad. Close the Terminal window to stop it.

Any static file server works too, for example `cd public && python3 -m http.server 8080`.
Opening `index.html` straight from disk won't work, because browsers block JavaScript modules on `file://`.

## Files

| Path | What it is |
|---|---|
| `public/index.html` | The whole app: model, painting tools, presets and UI |
| `public/three.module.js`, `public/three.core.js` | three.js r187 (MIT licence, see `public/three.LICENSE`) |
| `Dockerfile`, `nginx.conf`, `docker-compose.yml` | Container setup |
| `scripts/start-mac.command` | Local server for macOS |
