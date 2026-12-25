# Codex Auto на новом компьютере с Windows

Этот файл можно передать Codex на новом ПК без истории предыдущих чатов. Понадобятся обычный вход в ChatGPT и доступ к моделям Luna, Sol и Astra. Отдельный ключ API, Ollama и установка пакетов npm для этой сборки не нужны.

## 1. Скопируйте этот запрос в Codex

> Перейди по ссылке https://github.com/psyrut1983/codex-auto-windows и установи мне роутер Codex Auto.

**Для агента.** Прочитай [AGENTS.md](AGENTS.md). Если на ПК ещё нет папки `%LOCALAPPDATA%\CodexAuto` и ярлыка `Codex Auto.lnk`, выполни разделы 2 и 3 прямо из работающего Codex. При наличии предыдущей версии сначала сравни файлы по разделу 6 и проверь ярлык. Если требуется обновление, установщик попросит выйти из приложения до замены файлов. Не закрывай активный чат принудительно.

**После установки** сохраните работу, выберите «Выход» в меню значка ChatGPT/Codex возле часов, затем откройте ярлык **Codex Auto**. Отправьте в локальном чате `Переведи «Доброе утро» на английский.` Для проверки скопируйте в Codex следующий запрос.

> Проверь установленный Codex Auto. Прочитай последние строки %LOCALAPPDATA%\CodexAuto\routes.log, найди свежую запись для перевода и проверь gpt-6-luna medium luna-first с отметкой triage=v4. Учти, что текущий запрос тоже добавляет записи. Если есть передача, сопоставь chat и router. Если одновременно работало несколько чатов, укажи, какие записи удалось сопоставить уверенно.

## 2. Подготовка для Codex или ручной установки

Используйте обычную учётную запись Windows, под которой будет работать приложение. Команды ниже рассчитаны на **64-разрядный Windows PowerShell** (`powershell.exe`). В PowerShell 7 модуль Appx на некоторых ПК не загружается.

