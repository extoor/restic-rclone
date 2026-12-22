[English](README.md) | [Українська](README.uk.md) | **Русский**

# restic-rclone

[![image](https://github.com/extoor/restic-rclone/actions/workflows/image.yml/badge.svg)](https://github.com/extoor/restic-rclone/actions/workflows/image.yml)
[![image scan](https://github.com/extoor/restic-rclone/actions/workflows/scan.yml/badge.svg)](https://github.com/extoor/restic-rclone/actions/workflows/scan.yml)
[![checks](https://github.com/extoor/restic-rclone/actions/workflows/checks.yml/badge.svg)](https://github.com/extoor/restic-rclone/actions/workflows/checks.yml)
[![upstream](https://github.com/extoor/restic-rclone/actions/workflows/upstream.yml/badge.svg)](https://github.com/extoor/restic-rclone/actions/workflows/upstream.yml)
[![license](https://img.shields.io/github/license/extoor/restic-rclone)](LICENSE)

[restic](https://restic.net) и [rclone](https://rclone.org) в одном небольшом образе, собранные из официальных релизов
без известных уязвимостей HIGH / CRITICAL, работают не от root. Для резервных копий в хранилища, к которым restic
обращается через rclone (Google Drive и другие), и для `restic copy` из одного репозитория в другой.

Образ: `ghcr.io/extoor/restic-rclone`, linux/amd64.

## Отличия от официальных образов

| | официальные | этот образ |
|---|---|---|
| Программы | по одной в образе; в образе restic нет rclone | обе |
| Сборка | более старый Go и модули с известными уязвимостями | актуальный Go, исправленные модули ([overrides/](overrides)), базовые образы закреплены по digest |
| Пользователь | root | 65532:65532, работает с корневой файловой системой только для чтения |
| Содержимое | FUSE, клиент ssh | shell и `jq` для скриптов; без FUSE (`restic mount`) и без ssh (sftp) |

Образа для arm64 пока нет: в Alpine aarch64 ещё нет исправленного busybox (CVE-2026-124747).

## Использование

```bash
docker run --rm --read-only --cap-drop ALL --security-opt no-new-privileges --tmpfs /tmp \
  --env-file backup.env ghcr.io/extoor/restic-rclone:0.20.0-sec snapshots
```

```
# backup.env (chmod 600, git-ignored)
RESTIC_REPOSITORY=rclone:gdrive:<folder>
RESTIC_PASSWORD=<password>
RCLONE_CONFIG=/tmp/rclone.conf
RCLONE_CONFIG_GDRIVE_TYPE=drive
RCLONE_CONFIG_GDRIVE_SCOPE=drive.file
RCLONE_CONFIG_GDRIVE_CLIENT_ID=<client id>
RCLONE_CONFIG_GDRIVE_CLIENT_SECRET=<client secret>
RCLONE_CONFIG_GDRIVE_TOKEN=<token JSON of `rclone authorize`>
```

Точка входа: `restic`; для скрипта используйте `--entrypoint sh`. Пути для записи: `/tmp` и `RESTIC_CACHE_DIR`.

## Теги

- `<версия restic>-sec`, `<версия restic>-sec-r<n>` для пересборки с изменениями здесь, в том числе с новым rclone (см.
  [CHANGELOG.md](CHANGELOG.md)); закрепляйте вместе с digest;
- `latest` и `sha-<commit>` из `main`; `weekly-<дата>` из еженедельной пересборки (актуальные пакеты Alpine).

## Как собирается и проверяется

- `upstream.env` закрепляет релизы и их коммиты; `fetch-upstream.sh` клонирует их в `./src`, проверяет коммиты и
  останавливается, если изменился официальный Dockerfile или лицензия (копии в `upstream/`).
- `test.yml` (каждый pull request и push): сборка, trivy (любая HIGH / CRITICAL останавливает), пользователь, версии и
  запуск с ограничениями без сети: копия, `restic copy` через rclone, восстановление, сравнение с источником.
- `image.yml` публикует из `main` с аттестацией происхождения и SBOM и создаёт git-тег релиза; `scan.yml` ежедневно
  сканирует `latest`; `upstream.yml` ежедневно ищет новые релизы.

Новый официальный релиз: укажите версию, коммит и `REVISION` в `upstream.env`, запустите `./fetch-upstream.sh`,
добавьте запись в CHANGELOG, сделайте push.

Политика конфиденциальности: [PRIVACY.ru.md](PRIVACY.ru.md).

## Лицензия

Файлы этого репозитория: MIT ([LICENSE](LICENSE)). restic: BSD-2-Clause ([лицензия](upstream/restic/LICENSE)), rclone:
MIT ([лицензия](upstream/rclone/COPYING)); обе лежат в образе в `/usr/share/doc/`.
