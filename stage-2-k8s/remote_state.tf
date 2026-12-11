data "terraform_remote_state" "stage1" {
  backend = "s3"
  config = {
    bucket = "oleg-diploma-tfstate-bucket-2026"
    key    = "stage-1/terraform.tfstate"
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
