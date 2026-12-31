#!/usr/bin/env bash
# Respalda la base de datos SQLite y el token de K3s.
# Detiene K3s unos segundos; los contenedores en ejecución continúan.
# Uso: sudo bash scripts/04-respaldar-k3s.sh
set -euo pipefail

ORIGEN=/var/lib/rancher/k3s/server
DESTINO="respaldos/k3s-$(date +%Y%m%d-%H%M%S).tar.gz"

umask 077
mkdir -p respaldos

systemctl stop k3s
trap 'systemctl start k3s' EXIT
tar -czf "$DESTINO" -C "$ORIGEN" db token

echo "Respaldo creado en $DESTINO"
echo 'Contiene credenciales del clúster: guardarlo fuera del host y no subirlo a Git.'
