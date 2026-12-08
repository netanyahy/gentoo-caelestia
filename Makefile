SHELL := /usr/bin/env bash
.DEFAULT_GOAL := help

PREFIX_HOME ?= $(HOME)
CONFIG_DIR  := $(PREFIX_HOME)/.config
BIN_DIR     := $(PREFIX_HOME)/.local/bin
STATE_DIR   := $(PREFIX_HOME)/.local/state/caelestia/wallpaper
BACKUP_ROOT := $(PREFIX_HOME)/.local/share/gentoo-caelestia-backups
TIMESTAMP   := $(shell date +%Y%m%d-%H%M%S)
BACKUP_DIR  := $(BACKUP_ROOT)/$(TIMESTAMP)

ORIG_HOME   := /home/zhenya
PRIV        ?= $(shell command -v sudo || command -v doas || echo sudo)

GENTOO_PKGS := \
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

.PHONY: help check deps install-caelestia-app full-install backup install install-hypr install-caelestia install-foot install-bin install-wallpaper wallpaper reload sync restore

help: ## Показать список доступных команд
	@echo "gentoo-caelestia — Hyprland + Caelestia + linux-wallpaperengine"
	@echo ""
	@echo "Использование: make <цель> [PREFIX_HOME=/путь]"
	@echo ""
	@grep -E '^[a-zA-Z0-9_-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-18s\033[0m %s\n", $$1, $$2}'

