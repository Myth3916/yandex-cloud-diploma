resource "yandex_container_registry" "diploma_registry" {
  name = "diploma-registry"
}

output "registry_id" {
  value = yandex_container_registry.diploma_registry.id
}