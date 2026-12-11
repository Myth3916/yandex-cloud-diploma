resource "yandex_kubernetes_cluster" "diploma_cluster" {
  name       = var.cluster_name
  network_id = data.terraform_remote_state.stage1.outputs.network_id

  master {
    zonal {
      zone      = "ru-central1-a"
      subnet_id = data.terraform_remote_state.stage1.outputs.subnet_a_id
    }

    public_ip = true

    maintenance_policy {
      auto_upgrade = true
    }
  }

  service_account_id      = "aje5b184qjnc8n89hls5"
  node_service_account_id = "aje5b184qjnc8n89hls5"

  release_channel = "STABLE"
}

resource "yandex_kubernetes_node_group" "diploma_node_group" {
  cluster_id = yandex_kubernetes_cluster.diploma_cluster.id
  name       = "diploma-node-group"


  instance_template {
    platform_id = "standard-v3"

    resources {
      memory = 4
      cores  = 2
    }

    boot_disk {
      type = "network-hdd"
      size = 30
    }

    network_interface {
      subnet_ids = [
        data.terraform_remote_state.stage1.outputs.subnet_a_id,
        data.terraform_remote_state.stage1.outputs.subnet_d_id,
        data.terraform_remote_state.stage1.outputs.subnet_e_id
      ]
    }

    scheduling_policy {
      preemptible = true
    }
  }

  scale_policy {
    fixed_scale {
      size = 3
    }
  }

  allocation_policy {
    location {
      zone = "ru-central1-a"
    }
    location {
      zone = "ru-central1-d"
    }
    location {
      zone = "ru-central1-e"
    }
  }
}

output "cluster_id" {
  value = yandex_kubernetes_cluster.diploma_cluster.id
}

resource "yandex_container_registry" "diploma_registry" {
  name = "diploma-registry"
}

output "registry_id" {
  value = yandex_container_registry.diploma_registry.id
}
