output "vm_id" {
  description = "Идентификатор созданной ВМ"
  value       = yandex_compute_instance.vm.id
}

output "vm_name" {
  description = "Имя созданной ВМ"
  value       = yandex_compute_instance.vm.name
}

output "vm_internal_ip" {
  description = "Внутренний IP ВМ"
  value       = yandex_compute_instance.vm.network_interface.0.ip_address
}

output "disk_id" {
  description = "Идентификатор подключаемого диска"
  value       = yandex_compute_disk.secondary.id
}
