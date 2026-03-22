# Создаём ВМ для баз данных с использованием for_each
resource "yandex_compute_instance" "db" {
  for_each = { for vm in var.each_vm : vm.vm_name => vm }
  
  name        = each.value.vm_name
  platform_id = "standard-v1"
  zone        = var.default_zone
  
  resources {
    cores  = each.value.cpu
    memory = each.value.ram
  }
  
  boot_disk {
    initialize_params {
      image_id = "fd827b91d99psvq5fjit"  # Ubuntu 20.04 LTS
      size     = each.value.disk_volume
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
}
