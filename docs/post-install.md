# Ручные шаги после установки

Эти вещи нельзя (или небезопасно) переносить в git. Сделайте их руками.

## 1. Вход в графическую сессию

Скрипт ставит `ly@tty2.service` и включает его, если unit существует.
После перезагрузки на `tty2` появится экран входа `ly`; выбирается сессия
`Mango`. Если display manager не нужен, отключите:

```bash
sudo systemctl disable ly@tty2
```

и запускайте композитор из TTY вручную:

```bash
mango
```

## 2. Локаль, время, hostname

Текущие значения:

```bash
sudo timedatectl set-timezone Europe/Moscow
sudo localectl set-locale \
  LANG=en_US.UTF-8 \
  LC_TIME=ru_RU.UTF-8 \
  LC_NUMERIC=ru_RU.UTF-8 \
  LC_MONETARY=ru_RU.UTF-8 \
  LC_PAPER=ru_RU.UTF-8 \
  LC_NAME=ru_RU.UTF-8 \
  LC_ADDRESS=ru_RU.UTF-8 \
  LC_TELEPHONE=ru_RU.UTF-8 \
  LC_MEASUREMENT=ru_RU.UTF-8 \
  LC_IDENTIFICATION=ru_RU.UTF-8
sudo localectl set-keymap us
sudo hostnamectl set-hostname last   # при желании поменяйте на своё имя
```

## 3. Обои

Файл обоев лежит в `~/Pictures/wallhaven-gwvld7.jpg` и устанавливается
скриптом. В текущем `~/.config/mango/config.conf` нет автозапуска `swaybg`
(конфиг управляется DMS), поэтому задайте обои через настройки DMS или
добавьте в `~/.config/mango/config.conf`:

```
exec_once=swaybg -i /home/poly/Pictures/wallhaven-gwvld7.jpg
```

## 4. Группы и пароль

Скрипт добавляет пользователя в группы из `system/groups.txt`, включая
`wheel`. Группа `nopasswdlogin` нужна только для входа в `ly` с пустым
паролем (`allow_empty_password = true` в `/etc/ly/config.ini`). Если такой
вход не нужен:

```bash
sudo gpasswd -d "$USER" nopasswdlogin
```

## 5. Clash Verge

Подписки и профили не входят в репозиторий. После запуска Clash Verge:

1. Импортируйте подписку.
2. Включите системный прокси или TUN.
3. Проверьте службу:

```bash
systemctl status clash-verge-service.service
```

Файл `~/.local/share/applications/clash-verge-handler.desktop` уже
устанавливается, чтобы работали ссылки `clash://`.

## 6. Brave Origin Nightly

Профиль браузера не входит в репозиторий. Войдите в синхронизацию Brave
или перенесите профиль вручную.

## 7. SSH, GPG, токены

Ключи и токены не хранятся в репозитории. Восстановите:

```bash
mkdir -p ~/.ssh && chmod 700 ~/.ssh
# скопируйте ключи, затем:
chmod 600 ~/.ssh/id_*
chmod 644 ~/.ssh/*.pub
```

## 8. Проверка после входа

```bash
echo "$SHELL"                 # /usr/sbin/zsh
pgrep -a mango
pgrep -a dms
systemctl --user status dms.service --no-pager
ls ~/.config/mango/dms/
```

Если DMS при первом запуске перезапишет сгенерированные файлы
(`dank-colors.css`, `dank-theme.toml`, `color-schemes/*.colors`,
`mango/dms/*.conf`), это нормально: они должны совпасть, потому что
`settings.json` и `session.json` восстановлены из репозитория.
