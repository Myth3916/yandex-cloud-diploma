resource "yandex_storage_bucket" "tfstate" {
  # ВАЖНО: Имя бакета должно быть уникальным во всем Яндекс Облаке. 
  # Если "oleg-diploma-tfstate-bucket-2026" занято, добавь свои цифры или буквы.
  bucket     = "oleg-diploma-tfstate-bucket-2026"
  access_key = var.access_key
  secret_key = var.secret_key

  anonymous_access_flags {
    read = false
    list = false
  }

  force_destroy = true
}