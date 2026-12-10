#!/usr/bin/env bash
# The order of the Korean releases, and which one is Latest. A release is
# tagged v<yetone/magpie version>-ko.<n> and ordered number by number:
# v0.1.6059-ko.2 is above v0.1.6059-ko.1, v0.1.6125-ko.1 above v0.1.6059-ko.9.
# GitHub gives the mark to whichever release was published last, and the
# app's update check reads /releases/latest, so a release that went out after
# a newer one (a rerun of a failed mac job) took the mark from it: in
# yetone/magpie-releases v0.1.1255 on 10-15, v0.1.1891 on 10-28, v0.1.3360
# over 3362 on 11-09.
#
#   scripts/latest.sh newest REPO          the highest published release
#   scripts/latest.sh is-newest REPO TAG   true when TAG is at least as high
#                                          as every published release, else false
#   scripts/latest.sh mark REPO            gives REPO's highest published release
#                                          the mark, when another has it
#   scripts/latest.sh before REPO TAG      the highest published release below
#                                          TAG, or nothing
#   scripts/latest.sh stable REPO VERSION  the highest published release built
#                                          on yetone/magpie VERSION or older,
#                                          or nothing
#   scripts/latest.sh pending REPO SOURCE  SOURCE's highest v*-ko.* tag when it is
#                                          above every published release of
#                                          REPO, else nothing
#
# Drafts and prereleases are left out: neither can be Latest. A tag that is
# not v<x.y.z>-ko.<n> is no Korean release and is left out too.
set -euo pipefail

KO='^v[0-9]+\.[0-9]+\.[0-9]+-ko\.[0-9]+$'

# the Korean tags among those on stdin, lowest first
ordered() {
  { grep -E "$KO" || true; } |
    sed -E 's/^v([0-9]+)\.([0-9]+)\.([0-9]+)-ko\.([0-9]+)$/\1 \2 \3 \4 &/' |
    sort -k1,1n -k2,2n -k3,3n -k4,4n | cut -d' ' -f5
}

published() {
  # gh lists the newest 100 by date, far more than ever wait at once
  gh release list -R "$1" -L 100 --exclude-drafts --exclude-pre-releases --json tagName -q '.[].tagName'
}

newest() {
  published "$1" | ordered | tail -1
}

# whether tag $1 is at least as high as tag $2
at_least() {
  [ "$(printf '%s\n%s\n' "$1" "$2" | ordered | tail -1)" = "$1" ]
}

need_tag() {
  [[ "$1" =~ $KO ]] || { echo "latest.sh: $1 is not a v<x.y.z>-ko.<n> tag" >&2; exit 2; }
}

case "${1:-}" in
newest)
  newest "$2"
  ;;
is-newest)
  need_tag "$3"
  top=$(newest "$2")
  if [ -z "$top" ] || at_least "$3" "$top"; then
    echo true
  else
    echo false
  fi
  ;;
mark)
  top=$(newest "$2")
  [ -n "$top" ] || { echo "no published release in $2"; exit 0; }
  # a repo with no Latest answers 404
  now=$(gh api "repos/$2/releases/latest" -q .tag_name 2>/dev/null || true)
  if [ "$now" = "$top" ]; then
    echo "$top is Latest in $2"
  else
    echo "Latest in $2 was ${now:-none}: giving the mark to $top"
    gh release edit "$top" -R "$2" --latest >/dev/null
  fi
  ;;
before)
  need_tag "$3"
  list=$(published "$2")
  { printf '%s\n' "$list"; echo "$3"; } | ordered |
    awk -v t="$3" '$0 == t && !done { if (p != "") print p; done = 1 } { p = $0 }'
  ;;
stable)
  [[ "$3" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "latest.sh: $3 is not an x.y.z version" >&2; exit 2; }
  list=$(published "$2")
  printf '%s\n' "$list" | ordered | awk -v v="$3" '
    BEGIN { split(v, w, ".") }
    {
      split(substr($0, 2), p, /[.-]/)
      if (p[1] + 0 < w[1] + 0 || (p[1] + 0 == w[1] + 0 && (p[2] + 0 < w[2] + 0 || (p[2] + 0 == w[2] + 0 && p[3] + 0 <= w[3] + 0))))
        pick = $0
    }
    END { if (pick != "") print pick }'
  ;;
pending)
  refs=$(gh api --paginate "repos/$3/git/matching-refs/tags/v" -q '.[].ref')
  src=$(printf '%s\n' "$refs" | sed 's#^refs/tags/##' | ordered | tail -1)
  [ -n "$src" ] || exit 0
  top=$(newest "$2")
  if [ -z "$top" ] || ! at_least "$top" "$src"; then
    echo "$src"
  fi
  ;;
*)
  echo "usage: $0 newest|is-newest|mark|before|stable|pending REPO [TAG|VERSION|SOURCE]" >&2
  exit 2
  ;;
esac
