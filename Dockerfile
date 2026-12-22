# restic (github.com/restic/restic) and rclone (github.com/rclone/rclone) in one image, built from the upstream releases
# in ./src (fetch-upstream.sh) so that it has no known HIGH / CRITICAL vulnerability. Differences from upstream
# (upstream/restic/Dockerfile.release, upstream/rclone/Dockerfile):
#   - one image with both programs: restic reaches Google Drive and the like through `rclone:<remote>:<path>`;
#   - built with the current Go, pinned by digest (Dependabot proposes updates), static (CGO off), trimmed paths;
#     dependency versions of overrides/ forced over upstream's go.mod where upstream's are vulnerable;
#   - current Alpine packages; a shell and jq for backup scripts, no FUSE and no ssh client (no `restic mount`, no sftp);
#   - runs as 65532:65532 and works on a read-only root file system (writable: /tmp and RESTIC_CACHE_DIR).
# linux/amd64 only: Alpine aarch64 has no fixed busybox yet (CVE-2026-124747).
# The build context is the repository root; the upstream sources are in ./src.

FROM docker.io/library/golang:1.27.5-alpine3.25@sha256:8a75a689dd0c842764e6df05ff6d8a06fd2c2824f3668352f747bef28e6b39fa AS go
ENV CGO_ENABLED=0 GOTOOLCHAIN=local GOFLAGS="-trimpath -buildvcs=false"
COPY apply-overrides.sh overrides/ /build/

FROM go AS restic
WORKDIR /src
COPY src/restic/ ./
RUN sh /build/apply-overrides.sh /build/restic.txt && go mod verify \
    && go build -ldflags "-s -w" -o /out/restic ./cmd/restic

FROM go AS rclone
ARG RCLONE_VERSION
WORKDIR /src
COPY src/rclone/ ./
RUN test -n "$RCLONE_VERSION" \
    && sh /build/apply-overrides.sh /build/rclone.txt && go mod verify \
    && go build -tags noselfupdate -ldflags "-s -w -X github.com/rclone/rclone/fs.Version=v$RCLONE_VERSION" -o /out/rclone .

FROM docker.io/library/alpine:3.25.1@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e
RUN apk upgrade --no-cache && apk add --no-cache ca-certificates jq tzdata
COPY --from=restic /out/restic /usr/bin/restic
COPY --from=rclone /out/rclone /usr/bin/rclone
COPY upstream/restic/LICENSE /usr/share/doc/restic/LICENSE
COPY upstream/rclone/COPYING /usr/share/doc/rclone/COPYING
ENV HOME=/tmp
USER 65532:65532
ENTRYPOINT ["/usr/bin/restic"]
