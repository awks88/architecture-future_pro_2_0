# Event Storming

## Поток 1. Пациент, исследование, ИИ-заключение и счёт


```mermaid
flowchart LR
    doctor(["Врач"])
    patient(["Пациент"])

    subgraph flow["Пациентский поток"]
        cmd1["Команда<br/>Зарегистрировать пациента"]
        agg1["Агрегат<br/>Пациент"]
        ev1["Событие<br/>PatientRegistered"]
        cmd2["Команда<br/>Назначить исследование"]
        agg2["Агрегат<br/>Визит"]
        ev2["Событие<br/>StudyOrdered"]
        rm1["Витрина<br/>Заключение в карте пациента"]
    end

    subgraph med["Медицинские данные"]
        cmd3["Команда<br/>Провести исследование"]
        agg3["Агрегат<br/>Исследование"]
        ev3["Событие<br/>StudyCompleted"]
    end

    subgraph aid["ИИ-диагностика"]
        pol1["Политика<br/>Исследование завершено -<br/>отправить на анализ"]
        cmd4["Команда<br/>Запустить анализ"]
        agg4["Агрегат<br/>Запрос на анализ"]
        ev4["Событие<br/>AiConclusionIssued"]
        ev5["Событие<br/>AiServiceRendered"]
    end

    subgraph acc["Счета и платежи"]
        pol2["Политика<br/>Услуга оказана -<br/>выставить счёт"]
        cmd5["Команда<br/>Выставить счёт"]
        agg5["Агрегат<br/>Счёт"]
        ev6["Событие<br/>InvoiceIssued"]
        rm2["Витрина<br/>Оказанные услуги"]
    end

    patient --> cmd1
    cmd1 --> agg1 --> ev1
    doctor --> cmd2
    cmd2 --> agg2 --> ev2
    ev2 --> cmd3
    cmd3 --> agg3 --> ev3
    ev3 --> pol1 --> cmd4
    cmd4 --> agg4 --> ev4
    agg4 --> ev5
    ev4 --> rm1
    ev5 --> pol2 --> cmd5
    cmd5 --> agg5 --> ev6
    ev6 --> rm2

    classDef external fill:#a1887f,stroke:#5d4037,color:#fff
    classDef zone fill:none,stroke:#666,stroke-dasharray:5 5
    class doctor,patient external
    class flow,med,aid,acc zone
```

## Поток 2. Выдача кредита

```mermaid
flowchart LR
    client(["Клиент банка"])
    manager(["Кредитный менеджер"])

    subgraph lend["Кредитование"]
        cmd1["Команда<br/>Подать заявку на кредит"]
        agg1["Агрегат<br/>Кредитная заявка"]
        ev1["Событие<br/>LoanApplicationSubmitted"]
        rm1["Витрина<br/>Кредитная история клиента"]
        cmd2["Команда<br/>Принять решение по заявке"]
        ev2["Событие<br/>LoanApplicationApproved"]
        ev3["Событие<br/>LoanApplicationRejected"]
        pol1["Политика<br/>Заявка одобрена -<br/>оформить договор"]
        cmd3["Команда<br/>Создать кредитный договор"]
        agg2["Агрегат<br/>Кредитный договор"]
        ev4["Событие<br/>LoanContractCreated"]
    end

    subgraph acc["Счета и платежи"]
        pol2["Политика<br/>Договор создан -<br/>перечислить средства"]
        cmd4["Команда<br/>Провести выплату"]
        agg3["Агрегат<br/>Счёт"]
        ev5["Событие<br/>PaymentExecuted"]
    end

    subgraph fin["Финансы и отчётность"]
        rm2["Витрина<br/>Кредитный портфель"]
    end

    client --> cmd1
    cmd1 --> agg1 --> ev1
    rm1 --> cmd2
    manager --> cmd2
    cmd2 --> ev2
    cmd2 --> ev3
    ev2 --> pol1 --> cmd3
    cmd3 --> agg2 --> ev4
    ev4 --> pol2 --> cmd4
    cmd4 --> agg3 --> ev5
    ev4 --> rm2
    ev5 --> rm2

    classDef external fill:#a1887f,stroke:#5d4037,color:#fff
    classDef zone fill:none,stroke:#666,stroke-dasharray:5 5
    class client,manager external
    class lend,acc,fin zone
```

