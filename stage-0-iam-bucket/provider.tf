terraform {
  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = ">= 0.130.0"
    }
  }
}

provider "yandex" {
  folder_id = var.folder_id
  # Аутентификация через переменную окружения YC_TOKEN (токен SA)
}
