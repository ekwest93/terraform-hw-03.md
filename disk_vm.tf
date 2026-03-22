resource "yandex_compute_disk" "storage_disk" {
  count = 3
  
  name     = "storage-disk-${count.index + 1}"
  type     = "network-hdd"
  size     = 1
  zone     = var.default_zone
  
  # Добавляем описание для наглядности
  description = "Additional disk for storage VM - ${count.index + 1}"
}

# Создаём одиночную ВМ с именем "storage"
resource "yandex_compute_instance" "storage" {
  name        = "storage"
  platform_id = "standard-v1"
  zone        = var.default_zone
  
  resources {
    cores  = 2
    memory = 4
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
  
  # Динамическое подключение созданных дисков
  dynamic "secondary_disk" {
    for_each = yandex_compute_disk.storage_disk
    content {
      disk_id = secondary_disk.value.id
    }
  }
  
  # ВМ должна быть прерываемой для экономии средств
  scheduling_policy {
    preemptible = true
  }
  
  # Явная зависимость от дисков (хотя Terraform сам её определит)
  depends_on = [yandex_compute_disk.storage_disk]
}
