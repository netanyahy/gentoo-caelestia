# gentoo-caelestia

Готовый конфиг **Hyprland + Caelestia Quickshell + `foot` + `linux-wallpaperengine`** для Gentoo Linux с установкой в одну команду через `Makefile`, автоматическим бэкапом и откатом.

## Что внутри
- **Hyprland (Hyprlua)** (`config/hypr/`) — настроенный тайлинг, мягкий блюр (`blurSize = 2`, `blurPasses = 2`), курсор `Bibata-Modern-Classic`, снят `opaque` с `foot`.
- **Caelestia Quickshell** (`config/caelestia/`) — прозрачная боковая панель, динамическая иконка **Gentoo** вместо Сатурна (`gentoo-logo.svg`), бинды и раскладка `us,ru` (`Alt+Shift`).
- **Терминал `foot`** (`config/foot/foot.ini`) — прозрачность `alpha=0.7`, нативный Wayland-блюр (`blur=yes`) и `JetBrainsMono Nerd Font`.
- **Живые обои `linux-wallpaperengine`** (`bin/caelestia-we-hook`, `bin/caelestia-we-sync`) — автозапуск на всех мониторах и синхронизация превью из Steam Workshop (`431960`) прямо в меню обоев Caelestia.

---

## Инструкция по установке (пошагово, для чайников)

### Вариант А — поставить вообще ВСЁ с нуля одной командой
Если у тебя чистый Gentoo и ещё ничего не установлено:
```bash
git clone https://github.com/netanyahy/gentoo-caelestia.git
cd gentoo-caelestia
make full-install
```
`make full-install` **сам сделает всё подряд**:
1. Включит оверлей **GURU** (если ещё не включён) и поставит через `emerge` все нужные пакеты (`Hyprland`, `quickshell`, `foot`, `wl-clipboard`, `cliphist`, `playerctl`, редактор скриншотов `swappy` + `grim` + `slurp`, шрифт `jetbrains-mono`).
2. Скачает и установит **Caelestia Shell** (`~/.config/quickshell/caelestia`) и **Caelestia CLI** (`caelestia`).
3. Сохранит бэкап старых конфигов, скопирует все конфиги с автоподстановкой `$HOME`, поставит скрипты для `linux-wallpaperengine` и перезагрузит Hyprland.

*(Единственное, что не ставится автоматом — сам `linux-wallpaperengine` и купленные обои в Steam Workshop `431960`; если они уже стоят, просто запусти `make wallpaper`.)*

---

### Вариант Б — по шагам (если пакеты уже стоят)

#### Шаг 1. Поставить пакеты Gentoo (или проверить)
```bash
make check   # покажет, что есть и чего не хватает
make deps    # сам включит GURU и запустит emerge
```
Либо вручную одной командой:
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
  media-fonts/jetbrains-mono
```

#### Шаг 2. Поставить Caelestia Shell и CLI (если ещё нет)
```bash
make install-caelestia-app
```

#### Шаг 3. Поставить конфиги
```bash
make install
```
Что сделает `make install`:
1. **Автоматически сохранит бэкап** всех старых конфигов в `~/.local/share/gentoo-caelestia-backups/`.
2. Скопирует конфиги в `~/.config/hypr/`, `~/.config/caelestia/`, `~/.config/foot/`.
3. **Сам заменит пути** на твой текущий `$HOME` (работает под любым пользователем).
4. Поставит скрипты `caelestia-we-hook` и `caelestia-we-sync` в `~/.local/bin/`.
5. Перезагрузит Hyprland, если ты уже в сессии.

#### Шаг 4. Включить живые обои (если используешь Wallpaper Engine)
```bash
make wallpaper
```
Команда подтянет превью из Steam Workshop (`431960`) в `~/Pictures/Wallpapers/WE` и запустит `/usr/local/bin/linux-wallpaperengine`.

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
| `make full-install` | Ставит вообще всё с нуля (GURU + `emerge` + Caelestia Shell/CLI + конфиги) |
| `make deps` | Включает GURU и ставит все пакеты Gentoo через `emerge` |
| `make install-caelestia-app` | Ставит Caelestia Shell и Caelestia CLI |
| `make check` | Проверяет установленные программы |
| `make install` | Делает бэкап и ставит все конфиги |
| `make wallpaper` | Синхронизирует превью и запускает `linux-wallpaperengine` |
| `make backup` | Делает только бэкап текущих конфигов |
| `make restore` | Откатывает конфиги из последнего бэкапа |
| `make sync` | Копирует твои текущие живые конфиги обратно в репо |
| `make reload` | Перезагружает Hyprland |

## Лицензия
Распространяется под лицензией **BSD 2-Clause** — см. файл [LICENSE](LICENSE).
