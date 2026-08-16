# Задание 1. Модульная инфраструктура для нескольких сред

Переиспользуемый модуль `vm`, который создаёт виртуальную машину в Yandex Cloud и подключает к ней дополнительный диск.

Захардкоженных значений внутри модуля нет. Различия между средами вынесены в переменные.

## Что создаёт модуль

- `yandex_compute_disk` — подключаемый диск
- `yandex_compute_instance` — ВМ с загрузочным диском из образа, подключённым диском, сетевым интерфейсом и SSH-ключом

## Параметры модуля

| Переменная       | Тип    | Описание                                    |
| ---------------- | ------ | ------------------------------------------- |
| `vm_name`        | string | Имя виртуальной машины                      |
| `cores`          | number | Количество ядер vCPU                        |
| `memory`         | number | Объём оперативной памяти, ГБ                |
| `disk_size`      | number | Размер подключаемого диска, ГБ              |
| `subnet_id`      | string | Идентификатор подсети                       |
| `ssh_public_key` | string | Публичный SSH-ключ                          |
| `image_id`       | string | Идентификатор образа для загрузочного диска |
| `zone`           | string | Зона доступности                            |

Значений по умолчанию нет ни у одной переменной: если параметр не передан, Terraform сообщит об ошибке, а не подставит что-то своё.

## Выходы

| Output           | Описание                          |
| ---------------- | --------------------------------- |
| `vm_id`          | Идентификатор созданной ВМ        |
| `vm_name`        | Имя созданной ВМ                  |
| `vm_internal_ip` | Внутренний IP                     |
| `disk_id`        | Идентификатор подключаемого диска |

Выходы модуля пробрасываются наружу через `outputs.tf` каждого окружения.

## Конфигурация окружений

| Параметр        | dev           | stage         | prod          |
| --------------- | ------------- | ------------- | ------------- |
| `vm_name`       | vm-dev        | vm-stage      | vm-prod       |
| `cores`         | 2             | 4             | 8             |
| `memory`, ГБ    | 2             | 8             | 16            |
| `disk_size`, ГБ | 20            | 50            | 100           |
| `zone`          | ru-central1-a | ru-central1-b | ru-central1-d |

## Переменные окружения

Токен и идентификаторы облака и папки можно положить в `.env`:

```
YC_TOKEN=
TF_VAR_cloud_id=
TF_VAR_folder_id=
```

Перед запуском:

```bash
export YC_TOKEN=...
export TF_VAR_cloud_id=...
export TF_VAR_folder_id=...
```

## Запуск

```bash
cd envs/dev
terraform init
terraform plan  -var-file=dev.tfvars
terraform apply -var-file=dev.tfvars
```

```bash
cd envs/stage
terraform init
terraform plan  -var-file=stage.tfvars
terraform apply -var-file=stage.tfvars
```

```bash
cd envs/prod
terraform init
terraform plan  -var-file=prod.tfvars
terraform apply -var-file=prod.tfvars
```
