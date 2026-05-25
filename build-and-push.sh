#!/bin/bash
set -e

OCIR_REGION=${OCIR_REGION:-""}
OCIR_NAMESPACE=${OCIR_NAMESPACE:-""}
OCIR_REPO=${OCIR_REPO:-"oke-bucket-test"}
VERSION=${1:-"1.0.0"}

if [ -z "$OCIR_REGION" ]; then
  echo "ERROR: OCIR_REGION env var is required (e.g. gru.ocir.io)."
  exit 1
fi

if [ -z "$OCIR_NAMESPACE" ]; then
  echo "ERROR: OCIR_NAMESPACE env var is required."
  exit 1
fi

IMAGE="${OCIR_REGION}/${OCIR_NAMESPACE}/${OCIR_REPO}:${VERSION}"

echo "==> Building image: ${IMAGE}"
docker build --platform linux/amd64 -t "${IMAGE}" .

echo "==> Pushing image: ${IMAGE}"
docker push "${IMAGE}"

echo "Done! Image: ${IMAGE}"