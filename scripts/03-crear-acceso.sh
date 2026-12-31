#!/usr/bin/env bash
# Genera el kubeconfig de un equipo. El archivo contiene un token: no subirlo a Git.
# Uso: sudo bash scripts/03-crear-acceso.sh equipo-web 192.168.1.50
set -euo pipefail

if [ "$#" -ne 2 ]; then
  echo "Uso: sudo bash $0 NAMESPACE IP_DEL_HOST" >&2
  exit 1
fi
NS="$1"
IP="$2"
SALIDA="kubeconfig-$NS.yaml"
CA="$(mktemp)"
trap 'rm -f "$CA"' EXIT

k3s kubectl config view --raw \
  -o jsonpath='{.clusters[0].cluster.certificate-authority-data}' | base64 -d > "$CA"

# El token vence a los 30 días
TOKEN="$(k3s kubectl create token desarrollador -n "$NS" --duration=720h)"

umask 077
rm -f "$SALIDA"
k3s kubectl config --kubeconfig="$SALIDA" set-cluster caas-lab \
  --server="https://$IP:6443" --certificate-authority="$CA" --embed-certs=true
k3s kubectl config --kubeconfig="$SALIDA" set-credentials "$NS" --token="$TOKEN" > /dev/null
k3s kubectl config --kubeconfig="$SALIDA" set-context "$NS" \
  --cluster=caas-lab --user="$NS" --namespace="$NS"
k3s kubectl config --kubeconfig="$SALIDA" use-context "$NS"

# Entrega el archivo al usuario que ejecutó sudo
if [ -n "${SUDO_USER:-}" ]; then
  chown "$SUDO_USER" "$SALIDA"
fi
echo "Acceso creado en $SALIDA"
