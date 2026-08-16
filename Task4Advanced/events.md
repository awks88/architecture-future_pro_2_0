# Каталог доменных событий

## Конверт события

Служебная часть одинакова для всех событий, различается только `payload`.

| Поле | Тип | Назначение |
|---|---|---|
| `event_id` | uuid | Уникальный идентификатор события, по нему подписчики отсекают повторы |
| `event_type` | string | Тип события |
| `event_version` | string | Версия схемы |
| `occurred_at` | timestamp | Время наступления факта, а не время отправки |
| `producer` | string | Контекст-источник |
| `correlation_id` | uuid | Сквозной идентификатор бизнес-сценария |
| `causation_id` | uuid | Идентификатор события, ставшего причиной этого |
| `payload` | object | Данные события |


## Пациентский поток

| Событие | Семантика | Ключевые поля payload | Подписчики |
|---|---|---|---|
| `PatientRegistered` | Пациент заведён в системе | `patient_id`, `person_id`, `clinic_id`, `registered_at` | Счета и платежи, Платформа данных |
| `PatientDataUpdated` | Изменены контактные или паспортные данные | `patient_id`, `changed_fields` | Счета и платежи, Платформа данных |
| `VisitScheduled` | Пациент записан на приём | `visit_id`, `patient_id`, `doctor_id`, `scheduled_at` | Персонал и инвентарь, Платформа данных |
| `VisitCompleted` | Приём состоялся | `visit_id`, `patient_id`, `doctor_id`, `services[]`, `completed_at` | Счета и платежи, Финансы и отчётность, Платформа данных |
| `VisitCancelled` | Приём отменён | `visit_id`, `reason`, `cancelled_at` | Счета и платежи, Платформа данных |
| `StudyOrdered` | Назначено исследование | `study_order_id`, `visit_id`, `patient_id`, `study_type` | Медицинские данные |

## Медицинские данные

| Событие | Семантика | Ключевые поля payload | Подписчики |
|---|---|---|---|
| `StudyCompleted` | Исследование проведено | `study_id`, `study_order_id`, `patient_id`, `study_type`, `completed_at` | ИИ-диагностика, Счета и платежи |
| `StudyFailed` | Исследование не выполнено | `study_id`, `reason` | Пациентский поток |

Результаты исследований и снимки в payload не передаются. Наружу уходит только факт и идентификаторы: подписчикам нужно знать, что исследование состоялось, но не его содержание.

## ИИ-диагностика

| Событие | Семантика | Ключевые поля payload | Подписчики |
|---|---|---|---|
| `AnalysisRequested` | Запрос на анализ принят в обработку | `analysis_request_id`, `study_id`, `model_version` | Платформа данных |
| `AiConclusionIssued` | Модель выдала заключение | `analysis_request_id`, `study_id`, `conclusion_ref`, `model_version`, `confidence` | Пациентский поток, Медицинские данные |
| `AnalysisFailed` | Анализ не выполнен | `analysis_request_id`, `reason` | Пациентский поток |
| `AiServiceRendered` | Оказана платная ИИ-услуга | `analysis_request_id`, `patient_id`, `service_code`, `rendered_at` | Счета и платежи, Финансы и отчётность, Платформа данных |


## Счета и платежи

| Событие | Семантика | Ключевые поля payload | Подписчики |
|---|---|---|---|
| `AccountOpened` | Открыт счёт | `account_id`, `person_id`, `currency`, `opened_at` | Кредитование, Финансы и отчётность, Платформа данных |
| `AccountBlocked` | Счёт заблокирован | `account_id`, `reason` | Кредитование, Финансы и отчётность |
| `AccountClosed` | Счёт закрыт | `account_id`, `closed_at` | Кредитование, Финансы и отчётность, Платформа данных |
| `PaymentInitiated` | Платёж создан | `payment_id`, `account_id`, `amount`, `currency` | Платформа данных |
| `PaymentExecuted` | Платёж проведён | `payment_id`, `account_id`, `amount`, `currency`, `executed_at` | Финансы и отчётность, Кредитование, Платформа данных |
| `PaymentRejected` | Платёж отклонён | `payment_id`, `reason` | Финансы и отчётность, Платформа данных |
| `InvoiceIssued` | Выставлен счёт на оплату | `invoice_id`, `person_id`, `amount`, `items[]`, `due_date` | Финансы и отчётность, Платформа данных |
| `InvoicePaid` | Счёт оплачен | `invoice_id`, `payment_id`, `paid_at` | Финансы и отчётность, Платформа данных |

## Кредитование

| Событие | Семантика | Ключевые поля payload | Подписчики |
|---|---|---|---|
| `LoanApplicationSubmitted` | Подана заявка на кредит | `loan_application_id`, `person_id`, `amount`, `term_months` | Платформа данных |
| `LoanApplicationApproved` | Заявка одобрена | `loan_application_id`, `approved_amount`, `rate`, `decided_at` | Счета и платежи, Платформа данных |
| `LoanApplicationRejected` | Заявка отклонена | `loan_application_id`, `reason_code`, `decided_at` | Платформа данных |
| `LoanContractCreated` | Создан кредитный договор | `loan_contract_id`, `person_id`, `account_id`, `amount`, `rate`, `term_months`, `created_at` | Счета и платежи, Финансы и отчётность, Платформа данных |
| `LoanRepaymentReceived` | Получен платёж по кредиту | `loan_contract_id`, `payment_id`, `amount`, `outstanding_amount` | Финансы и отчётность, Платформа данных |
| `LoanContractClosed` | Договор закрыт | `loan_contract_id`, `closed_at` | Финансы и отчётность, Платформа данных |
| `LoanContractDefaulted` | Договор признан проблемным | `loan_contract_id`, `days_overdue` | Финансы и отчётность, Платформа данных |

## Финансы и отчётность

| Событие | Семантика | Ключевые поля payload | Подписчики |
|---|---|---|---|
| `PeriodOpened` | Открыт отчётный период | `period_id`, `starts_at`, `ends_at` | Платформа данных |
| `PeriodClosed` | Период закрыт, показатели зафиксированы | `period_id`, `closed_at` | Платформа данных |
| `AdjustmentPosted` | Проведена корректировка | `adjustment_id`, `period_id`, `amount`, `reason` | Платформа данных |

## Персонал и инвентарь

| Событие | Семантика | Ключевые поля payload | Подписчики |
|---|---|---|---|
| `EmployeeHired` | Сотрудник принят | `employee_id`, `clinic_id`, `position`, `hired_at` | Финансы и отчётность, Платформа данных |
| `EmployeeDismissed` | Сотрудник уволен | `employee_id`, `dismissed_at` | Пациентский поток, Платформа данных |
| `ResourceAllocated` | Ресурс выделен под работу | `equipment_id`, `clinic_id`, `allocated_to`, `allocated_at` | Финансы и отчётность, Платформа данных |
| `EquipmentDecommissioned` | Оборудование списано | `equipment_id`, `decommissioned_at` | Финансы и отчётность, Платформа данных |

## Платформа данных

| Событие | Семантика | Ключевые поля payload | Подписчики |
|---|---|---|---|
| `DataProductPublished` | Витрина опубликована в каталоге | `data_product_id`, `owner`, `schema_version`, `access_level` | Каталог данных |
| `DataProductUpdated` | Витрина обновлена | `data_product_id`, `updated_at`, `records_count` | Каталог данных |
| `DataProductDeprecated` | Витрина выводится из обращения | `data_product_id`, `sunset_date`, `replacement_id` | Каталог данных, потребители витрины |
