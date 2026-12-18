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

It's a static site with no build step and no server-side code. three.js is bundled in `public/`,
so it works without internet access.

## How updates flow

1. Changes are pushed to `main` on GitHub.
2. On the Docker host, `./slp update` pulls the new code, rebuilds the image and restarts the container.
   If nothing changed, it does nothing.

The build running in the container is shown at the bottom of the 🎨 Ideas panel (for example
`Build 2026-12-19-ad50123`, the commit date and id), so you can confirm an update reached the iPad.

## Docker host setup (once)

The repo is private, so the host needs read access to it. Either:

- **HTTPS with a token:** create a fine-grained personal access token limited to this repository with
  **Contents: Read-only**, and use it as the password when cloning. Git can remember it with
  `git config --global credential.helper store` (saved in plain text in `~/.git-credentials`).
- **SSH with a deploy key:** run `ssh-keygen -t ed25519 -f ~/.ssh/slp_deploy -N ""` on the host, add
  the `.pub` key under the repo's Settings → Deploy keys (read-only), and clone with
  `git@github.com:jxg81/street-library-paint.git`.

Then:

```bash
git clone https://github.com/jxg81/street-library-paint.git
cd street-library-paint
./slp update
```

The first build downloads the public `nginxinc/nginx-unprivileged` base image. Open
`http://<docker-host-ip>:8080` on the iPad. If the host's firewall is `ufw`, allow the port with
`sudo ufw allow 8080/tcp`.

The container restarts on its own after a reboot (`restart: unless-stopped`).

## Controls on the Docker host

Run these from the repo folder:

| Command | What it does |
|---|---|
| `./slp update` | Pull the latest code, rebuild and restart if it changed (the default) |
| `./slp status` | Show the running build and whether GitHub has newer commits |
| `./slp logs` | Follow the container logs |
| `./slp rebuild` | Rebuild and restart even if nothing changed |
| `./slp restart` / `stop` / `start` | Restart, stop or start the container |

**Different port:** create a file called `.env` next to `compose.yaml` containing, for example,
`SLP_PORT=8090`, then run `./slp rebuild`. The file is ignored by git, so updates still pull cleanly.
Don't edit tracked files on the host, or `git pull` will refuse to update.

**Automatic updates:** add a cron job on the host (`crontab -e`), for example every 15 minutes:

```
*/15 * * * * cd /path/to/street-library-paint && ./slp update >> /tmp/slp-update.log 2>&1
```

## About the container

nginx is only the small web server inside the container that serves the files on port 8080; there's
no reverse proxy. The image is based on `nginxinc/nginx-unprivileged` (Alpine), runs as a non-root
user, has a read-only filesystem and a health check.

## Run on a Mac without Docker

Double-click `scripts/start-mac.command`. It serves `public/` on port 8080 with Python and shows the
address to use from an iPad. Close the Terminal window to stop it.

Any static file server works too, for example `cd public && python3 -m http.server 8080`. Opening
`index.html` straight from disk won't work, because browsers block JavaScript modules on `file://`.

## Files

| Path | What it is |
|---|---|
| `public/index.html` | The whole app: model, painting tools, presets and UI |
| `public/three.module.js`, `public/three.core.js` | three.js r187 (MIT licence, see `public/three.LICENSE`) |
| `Dockerfile`, `nginx.conf` | Container image |
| `compose.yaml` | Builds and runs the container on the host |
| `slp` | Host controls: update, status, logs, rebuild, restart, stop, start |
| `scripts/start-mac.command` | Local server for macOS |