## Поток 3. От события к отчёту

```mermaid
flowchart LR
    analyst(["Бизнес-аналитик"])

    ev1["Событие<br/>LoanContractCreated"]
    ev2["Событие<br/>PaymentExecuted"]
    ev3["Событие<br/>VisitCompleted"]

    subgraph platform["Платформа данных"]
        pol1["Политика<br/>Событие домена -<br/>обновить витрину"]
        cmd1["Команда<br/>Обновить дата-продукт"]
        agg1["Агрегат<br/>Витрина домена"]
        ev4["Событие<br/>DataProductUpdated"]
        rm1["Витрина<br/>Каталог данных"]
        rm2["Витрина<br/>Портал самообслуживания"]
    end

    ev1 --> pol1
    ev2 --> pol1
    ev3 --> pol1
    pol1 --> cmd1
    cmd1 --> agg1 --> ev4
    ev4 --> rm1
    rm1 --> rm2
    analyst --> rm2

    classDef external fill:#a1887f,stroke:#5d4037,color:#fff
    classDef zone fill:none,stroke:#666,stroke-dasharray:5 5
    class analyst external
    class platform zone
```

## Источники и подписчики событий

| Событие | Контекст-источник | Подписчики | Что делают подписчики |
|---|---|---|---|
| `PatientRegistered` | Пациентский поток | Счета и платежи, Платформа данных | Заводят клиентский профиль, обновляют витрину пациентов |
| `VisitCompleted` | Пациентский поток | Счета и платежи, Финансы и отчётность, Платформа данных | Выставляют счёт за приём, обновляют выручку и витрину визитов |
| `StudyOrdered` | Пациентский поток | Медицинские данные | Регистрируют назначенное исследование |
| `StudyCompleted` | Медицинские данные | ИИ-диагностика, Счета и платежи | Запускают анализ, готовят начисление за исследование |
| `AiConclusionIssued` | ИИ-диагностика | Пациентский поток, Медицинские данные | Прикрепляют заключение к карте, показывают врачу |
| `AiServiceRendered` | ИИ-диагностика | Счета и платежи, Финансы и отчётность, Платформа данных | Выставляют счёт за услугу, учитывают выручку ИИ-направления |
| `AccountOpened` | Счета и платежи | Кредитование, Финансы и отчётность, Платформа данных | Открывают возможность кредитования, учитывают клиента |
| `PaymentExecuted` | Счета и платежи | Финансы и отчётность, Кредитование, Платформа данных | Отражают проводку, закрывают платёж по графику |
| `InvoiceIssued` | Счета и платежи | Финансы и отчётность, Платформа данных | Учитывают дебиторскую задолженность |
| `LoanApplicationSubmitted` | Кредитование | Платформа данных | Обновляет витрину заявок |
| `LoanApplicationApproved` | Кредитование | Счета и платежи, Платформа данных | Готовят выплату, обновляют воронку заявок |
| `LoanContractCreated` | Кредитование | Счета и платежи, Финансы и отчётность, Платформа данных | Перечисляют средства, отражают договор в отчётности |
| `LoanRepaymentReceived` | Кредитование | Финансы и отчётность, Платформа данных | Учитывают погашение, обновляют кредитный портфель |
| `ResourceAllocated` | Персонал и инвентарь | Финансы и отчётность, Платформа данных | Относят затраты на клинику, обновляют витрину загрузки |
| `DataProductUpdated` | Платформа данных | Каталог данных | Обновляет метаданные и время актуальности витрины |


