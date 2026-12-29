#!/bin/sh
set -eu
root="${1:-.}"
fail=0
err() { echo "ERROR: $*" >&2; fail=1; }
is_pinned() {
  ref="$1"
  case "$ref" in
    ""|*"$"*|*latest*|*@*) return 1 ;;
  esac
  tag="${ref##*:}"
  [ "$tag" != "$ref" ] || return 1
  echo "$tag" | grep -Eq '[0-9]' || return 1
  echo "$tag" | grep -Eiq '^(main|master|edge|nightly|stable|beta|alpha|rc|canary|dev|develop|next|current)$' && return 1
  echo "$tag" | grep -Eq '^[v]?[0-9]+(-[a-z0-9._-]+)?$' && return 1
  return 0
}
[ -f "$root/compose.yaml" ] || err "compose.yaml missing"
if [ -f "$root/compose.yaml" ]; then
  while IFS= read -r ref; do
    [ -n "$ref" ] || continue
    is_pinned "$ref" || err "unpinned compose image: $ref"
  done <<EOF
$(grep -E '^[[:space:]]+image:' "$root/compose.yaml" | sed -E 's/^[[:space:]]+image:[[:space:]]*//; s/["]//g')
EOF
fi
for df in "$root"/*/Dockerfile; do
  [ -f "$df" ] || continue
  while IFS= read -r ref; do
    [ -n "$ref" ] || continue
    [ "$ref" = "scratch" ] && continue
    is_pinned "$ref" || err "unpinned Dockerfile base: $ref in $df"
  done <<EOF
$(grep -E '^FROM[[:space:]]' "$df" | awk '{print $2}')
EOF
done
[ -f "$root/README.md" ] || err "README.md missing"
for wf in "$root"/.github/workflows/*.yml; do
  [ -f "$wf" ] || continue
  while IFS= read -r use; do
    case "$use" in
      ./*|"") : ;;
      *@v[0-9]*.[0-9]*.[0-9]*|*@[0-9a-f][0-9a-f]*) : ;;
      *) err "unpinned action: $use" ;;
    esac
  done <<EOF
$(grep -E 'uses:' "$wf" | sed -E 's/.*uses:[[:space:]]*//; s/["]//g')
EOF
done
[ "$fail" = 0 ] || exit 1
echo "Docker image checks passed."
