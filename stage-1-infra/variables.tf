variable "folder_id" {
  type = string
}

variable "cloud_id" {
  type = string
}

variable "sa_key_file" {
  type    = string
  default = "./yc-sa-key.json"
}

variable "access_key" {
  type      = string
  sensitive = true
}

variable "secret_key" {
  type      = string
  sensitive = true
}