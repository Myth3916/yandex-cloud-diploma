terraform {
  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = ">= 0.130.0"
    }
  }
}

provider "yandex" {
  # Указываем путь к файлу авторизационного ключа, который мы создали ранее
  service_account_key_file = var.sa_key_file
  # Указываем каталог, в котором будем работать
  folder_id                = var.folder_id
}