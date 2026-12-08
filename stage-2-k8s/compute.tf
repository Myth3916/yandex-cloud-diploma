/*resource "yandex_vpc_security_group" "k8s_node_sg" {
  name       = "k8s-node-sg"
  network_id = "enp4o59j78tbs6q2gr4q"

  ingress {
    protocol       = "TCP"
    port           = 22
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    protocol       = "TCP"
    port           = 6443
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    protocol       = "TCP"
    from_port      = 30000
    to_port        = 32767
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    protocol       = "TCP"
    from_port      = 2379
    to_port        = 2380
    v4_cidr_blocks = ["10.0.0.0/8"]
  }

  ingress {
    protocol       = "TCP"
    port           = 10250
    v4_cidr_blocks = ["10.0.0.0/8"]
  }

  ingress {
    protocol       = "TCP"
    port           = 10255
    v4_cidr_blocks = ["10.0.0.0/8"]
  }

  ingress {
    protocol       = "TCP"
    port           = 179
    v4_cidr_blocks = ["10.0.0.0/8"]
  }

  ingress {
    protocol       = "UDP"
    port           = 4789
    v4_cidr_blocks = ["10.0.0.0/8"]
  }

  ingress {
    protocol       = "ANY"
    v4_cidr_blocks = ["10.0.0.0/8"]
  }

  egress {
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
} */

#resource "yandex_compute_instance" "k8s_master" {
#  name        = "k8s-master"
#  platform_id = "standard-v3"
#  zone        = "ru-central1-a"
#
#  #scheduling_policy {
  #  preemptible = true
  #}

#  resources {
#    cores  = 2
#    memory = 4
#  }

#  boot_disk {
#    initialize_params {
#      image_id = "fd8s7cr7878pji2fj2c9"
#      type     = "network-hdd"
#      size     = 30
#    }
#  }

#  network_interface {
#    subnet_id = "e9bn94k3ccrh5cjbup6k"
#    nat                = true
#    security_group_ids = [yandex_vpc_security_group.k8s_node_sg.id]
#  }

#  metadata = {
#    ssh-keys = "ubuntu:${file("~/.ssh/id_rsa_yc_terraform.pub")}"
#  }
#}

resource "yandex_compute_instance" "k8s_worker_1" {
  name        = "k8s-worker-1"
  platform_id = "standard-v3"
  zone        = "ru-central1-a"

  scheduling_policy {
    preemptible = true
  }

  resources {
    cores  = 2
    memory = 4
  }

#  depends_on = [time_sleep.wait_for_master]
  
  boot_disk {
    initialize_params {
      image_id = "fd8s7cr7878pji2fj2c9"
      type     = "network-ssd"
      size     = 20
    }
  }

  network_interface {
    subnet_id = "e9bn94k3ccrh5cjbup6k"
    nat                = true
    security_group_ids = ["enpo8hr1jdj669hhom81"]
  }

  metadata = {
    ssh-keys = "ubuntu:${file("~/.ssh/id_rsa_yc_terraform.pub")}"
  }
}

resource "yandex_compute_instance" "k8s_worker_2" {
  name        = "k8s-worker-2"
  platform_id = "standard-v3"
  zone        = "ru-central1-d"  # ДРУГАЯ ЗОНА

  scheduling_policy {
    preemptible = true
  }

  resources {
    cores  = 2
    memory = 4
  }

  depends_on = [time_sleep.wait_for_worker_1]  # ЗАДЕРЖКА

  boot_disk {
    initialize_params {
      image_id = "fd8s7cr7878pji2fj2c9"
      type     = "network-ssd"
      size     = 20
    }
  }

  network_interface {
    subnet_id = "fl82fha2t6v98gfp7mbo"
    nat                = true
    security_group_ids = ["enpo8hr1jdj669hhom81"]
  }

  metadata = {
    ssh-keys = "ubuntu:${file("~/.ssh/id_rsa_yc_terraform.pub")}"
  }
}

resource "time_sleep" "wait_for_worker_1" {
  depends_on = [yandex_compute_instance.k8s_worker_1]
  create_duration = "180s"  # 3 минуты задержки
}

#resource "time_sleep" "wait_for_master" {
#  depends_on = [yandex_compute_instance.k8s_master]
#  create_duration = "180s"
#}

output "worker_2_public_ip" {
  value = yandex_compute_instance.k8s_worker_2.network_interface[0].nat_ip_address
}


#output "master_public_ip" {
#  value = yandex_compute_instance.k8s_master.network_interface[0].nat_ip_address
#}

output "worker_1_public_ip" {
  value = yandex_compute_instance.k8s_worker_1.network_interface[0].nat_ip_address
}


