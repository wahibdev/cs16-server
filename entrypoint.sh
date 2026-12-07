#!/bin/bash
set -euo pipefail

MAP="${CS_MAP:-de_dust2}"
SERVER_USER="${CS_USER:-CS 1.6 Docker Server}"
PASSWORD="${CS_PASSWORD:-}"
PORT="${CS_PORT:-27016}"
SV_LAN="${SV_LAN:-1}"
ROUNDLIMIT="${CS_ROUNDLIMIT:-0}"

if ! [[ "$PORT" =~ ^[0-9]+$ ]] || [ "$PORT" -lt 1 ] || [ "$PORT" -gt 65535 ]; then
  echo "Port invalide: ${PORT}. Utilise un nombre entre 1 et 65535." >&2
  exit 1
fi

if ! [[ "$MAP" =~ ^[A-Za-z0-9_]+$ ]]; then
  echo "Map invalide: ${MAP}. Utilise uniquement des lettres, des chiffres et _." >&2
  exit 1
fi

if [ "$SV_LAN" != "0" ] && [ "$SV_LAN" != "1" ]; then
  echo "SV_LAN invalide: ${SV_LAN}. Utilise 0 (Internet) ou 1 (réseau local)." >&2
  exit 1
fi

if ! [[ "$ROUNDLIMIT" =~ ^[0-9]+$ ]]; then
  echo "CS_ROUNDLIMIT invalide: ${ROUNDLIMIT}. Utilise 0 (illimité) ou un nombre positif." >&2
  exit 1
fi

sanitize() {
  printf '%s' "$1" | tr -d '\r\n"\\$`'
}

SERVER_USER="$(sanitize "$SERVER_USER")"
PASSWORD="$(sanitize "$PASSWORD")"

if [ -z "$SERVER_USER" ]; then
  echo "Le nom du serveur est vide." >&2
  exit 1
fi

{
  printf 'hostname "%s"\n' "$SERVER_USER"
  printf 'sv_lan %s\n' "$SV_LAN"
  printf 'sv_password "%s"\n' "$PASSWORD"
  printf 'rcon_password "CHANGE_ME"\n\n'
  printf 'mp_timelimit 0\n'
  printf 'mp_winlimit 0\n'
  printf 'mp_maxrounds %s\n' "$ROUNDLIMIT"
  printf 'mp_roundtime 3\n'
  printf 'mp_freezetime 5\n'
} > /opt/hlds/cstrike/server.cfg

printf '%s\n' "$MAP" > /opt/hlds/cstrike/mapcycle.txt

cd /opt/hlds
exec ./hlds_run -game cstrike -console -port "$PORT" -ip 0.0.0.0 +sv_lan "$SV_LAN" +maxplayers 16 +map "$MAP" +mp_timelimit 0 +mp_winlimit 0 +mp_maxrounds "$ROUNDLIMIT"
