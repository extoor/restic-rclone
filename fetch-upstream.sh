#!/bin/sh
# Fetches the upstream sources of upstream.env into ./src/restic and ./src/rclone (git-ignored), checks the pinned
# commits and that upstream's image files and licenses are still the ones this build replaces (copies in upstream/).
# Usage: ./fetch-upstream.sh
set -eu
cd "$(dirname "$0")"

restic='' restic_commit='' rclone='' rclone_commit=''
release=$(./release-tag.sh)
eval "$release"

# fetch <name> <version> <commit> <file compared with upstream/<name>/>...
fetch() {
  name=$1 version=$2 commit=$3; shift 3
  git -c advice.detachedHead=false clone --quiet --depth 1 --branch "v$version" \
    "https://github.com/$name/$name.git" "src/$name"
  got=$(git -C "src/$name" rev-parse HEAD)
  if [ "$got" != "$commit" ]; then
    echo "$name tag v$version is commit $got, expected $commit (upstream.env)" >&2
    exit 1
  fi
  for f in "$@"; do
    if ! diff -u "upstream/$name/${f##*/}" "src/$name/$f" >&2; then
      echo "$name $version: $f differs from the copy in upstream/$name/: port the change, then copy the file" >&2
      exit 1
    fi
  done
  echo "upstream $name $version ($commit) in ./src/$name"
}

rm -rf src
fetch restic "$restic" "$restic_commit" docker/Dockerfile.release LICENSE
fetch rclone "$rclone" "$rclone_commit" Dockerfile COPYING
