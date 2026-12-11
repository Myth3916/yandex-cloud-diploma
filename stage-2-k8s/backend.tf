terraform {
  backend "s3" {
    bucket = "oleg-diploma-tfstate-bucket-2026"
    key    = "stage-2/terraform.tfstate"
    region = "ru-central1"

    endpoints = {
      s3 = "https://storage.yandexcloud.net"
    }

    skip_region_validation      = true
    skip_credentials_validation = true
    skip_metadata_api_check     = true
    skip_requesting_account_id  = true

    access_key = "YCAJEDJtjJgpqmfrvuFueFLjV"
    secret_key = "YCMpj4wILzG9VQu5Mze_XGSQQVajMVFGVt8yEa92"
  }
}
