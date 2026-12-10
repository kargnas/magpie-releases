#!/usr/bin/env bash
# Checks scripts/notes.sh against a fake gh on PATH: nothing reaches the
# network.
#
#   scripts/notes-test.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
NOTES="$ROOT/scripts/notes.sh"
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
fail() { echo "FAIL: $*" >&2; exit 1; }

# the fake: this repo's published tags from $T/tags (for latest.sh before),
# yetone/magpie-releases' release list from $T/page.<n> (an empty list past
# the last), each call recorded in $T/calls; $T/broken makes the list fail
cat > "$T/gh" <<'EOF'
#!/usr/bin/env bash
d="$(dirname "$0")"
echo "$*" >> "$d/calls"
case "$1 $2" in
  "release list") cat "$d/tags" ;;
  "api repos/yetone/magpie-releases/releases?"*)
    [ ! -e "$d/broken" ] || { echo "HTTP 502" >&2; exit 1; }
    p="${2##*page=}"
    if [ -f "$d/page.$p" ]; then cat "$d/page.$p"; else echo '[]'; fi ;;
  *) echo "fake gh: $*" >&2; exit 1 ;;
esac
EOF
chmod +x "$T/gh"
export PATH="$T:$PATH"
R=kargnas/magpie-releases

# releases v0.1.<from> down to v0.1.<to>, newest first as GitHub lists them,
# each with notes shaped as yetone/magpie-releases' are; $3 pads each body
releases() {
  jq -n --argjson from "$1" --argjson to "$2" --argjson pad "${3:-0}" '[range($from; $to - 1; -1) | {
    tag_name: "v0.1.\(.)", draft: false,
    body: "## Improvements\n\n- change \(.)\n\("x" * $pad)\n\n```sh\n# a comment, not a heading\n```\n\n### Install\n\nDownload from [usemagpie.ai](https://usemagpie.ai), or `curl -fsSL https://usemagpie.ai/install.sh | sh`. An installed magpie updates itself.\n\n- **macOS (Apple Silicon):** `magpie-darwin-arm64.dmg`\n- **Terminal only:** `magpie-cli-<os>-<arch>`\n\nThanks to helper\(.), whose reports and code went into this release.\r\n\n<!-- lang:zh -->\n\n## 改进\n\n- 中文 \(.)\n"
  }]'
}
tags() { printf '%s\n' "$@" > "$T/tags"; }
run() { rm -rf "$T/out"; : > "$T/calls"; "$NOTES" "$@" "$R" "$T/out" > "$T/log" 2>&1 || fail "notes.sh exited $? ($*): $(cat "$T/log")"; C="$T/out/changelog.md"; }

# page 1: 6160 to 6061, page 2: 6060 to 5961, with a draft and stray tags on it
releases 6160 6061 > "$T/page.1"
releases 6060 5961 | jq '. + [{tag_name: "v0.1.6058", draft: true, body: "DRAFT"}, {tag_name: "nightly", draft: false, body: "NIGHTLY"}]' > "$T/page.2"

# 1. the first Korean release: its own yetone version's notes alone
: > "$T/tags"
run 0.1.6059-ko.1
head -1 "$C" | grep -qF 'yetone/magpie [v0.1.6059](https://github.com/yetone/magpie-releases/releases/tag/v0.1.6059) 기반 한국어판입니다.' || fail "header: $(head -1 "$C")"
[ "$(grep -c '^## v0\.1\.' "$C")" = 1 ] && grep -qx '## v0.1.6059' "$C" || fail "not 6059 alone: $(grep '^## v' "$C")"
grep -qx '### Improvements' "$C" || fail "headings not a level down"
grep -qx '# a comment, not a heading' "$C" || fail "a line in code was changed"
grep -qx 'Thanks to helper6059, whose reports and code went into this release.' "$C" || fail "the thanks line is gone"
! grep -q $'\r' "$C" || fail "a CR was kept"
! grep -qF 'usemagpie.ai' "$C" || fail "yetone's install section was kept"
! grep -qF 'lang:zh' "$C" && ! grep -qF '中文' "$C" || fail "the Chinese part was kept"
! grep -qF 'DRAFT' "$C" || fail "a draft was taken"
grep -qx '## 설치' "$C" || fail "no install section"
grep -qF "(https://github.com/$R/releases/download/v0.1.6059-ko.1/magpie-darwin-arm64.dmg)" "$C" || fail "install links are not this release's"
grep -qF "brew tap $R https://github.com/$R" "$C" || fail "no tap"
grep -qF 'page=2' "$T/calls" && ! grep -qF 'page=3' "$T/calls" || fail "pages read: $(cat "$T/calls")"

# 2. after a Korean release: every yetone version above its own, newest first,
# across the page boundary
tags v0.1.6056-ko.1 v0.1.6040-ko.1
run 0.1.6062-ko.1
[ "$(grep '^## v0\.1\.' "$C" | tr '\n' ' ')" = "## v0.1.6062 ## v0.1.6061 ## v0.1.6060 ## v0.1.6059 ## v0.1.6058 ## v0.1.6057 " ] || fail "range: $(grep '^## v' "$C" | tr '\n' ' ')"
! grep -qF 'NIGHTLY' "$C" || fail "a stray tag was taken"

# 3. a rebuild on the same yetone version: no notes, a link to what changed
tags v0.1.6059-ko.1
run 0.1.6059-ko.2
! grep -q '^## v0\.1\.' "$C" || fail "notes for an empty range"
grep -qF '(https://github.com/kargnas/magpie/compare/v0.1.6059-ko.1...v0.1.6059-ko.2)' "$C" || fail "no compare link"

# 4. too long: the oldest go, the newest stay, a line links to the rest
releases 6160 6061 30000 > "$T/page.1"
tags v0.1.6100-ko.1
run 0.1.6110-ko.1
[ "$(wc -c < "$C")" -le 125000 ] || fail "body is $(wc -c < "$C") bytes"
grep -qx '## v0.1.6110' "$C" || fail "the newest was left out"
! grep -qx '## v0.1.6101' "$C" || fail "the oldest was kept"
grep -qF 'v0.1.6101부터' "$C" && grep -qF '[yetone/magpie-releases](https://github.com/yetone/magpie-releases/releases)' "$C" || fail "no line for what was left out"
grep -q '::warning::.*left out for length' "$T/log" || fail "leaving notes out was not said"
grep -qx '## 설치' "$C" || fail "no install section when cut"

# 5. a failed read fails: never notes with releases silently missing
touch "$T/broken"
if "$NOTES" 0.1.6110-ko.1 "$R" "$T/out" > "$T/log" 2>&1; then fail "a failed read wrote notes"; fi
rm "$T/broken"

# 6. a version that is not Korean is refused
if "$NOTES" 0.1.6110 "$R" "$T/out" > "$T/log" 2>&1; then fail "took 0.1.6110"; fi

echo "notes-test: ok"