check: ## Проверить наличие системных зависимостей и вывести команду emerge для недостающих
	@echo "==> Проверка зависимостей:"
	@missing_pkgs=(); \
	declare -A PKG_MAP=( \
		[Hyprland]="gui-wm/hyprland" \
		[qs]="gui-apps/quickshell" \
		[foot]="gui-apps/foot" \
		[wl-paste]="gui-apps/wl-clipboard" \
		[cliphist]="app-misc/cliphist" \
		[playerctl]="media-sound/playerctl" \
		[swappy]="gui-apps/swappy" \
		[grim]="gui-apps/grim" \
		[slurp]="gui-apps/slurp" \
	); \
	for bin in Hyprland hyprctl qs caelestia foot python3 wl-paste cliphist playerctl swappy grim slurp; do \
		if command -v "$$bin" >/dev/null 2>&1; then \
			printf "  [OK]      %-12s (%s)\n" "$$bin" "$$(command -v "$$bin")"; \
		else \
			printf "  [MISSING] %-12s\n" "$$bin"; \
			if [ -n "$${PKG_MAP[$$bin]:-}" ]; then \
				missing_pkgs+=("$${PKG_MAP[$$bin]}"); \
			fi; \
		fi; \
	done; \
	if [ -x /usr/local/bin/linux-wallpaperengine ] || command -v linux-wallpaperengine >/dev/null 2>&1; then \
		printf "  [OK]      %-12s (%s)\n" "wallpaper" "$$(command -v linux-wallpaperengine || echo /usr/local/bin/linux-wallpaperengine)"; \
	else \
		printf "  [MISSING] %-12s (ожидается в /usr/local/bin/linux-wallpaperengine)\n" "wallpaper"; \
	fi; \
	if [ -d "$(PREFIX_HOME)/.local/share/Steam/steamapps/workshop/content/431960" ]; then \
		printf "  [OK]      Steam Wallpaper Engine workshop (431960)\n"; \
	else \
		printf "  [WARN]    Steam Wallpaper Engine workshop не найден (431960)\n"; \
	fi; \
	if [ $${#missing_pkgs[@]} -eq 0 ]; then \
		echo "==> Все основные пакеты Gentoo установлены."; \
	else \
		echo ""; \
		echo "==> Недостающие пакеты можно поставить одной командой:"; \
		echo "    $(PRIV) emerge -av --noreplace $${missing_pkgs[*]}"; \
		echo "    (или просто запусти: make deps)"; \
	fi

deps: ## Автоматически подключить GURU и установить все пакеты Gentoo через emerge
	@echo "==> Проверка оверлея GURU..."
	@if command -v eselect >/dev/null 2>&1; then \
		if ! eselect repository list -i 2>/dev/null | grep -qw guru; then \
			echo "==> Включаю оверлей GURU..."; \
			$(PRIV) eselect repository enable guru; \
			$(PRIV) emaint sync -r guru; \
		else \
			echo "  [OK] GURU уже подключён."; \
		fi; \
	fi
	@echo "==> Установка пакетов через emerge..."
	@$(PRIV) emerge -av --noreplace $(GENTOO_PKGS)

install-caelestia-app: ## Автоматически установить Caelestia Shell (quickshell) и Caelestia CLI
	@if [ ! -d "$(CONFIG_DIR)/quickshell/caelestia" ]; then \
		echo "==> Клонирую caelestia-dots/shell в $(CONFIG_DIR)/quickshell/caelestia..."; \
		mkdir -p "$(CONFIG_DIR)/quickshell"; \
		git clone https://github.com/caelestia-dots/shell.git "$(CONFIG_DIR)/quickshell/caelestia"; \
	else \
		echo "  [OK] $(CONFIG_DIR)/quickshell/caelestia уже установлен."; \
	fi
	@if ! command -v caelestia >/dev/null 2>&1; then \
		echo "==> Устанавливаю Caelestia CLI через pip..."; \
		python3 -m pip install --user --break-system-packages git+https://github.com/caelestia-dots/cli.git; \
	else \
		echo "  [OK] caelestia CLI уже установлен ($$(command -v caelestia))."; \
	fi

full-install: deps install-caelestia-app install ## Полная установка с нуля (пакеты emerge + Caelestia Shell/CLI + все конфиги)

backup: ## Сохранить резервную копию текущих конфигов перед установкой
	@echo "==> Создание бэкапа в $(BACKUP_DIR)..."
	@mkdir -p "$(BACKUP_DIR)/config" "$(BACKUP_DIR)/bin" "$(BACKUP_DIR)/state"
	@if [ -e "$(CONFIG_DIR)/hypr" ] || [ -L "$(CONFIG_DIR)/hypr" ]; then \
		cp -RL "$(CONFIG_DIR)/hypr" "$(BACKUP_DIR)/config/hypr"; \
	fi
	@if [ -d "$(CONFIG_DIR)/caelestia" ]; then \
		cp -R "$(CONFIG_DIR)/caelestia" "$(BACKUP_DIR)/config/caelestia"; \
	fi
	@if [ -f "$(CONFIG_DIR)/foot/foot.ini" ]; then \
		mkdir -p "$(BACKUP_DIR)/config/foot"; \
		cp "$(CONFIG_DIR)/foot/foot.ini" "$(BACKUP_DIR)/config/foot/foot.ini"; \
	fi
	@for f in caelestia-we-hook caelestia-we-sync; do \
		if [ -f "$(BIN_DIR)/$$f" ]; then \
			cp "$(BIN_DIR)/$$f" "$(BACKUP_DIR)/bin/$$f"; \
		fi; \
	done
	@if [ -f "$(STATE_DIR)/path.txt" ]; then \
		cp "$(STATE_DIR)/path.txt" "$(BACKUP_DIR)/state/wallpaper-path.txt"; \
	fi
	@echo "$(BACKUP_DIR)" > "$(BACKUP_ROOT)/LATEST"
	@echo "==> Бэкап готов: $(BACKUP_DIR)"

install-hypr: ## Установить только конфиги Hyprland (~/.config/hypr)
	@echo "==> Установка ~/.config/hypr..."
	@mkdir -p "$(CONFIG_DIR)"
	@if [ -L "$(CONFIG_DIR)/hypr" ]; then \
		rm -f "$(CONFIG_DIR)/hypr"; \
	fi
	@mkdir -p "$(CONFIG_DIR)/hypr"
	@cp -R config/hypr/. "$(CONFIG_DIR)/hypr/"

install-caelestia: ## Установить конфиги Caelestia Quickshell и Gentoo логотип (~/.config/caelestia)
	@echo "==> Установка ~/.config/caelestia..."
	@mkdir -p "$(CONFIG_DIR)/caelestia"
	@cp -R config/caelestia/. "$(CONFIG_DIR)/caelestia/"
	@for f in cli.json shell.json hypr-user.lua; do \
		if [ -f "$(CONFIG_DIR)/caelestia/$$f" ]; then \
			sed -i "s|$(ORIG_HOME)|$(PREFIX_HOME)|g" "$(CONFIG_DIR)/caelestia/$$f"; \
		fi; \
	done

install-foot: ## Установить конфиг терминала foot с блюром (~/.config/foot/foot.ini)
	@echo "==> Установка ~/.config/foot/foot.ini..."
	@mkdir -p "$(CONFIG_DIR)/foot"
	@cp config/foot/foot.ini "$(CONFIG_DIR)/foot/foot.ini"

install-bin: ## Установить хуки linux-wallpaperengine (~/.local/bin/caelestia-we-*)
	@echo "==> Установка скриптов Wallpaper Engine в $(BIN_DIR)..."
	@mkdir -p "$(BIN_DIR)"
	@install -m 0755 bin/caelestia-we-hook "$(BIN_DIR)/caelestia-we-hook"
	@install -m 0755 bin/caelestia-we-sync "$(BIN_DIR)/caelestia-we-sync"

install-wallpaper: ## Восстановить путь к текущим обоям Wallpaper Engine
	@if [ -f state/wallpaper-path.txt ]; then \
		mkdir -p "$(STATE_DIR)"; \
		sed "s|$(ORIG_HOME)|$(PREFIX_HOME)|g" state/wallpaper-path.txt > "$(STATE_DIR)/path.txt"; \
		echo "==> Восстановлен путь обоев в $(STATE_DIR)/path.txt"; \
	fi

install: backup install-hypr install-caelestia install-foot install-bin install-wallpaper reload ## Полная установка (бэкап + Hyprland + Caelestia + foot + Wallpaper Engine)
	@if [ "$(PREFIX_HOME)" = "$(HOME)" ] && [ -x "$(BIN_DIR)/caelestia-we-sync" ]; then \
		"$(BIN_DIR)/caelestia-we-sync" || true; \
	fi
	@echo "==> Готово! Все конфиги установлены."
	@echo "    Чтобы сразу применить живые обои, запусти: make wallpaper"

wallpaper: ## Синхронизировать превью и запустить linux-wallpaperengine с сохранёнными обоями
	@if [ -x "$(BIN_DIR)/caelestia-we-sync" ]; then \
		"$(BIN_DIR)/caelestia-we-sync"; \
	fi
	@if [ -x "$(BIN_DIR)/caelestia-we-hook" ]; then \
		"$(BIN_DIR)/caelestia-we-hook"; \
		echo "==> linux-wallpaperengine перезапущен."; \
	else \
		echo "Ошибка: $(BIN_DIR)/caelestia-we-hook не найден. Сначала выполни make install." >&2; \
		exit 1; \
	fi

reload: ## Перезагрузить Hyprland (если запущен в текущей сессии)
	@if [ "$(PREFIX_HOME)" = "$(HOME)" ] && [ -n "$${HYPRLAND_INSTANCE_SIGNATURE:-}" ] && command -v hyprctl >/dev/null 2>&1; then \
		echo "==> Перезагрузка Hyprland..."; \
		hyprctl reload >/dev/null || true; \
	fi

sync: ## Обновить этот репозиторий из текущих живых конфигов системы
	@echo "==> Синхронизация живых конфигов в репозиторий..."
	@rm -rf config/hypr config/caelestia config/foot bin state
	@mkdir -p config/hypr config/caelestia config/foot bin state
	@cp -RL "$(CONFIG_DIR)/hypr/." config/hypr/
	@for item in cli.json gentoo-logo.svg hypr-user.lua hypr-vars.lua shell.json monitors; do \
		if [ -e "$(CONFIG_DIR)/caelestia/$$item" ]; then \
			cp -R "$(CONFIG_DIR)/caelestia/$$item" config/caelestia/; \
		fi; \
	done
	@if [ -f "$(CONFIG_DIR)/foot/foot.ini" ]; then \
		cp "$(CONFIG_DIR)/foot/foot.ini" config/foot/foot.ini; \
	fi
	@for f in caelestia-we-hook caelestia-we-sync; do \
		if [ -f "$(BIN_DIR)/$$f" ]; then \
			install -m 0755 "$(BIN_DIR)/$$f" "bin/$$f"; \
		fi; \
	done
	@if [ -f "$(STATE_DIR)/path.txt" ]; then \
		cp "$(STATE_DIR)/path.txt" state/wallpaper-path.txt; \
	fi
	@echo "==> Репозиторий обновлён из текущих конфигов."

restore: ## Откатить конфиги из последнего бэкапа
	@if [ ! -f "$(BACKUP_ROOT)/LATEST" ]; then \
		echo "Бэкапы не найдены в $(BACKUP_ROOT)." >&2; \
		exit 1; \
	fi
	@last="$$(cat "$(BACKUP_ROOT)/LATEST")"; \
	echo "==> Откат из $$last..."; \
	if [ -d "$$last/config/hypr" ]; then \
		rm -rf "$(CONFIG_DIR)/hypr"; \
		cp -R "$$last/config/hypr" "$(CONFIG_DIR)/hypr"; \
	fi; \
	if [ -d "$$last/config/caelestia" ]; then \
		rm -rf "$(CONFIG_DIR)/caelestia"; \
		cp -R "$$last/config/caelestia" "$(CONFIG_DIR)/caelestia"; \
	fi; \
	if [ -f "$$last/config/foot/foot.ini" ]; then \
		mkdir -p "$(CONFIG_DIR)/foot"; \
		cp "$$last/config/foot/foot.ini" "$(CONFIG_DIR)/foot/foot.ini"; \
	fi; \
	for f in caelestia-we-hook caelestia-we-sync; do \
		if [ -f "$$last/bin/$$f" ]; then \
			install -m 0755 "$$last/bin/$$f" "$(BIN_DIR)/$$f"; \
		fi; \
	done; \
	if [ -f "$$last/state/wallpaper-path.txt" ]; then \
		mkdir -p "$(STATE_DIR)"; \
		cp "$$last/state/wallpaper-path.txt" "$(STATE_DIR)/path.txt"; \
	fi; \
	echo "==> Откат завершён."
	@$(MAKE) --no-print-directory reload PREFIX_HOME="$(PREFIX_HOME)"
