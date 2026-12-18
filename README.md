# dotfiles — CachyOS + MangoWC + DMS

Отдельный репозиторий с конфигурацией текущей системы:

- **CachyOS Linux** (Arch-based)
- **MangoWC** (`mangowm-git`) + **Dux Modular Shell / DMS** (`dux-shell`)
- **Alacritty** с темой DMS `dank-theme.toml`
- **Zsh** + CachyOS zsh config + **Powerlevel10k** (тема Pure)
- **micro** с темой Catppuccin Macchiato
- **Dolphin**, **Fuzzel**, **Ly** (`ly@tty2.service`), PipeWire, NetworkManager, UFW
- **Clash Verge Rev** и **Brave Origin Nightly** (AUR-пакеты; их данные не включены)

После установки конфигурация пользователя становится такой же, как на
референсной машине.

## Установка одной командой

### Через curl (GitHub)

```bash
curl -fsSL https://raw.githubusercontent.com/pernylrtom/dotfiles/main/install.sh | bash
```

### Через короткую ссылку da.gd (альтернатива)

```bash
curl -fsSL https://da.gd/polydots | bash
```

Короткая ссылка `https://da.gd/polydots` ведёт на тот же `install.sh`.
Если da.gd отдаёт закэшированную старую версию, используйте прямой GitHub:

```bash
curl -fsSL "https://raw.githubusercontent.com/pernylrtom/dotfiles/main/install.sh?$(date +%s)" | bash
```

> Скрипт запускается от обычного пользователя, не от root. `sudo` он
> запросит сам там, где нужно: пакеты, службы, `chsh`, `/etc/shells`.
> Если репозитория ещё нет локально, скрипт клонирует его в `~/dotfiles`
> и запускает установку оттуда.

### С флагами

```bash
curl -fsSL https://da.gd/polydots | bash -s -- --dry-run
curl -fsSL https://da.gd/polydots | bash -s -- --no-packages
curl -fsSL https://da.gd/polydots | bash -s -- --link --no-services
```

### Вручную через git

