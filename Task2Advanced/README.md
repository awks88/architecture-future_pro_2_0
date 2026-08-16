# Задание 2. Интеграция с CI/CD и удалённым хранением состояния

Развёртывание инфраструктуры через GitHub Actions. Состояние Terraform хранится не локально, а в Yandex Object Storage.

## Хранение состояния

Состояние лежит в бакете `future20-tfstate` по ключу `task2/terraform.tfstate`.

Yandex Object Storage совместим с протоколом S3, поэтому используется стандартный `backend "s3"` с подменённым адресом `https://storage.yandexcloud.net`.

## Подготовка

Бакет для состояния должен существовать до первого `terraform init`.

```bash
yc iam service-account create --name tf-sa
yc resource-manager folder add-access-binding <folder-id> \
  --role storage.editor \
  --subject serviceAccount:<service-account-id>

yc iam access-key create --service-account-name tf-sa

yc storage bucket create --name future20-tfstate
```

Команда `yc iam access-key create` вернёт `key_id` и `secret`. Это и есть значения для `AWS_ACCESS_KEY_ID` и `AWS_SECRET_ACCESS_KEY`.

## Секреты GitHub

| Секрет                  | Назначение                                   |
| ----------------------- | -------------------------------------------- |
| `YC_TOKEN`              | OAuth-токен, авторизация провайдера в облаке |
| `YC_STORAGE_ACCESS_KEY` | ключ доступа к бакету состояния              |
| `YC_STORAGE_SECRET_KEY` | секретный ключ к бакету состояния            |
| `YC_CLOUD_ID`           | идентификатор облака                         |
| `YC_FOLDER_ID`          | идентификатор каталога                       |

## Пайплайн

### Скрипты

| Шаг                                    | Что делает                                                                     |
| -------------------------------------- | ------------------------------------------------------------------------------ |
| `terraform fmt -check`                 | проверяет форматирование, падает при нарушении стиля                           |
| `terraform init`                       | инициализирует провайдеры и подключает backend, подтягивая состояние из бакета |
| `terraform validate`                   | проверяет синтаксис и корректность ссылок между ресурсами                      |
| `terraform plan -out=tfplan`           | считает изменения и сохраняет план в файл                                      |
| `terraform apply -auto-approve tfplan` | применяет сохранённый план                                                     |
