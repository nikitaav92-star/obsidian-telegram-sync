# Troubleshooting

Решение типичных проблем при настройке и использовании системы.

## n8n

### n8n не запускается

**Симптомы:** Контейнер не стартует или постоянно перезапускается.

**Диагностика:**
```bash
cd ~/obsidian-system
docker compose logs n8n
```

**Решения:**

1. **Порт занят:**
   ```bash
   sudo lsof -i :5678
   # Если что-то занимает порт, остановите это или измените порт в .env
   ```

2. **Не хватает памяти:**
   ```bash
   free -h
   # n8n требует минимум 512MB свободной RAM
   ```

3. **Ошибка прав доступа:**
   ```bash
   sudo chown -R 1000:1000 ~/obsidian-system/obsidian-vault
   ```

### n8n не отвечает

**Симптомы:** GUI не открывается, страница не загружается.

**Решения:**

1. **Проверьте статус:**
   ```bash
   docker compose ps
   docker compose logs -f n8n
   ```

2. **Проверьте firewall:**
   ```bash
   sudo ufw status
   sudo ufw allow 5678/tcp
   ```

3. **Перезапустите:**
   ```bash
   docker compose restart n8n
   ```

## Telegram

### Бот не отвечает на сообщения

**Симптомы:** Сообщения отправляются, но бот молчит.

**Диагностика:**
```bash
docker compose logs n8n | grep -i telegram
```

**Решения:**

1. **Workflow не активирован:**
   - Откройте n8n GUI
   - Проверьте, что workflow в статусе `Active`

2. **Неправильный токен:**
   - Проверьте credentials в n8n
   - Убедитесь, что токен не содержит лишних пробелов

3. **Webhook не зарегистрирован:**
   - Деактивируйте и снова активируйте workflow
   - Это перерегистрирует webhook

4. **Неправильный WEBHOOK_URL:**
   ```bash
   cat ~/obsidian-system/.env | grep WEBHOOK_URL
   # Должен быть http://YOUR_REAL_IP:5678/
   ```

### Ошибка "Conflict: terminated by other getUpdates request"

**Причина:** Два webhook пытаются получать обновления.

**Решение:**
```bash
# Удалите webhook вручную
curl -X POST "https://api.telegram.org/bot<YOUR_TOKEN>/deleteWebhook"

# Затем снова активируйте workflow в n8n
```

## OpenAI

### Голосовые не транскрибируются

**Симптомы:** Бот получает голосовое, но не создаёт заметку.

**Диагностика:**
```bash
docker compose logs n8n | grep -i openai
docker compose logs n8n | grep -i whisper
```

**Решения:**

1. **Проверьте API ключ:**
   - Откройте https://platform.openai.com/api-keys
   - Убедитесь, что ключ активен

2. **Проверьте баланс:**
   - Откройте https://platform.openai.com/usage
   - Убедитесь, что есть средства на счёте

3. **Проверьте credentials в n8n:**
   - Откройте workflow
   - Кликните на OpenAI узел
   - Проверьте, что credentials настроены

### Ошибка Rate Limit

**Симптомы:** `Error: 429 Too Many Requests`

**Решения:**
1. Подождите минуту и попробуйте снова
2. Проверьте лимиты на https://platform.openai.com/account/rate-limits
3. Для gpt-4o-mini лимиты обычно достаточные

## Syncthing

### Устройства не видят друг друга

**Симптомы:** Статус `Disconnected`

**Решения:**

1. **Проверьте порты на VPS:**
   ```bash
   sudo ufw status
   sudo ufw allow 22000/tcp
   sudo ufw allow 22000/udp
   sudo ufw allow 21027/udp
   ```

2. **Проверьте Device ID:**
   - ID должны точно совпадать
   - Скопируйте ID заново через `Actions` → `Show ID`

3. **Перезапустите Syncthing:**
   ```bash
   # На VPS
   docker compose restart syncthing

   # На Mac
   brew services restart syncthing
   ```

### Папка не синхронизируется

**Симптомы:** Статус `Out of Sync` или `Unknown`

**Решения:**

1. **Проверьте Folder ID:**
   - ID должен быть одинаковым на обоих устройствах
   - Обычно `obsidian-vault`

2. **Проверьте пути:**
   - На VPS: `/var/syncthing/obsidian-vault`
   - На Mac: `~/Obsidian/vault`

3. **Проверьте права:**
   ```bash
   # На VPS
   ls -la ~/obsidian-system/obsidian-vault/
   ```

4. **Ресканируйте папку:**
   - В GUI нажмите на папку
   - Выберите `Rescan`

### Конфликты файлов

**Симптомы:** Появляются файлы с `.sync-conflict` в имени.

**Решение:**
1. Откройте оба файла
2. Объедините изменения вручную
3. Удалите файл с `.sync-conflict`

## Файлы и права

### Заметки не создаются

**Симптомы:** Workflow выполняется, но файл не появляется.

**Диагностика:**
```bash
docker compose logs n8n | grep -i "write\|file\|error"
```

**Решения:**

1. **Проверьте путь в workflow:**
   - Откройте узел `Write to Obsidian`
   - Путь должен быть `/obsidian-vault/00_Inbox/...`

2. **Проверьте права:**
   ```bash
   docker exec n8n ls -la /obsidian-vault/
   docker exec n8n touch /obsidian-vault/00_Inbox/test.md
   ```

3. **Исправьте права:**
   ```bash
   sudo chown -R 1000:1000 ~/obsidian-system/obsidian-vault
   sudo chmod -R 755 ~/obsidian-system/obsidian-vault
   ```

### Кириллица в именах файлов

**Симптомы:** Файлы создаются с `?` вместо кириллицы.

**Решение:**
Убедитесь, что в `.env` установлена локаль:
```bash
TZ=Europe/Moscow
```

## Docker

### Контейнеры не запускаются после перезагрузки

**Симптомы:** После ребута VPS сервисы не работают.

**Решение:**
Контейнеры настроены с `restart: unless-stopped` и должны запускаться автоматически.

Если не работает:
```bash
cd ~/obsidian-system
docker compose up -d
```

### Очистка Docker

Если нужно освободить место:
```bash
# Удалить неиспользуемые образы
docker image prune -a

# Удалить неиспользуемые volumes (осторожно!)
docker volume prune

# Полная очистка (осторожно!)
docker system prune -a
```

## Логирование

### Включить подробные логи n8n

Добавьте в `.env`:
```bash
N8N_LOG_LEVEL=debug
```

Перезапустите:
```bash
docker compose down && docker compose up -d
```

### Просмотр логов в реальном времени

```bash
# Все сервисы
docker compose logs -f

# Только n8n
docker compose logs -f n8n

# Только syncthing
docker compose logs -f syncthing

# Последние 100 строк
docker compose logs --tail 100 n8n
```

## Сброс и переустановка

### Полный сброс n8n (удаление всех данных)

```bash
cd ~/obsidian-system
docker compose down -v
docker compose up -d
```

**Внимание:** Это удалит все workflows и credentials!

### Переустановка с нуля

```bash
cd ~
rm -rf obsidian-system
cd obsidian-telegram-sync
bash scripts/setup-vps.sh
```

## Получение помощи

Если проблема не решается:

1. Соберите логи:
   ```bash
   docker compose logs > logs.txt
   ```

2. Проверьте версии:
   ```bash
   docker --version
   docker compose version
   ```

3. Создайте issue в репозитории с описанием проблемы и логами.
