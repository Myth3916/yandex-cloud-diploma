# Дипломный практикум в Yandex.Cloud - Шаров Олег

## Стек технологий
- **Облако**: Yandex Cloud
- **IaC**: Terraform
- **Кластер**: Kubernetes (self-hosted, kubeadm)
- **Контейнеризация**: Docker, Yandex Container Registry
- **Мониторинг**: Prometheus, Grafana, Alertmanager, node_exporter (kube-prometheus-stack)
- **Ingress**: Nginx Ingress Controller
- **CI/CD**: GitHub Actions
- **Ansible**: не использовался (kubeadm вручную)

## Структура репозитория

```
yandex-cloud-diploma/
├── stage-0-iam-bucket/      # IAM сервисный аккаунт + S3 bucket для backend
├── stage-1-infra/           # VPC, подсети, ВМ (Terraform)
├── stage-2-k8s/             # Kubernetes кластер (Terraform)
├── stage-2-k8s-ansible/     # (зарезервировано)
├── stage-3-app/             # (зарезервировано)
├── stage-4-monitoring/      # (зарезервировано)
├── screenshots/             # Скриншоты для отчёта
└── .github/workflows/       # Terraform CI/CD
```

## Этапы выполнения

### 1. Создание облачной инфраструктуры (Terraform)

**stage-0-iam-bucket/** — создание сервисного аккаунта с ограниченными правами и S3 bucket для хранения state-файла Terraform.

**stage-1-infra/** — VPC с подсетями в трёх зонах доступности (`ru-central1-a`, `ru-central1-b`, `ru-central1-d`).

Backend: S3 (Yandex Object Storage), state хранится в бакете `oleg-diploma-tfstate-bucket-2026`.

```bash
cd stage-1-infra
terraform init
terraform apply
```

**Скриншот 1**: terraform apply — создание ресурсов
![Terraform apply](screenshots/stage-1-infra/terraform-apply.png)

### 2. Создание Kubernetes кластера

**stage-2-k8s/** — Terraform создаёт 3 ВМ:
- `k8s-master` — 2 vCPU, 4 GB RAM, не прерываемая
- `k8s-worker-1`, `k8s-worker-2` — 2 vCPU, 4 GB RAM, прерываемые

Kubernetes установлен через `kubeadm` вручную. Доступ из интернета через NodePort и Nginx Ingress Controller (hostNetwork на порту 80).

```bash
kubectl get nodes
kubectl get pods --all-namespaces
```

**Скриншот 2**: kubectl get nodes
![Kubernetes nodes](screenshots/stage-2-k8s/kubectl-nodes.png)

### 3. Тестовое приложение

Отдельный репозиторий: https://github.com/Myth3916/yandex-cloud-diploma-appВыполни шаги 1-4 и пришли подтверждение пуша. После этого можно отправлять диплом на проверку. Есть вопросы?

- Nginx со статической страницей `index.html`
- Dockerfile на основе `nginx:alpine`
- Образ собирается в Yandex Container Registry (`cr.yandex/crpgqe5teq2jmkspnl6e/diploma-app`)

**Скриншот 3**: работающее приложение
![Приложение](screenshots/stage-3-app/app.png)

### 4. Мониторинг и деплой приложения

Установлен `kube-prometheus-stack` через Helm в namespace `monitoring`:
- Prometheus
- Grafana
- Alertmanager
- node_exporter

Доступ через Nginx Ingress на порту 80:
- **Приложение**: http://app.local
- **Grafana**: http://grafana.local
  - Логин: `admin`
  - Пароль: из secret `kube-prometheus-stack-grafana`

**Скриншот 4**: дашборд Grafana
![Grafana](screenshots/stage-4-monitoring/grafana.png)

### 5. CI/CD

#### 5.1. Terraform CI/CD (этот репозиторий)

Workflow `.github/workflows/terraform.yml`:
- При **PR** в `main` → `terraform plan`
- При **push** в `main` → `terraform apply`

Используются GitHub Secrets: `YC_SA_KEY`, `YC_ACCESS_KEY_ID`, `YC_SECRET_ACCESS_KEY`.

**Скриншот 5**: PR с terraform plan
![Terraform PR](screenshots/stage-5-cicd/terraform-pr.png)

**Скриншот 6**: terraform apply после merge
![Terraform apply](screenshots/stage-5-cicd/terraform-apply.png)

#### 5.2. CI/CD приложения

Репозиторий: https://github.com/Myth3916/yandex-cloud-diploma-app

Workflow `.github/workflows/build.yml`:
- При **push** в `main` → сборка Docker-образа с тегом `sha`
- При **теге** `v*` → сборка с тегом версии + деплой в Kubernetes

Workflow `.github/workflows/deploy.yml`:
- При **теге** `v*` → деплой в Kubernetes через `kubectl set image`

**Скриншот 7**: сборка по коммиту
![Build](screenshots/stage-5-cicd/build.png)

**Скриншот 8**: деплой по тегу v1.0.9
![Deploy](screenshots/stage-5-cicd/deploy.png)

## Как запустить с нуля

1. Установить Terraform, kubectl, helm, yc CLI
2. Настроить переменные окружения: `YC_TOKEN`, `YC_CLOUD_ID`, `YC_FOLDER_ID`
3. ```bash
   cd stage-0-iam-bucket && terraform init && terraform apply
   cd ../stage-1-infra && terraform init && terraform apply
   cd ../stage-2-k8s && terraform init && terraform apply
   ```
4. Подключиться к мастеру и установить Kubernetes через kubeadm
5. Установить kube-prometheus-stack и ingress-nginx через Helm
6. Настроить GitHub Secrets и запушить код приложения

## Ссылки

| Ресурс | Ссылка |
|--------|--------|
| Инфраструктура (Terraform) | https://github.com/Myth3916/yandex-cloud-diploma |
| Приложение + CI/CD | https://github.com/Myth3916/yandex-cloud-diploma-app |
| Yandex Container Registry | cr.yandex/crpgqe5teq2jmkspnl6e/diploma-app |
| Приложение (HTTP) | http://app.local (через /etc/hosts → 89.169.151.4) |
| Grafana (HTTP) | http://grafana.local (через /etc/hosts → 89.169.151.4) |