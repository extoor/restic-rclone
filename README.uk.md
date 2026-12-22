[English](README.md) | **Українська** | [Русский](README.ru.md)

# restic-rclone

[![image](https://github.com/extoor/restic-rclone/actions/workflows/image.yml/badge.svg)](https://github.com/extoor/restic-rclone/actions/workflows/image.yml)
[![image scan](https://github.com/extoor/restic-rclone/actions/workflows/scan.yml/badge.svg)](https://github.com/extoor/restic-rclone/actions/workflows/scan.yml)
[![checks](https://github.com/extoor/restic-rclone/actions/workflows/checks.yml/badge.svg)](https://github.com/extoor/restic-rclone/actions/workflows/checks.yml)
[![upstream](https://github.com/extoor/restic-rclone/actions/workflows/upstream.yml/badge.svg)](https://github.com/extoor/restic-rclone/actions/workflows/upstream.yml)
[![license](https://img.shields.io/github/license/extoor/restic-rclone)](LICENSE)

[restic](https://restic.net) і [rclone](https://rclone.org) в одному невеликому образі, зібрані з офіційних релізів
без відомих вразливостей HIGH / CRITICAL, працюють не від root. Для резервних копій у сховища, до яких restic
звертається через rclone (Google Drive та інші), і для `restic copy` з одного репозиторію в інший.

Образ: `ghcr.io/extoor/restic-rclone`, linux/amd64.

## Відмінності від офіційних образів

| | офіційні | цей образ |
|---|---|---|
| Програми | по одній в образі; в образі restic немає rclone | обидві |
| Збірка | старіший Go і модулі з відомими вразливостями | актуальний Go, виправлені модулі ([overrides/](overrides)), базові образи закріплені за digest |
| Користувач | root | 65532:65532, працює з кореневою файловою системою лише для читання |
| Вміст | FUSE, клієнт ssh | shell і `jq` для скриптів; без FUSE (`restic mount`) і без ssh (sftp) |

Образу для arm64 поки немає: в Alpine aarch64 ще немає виправленого busybox (CVE-2026-124747).

## Використання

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

Точка входу: `restic`; для скрипта використовуйте `--entrypoint sh`. Шляхи для запису: `/tmp` і `RESTIC_CACHE_DIR`.

## Теги

- `<версія restic>-sec`, `<версія restic>-sec-r<n>` для перезбірки зі змінами тут, зокрема з новим rclone (див.
  [CHANGELOG.md](CHANGELOG.md)); закріплюйте разом із digest;
- `latest` і `sha-<commit>` з `main`; `weekly-<дата>` із щотижневої перезбірки (актуальні пакети Alpine).

## Як збирається і перевіряється

- `upstream.env` закріплює релізи та їхні коміти; `fetch-upstream.sh` клонує їх у `./src`, перевіряє коміти і
  зупиняється, якщо змінився офіційний Dockerfile або ліцензія (копії в `upstream/`).
- `test.yml` (кожен pull request і push): збірка, trivy (будь-яка HIGH / CRITICAL зупиняє), користувач, версії та
  запуск з обмеженнями без мережі: копія, `restic copy` через rclone, відновлення, порівняння з джерелом.
- `image.yml` публікує з `main` з атестацією походження і SBOM та створює git-тег релізу; `scan.yml` щодня сканує
  `latest`; `upstream.yml` щодня шукає нові релізи.

Новий офіційний реліз: вкажіть версію, коміт і `REVISION` в `upstream.env`, запустіть `./fetch-upstream.sh`, додайте
запис у CHANGELOG, зробіть push.

Політика конфіденційності: [PRIVACY.uk.md](PRIVACY.uk.md).

## Ліцензія

Файли цього репозиторію: MIT ([LICENSE](LICENSE)). restic: BSD-2-Clause ([ліцензія](upstream/restic/LICENSE)), rclone:
MIT ([ліцензія](upstream/rclone/COPYING)); обидві є в образі в `/usr/share/doc/`.
