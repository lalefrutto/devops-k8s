#!/usr/bin/env bash
set -euo pipefail

CERT_MANAGER_VERSION=v1.22.0
CNPG_CHART_VERSION=0.30.0      # CloudNativePG 1.31.0
BARMAN_PLUGIN_VERSION=v0.16.0

fetch() { curl -fsSL --retry 10 --retry-all-errors --retry-delay 3 -m 120 "$1"; }

echo ">>> cert-manager ${CERT_MANAGER_VERSION}"
fetch "https://github.com/cert-manager/cert-manager/releases/download/${CERT_MANAGER_VERSION}/cert-manager.yaml" \
  | kubectl apply -f - >/dev/null
kubectl -n cert-manager rollout status deploy/cert-manager-webhook --timeout=600s

echo ">>> CloudNativePG operator (chart ${CNPG_CHART_VERSION})"
for i in $(seq 1 20); do
  helm repo add cnpg https://cloudnative-pg.github.io/charts --force-update >/dev/null && break
  echo "helm repo add failed, retry $i"; sleep 5
done
for i in $(seq 1 10); do
  helm upgrade --install cnpg cnpg/cloudnative-pg \
    --namespace cnpg-system --create-namespace \
    --version "${CNPG_CHART_VERSION}" --wait --timeout 10m && break
  echo "helm install failed, retry $i"; sleep 10
done

echo ">>> Barman Cloud Plugin ${BARMAN_PLUGIN_VERSION}"
fetch "https://github.com/cloudnative-pg/plugin-barman-cloud/releases/download/${BARMAN_PLUGIN_VERSION}/manifest.yaml" \
  | kubectl apply -f - >/dev/null
kubectl -n cnpg-system rollout status deploy/barman-cloud --timeout=600s

kubectl get pods -n cert-manager
kubectl get pods -n cnpg-system
