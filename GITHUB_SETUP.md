# 🚀 Публикация на GitHub

## Быстрый способ (через GitHub CLI)

### Шаг 1: Авторизация

Выполните команду для авторизации через браузер:

```bash
gh auth login
```

Выберите:
- **GitHub.com**
- **HTTPS**
- **Авторизация через браузер** (Y)
- Откройте ссылку в браузере и подтвердите

### Шаг 2: Публикация

```bash
cd /home/ubuntu/obsidian-telegram-sync
bash scripts/publish-to-github.sh
```

Или вручную:

```bash
gh repo create obsidian-telegram-sync \
    --public \
    --source=. \
    --remote=origin \
    --description="Записывайте мысли голосом или текстом через Telegram — они автоматически сохраняются в Obsidian" \
    --push
```

---

## Альтернативный способ (вручную)

### Шаг 1: Создайте репозиторий на GitHub

1. Перейдите на https://github.com/new
2. Заполните:
   - **Repository name**: `obsidian-telegram-sync`
   - **Description**: `Записывайте мысли голосом или текстом через Telegram — они автоматически сохраняются в Obsidian`
   - **Public** (выберите публичный)
   - **НЕ** добавляйте README, .gitignore или лицензию (они уже есть)
3. Нажмите **Create repository**

### Шаг 2: Подключите remote и отправьте код

```bash
cd /home/ubuntu/obsidian-telegram-sync

# Замените YOUR_USERNAME на ваш GitHub username
git remote add origin https://github.com/YOUR_USERNAME/obsidian-telegram-sync.git

# Отправьте код
git push -u origin main
```

---

## Через GitHub Token (для автоматизации)

Если у вас есть Personal Access Token:

```bash
export GH_TOKEN=your_github_token_here
gh auth login --with-token <<< $GH_TOKEN
gh repo create obsidian-telegram-sync --public --source=. --remote=origin --push
```

---

## После публикации

После успешной публикации вы получите:

- **URL репозитория**: `https://github.com/YOUR_USERNAME/obsidian-telegram-sync`
- **Clone URL**: `https://github.com/YOUR_USERNAME/obsidian-telegram-sync.git`
- **SSH URL**: `git@github.com:YOUR_USERNAME/obsidian-telegram-sync.git`

### Обновите README.md

Замените `YOUR_USERNAME` в README.md на ваш реальный username:

```bash
sed -i 's/YOUR_USERNAME/ваш_username/g' README.md
git add README.md
git commit -m "Update GitHub URLs"
git push
```

---

## Проверка

После публикации проверьте:

```bash
# Проверить remote
git remote -v

# Открыть репозиторий в браузере
gh repo view --web

# Получить информацию о репозитории
gh repo view
```

