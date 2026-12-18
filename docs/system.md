# Снимок референсной системы

Снято 2026-12-18 с машины `poly`.

## ОС и железо

- Дистрибутив: CachyOS Linux (Arch-based, rolling)
- Ядро: `7.3.9-1-cachyos` (установлены также `linux-cachyos-lts`)
- Загрузчик: Limine, Plymouth-тема CachyOS
- Hostname: `last`
- Часовой пояс: `Europe/Moscow`
- Локаль: `LANG=en_US.UTF-8`, при этом `LC_TIME`, `LC_NUMERIC`, `LC_MONETARY`,
  `LC_PAPER`, `LC_NAME`, `LC_ADDRESS`, `LC_TELEPHONE`, `LC_MEASUREMENT`,
  `LC_IDENTIFICATION` = `ru_RU.UTF-8`
- Раскладка консоли/X11: `us`
- Пользователь: `poly` (uid 1000), shell `/usr/sbin/zsh`
- Группы: `sys, network, wheel, audio, lp, storage, video, users, rfkill, nopasswdlogin`

## Графическая сессия

- Display manager: `ly@tty2.service` (включён через symlink в
  `/etc/systemd/system/multi-user.target.wants/`)
- Сессия: MangoWC (`mangowm-git 0.19.17.r1.gdbe4c14-1`) на Wayland
- Оболочка: Dux Modular Shell / DMS (`dux-shell 2.1.2-1`)
- Терминал: Alacritty `0.17.0-1`
- Шрифт интерфейса: `FiraCode Nerd Font` (моно: `FiraCode Nerd Font Mono`)
- Тема DMS: `monochrome` / `generic`, interface style `expressive`, density `comfortable`
- Тема терминала: `dank-theme.toml` (monochrome, фон `#131315`)
- GTK: `prefer-dark`, DMS-цвета в `dank-colors.css`
- Тема micro: `catppuccin-macchiato`

## Пакеты

- Явно установленных официальных пакетов: 177 (`packages/pacman-explicit.txt`)
- AUR-пакеты (`packages/aur.txt`):
  - `brave-origin-nightly-bin 1.103.49-1`
  - `clash-verge-rev-autobuild-bin 1:2.6.1+autobuild.1218.bd5df46-1`
  - `fetch-git 2.3.0.r63.g3430aa9-1`
  - `mangowm-git 0.19.17.r1.gdbe4c14-1`
- Полный снимок версий всех 1078 установленных пакетов: `packages/versions.txt`

## Службы

Системные (включены): `ananicy-cpp`, `avahi-daemon`, `bluetooth`, `clash-verge-service`,
`NetworkManager` (+ dispatcher, wait-online), `systemd-oomd`, `systemd-resolved`,
`systemd-timesyncd`, `ufw`, `limine-snapper-sync`, `cachyos-iw-set-regdomain.path`,
`cachyos-rate-mirrors.timer`, `fstrim.timer`, `snapper-cleanup.timer`, `ly@tty2`.

Пользовательские: `dms.service`, `wireplumber.service`, `xdg-user-dirs.service`,
`p11-kit-server.socket`, `pipewire-pulse.socket`, `pipewire.socket`,
`xdg-desktop-autostart.target`.

UFW: `active`, `deny incoming`, `allow outgoing`.

## Что не хранится в репозитории

Исключены секреты и быстро меняющиеся данные:

- подписки и профили Clash Verge (`~/.local/share/io.github.clash-verge-rev.*`)
- профиль Brave (`~/.config/BraveSoftware`)
- `.ssh`, ключи, токены
- история shell, `.cache`, `.zcompdump*`
- cookies PulseAudio/PKI
- база wellbeing DMS и PAM-файлы DMS
- `dconf` экспортирован в `system/dconf.ini` без системного proxy-URL от Clash
