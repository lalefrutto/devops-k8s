# Kubernetes

## Что развёрнуто

- **Кластер**: k3s v1.37, одна нода.
- **Операторы**: cert-manager, CloudNativePG 1.31 и Barman Cloud Plugin, см. [infra/install-operators.sh](infra/install-operators.sh).
- **PostgreSQL**: 1 primary + 2 реплики, синхронная репликация, автоматический failover, см. [k8s/postgres/cluster.yaml](k8s/postgres/cluster.yaml).
- **Бэкапы**: WAL непрерывно и полный бэкап каждый день, см. [k8s/postgres/](k8s/postgres/).
- **S3**: SeaweedFS с бакетом `cnpg-backups`, см. [k8s/s3/seaweedfs.yaml](k8s/s3/seaweedfs.yaml).
- **Приложение**: Helm-чарт с api ×3, worker ×2, redis и ingress, см. [helm/devops-app/](helm/devops-app/).

## Развёртывание

```bash
curl -sfL https://get.k3s.io | INSTALL_K3S_VERSION="v1.37.4+k3s1" sh -s - --write-kubeconfig-mode 644

bash infra/install-operators.sh

kubectl apply -f k8s/00-namespace.yaml
bash infra/create-secrets.sh
kubectl apply -f k8s/s3/seaweedfs.yaml

kubectl apply -f k8s/postgres/objectstore.yaml -f k8s/postgres/cluster.yaml
kubectl apply -f k8s/postgres/scheduled-backup.yaml

docker build -t devops-app:1.1 app
docker save devops-app:1.1 | sudo k3s ctr images import -
helm upgrade --install app helm/devops-app -n devops --wait
```

## Проверка

```bash
kubectl -n devops get pods
kubectl -n devops get cluster pg
kubectl -n devops get backup
kubectl create -f k8s/postgres/backup-now.yaml
curl http://<IP ноды>/health
```
