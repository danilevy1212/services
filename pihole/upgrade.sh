#!/usr/bin/env sh

BASEDIR="$(dirname "$0")"
cd "$BASEDIR"

echo "Updating Pi-hole gravity blocklist..."
docker exec pihole pihole -g

docker compose pull
docker compose down
docker compose up -d
sleep 5

cd --
