#!/usr/bin/env bash
# Configura UFW para SSH y K3s. Ejecutar antes de instalar K3s.
# Uso: sudo bash scripts/01-firewall.sh 192.168.1.0/24
set -euo pipefail

if [ "$#" -ne 1 ]; then
  echo "Uso: sudo bash $0 RED_LAN   (ejemplo: 192.168.1.0/24)" >&2
  exit 1
fi
LAN="$1"

# SSH se permite antes de activar el firewall para no perder el acceso
ufw allow from "$LAN" to any port 22 proto tcp comment 'SSH desde la LAN'
ufw allow from "$LAN" to any port 6443 proto tcp comment 'API de Kubernetes desde la LAN'

# Redes internas de K3s: pods y servicios
ufw allow from 10.42.0.0/16 to any comment 'Pods de K3s'
ufw allow from 10.43.0.0/16 to any comment 'Servicios de K3s'

ufw --force enable
ufw status verbose
