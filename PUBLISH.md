# 🚀 Автоматическая публикация на GitHub

## Самый простой способ (один запрос токена)

Выполните одну команду - скрипт запросит токен и сразу опубликует:

```bash
cd /home/ubuntu/obsidian-telegram-sync
bash scripts/quick-publish.sh
```

Скрипт:
1. Покажет ссылку для создания токена
2. Запросит токен (ввод скрыт)
3. Автоматически создаст репозиторий
4. Отправит весь код

**Время выполнения: ~30 секунд**

---

## Полностью автоматический способ (если токен уже есть)

Если у вас уже есть GitHub токен в переменной окружения:

```bash
export GITHUB_TOKEN=ваш_токен_здесь
cd /home/ubuntu/obsidian-telegram-sync
bash scripts/auto-publish-github.sh
```

Или сохраните токен в файл для будущего использования:

```bash
echo 'ваш_токен_здесь' > ~/.github_token
chmod 600 ~/.github_token
cd /home/ubuntu/obsidian-telegram-sync
bash scripts/try-auto-publish.sh
```

---

## Как получить GitHub токен (один раз)

1. Откройте: **https://github.com/settings/tokens/new**
2. **Note**: `Obsidian Sync`
3. **Expiration**: 90 days (или No expiration)
4. **Select scopes**: выберите `repo` (полный доступ к репозиториям)
5. Нажмите **Generate token**
6. Скопируйте токен (он показывается только один раз!)

**Токен нужен только один раз** - после публикации репозиторий будет работать без него.

---

## Что делает скрипт

✅ Проверяет существование репозитория  
✅ Создает публичный репозиторий `obsidian-telegram-sync`  
✅ Настраивает git remote  
✅ Отправляет весь код на GitHub  
✅ Выводит ссылку на репозиторий  

**Результат**: `https://github.com/YOUR_USERNAME/obsidian-telegram-sync`

---

## После публикации

Обновите README.md, заменив `YOUR_USERNAME`:

```bash
cd /home/ubuntu/obsidian-telegram-sync
sed -i 's/YOUR_USERNAME/ваш_username/g' README.md
git add README.md
git commit -m "Update GitHub URLs"
git push
```

---

## Доступные скрипты

- `scripts/quick-publish.sh` - быстрая публикация (запросит токен)
- `scripts/auto-publish-github.sh` - автоматическая публикация (нужен GITHUB_TOKEN)
- `scripts/try-auto-publish.sh` - попытка автоматической публикации (проверяет все способы)
- `scripts/publish-to-github.sh` - публикация через GitHub CLI (нужна авторизация)

