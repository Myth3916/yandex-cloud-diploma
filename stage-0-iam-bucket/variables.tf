variable "folder_id" {
  description = "ID каталога Яндекс Облака"
  type        = string
}

variable "sa_key_file" {
  description = "Путь к файлу ключа сервисного аккаунта (yc-sa-key.json)"
  type        = string
  default     = "./yc-sa-key.json"
}

variable "access_key" {
  description = "Access key для S3 из файла yc-sa-access-key.json"
  type        = string
  sensitive   = true
}

variable "secret_key" {
  description = "Secret key для S3 из файла yc-sa-access-key.json"
  type        = string
  sensitive   = true
}
variable "cloud_id" {
  description = "ID облака Яндекс"
  type        = string
}
