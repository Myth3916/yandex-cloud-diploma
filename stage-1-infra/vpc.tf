resource "yandex_vpc_network" "diploma_network" {
  name = "diploma-network"
}

resource "yandex_vpc_subnet" "subnet_a" {
  name           = "diploma-subnet-a"
  zone           = "ru-central1-a"
  network_id     = yandex_vpc_network.diploma_network.id
  v4_cidr_blocks = ["10.0.1.0/24"]
}

resource "yandex_vpc_subnet" "subnet_d" {
  name           = "diploma-subnet-d"
  zone           = "ru-central1-d"
  network_id     = yandex_vpc_network.diploma_network.id
  v4_cidr_blocks = ["10.0.2.0/24"]
}

resource "yandex_vpc_subnet" "subnet_e" {
  name           = "diploma-subnet-e"
  zone           = "ru-central1-e"
  network_id     = yandex_vpc_network.diploma_network.id
  v4_cidr_blocks = ["10.0.3.0/24"]
}

output "network_id" {
  value = yandex_vpc_network.diploma_network.id
}

output "subnet_a_id" {
  value = yandex_vpc_subnet.subnet_a.id
}

output "subnet_d_id" {
  value = yandex_vpc_subnet.subnet_d.id
}

output "subnet_e_id" {
  value = yandex_vpc_subnet.subnet_e.id
}