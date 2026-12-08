terraform {
  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = ">= 0.130.0"
    }
  }
}

provider "yandex" {
  service_account_key_file = var.sa_key_file
  folder_id                = var.folder_id
  cloud_id                 = var.cloud_id
}