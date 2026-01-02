# Настройка Mac

Пошаговая инструкция по настройке Syncthing на Mac для синхронизации с VPS.

## Требования

- macOS 10.15 (Catalina) или новее
- Device ID с VPS (из предыдущего шага)

## Шаг 1: Запуск скрипта установки

```bash
# Если репозиторий уже клонирован
cd obsidian-telegram-sync
bash scripts/setup-mac.sh

# Или скачайте и запустите скрипт напрямую
curl -sL https://raw.githubusercontent.com/YOUR_USERNAME/obsidian-telegram-sync/main/scripts/setup-mac.sh | bash
```

Скрипт:
1. Установит Homebrew (если нужно)
2. Установит Syncthing
3. Создаст папку `~/Obsidian/vault`
4. Запустит Syncthing как сервис

## Шаг 2: Добавление VPS устройства

1. Откройте Syncthing GUI: http://127.0.0.1:8384

2. Нажмите `Add Remote Device`

3. Введите данные:
   - **Device ID**: вставьте ID с VPS (длинная строка из шага 7 настройки VPS)
   - **Device Name**: `VPS` или `Obsidian Server`

4. Нажмите `Save`

## Шаг 3: Добавление папки синхронизации

1. В Syncthing GUI нажмите `Add Folder`

2. Заполните:
   - **Folder Label**: `obsidian-vault`
   - **Folder ID**: `obsidian-vault` (важно использовать именно это значение)
   - **Folder Path**: `~/Obsidian/vault` или путь, который вы выбрали при установке

3. Перейдите на вкладку `Sharing`

4. Отметьте галочкой ваше VPS устройство

5. Нажмите `Save`

## Шаг 4: Принятие на VPS

1. Откройте Syncthing на VPS: `http://YOUR_VPS_IP:8384`

2. Вы увидите уведомление о новом устройстве:
   - Нажмите `Add Device`
   - Проверьте Device ID
   - Нажмите `Save`

3. Появится уведомление о новой папке:
   - Нажмите `Add`
   - **Folder Path**: `/var/syncthing/obsidian-vault`
   - Нажмите `Save`

## Шаг 5: Ожидание синхронизации

После добавления устройства и папки:

1. Статус устройства изменится на `Connected`
2. Папка начнёт синхронизироваться
3. Первая синхронизация может занять несколько минут

Проверьте статус:
- На Mac: папка должна показывать `Up to Date`
- На VPS: папка должна показывать `Up to Date`

## Шаг 6: Установка Obsidian

1. Скачайте Obsidian: https://obsidian.md/download

2. Установите приложение

3. Запустите Obsidian

4. Выберите `Open folder as vault`

5. Выберите путь: `~/Obsidian/vault`

## Шаг 7: Проверка

1. Отправьте сообщение боту в Telegram

2. Подождите несколько секунд

3. В Obsidian откройте папку `00_Inbox`

4. Должна появиться новая заметка с вашим сообщением

## Управление Syncthing

```bash
# Статус сервиса
brew services list

# Перезапуск
brew services restart syncthing

# Остановка
brew services stop syncthing

# Запуск
brew services start syncthing

# Открыть GUI
open http://127.0.0.1:8384
```

## Автозапуск

Syncthing автоматически запускается при входе в систему, если установлен через `brew services start`.

Чтобы отключить автозапуск:
```bash
brew services stop syncthing
```

## Настройки Syncthing

### Игнорирование файлов

Создайте файл `.stignore` в папке vault для исключения файлов из синхронизации:

```
// .stignore
.DS_Store
.obsidian/workspace.json
.obsidian/workspace-mobile.json
*.tmp
```

### Версионирование

В настройках папки можно включить File Versioning для сохранения истории изменений.

## Следующий шаг

При возникновении проблем обратитесь к [04-troubleshooting.md](04-troubleshooting.md).
