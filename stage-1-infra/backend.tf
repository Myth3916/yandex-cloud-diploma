terraform {
  backend "s3" {
    bucket = "oleg-diploma-tfstate-bucket-2026"
    key    = "stage-1/terraform.tfstate"
    region = "ru-central1"
    
    # Правильный формат указания эндпоинта для Яндекс Object Storage
    endpoints = {
      s3 = "https://storage.yandexcloud.net"
    }
    
    # Отключаем проверки, специфичные для настоящего AWS
    skip_region_validation      = true
    skip_credentials_validation = true
    skip_metadata_api_check     = true
    skip_requesting_account_id  = true
  }
}