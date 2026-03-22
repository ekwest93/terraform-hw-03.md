locals {
  public_key = file("~/.ssh/id_rsa.pub")
}

# Создаём две одинаковые ВМ web-1 и web-2 с использованием count
resource "yandex_compute_instance" "web" {
  count = 2
  
  name        = "web-${count.index + 1}"
  platform_id = "standard-v1"
  zone        = var.default_zone
  
  resources {
    cores  = 2
    memory = 2
  }
  
  boot_disk {
    initialize_params {
      image_id = "fd827b91d99psvq5fjit"  # Ubuntu 20.04 LTS
      size     = 10
      type     = "network-hdd"
    }
  }
  
  network_interface {
    subnet_id          = yandex_vpc_subnet.develop.id
    security_group_ids = [yandex_vpc_security_group.example.id]
    nat                = true
  }
  
  metadata = {
    ssh-keys = "ubuntu:${local.public_key}"
  }
  
  # ВМ должны быть прерываемыми для экономии средств
  scheduling_policy {
    preemptible = true
  }
  
  depends_on = [yandex_compute_instance.db]
}
