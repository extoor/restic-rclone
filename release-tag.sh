#!/bin/sh
# Prints the upstream releases of upstream.env and this repository's release tag as key=value lines (restic,
# restic_commit, rclone, rclone_commit, tag), for $GITHUB_OUTPUT, `eval` in fetch-upstream.sh and the checks. The single
# place where upstream.env is validated and the tag scheme is defined.
set -eu
cd "$(dirname "$0")"
# shellcheck source=upstream.env
. ./upstream.env

# check <name> <version> <commit>
check() {
  printf '%s\n' "$2" | grep -qxE '[0-9]+\.[0-9]+\.[0-9]+' || { echo "bad $1_VERSION '$2' in upstream.env" >&2; exit 1; }
  printf '%s\n' "$3" | grep -qxE '[0-9a-f]{40}' || { echo "bad $1_COMMIT '$3' in upstream.env" >&2; exit 1; }
}
check RESTIC "$RESTIC_VERSION" "$RESTIC_COMMIT"
check RCLONE "$RCLONE_VERSION" "$RCLONE_COMMIT"
case $REVISION in
  1) tag="$RESTIC_VERSION-sec" ;;
  [2-9] | [1-9][0-9]*) tag="$RESTIC_VERSION-sec-r$REVISION" ;;
  *) echo "bad REVISION '$REVISION' in upstream.env" >&2; exit 1 ;;
esac
echo "restic=$RESTIC_VERSION"
echo "restic_commit=$RESTIC_COMMIT"
echo "rclone=$RCLONE_VERSION"
echo "rclone_commit=$RCLONE_COMMIT"
echo "tag=$tag"
