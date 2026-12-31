#!/usr/bin/env bash
# Instala K3s en un solo nodo, con versión fija y sin Traefik ni ServiceLB.
# Uso: sudo bash scripts/02-instalar-k3s.sh
set -euo pipefail

export INSTALL_K3S_VERSION='v1.37.4+k3s1'

curl -sfL https://get.k3s.io -o /tmp/instalar-k3s.sh
sh /tmp/instalar-k3s.sh server --disable traefik --disable servicelb
rm -f /tmp/instalar-k3s.sh

echo 'Esperando a que el nodo aparezca y quede en estado Ready...'
for _ in $(seq 1 30); do
  if k3s kubectl get nodes --no-headers 2>/dev/null | grep -q .; then break; fi
  sleep 2
done
k3s kubectl wait --for=condition=Ready node --all --timeout=120s
k3s kubectl get nodes -o wide
