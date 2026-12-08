# gentoo-caelestia

Готовый конфиг **Hyprland + Caelestia Quickshell + `foot` + `linux-wallpaperengine`** для Gentoo Linux с установкой в одну команду через `Makefile`, автоматическим бэкапом и откатом.

## Что внутри
- **Hyprland (Hyprlua)** (`config/hypr/`) — настроенный тайлинг, мягкий блюр (`blurSize = 2`, `blurPasses = 2`), курсор `Bibata-Modern-Classic`, снят `opaque` с `foot`.
- **Caelestia Quickshell** (`config/caelestia/`) — прозрачная боковая панель, динамическая иконка **Gentoo** вместо Сатурна (`gentoo-logo.svg`), бинды и раскладка `us,ru` (`Alt+Shift`).
- **Терминал `foot`** (`config/foot/foot.ini`) — прозрачность `alpha=0.7`, нативный Wayland-блюр (`blur=yes`) и `JetBrainsMono Nerd Font`.
- **Живые обои `linux-wallpaperengine`** (`bin/caelestia-we-hook`, `bin/caelestia-we-sync`) — автозапуск на всех мониторах и синхронизация превью из Steam Workshop (`431960`) прямо в меню обоев Caelestia.

---

## Инструкция по установке (пошагово, для чайников)

### Шаг 1. Установка всех пакетов на Gentoo с нуля
Если ставишь на чистый Gentoo, сначала убедись, что подключён оверлей **GURU** (там лежат `quickshell` и часть утилит):
```bash
sudo eselect repository enable guru
sudo emaint sync -r guru
```

Затем поставь все нужные пакеты одной командой (включая `Hyprland`, `quickshell`, `foot`, буфер обмена и скриншотер с меню-редактором **`swappy` + `grim` + `slurp`**):
```bash
sudo emerge -av --noreplace \
  gui-wm/hyprland \
  gui-apps/quickshell \
  gui-apps/foot \
  gui-apps/wl-clipboard \
  app-misc/cliphist \
  media-sound/playerctl \
  gui-apps/swappy \
  gui-apps/grim \
  gui-apps/slurp \
  media-fonts/jetbrains-mono \
  dev-build/make
```

Отдельно (вне Portage):
- **Caelestia CLI / Shell** (`caelestia`) — должна быть установлена в систему.
- *(Для живых обоев)* **`linux-wallpaperengine`** по пути `/usr/local/bin/linux-wallpaperengine` и обои из Steam Wallpaper Engine (`~/.local/share/Steam/steamapps/workshop/content/431960`).

> Подсказка: команда `make check` сама проверит, чего не хватает, и сразу напечатает готовую команду `emerge` только для недостающих пакетов.

### Шаг 2. Скачай репозиторий
```bash
git clone https://github.com/netanyahy/gentoo-caelestia.git
cd gentoo-caelestia
```

### Шаг 3. Проверь, всё ли стоит в системе
```bash
make check
```
Скрипт покажет `[OK]` или `[MISSING]` по каждой программе. Даже если чего-то нет, конфиги всё равно можно поставить.

### Шаг 4. Установи конфиги (одной командой)
```bash
make install
```
Что сделает `make install`:
1. **Автоматически сохранит бэкап** всех твоих старых конфигов в `~/.local/share/gentoo-caelestia-backups/`.
2. Скопирует конфиги в `~/.config/hypr/`, `~/.config/caelestia/`, `~/.config/foot/`.
3. **Сам заменит пути** на твой текущий `$HOME` (работает под любым именем пользователя).
4. Поставит скрипты `caelestia-we-hook` и `caelestia-we-sync` в `~/.local/bin/`.
5. Перезагрузит Hyprland, если ты уже в сессии.

### Шаг 5. Включи живые обои (если используешь Wallpaper Engine)
```bash
make wallpaper
```
Команда подтянет превью из Steam Workshop в `~/Pictures/Wallpapers/WE` и запустит `linux-wallpaperengine`.

---

## Если что-то пошло не так — откат в одну команду
```bash
make restore
```
Вернёт все файлы ровно в то состояние, в котором они были до `make install`.

---

## Как подкрутить под себя

### Поменять монитор или герцовку
Открой `~/.config/caelestia/hypr-user.lua` и поправь блок `hl.monitor`:
```lua
hl.monitor({
    output   = "DP-1",
    mode     = "2560x1440@180",
    position = "0x0",
    scale    = 1,
})
```
Посмотреть имя своего монитора: `hyprctl monitors`.

### Поменять силу блюра
В `~/.config/hypr/variables.lua`:
- `blurSize` — радиус (чем меньше, тем слабее; по умолчанию `2`)
- `blurPasses` — проходы (`1` — совсем лёгкое стекло, `2` — стандарт)

Применить сразу: `hyprctl reload`.

### Поменять город погоды в Caelestia
В `~/.config/caelestia/shell.json` измени `"weatherLocation"`.

### Сохранить свои новые правки обратно в репозиторий
Если ты что-то поменял в `~/.config/...` и хочешь обновить репозиторий:
```bash
make sync
git status
git add -A && git commit -m "update configs" && git push
```

---

## Все команды `Makefile`

| Команда | Что делает |
| --- | --- |
| `make help` | Показывает справку |
| `make check` | Проверяет установленные программы |
| `make install` | Делает бэкап и ставит все конфиги |
| `make wallpaper` | Синхронизирует превью и запускает `linux-wallpaperengine` |
| `make backup` | Делает только бэкап текущих конфигов |
| `make restore` | Откатывает конфиги из последнего бэкапа |
| `make sync` | Копирует твои текущие живые конфиги обратно в репо |
| `make reload` | Перезагружает Hyprland |

## Лицензия
Распространяется под лицензией **BSD 2-Clause** — см. файл [LICENSE](LICENSE).