1. Установите настольное приложение из Microsoft Store, пакет `OpenAI.Codex`. Откройте его один раз, войдите через ChatGPT и дождитесь полной загрузки. В списке моделей проверьте доступность GPT-6 Luna, GPT-6.2 Sol и GPT-6.3 Astra.
2. Установите [Node.js для Windows x64](https://nodejs.org/en/download) в стандартную папку. Проверенная конфигурация проекта — Node.js 26 и Codex CLI 0.179.0. Совместимость с более новыми сборками проверяйте на месте.
3. Проверьте компоненты. Эти команды можно выполнить ещё до выхода из настольного приложения.

```powershell
Get-AppxPackage OpenAI.Codex | Select-Object Name,Version,InstallLocation
& 'C:\Program Files\nodejs\node.exe' --version
Test-Path "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
Test-Path "$env:LOCALAPPDATA\Microsoft\WindowsApps\chatgpt-desktop.exe"
Get-ChildItem "$env:LOCALAPPDATA\OpenAI\Codex\bin\*\codex.exe" -File |
    Select-Object FullName,Length
```

Ожидаются пакет, версия Node.js, два значения `True` и хотя бы один локальный `codex.exe`. Встроенный компилятор C# из .NET Framework 4.x собирает модуль запуска. Псевдоним `chatgpt-desktop.exe` нужен для открытия приложения. Если компонент отсутствует, см. раздел 5.

### Получить исходники

Выберите один вариант. С Git выполните команды ниже. Они используют новую папку в профиле пользователя. При повторной установке сначала проверьте существующую копию.

```powershell
$repo = Join-Path $env:USERPROFILE 'codex-auto-windows'
git clone --branch main --single-branch https://github.com/psyrut1983/codex-auto-windows.git "$repo"
if ($LASTEXITCODE -ne 0) { throw 'Clone failed. Check the destination folder.' }
Set-Location -LiteralPath $repo
git rev-parse --short HEAD
```

Без Git скачайте [ZIP ветки main](https://github.com/psyrut1983/codex-auto-windows/archive/refs/heads/main.zip) и распакуйте в новую папку. Для автоматической загрузки через PowerShell используйте следующий вариант.

```powershell
$stage = Join-Path $env:TEMP ('codex-auto-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $stage -ErrorAction Stop | Out-Null
Invoke-WebRequest -UseBasicParsing -Uri 'https://github.com/psyrut1983/codex-auto-windows/archive/refs/heads/main.zip' -OutFile "$stage\main.zip" -ErrorAction Stop
Expand-Archive -LiteralPath "$stage\main.zip" -DestinationPath $stage -ErrorAction Stop
Set-Location -LiteralPath "$stage\codex-auto-windows-main" -ErrorAction Stop
```

В обоих вариантах откройте папку с `install.ps1` и `Auto.cmd`. Проверьте содержимое файлов перед запуском.

```powershell
Get-Content .\install.ps1, .\Auto.cmd, .\src\desktop.js, .\src\start-desktop.ps1 -Encoding UTF8
& 'C:\Program Files\nodejs\node.exe' .\src\desktop.js --check
if ($LASTEXITCODE -ne 0) { throw 'Codex Auto preflight failed' }
```

`--check` проверяет доступность подходящего CLI и печатает параметры без запуска приложения. Убедитесь, что `compiler` равен `true` и `router` равен `luna`. Поле `running` показывает, открыт ли ChatGPT. До установки `project` может указывать на папку исходников.

### Установить роутер

Выполните из папки исходников. При первой установке настольный Codex может оставаться открытым.

```powershell
powershell.exe -NoProfile -File .\install.ps1
if ($LASTEXITCODE -ne 0) { throw 'Codex Auto installation failed' }
```

**Только при обновлении из работающего приложения.** Если для замены файлов нужно закрыть текущее окно Codex, выполните следующую строку из папки исходников. Передайте пользователю готовую команду с абсолютным путём для отдельного окна PowerShell. Пользователь сможет выполнить её после выхода из приложения через трей.

```powershell
'powershell.exe -NoProfile -File "{0}"' -f (Resolve-Path .\install.ps1).Path
```

Установщик создаёт рабочую папку `%USERPROFILE%\Documents\Codex`, копирует файлы в `%LOCALAPPDATA%\CodexAuto`, компилирует `.router-memory\desktop\jev-desktop-shim.exe` и создаёт ярлык **Codex Auto** на рабочем столе текущего пользователя. Исходники и тесты остаются в папке клона. Установщик не редактирует глобальный `config.toml`.

## 3. Проверка на новом ПК

Из любого окна PowerShell проверьте результат установки.

```powershell
$auto = Join-Path $env:LOCALAPPDATA 'CodexAuto'
$desktop = [Environment]::GetFolderPath('Desktop')
$link = Join-Path $desktop 'Codex Auto.lnk'
if (!(Test-Path -LiteralPath $link)) { throw 'Shortcut missing' }
$shortcut = (New-Object -ComObject WScript.Shell).CreateShortcut($link)
$shortcut | Select-Object TargetPath,WorkingDirectory,IconLocation
if ($shortcut.TargetPath -ne "$auto\Auto.cmd") { throw 'Unexpected target' }
if (!(Test-Path -LiteralPath "$auto\codex-auto.ico")) { throw 'Icon missing' }
Test-Path "$auto\.router-memory\desktop\jev-desktop-shim.exe"
& "$auto\Auto.cmd" --check
```

Цель ярлыка — `Auto.cmd` в папке установки. Проверка модуля должна вывести `True`. Значение `"launch":false` ожидаемо для `--check`. Чтобы подтвердить работу, откройте **Codex Auto** и отправьте короткий запрос в локальном чате. Посмотрите журнал после ответа.

```powershell
Get-Content "$env:LOCALAPPDATA\CodexAuto\routes.log" -Tail 12
```

| Что отправить | Что искать в новых строках |
|---|---|
| Переведи «Доброе утро» на английский. | Одна запись `gpt-6-luna medium luna-first` с `triage=v4` и перевод в чате |
| Напиши функцию Python unique_27 для удаления повторов с сохранением порядка и обработкой невалидного ввода. Приведи короткий тест. | Luna, затем `gpt-6.2-sol medium luna-handoff` и код в чате |
| Как называлась функция в предыдущем ответе? Ответь только именем. | В том же чате ожидается одна запись Luna и ответ `unique_27` |
| Спроектируй распределённое бронирование без двойной брони при отказе региона. | Luna, затем `gpt-6.3-astra high luna-handoff` |
| `Sol: ответь только числом 42` | Сразу `gpt-6.2-sol medium rules` |

В журнале время указано в UTC. Для двух ходов одной передачи должны совпадать `chat=` (сокращённый хеш идентификатора чата) и `router=` (номер процесса). После перезапуска номер процесса может измениться. Запись означает выбор маршрута до отправки. Проверьте также, что в чате появился результат. Luna может оценить задачу иначе. Подробности и тесты приведены в [памятке для ИИ](AGENTS.md).

Для автоматической проверки установленной версии используйте раздел «Полная проверка» в [AGENTS.md](AGENTS.md). Проверка расходует лимит подписки. Семь запросов, включая проверку контекста и три ручных префикса, должны дать девять последовательных ходов в одном временном чате. Её журнал `luna-test.log` находится в папке исходников. Запуск через ярлык проверяется отдельно по `routes.log`.

## 4. Повседневная работа

- В режиме v4 роутер добавляет [инструкцию выбора](src/luna-dispatch.js) отдельно при открытии или возобновлении чата. На первом ходе к сообщению добавляется короткий служебный маркер. Вручную вставлять промт или маркер не нужно. Luna получает указание не вызывать инструменты. Технической блокировки всех инструментов на один ход в этой сборке нет.
- Для автоматического выбора пишите как обычно. Ручной выбор на один запрос доступен через `Луна:` или `Luna:` (Low), `Сол:` или `Sol:` (Medium), `Астра:` или `Astra:` (High).
- Один запрос с длинным чек-листом проходит оценку при старте. Отдельные вызовы инструментов внутри него повторной оценки не требуют. Передача добавляет один ход в тот же чат. Исходная задача берётся из истории, поэтому доступность ранних деталей зависит от контекста Codex.
- Выбор Luna и работа следующей модели расходуют лимит ChatGPT. Дополнительный сервис классификации не используется.
- Чтобы вернуться к штатному запуску, полностью выйдите через трей и откройте обычное приложение. Повторный запуск Auto при открытом обычном окне может просто активировать это окно.

## 5. Если что-то пошло не так

| Симптом | Действие |
|---|---|
| `Exit ChatGPT from the system tray` | Уже есть каталог установки или ярлык. Сохраните работу, выйдите через трей и проверьте `Get-Process ChatGPT,chatgpt-desktop -ErrorAction SilentlyContinue`. После выхода повторите установку. |
| Windows запрещает запуск скрипта | Проверьте `Get-ExecutionPolicy -List`. Для скачанного архива проверьте источник и файлы. Следуйте правилам компьютера для запуска проверенных локальных скриптов. |
| Node работает в терминале, но ярлык не запускается | Установщик и `Auto.cmd` ищут `%ProgramFiles%\nodejs\node.exe`. Проверьте стандартный путь к 64-разрядному Node.js. |
| `csc.exe` отсутствует | Проверьте 64-разрядный .NET Framework 4.x и восстановите его компоненты. Одного установленного `dotnet` может быть недостаточно. |
| `spawn EPERM` или отсутствует псевдоним | Проверьте пакет Store и включите `chatgpt-desktop.exe` в параметрах Windows для псевдонимов выполнения приложений. Прямой запуск из защищённой папки WindowsApps может завершиться отказом. |
| После обновления нет подходящего `codex.exe` | Откройте обычное приложение один раз, дождитесь загрузки и выйдите. Повторите `--check`. Версия CLI подбирается по размеру и времени файла в установленном пакете. |
| У свежего `luna-first` нет `triage=v4` | Убедитесь, что обновлена установленная папка. Полностью выйдите из приложения, откройте ярлык Auto, отправьте запрос без префикса. Старые строки, ручной выбор и `luna-handoff` не содержат отметку v4. |
| `triage=config-unavailable` | Роутеру не удалось подготовить отдельную инструкцию. Для этого чата работают локальные правила и ручные префиксы. Проверьте конфигурацию проекта и совместимость CLI, затем заново откройте чат. |
| Нет свежих строк в `routes.log` | Убедитесь, что открыт локальный чат, приложение было полностью закрыто перед запуском Auto и вы отправили новое сообщение. Проверьте путь ярлыка, режим `luna` и доступность моделей. |
| Появляется второе окно или сообщение о другом чате | Завершите работу и выйдите из обоих экземпляров через трей. Запустите только Auto. Сравните идентификаторы в журнале. Дочерние процессы интерфейса сами по себе не доказывают открытие другого чата. |
| Виден только текст передачи | Проверьте доступность целевой модели, лимит и следующую запись `luna-handoff`. Перед повтором проверьте результат предыдущего действия, особенно если оно изменяло файлы. |

## 6. Обновление и откат

Сохраните копию текущей папки установки и ярлыка, если хотите иметь возможность отката. В чистом клоне обновите исходники через `git pull --ff-only` или скачайте новый ZIP. После выхода из приложения запустите `install.ps1` ещё раз. При проблемах вернитесь к обычному запуску или переустановите ранее работавшую версию из сохранённых исходников.

Для проверки версии из папки исходников сверьте рабочие файлы с установленными. Текущий процесс подхватит изменённые модули после полного выхода и запуска через ярлык.

```powershell
$auto = Join-Path $env:LOCALAPPDATA 'CodexAuto'
$files = @(Get-ChildItem .\src -File | Where-Object { $_.Extension -in '.js','.cs','.ps1' -and $_.Name -notlike '*.test.js' } | ForEach-Object { 'src\' + $_.Name })
foreach ($name in ($files + @('Auto.cmd','package.json','codex-auto.ico'))) {
    $source = Get-FileHash -LiteralPath ".\$name" -ErrorAction Stop
    $installed = Get-FileHash -LiteralPath "$auto\$name" -ErrorAction Stop
    if ($source.Hash -ne $installed.Hash) { throw "Different module: $name" }
}
'Router files match'
```

Для удаления после выхода из приложения уберите ярлык **Codex Auto** и папку `%LOCALAPPDATA%\CodexAuto` вместе с журналом, если он больше не нужен. Сохраните папки проектов, профиль приложения и `%USERPROFILE%\.codex`.
