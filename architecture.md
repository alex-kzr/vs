# Архитектура и разработка

Браузер обращается к локальному серверу по HTTP. В собранном приложении один процесс Rust обслуживает статические файлы React и API. В режиме разработки Vite перенаправляет запросы `/api` на сервер. Доступ к SQLite выполняет сервер.

## Как вакансия попадает в список

1. [Профиль поиска](https://github.com/alex-kzr/vs-frontend/blob/main/src/forms.tsx) хранит критерии. Один профиль можно использовать для нескольких просмотров.
2. [Тестовый адаптер](https://github.com/alex-kzr/vs-backend/blob/main/src/adapters.rs) отбирает примеры локально. [Адаптер HH](https://github.com/alex-kzr/vs-backend/blob/main/src/hh.rs) запрашивает страницу результатов по команде пользователя. Сервер завершает чтение профиля до сетевого запроса.
3. [Импорт](https://github.com/alex-kzr/vs-backend/blob/main/src/ingestion.rs) связывает вакансию с выбранной компанией и идентификатором объявления в источнике. Отдельная запись обнаружения сохраняет контекст конкретного поиска. Совпадения названий компаний недостаточно для автоматического объединения.
4. [Слой чтения](https://github.com/alex-kzr/vs-backend/blob/main/src/storage.rs) применяет фильтры и сортировку. Курсор фиксирует верхнюю границу вставок при первом запросе. Новые вакансии появятся после обновления списка. Изменения уже существующих записей могут повлиять на порядок и состав следующих страниц.
5. [Карточка вакансии](https://github.com/alex-kzr/vs-frontend/blob/main/src/screens.tsx) сохраняет статус, рейтинг и заметки. История обнаружений позволяет сверить текущую карточку с данными источника.

## Резюме и задания

[Модуль резюме](https://github.com/alex-kzr/vs-backend/blob/main/src/cvs.rs) хранит версии отдельно от состояния удаления. [Сопоставление](https://github.com/alex-kzr/vs-backend/blob/main/src/matching.rs) фиксирует входные данные для задания. Внешний исполнитель возвращает результат и подтверждающие фрагменты. [Модуль рекомендаций](https://github.com/alex-kzr/vs-backend/blob/main/src/cv_reviews.rs) связывает предложение с версией резюме и сохраняет решение пользователя.

## Разработка

Сначала выполните [запуск из исходников](https://github.com/alex-kzr/vs/blob/main/start.md). Оставьте сервер на стандартном порту. Для работы с интерфейсом в отдельном терминале из каталога фронтенда выполните `npm run dev` и откройте `http://127.0.0.1:45173`. Изменения интерфейса будут видны без повторной сборки статических файлов.

| Каталог | Проверки |
| --- | --- |
| [vs-frontend](https://github.com/alex-kzr/vs-frontend) | `npm run typecheck`, `npm run lint`, `npm test`, `npm run build` |
| [vs-backend](https://github.com/alex-kzr/vs-backend) | `cargo fmt --check`, `cargo test --locked`, `cargo clippy --all-targets --all-features --locked -- -D warnings` |

## Резервная копия

Из каталога сервера в окне с заданной переменной `VACANCY_DB` укажите новое имя файла. Команда использует SQLite Backup API. Существующий файл назначения перезаписывать нельзя.

```powershell
$copy = Join-Path $HOME 'vacancy-demo-backup.sqlite3'
cargo run --locked -- maintenance backup --database "$env:VACANCY_DB" --output "$copy"
```

Копия содержит те же сведения, что и оригинал. Ограничьте доступ к обоим файлам. Подробности реализации доступны в [модуле обслуживания базы](https://github.com/alex-kzr/vs-backend/blob/main/src/maintenance.rs).
