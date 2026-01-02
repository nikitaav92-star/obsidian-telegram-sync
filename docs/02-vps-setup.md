# Настройка VPS

Пошаговая инструкция по настройке сервера для Obsidian Telegram Sync.

## Требования

- Ubuntu 20.04+ (или другой Linux дистрибутив)
- Минимум 1 GB RAM
- Открытые порты: 5678, 8384, 22000, 21027

## Шаг 1: Подключение к VPS

```bash
ssh root@YOUR_VPS_IP
```

Или если используете обычного пользователя:
```bash
ssh user@YOUR_VPS_IP
```

## Шаг 2: Откройте порты в firewall

### UFW (Ubuntu)
```bash
sudo ufw allow 5678/tcp    # n8n
sudo ufw allow 8384/tcp    # Syncthing GUI
sudo ufw allow 22000/tcp   # Syncthing transfers
sudo ufw allow 22000/udp   # Syncthing QUIC
sudo ufw allow 21027/udp   # Syncthing discovery
sudo ufw reload
```

### Timeweb Cloud
Если вы на Timeweb, также откройте порты в панели управления:
1. Зайдите в панель timeweb.cloud
2. Выберите ваш сервер
3. Перейдите в "Сеть" → "Firewall"
4. Добавьте правила для портов выше

## Шаг 3: Клонирование репозитория

```bash
# Установите git если нужно
sudo apt update && sudo apt install -y git

# Склонируйте репозиторий
git clone https://github.com/YOUR_USERNAME/obsidian-telegram-sync.git
cd obsidian-telegram-sync
```

## Шаг 4: Запуск установки

```bash
bash scripts/setup-vps.sh
```

Скрипт выполнит:
1. Проверку ОС
2. Установку Docker и Docker Compose
3. Создание рабочих директорий
4. Запрос токенов (Telegram, OpenAI)
5. Генерацию безопасных паролей
6. Запуск контейнеров

### Что вводить:

**Telegram Bot Token:**
```
123456789:ABCdefGHIjklMNOpqrsTUVwxyz
```

**OpenAI API Key:**
```
sk-proj-xxxxxxxxxxxxx
```

**n8n Password:**
Оставьте пустым для автогенерации или введите свой.

## Шаг 5: Проверка статуса

```bash
cd ~/obsidian-system
docker compose ps
```

Должно показать:
```
NAME        STATUS
n8n         running (healthy)
syncthing   running
```

## Шаг 6: Импорт workflow в n8n

1. Откройте браузер: `http://YOUR_VPS_IP:5678`

2. Войдите:
   - Username: `admin`
   - Password: из файла `~/obsidian-system/.credentials`

3. Создайте новый Workflow:
   - Нажмите `+ Create Workflow`

4. Импортируйте JSON:
   - Нажмите `...` (три точки) в правом верхнем углу
   - Выберите `Import from File`
   - Загрузите: `~/obsidian-system/n8n-workflows/telegram_to_obsidian.json`

5. Настройте Telegram credentials:
   - Кликните на узел `Telegram Trigger`
   - В Credentials нажмите `Create New`
   - Вставьте ваш Bot Token
   - Сохраните

6. Настройте OpenAI credentials:
   - Кликните на узел `Classify Message (GPT)`
   - В Credentials нажмите `Create New`
   - Вставьте ваш API Key
   - Сохраните

7. Активируйте workflow:
   - Переключите `Inactive` → `Active` в правом верхнем углу

## Шаг 7: Получите Syncthing Device ID

1. Откройте: `http://YOUR_VPS_IP:8384`

2. При первом входе может потребоваться настройка:
   - Рекомендуется установить пароль для GUI

3. Получите Device ID:
   - Нажмите `Actions` → `Show ID`
   - Скопируйте длинную строку вида:
     ```
     XXXXXXX-XXXXXXX-XXXXXXX-XXXXXXX-XXXXXXX-XXXXXXX-XXXXXXX-XXXXXXX
     ```

Этот ID понадобится для настройки Mac.

## Проверка работы

1. Отправьте сообщение боту в Telegram
2. Проверьте логи n8n:
   ```bash
   docker compose logs -f n8n
   ```
3. Проверьте создание файла:
   ```bash
   ls -la ~/obsidian-system/obsidian-vault/00_Inbox/
   ```

## Полезные команды

```bash
# Перейти в рабочую директорию
cd ~/obsidian-system

# Статус
docker compose ps

# Логи
docker compose logs -f

# Перезапуск
docker compose restart

# Остановка
docker compose down

# Обновление образов
docker compose pull && docker compose up -d

# Просмотр credentials
cat ~/.credentials
```

## Следующий шаг

Переходите к [03-mac-setup.md](03-mac-setup.md) для настройки Mac.
