#!/bin/sh
# Forces the dependency versions of an overrides file (overrides.txt) onto the Go module in the current directory:
# one `go get <module>@<version> ...` for all lines, then `go mod tidy`. Fails on a malformed line, on a line that is
# obsolete (upstream already requires that version or a newer one: delete it) and when a module does not end at the
# version asked for. Run by the Dockerfile in the upstream sources; locally: (cd src && ../apply-overrides.sh ../overrides.txt)
# Usage: apply-overrides.sh <overrides file>
set -euf
[ "$#" = 1 ] || { echo "usage: $0 <overrides file>" >&2; exit 2; }
# `<module>@<version>` per line, comments and blank lines dropped, every line checked
wanted=$(sed -e 's/#.*//' "$1" | awk '
  NF == 0 { next }
  NF != 2 || $1 !~ /^[A-Za-z0-9._~\/-]+$/ || $2 !~ /^v[0-9]+\.[0-9]+\.[0-9]+([-+][0-9A-Za-z.-]+)?$/ {
    print "bad line in overrides: " $0 > "/dev/stderr"; bad = 1; next
  }
  { print $1 "@" $2 }
  END { exit bad }')
if [ -z "$wanted" ]; then
  echo "no overrides"
  exit 0
fi
modules=$(printf '%s\n' "$wanted" | sed 's/@.*//')
# the `<module>@<version>` line of module $2 in the list $1
line_of() { printf '%s\n' "$1" | awk -F@ -v m="$2" '$1 == m'; }
# shellcheck disable=SC2086 # module paths are checked above: no blanks, no glob characters (set -f anyway)
before=$(go list -m -f '{{.Path}}@{{.Version}}' $modules)
rc=0
for w in $wanted; do
  if [ "$(line_of "$before" "${w%@*}")" = "$w" ]; then
    echo "override $w is obsolete: upstream already requires it, delete the line" >&2
    rc=1
  fi
done
[ "$rc" = 0 ] || exit 1
# shellcheck disable=SC2086
out=$(go get $wanted 2>&1) || { printf '%s\n' "$out" >&2; exit 1; }
printf '%s\n' "$out"
if printf '%s\n' "$out" | grep -q 'downgraded'; then
  echo "an override would lower a version upstream requires: delete or raise that line" >&2
  exit 1
fi
go mod tidy
# shellcheck disable=SC2086
after=$(go list -m -f '{{.Path}}@{{.Version}}' $modules)
for w in $wanted; do
  if [ "$(line_of "$after" "${w%@*}")" != "$w" ]; then
    echo "override $w not applied: $(line_of "$after" "${w%@*}")" >&2
    rc=1
  fi
done
[ "$rc" = 0 ] || exit 1
printf 'before:\n%s\nafter:\n%s\n' "$before" "$after"
