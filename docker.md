# Запуск в Docker Desktop

Понадобятся Git, PowerShell 7 и Docker Desktop с Linux-контейнерами и Docker Compose v2.20.2 или новее. Rust и Node.js устанавливаются внутри образов.

Этот пример создаёт **новую пустую базу** в отдельном томе `vs-demo-data`. Если вы уже работаете с вакансиями в другой установке, данные оттуда автоматически не переносятся. Для существующего проекта Compose выполняйте команды повторного запуска из его каталога.

## Подготовка

Откройте PowerShell в пустой папке. Сохраните имена трёх соседних каталогов, поскольку [compose.yaml](compose.yaml) использует относительные пути.

```powershell
git clone https://github.com/alex-kzr/vs.git
git clone https://github.com/alex-kzr/vs-backend.git
git clone https://github.com/alex-kzr/vs-frontend.git
Set-Location vs
docker compose build
```

## Первый запуск

Убедитесь, что порт 48173 свободен. Если приложение уже открывается на [localhost:48173](http://localhost:48173/), проверьте, какая установка запущена.

Следующие команды создадут том и запустят сервер с разрешением создать базу. Дождитесь состояния `Healthy` у обоих контейнеров.

```powershell
docker volume create vs-demo-data
docker compose -f compose.yaml -f docker/first-run.yaml up -d --wait
```

Теперь пересоздайте контейнеры в обычном режиме. Команда `down` сохранит внешний том. В обычном режиме сервер открывает существующую базу и остановится, если файл пропадёт.

```powershell
docker compose down
docker compose up -d --wait
Invoke-RestMethod 'http://localhost:48173/api/health'
```

Если поле `status` равно `ok`, откройте [приложение](http://localhost:48173/) и попробуйте [первый поиск](guide.md). В Docker Desktop группа **vs-demo** объединяет интерфейс **web** и сервер **api**. Только веб-сервер доступен через локальный порт компьютера.

## Повторный запуск и остановка

Выполняйте команды из папки `vs` с файлом `compose.yaml`. Файл `first-run.yaml` больше не нужен.

| Действие | Команда |
| --- | --- |
| Запустить | `docker compose up -d --wait` |
| Проверить состояние | `docker compose ps` |
| Посмотреть последние ошибки | `docker compose logs --tail 50` |
| Остановить | `docker compose stop` |
| Пересобрать после обновления исходников | `docker compose up -d --build --wait` |

## Резервная копия

Перед обновлением сделайте снимок работающей базы. Команды сохранят его в домашней папке под уникальным именем. Сервер использует SQLite Backup API.

```powershell
$name = "vacancy-$([guid]::NewGuid()).sqlite3"
$file = Join-Path $HOME $name
docker compose exec -T api server maintenance backup --database /data/vacancy.sqlite3 --output "/tmp/$name"
if ($LASTEXITCODE) { throw 'Не удалось создать снимок' }
docker compose cp "api:/tmp/$name" $file
if ($LASTEXITCODE) { throw 'Не удалось скопировать снимок' }
docker compose exec -T api rm -- "/tmp/$name"
Write-Host $file
```

Храните снимок в приватной папке. Удаление тома `vs-demo-data` через Docker Desktop уничтожит рабочую базу. Если сервер сообщает об отсутствии файла, проверьте выбранный проект и том перед созданием новой базы.
