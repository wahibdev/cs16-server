# Serveur dédié Counter-Strike 1.6 (Docker)

Documentation en français. English version: [README.md](README.md).

Image Docker d’un serveur dédié Counter-Strike 1.6 (HLDS). Le jeu est installé dans l’image. La carte, le nom, le mot de passe, le port et le mode LAN se règlent au lancement, sans reconstruire l’image.

Ne publie pas le fichier `.env` : il contient le mot de passe. Copie `.env.example` et remplis tes propres valeurs.

## Prérequis

- Docker
- `Dockerfile`, `compose.yaml`, `entrypoint.sh`

## Paramètres

```env
CS_MAP=de_dust2
CS_USER=CS 1.6 Server
CS_PASSWORD=
CS_PORT=27016
SV_LAN=1
CS_ROUNDLIMIT=0
```

| Variable | Rôle | Exemple |
| --- | --- | --- |
| `CS_MAP` | Carte au démarrage. Lettres, chiffres et `_` seulement. | `de_dust2` |
| `CS_USER` | Nom affiché dans la liste des serveurs. | `CS 1.6 Server` |
| `CS_PASSWORD` | Mot de passe. Vide = aucun mot de passe. | `changeme` |
| `CS_PORT` | Port UDP. Le port publié par Docker doit être le même. | `27016` |
| `SV_LAN` | `1` = réseau local uniquement. `0` = au-delà du réseau local, avec validation Steam. | `1` |
| `CS_ROUNDLIMIT` | Rounds avant un changement de carte. `0` = illimité. | `0` |

Le serveur reste sur `CS_MAP`. La limite de temps et la limite de victoires sont à `0`, et le cycle ne contient que cette carte. Cartes en plus dans cette image : `cs_1337_assault`, `de_Dust2x2`.

`SV_LAN=1` coupe la validation Steam. Les joueurs doivent partager la même classe C que l’adresse utilisée par HLDS (les trois premiers nombres de l’IPv4). Un autre réseau est refusé avec `LAN servers are restricted to local clients (class C)`. Un serveur public utilise `SV_LAN=0` et un client Counter-Strike 1.6 lancé depuis Steam. Maximum : 16 joueurs.

Sur le même PC Windows que le jeu, garde le port `27016`. Le client CS 1.6 occupe déjà l’UDP `27015`.

## Lancer

Depuis ce dossier :

```powershell
docker compose up -d --build
```

`--build` est nécessaire la première fois, et après une modification de `Dockerfile` ou `entrypoint.sh`. Après un changement de `.env` seulement :

```powershell
docker compose up -d
```

Arrêter :

```powershell
docker compose down
```

Journaux :

```powershell
docker logs -f cs16-server
```

Le premier démarrage peut afficher `Unable to initialize Steam`, puis redémarrer seul. Avec `SV_LAN=1`, le serveur est prêt quand le journal contient `VAC secure mode disabled`. Avec `SV_LAN=0`, il contient `VAC secure mode is activated`. La ligne `Server IP address` doit être l’adresse utilisée dans `connect`.

`compose.yaml` publie le port seulement sur `127.0.0.1`. Remplace cette adresse pour écouter sur une autre interface.

## Rejoindre

Dans la console CS 1.6, sans mot de passe :

```text
connect 127.0.0.1:27016
```

Avec un mot de passe :

```text
password changeme; connect 127.0.0.1:27016
```

Depuis un autre PC du réseau local, utilise l’IPv4 de la machine hôte, par exemple `192.168.1.10`.

## Hôte public ou VPN

`SV_LAN=0` est nécessaire quand les joueurs ne sont pas dans la même classe C. `-ip` doit être l’adresse utilisée pour se connecter. `YOUR_SERVER_IP` est un exemple à remplacer.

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

Si l’image force encore le mode LAN :

```bash
docker run -d --name cs16-server --restart unless-stopped \
  --network host \
  --entrypoint /opt/hlds/hlds_run \
  YOUR_DOCKERHUB_USER/cs16-server:latest \
  -game cstrike -console -port 27015 -ip YOUR_SERVER_IP +sv_lan 0 +maxplayers 16 +map de_dust2 +hostname "CS 1.6 Server" +sv_password changeme
```

Ouvre seulement le port UDP nécessaire sur le pare-feu. Dans le jeu :

```text
password changeme; connect YOUR_SERVER_IP:27015
```

## Publier l’image

Le nom local est `csdocker-cs16`. L’image contient le serveur, pas le fichier `.env`.

```powershell
docker login
docker tag csdocker-cs16:latest YOUR_DOCKERHUB_USER/cs16-server:latest
docker push YOUR_DOCKERHUB_USER/cs16-server:latest
```

Quelqu’un d’autre lance :

```powershell
docker pull YOUR_DOCKERHUB_USER/cs16-server:latest
docker run -d --name cs16-server --restart unless-stopped -p 27015:27015/udp -e CS_PORT=27015 -e SV_LAN=1 -e CS_MAP=de_dust2 -e CS_USER="CS 1.6 Server" -e CS_PASSWORD=changeme YOUR_DOCKERHUB_USER/cs16-server:latest
```

Sans Docker Hub, environ 2 Go :

```powershell
docker save -o cs16-server.tar csdocker-cs16:latest
```

```powershell
docker load -i cs16-server.tar
```
