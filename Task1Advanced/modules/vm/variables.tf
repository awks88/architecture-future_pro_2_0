variable "vm_name" {
  description = "Имя виртуальной машины"
  type        = string
}

variable "cores" {
  description = "Количество ядер vCPU"
  type        = number
}

variable "memory" {
  description = "Объём оперативной памяти, ГБ"
  type        = number
}

variable "disk_size" {
  description = "Размер подключаемого диска, ГБ"
  type        = number
}

variable "subnet_id" {
  description = "Идентификатор подсети, к которой подключается ВМ"
  type        = string
}

variable "ssh_public_key" {
  description = "Публичный SSH-ключ для доступа к ВМ"
  type        = string
}

variable "image_id" {
  description = "Идентификатор образа для загрузочного диска"
  type        = string
}

variable "zone" {
  description = "Зона доступности"
  type        = string
}
