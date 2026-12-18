# Запуск из исходников

Для запуска без установки Rust и Node.js на компьютер воспользуйтесь [инструкцией для Docker Desktop](docker.md).

Инструкция для Windows и PowerShell. Понадобятся Git, Rust 1.96 или новее с инструментами сборки MSVC, Node.js 24.14 или новее и npm. Для первого запуска выберите пустую рабочую папку. База примера будет храниться отдельно от обоих клонов.

## 1. Соберите интерфейс

```powershell
git clone https://github.com/alex-kzr/vs-frontend.git
git clone https://github.com/alex-kzr/vs-backend.git
Set-Location vs-frontend
npm ci
npm run build
Set-Location ../vs-backend
```

Проверьте, что сборка завершилась успешно. Серверу нужен файл `index.html` в каталоге `dist`.

## 2. Создайте демонстрационную базу

Выполните команды из каталога `vs-backend`. Для примера используется отдельный файл. Если он уже существует, перейдите к повторному запуску или выберите новое имя.

```powershell
$env:VACANCY_ASSETS = (Resolve-Path ../vs-frontend/dist).Path
$env:VACANCY_DB = Join-Path $HOME 'vacancy-demo.sqlite3'
if (Test-Path -LiteralPath $env:VACANCY_DB) { throw 'Demo database already exists' }
cargo run --locked -- --create-database
```

После запуска откройте в браузере `http://127.0.0.1:48173`. Для проверки в другом окне PowerShell выполните команду ниже. Ожидаемый статус — `ok`.

```powershell
Invoke-RestMethod 'http://127.0.0.1:48173/api/health'
```

Перейдите к [первому поиску](https://github.com/alex-kzr/vs/blob/main/guide.md). Чтобы остановить сервер, нажмите Ctrl+C в окне с Cargo.

## 3. Откройте базу повторно

В новом окне PowerShell снова задайте пути из каталога `vs-backend`. При обычном запуске сервер требует существующий файл. Перед обновлением кода сделайте резервную копию, поскольку при старте сервер применяет миграции.

```powershell
$env:VACANCY_ASSETS = (Resolve-Path ../vs-frontend/dist).Path
$env:VACANCY_DB = Join-Path $HOME 'vacancy-demo.sqlite3'
cargo run --locked
```

## Если приложение не открывается

| Симптом | Что проверить |
| --- | --- |
| Порт занят | Проверьте, не запущен ли уже сервер. Для отдельного тестового запуска задайте свободный порт через `VACANCY_PORT` и используйте его в адресе. |
| API отвечает, страница не открывается | Проверьте путь `VACANCY_ASSETS` и наличие собранного `index.html`. |
| Сервер не находит базу | Проверьте `Test-Path -LiteralPath $env:VACANCY_DB` в том же окне. Для восстановления доступа к своим данным найдите исходный файл. |
| Интерфейс показывает старую версию | Повторите сборку фронтенда и обновите вкладку после сохранения черновиков. |

[Параметры запуска сервера](https://github.com/alex-kzr/vs-backend/blob/main/src/main.rs) · [Настройки Vite](https://github.com/alex-kzr/vs-frontend/blob/main/vite.config.ts)
