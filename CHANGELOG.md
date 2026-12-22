# Changelog

One entry per image release tag (`<restic version>-sec[-r<n>]`, see upstream.env); the top one must match upstream.env
(checked by the checks workflow).

## 0.20.0-sec

2026-12-22

- First build: restic 0.20.0 (commit 9c88ff7) and rclone 1.76.1 (commit 90b51bb) with Go 1.27.5 and golang.org/x/net
  v0.64.0 on Alpine 3.25.1 with current packages, runs as 65532:65532, linux/amd64. Findings HIGH / CRITICAL by trivy in
  the upstream images: restic 0.20.0: 19, rclone 1.75.1: 32.
