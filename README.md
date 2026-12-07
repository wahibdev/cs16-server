# Counter-Strike 1.6 dedicated server (Docker)

English documentation. Version française : [README.fr.md](README.fr.md).

A Docker image for a Counter-Strike 1.6 dedicated server (HLDS). The game is installed in the image. Map, hostname, password, port, and LAN mode are set at startup. Rebuilding is not required to change them.

Do not publish a `.env` file. It holds your password. Copy `.env.example` and fill in your own values.

## Requirements

- Docker
- `Dockerfile`, `compose.yaml`, `entrypoint.sh`

## Parameters

```env
CS_MAP=de_dust2
CS_USER=CS 1.6 Server
CS_PASSWORD=
CS_PORT=27016
SV_LAN=1
CS_ROUNDLIMIT=0
```

| Variable | Purpose | Example |
| --- | --- | --- |
| `CS_MAP` | Map loaded at startup. Letters, digits, and `_` only. | `de_dust2` |
| `CS_USER` | Name shown in the server list. | `CS 1.6 Server` |
| `CS_PASSWORD` | Join password. Empty means no password. | `changeme` |
| `CS_PORT` | UDP port. The published Docker port must be the same. | `27016` |
| `SV_LAN` | `1` = LAN only. `0` = reachable beyond the local network, with Steam validation. | `1` |
| `CS_ROUNDLIMIT` | Rounds before a map change. `0` means unlimited. | `0` |

The server stays on `CS_MAP`. Time limit and win limit are `0`, and the map cycle contains only that map. Extra maps in this image: `cs_1337_assault`, `de_Dust2x2`.

`SV_LAN=1` turns Steam validation off. Players must share the same class C network as the address HLDS is using (the first three numbers of the IPv4 address). A different network is refused with `LAN servers are restricted to local clients (class C)`. A public server uses `SV_LAN=0` and a Counter-Strike 1.6 client started from Steam. Maximum players: 16.

On the same Windows PC as the game, keep port `27016`. The CS 1.6 client already binds UDP `27015`.

## Run

From this directory:

```powershell
docker compose up -d --build
```

Use `--build` the first time, and again after changing `Dockerfile` or `entrypoint.sh`. After a `.env` change only:

```powershell
docker compose up -d
```

Stop:

```powershell
docker compose down
```

Logs:

```powershell
docker logs -f cs16-server
```

The first start can print `Unable to initialize Steam` and then restart by itself. With `SV_LAN=1`, the server is ready when the log contains `VAC secure mode disabled`. With `SV_LAN=0`, it contains `VAC secure mode is activated`. The log line `Server IP address` must be the address players use in `connect`.

`compose.yaml` publishes the port on `127.0.0.1` only. Replace that address to listen on another interface.

## Join

In the CS 1.6 console, without a password:

```text
connect 127.0.0.1:27016
```

With a password:

```text
password changeme; connect 127.0.0.1:27016
```

From another PC on the LAN, use the host IPv4 address, for example `192.168.1.10`.

## Public or VPN host

`SV_LAN=0` is required when players are not on the same class C network. Set `-ip` to the address they connect to. `YOUR_SERVER_IP` below is a placeholder.

```bash
docker rm -f cs16-server
docker run -d --name cs16-server --restart unless-stopped \
  --network host \
  -e CS_PORT=27015 \
  -e SV_LAN=0 \
  -e CS_MAP=de_dust2 \
  -e CS_USER="CS 1.6 Server" \
  -e CS_PASSWORD=changeme \
  YOUR_DOCKERHUB_USER/cs16-server:latest
```

If the image still forces LAN mode, pass the game command directly:

```bash
docker run -d --name cs16-server --restart unless-stopped \
  --network host \
  --entrypoint /opt/hlds/hlds_run \
  ouahib2456/cs16-server:latest \
  -game cstrike -console -port 27015 -ip YOUR_SERVER_IP +sv_lan 0 +maxplayers 16 +map de_dust2 +hostname "CS 1.6 Server" +sv_password changeme
```

Open only the UDP port you need on the firewall. In the game:

```text
password changeme; connect YOUR_SERVER_IP:27015
```

## Publish the image

Local image name: `csdocker-cs16`. It contains the server, not your `.env`.

```powershell
docker login
docker tag csdocker-cs16:latest YOUR_DOCKERHUB_USER/cs16-server:latest
docker push YOUR_DOCKERHUB_USER/cs16-server:latest
```

Someone else runs:

```powershell
docker pull YOUR_DOCKERHUB_USER/cs16-server:latest
docker run -d --name cs16-server --restart unless-stopped -p 27015:27015/udp -e CS_PORT=27015 -e SV_LAN=1 -e CS_MAP=de_dust2 -e CS_USER="CS 1.6 Server" -e CS_PASSWORD=changeme YOUR_DOCKERHUB_USER/cs16-server:latest
```

Without Docker Hub, about 2 GB:

```powershell
docker save -o cs16-server.tar csdocker-cs16:latest
```

```powershell
docker load -i cs16-server.tar
```
