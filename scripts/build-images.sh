#!/usr/bin/env bash
# Construye las imágenes del backend y del frontend con Cloud Build y las sube a Artifact Registry.
# No despliega nada: las rutas que imprime se pasan a Terraform (Cloud Run).
#
# Uso: scripts/build-images.sh PROJECT_ID REGION REPOSITORIO [ETIQUETA]
#   ETIQUETA por defecto: el commit actual (git rev-parse --short HEAD)
set -euo pipefail

if [[ $# -lt 3 ]]; then
  echo "Uso: $0 PROJECT_ID REGION REPOSITORIO [ETIQUETA]" >&2
  exit 1
fi

PROJECT_ID=$1
REGION=$2
REPO=$3
TAG=${4:-$(git rev-parse --short HEAD)}
RAIZ=$(cd "$(dirname "$0")/.." && pwd)
BASE="${REGION}-docker.pkg.dev/${PROJECT_ID}/${REPO}"

for servicio in backend frontend; do
  imagen="${BASE}/${servicio}:${TAG}"
  echo ">> Construyendo ${imagen}"
  gcloud builds submit "${RAIZ}/app/${servicio}" --project "${PROJECT_ID}" --tag "${imagen}"
done

echo
echo "Imágenes listas para Terraform:"
echo "  backend:  ${BASE}/backend:${TAG}"
echo "  frontend: ${BASE}/frontend:${TAG}"
