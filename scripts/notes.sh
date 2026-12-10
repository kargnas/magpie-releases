#!/usr/bin/env bash
# The notes of one Korean release: a line naming the yetone/magpie version it
# is built on, yetone/magpie's own notes since the Korean release before it,
# then how to install this build. The app shows English and Korean users the
# part of the notes above <!-- lang:zh -->; these have no such marker, so
# they are shown whole.
#
#   scripts/notes.sh <version> <repo> <out>
#
# <version> is the Korean release (0.1.6059-ko.2), <repo> the repo it is
# published in. The yetone/magpie releases taken are those above the
# yetone/magpie version of the Korean release before it in <repo>, up to and
# with this one's; with none before it, this one's alone. Each is its notes
# above <!-- lang:zh --> without their install section, which points at
# usemagpie.ai's builds, under "## v<version>", newest first, their headings
# a level down. GitHub refuses a body over 125000 characters, so the oldest
# are left out, and linked to, until the body fits. It writes
# <out>/changelog.md.
#
# GH_TOKEN reads the releases. A failed read fails the script: notes that
# leave releases out without saying so are never published.
set -euo pipefail

VERSION="$1"
REPO="$2"
OUT="$3"
UPSTREAM=yetone/magpie-releases
SOURCE=kargnas/magpie
# bytes, which are never fewer than characters
LIMIT=125000

[[ "$VERSION" =~ ^([0-9]+\.[0-9]+\.[0-9]+)-ko\.[0-9]+$ ]] || { echo "notes.sh: $VERSION is not an x.y.z-ko.n version" >&2; exit 2; }
BASE="${BASH_REMATCH[1]}"
PREV=$("$(dirname "$0")/latest.sh" before "$REPO" "v$VERSION")
PREV_BASE=""
[ -z "$PREV" ] || PREV_BASE=$(sed -E 's/^v(.*)-ko\.[0-9]+$/\1/' <<<"$PREV")
echo "v$VERSION: yetone/magpie after ${PREV_BASE:-nothing} up to $BASE (the Korean release before: ${PREV:-none})"

T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
mkdir -p "$OUT"

# Versions compare as arrays of numbers. The release list is newest first by
# date, so a page with nothing above the bottom of the range is past it.
VER='def ver: ltrimstr("v") | split(".") | map(tonumber);
  def ours: (.draft | not) and (.tag_name | test("^v[0-9]+\\.[0-9]+\\.[0-9]+$"));
  def bottom: if $lo == null then .tag_name | ver >= $hi else .tag_name | ver > $lo end;'
