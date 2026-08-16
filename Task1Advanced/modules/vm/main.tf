terraform {
  required_providers {
    yandex = {
      source = "yandex-cloud/yandex"
    }
  }
}

resource "yandex_compute_disk" "secondary" {
  name = "${var.vm_name}-disk"
  zone = var.zone
  size = var.disk_size
}

resource "yandex_compute_instance" "vm" {
  name = var.vm_name
  zone = var.zone

  resources {
    cores  = var.cores
    memory = var.memory
  }

  boot_disk {
    initialize_params {
      image_id = var.image_id
    }
  }

  secondary_disk {
    disk_id = yandex_compute_disk.secondary.id
  }

  network_interface {
    subnet_id = var.subnet_id
  }

  metadata = {
    ssh-keys = "ubuntu:${var.ssh_public_key}"
  }
}
