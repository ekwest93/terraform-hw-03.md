resource "local_file" "hosts_templatefile" {
  content = templatefile("${path.module}/hosts.tftpl", {
    webservers = yandex_compute_instance.web
    databases  = yandex_compute_instance.db
    storage    = yandex_compute_instance.storage
  })
  filename = "${abspath(path.module)}/hosts.ini"
}

 # Выводим пути к созданным файлам
output "inventory_file_path" {
  description = "Path to the generated Ansible inventory file"
  value       = local_file.hosts_templatefile.filename
}