hi=$(jq -cn --arg v "$BASE" '$v | split(".") | map(tonumber)')
lo=$(jq -cn --arg v "$PREV_BASE" 'if $v == "" then null else $v | split(".") | map(tonumber) end')
: > "$T/picked"
page=1
while :; do
  gh api "repos/$UPSTREAM/releases?per_page=100&page=$page" > "$T/page"
  jq -c --argjson lo "$lo" --argjson hi "$hi" "$VER"'
    .[] | select(ours and bottom and (.tag_name | ver <= $hi))
    | {tag: .tag_name, body: ((.body // "") | split("<!-- lang:zh -->")[0])}' "$T/page" >> "$T/picked"
  jq -e --argjson lo "$lo" --argjson hi "$hi" "$VER"'length == 100 and any(.[]; ours and bottom)' "$T/page" > /dev/null || break
  page=$((page + 1))
done

# One release's notes as they go here: CRs gone, the install section left
# out (a "### Install" line and the paragraph and list under it), headings
# outside code a level down, blank lines at either end trimmed.
english() {
  awk '
    { sub(/\r$/, "") }
    /^(```|~~~)/ { code = !code }
    !code && $0 == "### Install" { skip = 1; next }
    skip && ($0 == "" || /^Download from / || /^- /) { next }
    { skip = 0 }
    !code && /^#+( |$)/ && !/^######/ { $0 = "#" $0 }
    { line[++n] = $0 }
    END {
      first = 1; while (first <= n && line[first] ~ /^[ \t]*$/) first++
      last = n; while (last >= first && line[last] ~ /^[ \t]*$/) last--
      for (i = first; i <= last; i++) print line[i]
    }'
}

jq -rs 'sort_by(.tag | ltrimstr("v") | split(".") | map(tonumber)) | reverse | .[] | [.tag, (.body | @base64)] | @tsv' "$T/picked" > "$T/sorted"
n=0
while IFS=$'\t' read -r tag body; do
  printf '%s' "$body" | base64 -d | english > "$T/text"
  [ -s "$T/text" ] || continue
  n=$((n + 1))
  { printf '## %s\n\n' "$tag"; cat "$T/text"; echo; } > "$T/entry.$n"
  echo "$tag" > "$T/tag.$n"
done < "$T/sorted"
echo "$n yetone/magpie releases with notes"

FILES="https://github.com/$REPO/releases/download/v$VERSION"
file() { printf '[`%s`](%s/%s)' "$1" "$FILES" "$1"; }
{
  echo "## 설치"
  echo
  echo "설치된 magpie는 스스로 업데이트합니다. 처음 설치한다면 아래 파일을 받으세요."
  echo
  echo "- **macOS (Apple Silicon):** $(file magpie-darwin-arm64.dmg)"
  echo "- **macOS (Intel):** $(file magpie-darwin-amd64.dmg)"
  echo "- **Windows:** $(file magpie-windows-amd64.exe) (ARM: $(file magpie-windows-arm64.exe)). 서명하지 않은 파일이라 Windows가 막으면 \"추가 정보\"를 누른 뒤 \"실행\"을 누르세요."
  echo "- **Linux:** $(file magpie-linux-amd64) / $(file magpie-linux-arm64) (GTK 3과 WebKitGTK 4.1이 필요합니다)"
  echo "- **터미널 전용:** \`magpie-cli-<os>-<arch>\`"
  echo "- **Homebrew:** \`brew tap $REPO https://github.com/$REPO\` 다음 \`brew install --cask $REPO/magpie-app\` (macOS 앱) 또는 \`brew install $REPO/magpie\` (터미널 전용)"
} > "$T/install"

{
  echo "yetone/magpie [v$BASE](https://github.com/$UPSTREAM/releases/tag/v$BASE) 기반 한국어판입니다."
  echo
  if [ "$n" = 0 ] && [ "$PREV_BASE" = "$BASE" ]; then
    echo "이전 한국어판($PREV)과 yetone/magpie 버전이 같습니다. 바뀐 내용은 [${SOURCE}의 비교 화면](https://github.com/$SOURCE/compare/$PREV...v$VERSION)에서 볼 수 있습니다."
    echo
  fi
} > "$T/head"
[ "$n" != 0 ] || [ "$PREV_BASE" = "$BASE" ] || echo "::warning::$UPSTREAM has no release notes for v$BASE"

# the newest that fit, with room for the line that links to the rest
budget=$((LIMIT - $(cat "$T/head" "$T/install" | wc -c) - 1000))
kept=0
used=0
while [ "$kept" -lt "$n" ]; do
  size=$(wc -c < "$T/entry.$((kept + 1))")
  [ $((used + size)) -le "$budget" ] || break
  used=$((used + size))
  kept=$((kept + 1))
done

{
  cat "$T/head"
  for ((i = 1; i <= kept; i++)); do cat "$T/entry.$i"; done
  if [ "$kept" -lt "$n" ]; then
    echo "$(cat "$T/tag.$n")부터 $(cat "$T/tag.$((kept + 1))")까지 $((n - kept))개 릴리스의 노트는 길이 제한 때문에 넣지 않았습니다. [$UPSTREAM](https://github.com/$UPSTREAM/releases)에서 볼 수 있습니다."
    echo
  fi
  cat "$T/install"
} > "$OUT/changelog.md"
[ "$kept" = "$n" ] || echo "::warning::$((n - kept)) of $n yetone/magpie releases' notes left out for length"
echo "changelog.md: $(wc -c < "$OUT/changelog.md") bytes"
