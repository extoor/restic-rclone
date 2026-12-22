**English** | [Українська](README.uk.md) | [Русский](README.ru.md)

# restic-rclone

[![image](https://github.com/extoor/restic-rclone/actions/workflows/image.yml/badge.svg)](https://github.com/extoor/restic-rclone/actions/workflows/image.yml)
[![image scan](https://github.com/extoor/restic-rclone/actions/workflows/scan.yml/badge.svg)](https://github.com/extoor/restic-rclone/actions/workflows/scan.yml)
[![checks](https://github.com/extoor/restic-rclone/actions/workflows/checks.yml/badge.svg)](https://github.com/extoor/restic-rclone/actions/workflows/checks.yml)
[![upstream](https://github.com/extoor/restic-rclone/actions/workflows/upstream.yml/badge.svg)](https://github.com/extoor/restic-rclone/actions/workflows/upstream.yml)
[![license](https://img.shields.io/github/license/extoor/restic-rclone)](LICENSE)

[restic](https://restic.net) and [rclone](https://rclone.org) in one small image, built from the upstream releases
without known HIGH / CRITICAL vulnerabilities, run as a non-root user. For backups to storage that restic reaches
through rclone (Google Drive and others) and for `restic copy` from one repository to another.

Image: `ghcr.io/extoor/restic-rclone`, linux/amd64.

## What differs from upstream

| | upstream | this image |
|---|---|---|
| Programs | one per image; the restic image has no rclone | both |
| Build | older Go and modules with known vulnerabilities | current Go, fixed modules ([overrides/](overrides)), base images pinned by digest |
| User | root | 65532:65532, works on a read-only root file system |
| Contents | FUSE, ssh client | shell and `jq` for scripts; no FUSE (`restic mount`) and no ssh (sftp) |

No arm64 image yet: Alpine aarch64 has no fixed busybox (CVE-2026-124747).

## Usage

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

The entrypoint is `restic`; for a script use `--entrypoint sh`. Writable paths: `/tmp` and `RESTIC_CACHE_DIR`.

## Tags

- `<restic version>-sec`, `<restic version>-sec-r<n>` for a rebuild with changes here, a new rclone included (see
  [CHANGELOG.md](CHANGELOG.md)); pin it with its digest;
- `latest` and `sha-<commit>` from `main`; `weekly-<date>` from the weekly rebuild (current Alpine packages).

## How it is built and checked

- `upstream.env` pins the releases and their commits; `fetch-upstream.sh` clones them into `./src`, checks the commits
  and stops when upstream's Dockerfile or license changed (copies in `upstream/`).
- `test.yml` (every pull request and push): build, trivy (any HIGH / CRITICAL fails), user, versions, and a hardened
  run without network: backup, `restic copy` through rclone, restore, comparison with the source.
- `image.yml` publishes from `main` with provenance attestation and SBOM and creates the release git tag; `scan.yml`
  scans `latest` daily; `upstream.yml` looks for new releases daily.

New upstream release: set version, commit and `REVISION` in `upstream.env`, run `./fetch-upstream.sh`, add a CHANGELOG
entry, push.

Privacy policy: [PRIVACY.md](PRIVACY.md).

## License

The files of this repository: MIT ([LICENSE](LICENSE)). restic: BSD-2-Clause ([license](upstream/restic/LICENSE)),
rclone: MIT ([license](upstream/rclone/COPYING)); both are in the image under `/usr/share/doc/`.
