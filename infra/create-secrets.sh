#!/usr/bin/env bash
set -euo pipefail
NS=devops

if kubectl -n "$NS" get secret s3-creds >/dev/null 2>&1; then
  echo "secret s3-creds already exists"; exit 0
fi

AK="cnpg$(openssl rand -hex 6)"
SK="$(openssl rand -hex 20)"

kubectl -n "$NS" create secret generic s3-creds \
  --from-literal=ACCESS_KEY_ID="$AK" \
  --from-literal=ACCESS_SECRET_KEY="$SK" \
  --from-literal=s3.json="{\"identities\":[{\"name\":\"cnpg\",\"credentials\":[{\"accessKey\":\"$AK\",\"secretKey\":\"$SK\"}],\"actions\":[\"Admin\",\"Read\",\"Write\",\"List\",\"Tagging\"]}]}"
echo "secret s3-creds created"
