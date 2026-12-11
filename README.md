# Yandex Cloud Дипломный проект - Шаров Олег

## Архитектура

Проект создаёт следующую инфраструктуру в Yandex Cloud:

- **VPC** с 3 подсетями в разных зонах доступности
- **Managed Kubernetes кластер** (zonal master, 3 worker-ноды)
- **Container Registry** для Docker образов
- **S3 bucket** для хранения Terraform state
- **Мониторинг**: Prometheus + Grafana + Alertmanager
- **Тестовое приложение**: nginx со статической страницей

## Структура проекта

- `stage-0-iam-bucket/` — создание сервисного аккаунта и S3 bucket для backend
- `stage-1-infra/` — VPC, подсети, группы безопасности
- `stage-2-k8s/` — Managed Kubernetes кластер и node group

## Предварительные требования

1. Установить [Yandex Cloud CLI](https://cloud.yandex.ru/docs/cli/quickstart)
2. Создать сервисный аккаунт с ролями:
   - `admin` на папку
   - `storage.admin` на папку
3. Создать авторизованный ключ:
   ```bash
   yc iam access-key create --service-account-name terraform-sa
   ```
4. Экспортировать ключи в переменные окружения:
   ```bash
   export AWS_ACCESS_KEY_ID="your-access-key-id"
   export AWS_SECRET_ACCESS_KEY="your-secret-key"
   ```

## Развёртывание

### Stage 0: IAM и S3 bucket

```bash
cd stage-0-iam-bucket
terraform init
terraform apply
```

### Stage 1: Инфраструктура

```bash
cd ../stage-1-infra
terraform init
terraform apply
```

### Stage 2: Kubernetes кластер

```bash
cd ../stage-2-k8s
terraform init
terraform apply
```

После создания кластера получить kubeconfig:

```bash
yc managed-kubernetes cluster get-credentials <cluster-id> --external --force
```

## Мониторинг

После развёртывания кластера установить kube-prometheus-stack:

```bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update

helm install kube-prometheus-stack prometheus-community/kube-prometheus-stack \
  --namespace monitoring --create-namespace \
  --set grafana.service.type=NodePort \
  --set grafana.service.nodePort=30300 \
  --set prometheus.service.type=NodePort \
  --set prometheus.service.nodePort=30090 \
  --set alertmanager.service.type=NodePort \
  --set alertmanager.service.nodePort=30093 \
  --set prometheusOperator.admissionWebhooks.enabled=false \
  --set prometheusOperator.tls.enabled=false
```

Получить внешний IP ноды:

```bash
yc compute instance list
# или
kubectl get nodes -o wide
```

Доступ к Grafana: `http://<node-external-ip>:30300`
Логин: `admin`
Пароль: `kubectl --namespace monitoring get secrets kube-prometheus-stack-grafana -o jsonpath="{.data.admin-password}" | base64 -d`

## Тестовое приложение

```bash
kubectl create namespace app
kubectl apply -f app-deployment.yaml
```

Доступ: `http://<node-external-ip>:30080`

## CI/CD

Автоматическая сборка и деплой настроены через GitHub Actions:

- При коммите в `main` — сборка Docker образа
- При создании тега (например, `v1.0.0`) — сборка и деплой в Kubernetes

Скриншоты работы пайплайна: [screenshots/stage-5-cicd/](screenshots/stage-5-cicd/)

## Скриншоты

- [kubectl get nodes](screenshots/stage-2-k8s/kubectl-nodes-managed.png)
- [kubectl get pods --all-namespaces](screenshots/stage-2-k8s/kubectl-pods-all-namespaces.png)
- [Grafana Dashboard](screenshots/stage-4-monitoring/03-grafana-cluster-dashboard.png)
- [Тестовое приложение](screenshots/stage-4-monitoring/04-app-http-30080.png)

## Остановка кластера (экономия ресурсов)

```bash
yc managed-kubernetes cluster stop <cluster-id>
```

## Запуск кластера

```bash
yc managed-kubernetes cluster start <cluster-id>
```

## Стоимость ресурсов (примерно)

- Managed Kubernetes кластер (master): ~45₽/час
- Worker ноды (3x preemptible, 4GB/2core): ~15₽/час
- Диски (3x 30GB): ~5₽/час
- **Итого при работе**: ~65₽/час
- **Итого при остановке**: ~2₽/час (только диски)

Рекомендуется останавливать кластер когда не используется.

## Безопасность

- Никогда не коммитьте ключи в git
- Используйте переменные окружения для credentials
- Файлы `*.tfvars`, `*.json`, `backend.tf` добавлены в `.gitignore`