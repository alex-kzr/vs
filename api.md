# Локальный HTTP API

Примеры для PowerShell используют [демонстрационную базу](https://github.com/alex-kzr/vs/blob/main/start.md) и стандартный порт. Выполняйте их последовательно в одном окне. Запросы на создание профиля и изменение оценки сохраняют данные.

## Доступность сервера и список вакансий

```powershell
$server = 'http://127.0.0.1:48173'
$api = "$server/api/v1"
Invoke-RestMethod "$server/api/health"
$page = Invoke-RestMethod "$api/vacancies?rating=4&rating=5&limit=20"
$page.items | Select-Object id, title, rating, status
```

На новой базе список пуст. В ответе списка есть массив `items` и курсор `next_cursor`. Размер страницы по умолчанию 50, допустимый диапазон от 1 до 100. Повторение `rating` выбирает любую из перечисленных оценок. Значение `0` в фильтре означает отсутствие оценки.

```powershell
if ($page.next_cursor) {
    $cursor = [uri]::EscapeDataString($page.next_cursor)
    $next = Invoke-RestMethod "$api/vacancies?rating=4&rating=5&limit=20&cursor=$cursor"
    $next.items | Select-Object id, title
}
```

Сохраняйте исходные фильтры при переходе на следующую страницу. После изменения рейтинга начните просмотр заново, поскольку порядок записей мог измениться.

## Профиль и тестовый поиск

Для POST создайте UUID и передайте его в заголовке `Idempotency-Key`. При обрыве соединения повторите тот же запрос с прежним ключом и телом. Для отдельной операции создайте новый ключ.

```powershell
$headers = @{ 'Idempotency-Key' = [guid]::NewGuid().ToString() }
$body = '{"name":"Demo","criteria_version":1,"criteria":{}}'
$created = Invoke-RestMethod "$api/search-configurations" -Method Post -Headers $headers -ContentType 'application/json' -Body $body
$id = $created.data.id
$preview = Invoke-RestMethod "$api/search-configurations/$id/preview?adapter=fixture-v1"
$preview.candidates | Select-Object company_name, external_vacancy_id
```

Просмотр не создаёт вакансии. Для импорта выберите результат и компанию в [интерфейсе](https://github.com/alex-kzr/vs/blob/main/guide.md). Программный импорт выполняет `POST /api/v1/vacancy-source-references`. Состав запроса показан в [коде импорта](https://github.com/alex-kzr/vs-frontend/blob/main/src/preview.tsx).

## Оценка вакансии

Выполните пример после импорта в демонстрационную базу. Он меняет оценку первой вакансии в списке. Допустимы целые числа от 1 до 5. Чтобы снять оценку, передайте `{"rating":null}`.

```powershell
$items = (Invoke-RestMethod "$api/vacancies?limit=1").items
if ($items.Count -gt 0) {
    $url = "$api/vacancies/$($items[0].id)"
    $updated = Invoke-RestMethod $url -Method Patch -ContentType 'application/json' -Body '{"rating":5}'
    $updated.data | Select-Object title, rating
}
```

## Ошибки

Читайте `error.code`, `error.message` и сообщения по полям в `error.fields`. При `invalid_cursor` запросите первую страницу. При `unsupported_media_type` проверьте заголовок `Content-Type`. При ошибке валидации исправьте указанные поля. Размер тела запроса ограничен 1 МиБ.

[Обработка HTTP](https://github.com/alex-kzr/vs-backend/blob/main/src/lib.rs) · [Интеграционные тесты API](https://github.com/alex-kzr/vs-backend/blob/main/tests/api.rs) · [Клиент API](https://github.com/alex-kzr/vs-frontend/blob/main/src/api.ts)