```bash
git clone https://github.com/pernylrtom/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

Перед изменениями существующие файлы сохраняются в:

```
~/.local/state/dotfiles-backup/<дата-время>/
```

## Флаги установщика

| Флаг | Что делает |
|---|---|
| `--copy` | Копировать файлы в `$HOME` (по умолчанию) |
| `--link` | Сделать symlink на файлы репозитория |
| `--no-packages` | Не устанавливать пакеты |
| `--full-packages` | Установить весь явный список пакетов (177 шт.) |
| `--no-services` | Не включать системные службы |
| `--no-shell` | Не менять shell и `/etc/shells` |
| `--no-groups` | Не добавлять пользователя в группы |
| `--no-dconf` | Не загружать `system/dconf.ini` |
| `--with-root` | Дополнительно установить конфиги `/root` |
| `--dry-run` | Показать план без изменений |
| `-y`, `--yes` | Не спрашивать подтверждение |
| `-h`, `--help` | Справка |

> Для DMS рекомендуется режим `--copy` (по умолчанию): DMS и некоторые
> приложения перезаписывают файлы атомарно, и symlink может замениться
> обычным файлом.

## Что восстанавливает `install.sh`

1. **Конфиги в `$HOME`** из `home/`:
   - `.zshrc`, `.p10k.zsh`
   - `.config/alacritty/{alacritty.toml,dank-theme.toml}`
   - `.config/dms/{settings.json,plugins.lock.json,.changelog-2.1}`
   - `.config/mango/config.conf` и фрагменты `.config/mango/dms/*.conf`
   - `.config/environment.d/90-dms.conf`
   - `.config/gtk-3.0/dank-colors.css`, `.config/gtk-4.0/dank-colors.css`
   - `.config/micro/settings.json` + 4 цвета Catppuccin
   - `.config/dolphinrc`, `mimeapps.list`, `user-dirs.dirs`, `user-dirs.locale`,
     `cachyos-hello.json`
   - `.config/systemd/user/mango-session.target.wants/`
     (`dms.service`, `xdg-desktop-autostart.target`)
   - `.local/share/color-schemes/DankMatugen*.colors`
   - `.local/share/applications/clash-verge-handler.desktop` + `mimeinfo.cache`
   - `.local/state/dms/session.json` (seed темы DMS)
   - `Pictures/wallhaven-gwvld7.jpg` (обои)
2. **XDG-каталоги**: `Desktop`, `Documents`, `Downloads`, `Music`, `Pictures`,
   `Public`, `Templates`, `Videos`, `Projects`.
3. **dconf**: `system/dconf.ini` через `dconf load /` (тема `prefer-dark`,
   настройки file chooser).
4. **Пакеты**: по умолчанию `packages/desktop.txt` (официальные репозитории) +
   `packages/aur.txt` (4 AUR-пакета). С `--full-packages` — все 177 явно
   установленных официальных пакетов.
5. **Службы**: список из `system/services-system.txt`, включая `ly@tty2.service`.
   Пользовательские связи `dms.service` и `xdg-desktop-autostart.target`
   приходят вместе с symlink'ами в `home/.config/systemd`.
6. **Группы** из `system/groups.txt` и **shell** `/usr/sbin/zsh` (+ запись в
   `/etc/shells`).
7. **Опционально `/root`** (`--with-root`): `.zshrc` с Powerlevel10k,
   `.p10k.zsh`, `.zshenv`, `.config/fuzzel/askpass.ini`, `.local/bin/askpass`.
   Если `/root/powerlevel10k` отсутствует, скрипт клонирует его.

## Пакеты

| Файл | Назначение |
|---|---|
| `packages/desktop.txt` | Курируемый список для рабочего окружения (ставится по умолчанию) |
| `packages/aur.txt` | `brave-origin-nightly-bin`, `clash-verge-rev-autobuild-bin`, `fetch-git`, `mangowm-git` |
| `packages/pacman-explicit.txt` | Все 177 явно установленных официальных пакетов (снимок) |
| `packages/versions.txt` | Полный снимок версий всех 1078 пакетов (для справки) |

`packages/pacman-explicit.txt` содержит и системные пакеты (ядро, Limine,
Plymouth, firmware, файловые системы), поэтому по умолчанию он не ставится:
на другой машине это может переписать загрузчик/ядро. Для точного повтора на
той же машине используйте `--full-packages`.

## После установки

Выполните ручные шаги из [`docs/post-install.md`](docs/post-install.md):

- локаль, часовой пояс, hostname;
- обои (файл уже лежит в `~/Pictures/`, но автозапуск `swaybg` не включён);
- подписка и профиль Clash Verge;
- вход в Brave Origin Nightly;
- SSH/GPG-ключи и токены.

Горячие клавиши MangoWC: [`docs/keybinds.md`](docs/keybinds.md).
Снимок референсной системы: [`docs/system.md`](docs/system.md).

## Структура

```
.
├── install.sh              # установщик + bootstrap для curl | bash
├── home/                   # файлы, копируемые в $HOME
├── root/                   # опциональные файлы для /root (--with-root)
├── packages/               # списки пакетов и версий
├── system/
│   ├── dconf.ini           # экспорт dconf
│   ├── groups.txt          # группы пользователя
│   ├── services-system.txt # системные unit'ы
│   └── services-user.txt   # пользовательские unit'ы (справочно)
└── docs/
    ├── keybinds.md         # горячие клавиши MangoWC
    ├── post-install.md     # ручные шаги после установки
    └── system.md           # снимок референсной системы
```

## Что не хранится в репозитории

Секреты и изменяемые данные исключены (см. `.gitignore` и `docs/system.md`):

- подписки/профили Clash Verge;
- профиль Brave;
- `.ssh`, GPG-ключи, токены;
- история shell, `.cache`, `.zcompdump*`;
- cookies PulseAudio/PKI, PAM-файлы и wellbeing-база DMS;
- системный proxy-URL от Clash в dconf.

## Требования

- Свежая CachyOS/Arch с установленным `yay` (для AUR-пакетов).
- Пользователь в группе `wheel` (скрипт добавит его при необходимости).
- Сеть для установки отсутствующих пакетов и клонирования Powerlevel10k
  (только `--with-root`).

## Проверка

```bash
bash -n install.sh
./install.sh --dry-run --no-packages --no-services --no-shell --no-groups
```

## Благодарности

- [CachyOS](https://cachyos.org/)
- [MangoWC](https://github.com/DreamMaoMao/mangowm)
- Dux Modular Shell / DMS (`dux-shell`, duxlabs)
- [Powerlevel10k](https://github.com/romkatv/powerlevel10k)
- [Catppuccin](https://github.com/catppuccin/micro)
