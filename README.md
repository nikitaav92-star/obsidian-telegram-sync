# Obsidian Telegram Sync

Записывайте мысли голосом или текстом через Telegram — они автоматически сохраняются в Obsidian.

```
[Telegram] → [n8n на VPS] → [GPT классификация] → [Obsidian vault]
                                                         ↕
                                                   [Syncthing]
                                                         ↕
                                                 [Obsidian на Mac]
```

## Возможности

- **Голосовые заметки** — отправьте голосовое в Telegram, оно транскрибируется (Whisper) и сохраняется
- **Текстовые заметки** — просто напишите мысль боту
- **Умная классификация** — GPT определяет тип сообщения и форматирует заметку
- **Автосинхронизация** — Syncthing мгновенно синхронизирует заметки с вашим Mac
- **YAML frontmatter** — каждая заметка содержит метаданные для Obsidian
- **Работает 24/7** — бот на вашем VPS всегда доступен

## Требования

### VPS (Ubuntu)
- Ubuntu 20.04+ на [Timeweb Cloud](https://timeweb.cloud/) или другом хостинге
- Минимум 1 GB RAM, 1 CPU
- Открытые порты: 5678 (n8n), 8384, 22000, 21027 (Syncthing)

### Mac
- macOS 10.15+
- [Homebrew](https://brew.sh/)
- [Obsidian](https://obsidian.md/)

### API ключи
- **Telegram Bot Token** — получить у [@BotFather](https://t.me/BotFather)
- **OpenAI API Key** — получить на [platform.openai.com](https://platform.openai.com/api-keys)

## Быстрый старт

### Шаг 1: Создайте Telegram бота

1. Откройте [@BotFather](https://t.me/BotFather) в Telegram
2. Отправьте `/newbot`
3. Введите имя бота (например: "My Notes Bot")
4. Введите username (например: "my_notes_12345_bot")
5. Скопируйте токен вида `123456789:ABCdefGHI...`

### Шаг 2: Получите OpenAI API ключ

1. Зайдите на [platform.openai.com](https://platform.openai.com/)
2. Перейдите в API Keys
3. Создайте новый ключ
4. Скопируйте ключ вида `sk-...`

### Шаг 3: Настройте VPS

```bash
# Подключитесь к VPS
ssh user@your-vps-ip

# Склонируйте репозиторий
git clone https://github.com/YOUR_USERNAME/obsidian-telegram-sync.git
cd obsidian-telegram-sync

# Запустите установку
bash scripts/setup-vps.sh
```

Скрипт:
- Установит Docker и Docker Compose
- Создаст необходимые директории
- Запросит ваши токены (Telegram, OpenAI)
- Запустит n8n и Syncthing

### Шаг 4: Импортируйте workflow в n8n

1. Откройте n8n: `http://YOUR_VPS_IP:5678`
2. Войдите (логин: `admin`, пароль из установки)
3. Создайте новый Workflow
4. Нажмите `...` → `Import from File`
5. Выберите `n8n-workflows/telegram_to_obsidian.json`
6. Настройте credentials:
   - **Telegram Bot**: вставьте токен
   - **OpenAI API**: вставьте API ключ
7. Нажмите `Activate` (переключатель в правом верхнем углу)

### Шаг 5: Настройте Mac

```bash
# Склонируйте репозиторий (или скачайте скрипт)
git clone https://github.com/YOUR_USERNAME/obsidian-telegram-sync.git
cd obsidian-telegram-sync

# Запустите установку
bash scripts/setup-mac.sh
```

Скрипт:
- Установит Homebrew (если нужно)
- Установит Syncthing
- Создаст папку для Obsidian vault
- Запустит Syncthing как сервис

### Шаг 6: Свяжите Syncthing

1. Откройте Syncthing на Mac: http://127.0.0.1:8384
2. Откройте Syncthing на VPS: http://YOUR_VPS_IP:8384
3. На Mac: `Add Remote Device` → введите Device ID с VPS
4. На VPS: примите запрос на подключение
5. На Mac: `Add Folder` → путь `~/Obsidian/vault` → поделитесь с VPS
6. На VPS: примите папку, путь `/var/syncthing/obsidian-vault`

### Шаг 7: Откройте в Obsidian

1. Установите [Obsidian](https://obsidian.md/)
2. Откройте Obsidian
3. `Open folder as vault` → `~/Obsidian/vault`

## Готово!

Отправьте голосовое или текстовое сообщение вашему боту — через несколько секунд заметка появится в Obsidian.

## Структура Vault

```
obsidian-vault/
├── 00_Inbox/           ← сюда падают все новые заметки
├── 01_Договоры/
│   ├── Аренда/
│   ├── Купля-продажа/
│   └── Подряд/
├── 02_ЕГРН/
│   ├── Выписки/
│   └── Кадастр/
├── 03_Судебная_практика/
├── 04_Шаблоны/
├── 05_Сделки/
├── 06_Заметки/
│   └── Today/
└── _system/
```

## Формат заметок

Каждая заметка создаётся с YAML frontmatter:

```yaml
---
created: 2025-01-15T14:30:00+03:00
source: telegram_voice
status: inbox
tags:
  - inbox
  - unprocessed
---

Текст вашей заметки здесь...
```

## Архитектура

```
┌─────────────┐     ┌─────────────────────────────────────┐
│  Telegram   │     │              VPS                    │
│    App      │────▶│  ┌─────────┐    ┌──────────────┐   │
└─────────────┘     │  │   n8n   │───▶│ Obsidian     │   │
                    │  │  :5678  │    │   Vault      │   │
                    │  └─────────┘    └──────┬───────┘   │
                    │                        │           │
                    │               ┌────────┴───────┐   │
                    │               │   Syncthing    │   │
                    │               │  :8384/:22000  │   │
                    │               └────────┬───────┘   │
                    └────────────────────────┼───────────┘
                                             │
                    ┌────────────────────────┼───────────┐
                    │           Mac          │           │
                    │               ┌────────┴───────┐   │
                    │               │   Syncthing    │   │
                    │               └────────┬───────┘   │
                    │                        │           │
                    │               ┌────────┴───────┐   │
                    │               │   Obsidian     │   │
                    │               │     App        │   │
                    │               └────────────────┘   │
                    └────────────────────────────────────┘
```

## Troubleshooting

### n8n не запускается
```bash
cd ~/obsidian-system
docker compose logs n8n
```

### Telegram webhook не работает
- Проверьте, что порт 5678 открыт в firewall
- Убедитесь, что WEBHOOK_URL в .env содержит правильный IP

### Syncthing не синхронизирует
- Проверьте, что оба устройства видят друг друга в GUI
- Убедитесь, что Folder ID совпадает на обоих устройствах
- Проверьте порты 22000 и 21027

### Голосовые не транскрибируются
- Проверьте баланс OpenAI API
- Проверьте логи: `docker compose logs n8n | grep -i openai`

### Файлы не создаются
- Проверьте права: `ls -la ~/obsidian-system/obsidian-vault/`
- Проверьте путь в n8n workflow

Подробнее: [docs/04-troubleshooting.md](docs/04-troubleshooting.md)

## Полезные команды

```bash
# Статус контейнеров
docker compose ps

# Логи в реальном времени
docker compose logs -f

# Перезапуск
docker compose restart

# Остановка
docker compose down

# Обновление
docker compose pull && docker compose up -d
```

## Roadmap

- [x] **Шаг 1**: Базовая система (текст/голос → Obsidian)
- [ ] **Шаг 2**: RAG — векторизация заметок и поиск по базе знаний

## Документация

- [01-telegram-bot-setup.md](docs/01-telegram-bot-setup.md) — Создание Telegram бота
- [02-vps-setup.md](docs/02-vps-setup.md) — Настройка VPS
- [03-mac-setup.md](docs/03-mac-setup.md) — Настройка Mac
- [04-troubleshooting.md](docs/04-troubleshooting.md) — Решение проблем

## Лицензия

MIT

## Автор

Создано для личного использования. Все данные хранятся на вашем VPS.
