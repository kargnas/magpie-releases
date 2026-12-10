#!/usr/bin/env bash
# Checks scripts/latest.sh against a fake gh on PATH: nothing reaches the
# network.
#
#   scripts/latest-test.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LATEST="$ROOT/scripts/latest.sh"
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
fail() { echo "FAIL: $*" >&2; exit 1; }

# the fake: lists $T/tags (newest first, as gh does), the source's tags from
# $T/refs, answers releases/latest from $T/now and records each edit in
# $T/edits
cat > "$T/gh" <<'EOF'
#!/usr/bin/env bash
d="$(dirname "$0")"
case "$1 $2 $3" in
  "release list "*) cat "$d/tags" ;;
  "api --paginate repos/"*/git/matching-refs/*) cat "$d/refs" ;;
  "api repos/"*) [ -s "$d/now" ] && cat "$d/now" || { echo "HTTP 404" >&2; exit 1; } ;;
  "release edit "*) shift 2; echo "$*" >> "$d/edits"; printf '%s\n' "$1" > "$d/now" ;;
  *) echo "fake gh: $*" >&2; exit 1 ;;
esac
EOF
chmod +x "$T/gh"
export PATH="$T:$PATH"
R=kargnas/magpie-releases
S=kargnas/magpie

tags() { printf '%s\n' "$@" > "$T/tags"; }
refs() { printf 'refs/tags/%s\n' "$@" > "$T/refs"; }

# a rerun of an older one after newer ones went out
tags v0.1.6125-ko.1 v0.1.6059-ko.2 v0.1.6059-ko.1
[ "$(bash "$LATEST" is-newest $R v0.1.6059-ko.3)" = false ] || fail "6059-ko.3 under 6125-ko.1 is not newest"
[ "$(bash "$LATEST" is-newest $R v0.1.6125-ko.2)" = true ] || fail "6125-ko.2 over 6125-ko.1 is newest"
[ "$(bash "$LATEST" newest $R)" = v0.1.6125-ko.1 ] || fail "newest is 6125-ko.1"

# a rerun over its own published release: equal counts as newest
[ "$(bash "$LATEST" is-newest $R v0.1.6125-ko.1)" = true ] || fail "6125-ko.1 rerun is newest"

# numbers, not text: the yetone version first, then the Korean count
tags v0.1.6059-ko.9 v0.1.999-ko.1
[ "$(bash "$LATEST" is-newest $R v0.1.6125-ko.1)" = true ] || fail "6125-ko.1 over 6059-ko.9"
[ "$(bash "$LATEST" newest $R)" = v0.1.6059-ko.9 ] || fail "6059 over 999"
tags v0.1.6059-ko.10 v0.1.6059-ko.9
[ "$(bash "$LATEST" newest $R)" = v0.1.6059-ko.10 ] || fail "ko.10 over ko.9"
[ "$(bash "$LATEST" is-newest $R v0.1.6059-ko.9)" = false ] || fail "ko.9 under ko.10"
tags v0.2.0-ko.1 v0.1.9999-ko.1
[ "$(bash "$LATEST" newest $R)" = v0.2.0-ko.1 ] || fail "0.2.0 over 0.1.9999"

# a stray tag name, or a release of yetone/magpie's own numbering, is not a
# Korean release
tags vnext v0.1.7000 v0.1.6059-ko.1 v0.1.6059-ko nightly
[ "$(bash "$LATEST" newest $R)" = v0.1.6059-ko.1 ] || fail "only v<x.y.z>-ko.<n> tags count"
if bash "$LATEST" is-newest $R v0.1.7000 >/dev/null 2>&1; then fail "is-newest took a tag that is not Korean"; fi

# no release yet
: > "$T/tags"
[ "$(bash "$LATEST" is-newest $R v0.1.6059-ko.1)" = true ] || fail "the first release is newest"
bash "$LATEST" mark $R | grep -q "no published release" || fail "mark with none"
[ ! -e "$T/edits" ] || fail "mark with none edited"

# mark: the mark moves from 6059-ko.1 back to 6125-ko.1, once
tags v0.1.6059-ko.1 v0.1.6125-ko.1 v0.1.6059-ko.2
echo v0.1.6059-ko.1 > "$T/now"
bash "$LATEST" mark $R
[ "$(cat "$T/edits")" = "v0.1.6125-ko.1 -R $R --latest" ] || fail "mark moved: $(cat "$T/edits")"
bash "$LATEST" mark $R | grep -q "v0.1.6125-ko.1 is Latest" || fail "second mark"
[ "$(wc -l < "$T/edits")" -eq 1 ] || fail "mark edited a Latest release again"

# mark with no Latest at all (404)
rm -f "$T/now" "$T/edits"
bash "$LATEST" mark $R
[ "$(cat "$T/edits")" = "v0.1.6125-ko.1 -R $R --latest" ] || fail "mark from none"

# before: the release below, published or not; nothing below the lowest
tags v0.1.6125-ko.1 v0.1.6059-ko.2 v0.1.6059-ko.1
[ "$(bash "$LATEST" before $R v0.1.6125-ko.2)" = v0.1.6125-ko.1 ] || fail "before 6125-ko.2"
[ "$(bash "$LATEST" before $R v0.1.6125-ko.1)" = v0.1.6059-ko.2 ] || fail "before a published 6125-ko.1"
[ "$(bash "$LATEST" before $R v0.1.6100-ko.1)" = v0.1.6059-ko.2 ] || fail "before 6100-ko.1"
[ -z "$(bash "$LATEST" before $R v0.1.6059-ko.1)" ] || fail "nothing before the lowest"
[ -z "$(bash "$LATEST" before $R v0.1.5000-ko.1)" ] || fail "nothing before one below all"

# stable: the highest built on that yetone version or older
[ "$(bash "$LATEST" stable $R 0.1.6059)" = v0.1.6059-ko.2 ] || fail "stable at 6059"
[ "$(bash "$LATEST" stable $R 0.1.6124)" = v0.1.6059-ko.2 ] || fail "stable at 6124"
[ "$(bash "$LATEST" stable $R 0.1.7000)" = v0.1.6125-ko.1 ] || fail "stable at 7000"
[ "$(bash "$LATEST" stable $R 0.2.0)" = v0.1.6125-ko.1 ] || fail "stable at 0.2.0"
[ -z "$(bash "$LATEST" stable $R 0.1.5560)" ] || fail "no stable below every release"
tags v0.1.999-ko.1 v0.1.1000-ko.1
[ "$(bash "$LATEST" stable $R 0.1.999)" = v0.1.999-ko.1 ] || fail "stable by number, not text"

# pending: the source's highest tag, only when above every release here
tags v0.1.6059-ko.1
refs v0.1.5560 v0.1.6059-ko.1 v0.1.6059-ko.2 v0.1.6125-ko.1 v0.1.7000
[ "$(bash "$LATEST" pending $R $S)" = v0.1.6125-ko.1 ] || fail "pending 6125-ko.1"
tags v0.1.6125-ko.1 v0.1.6059-ko.1
[ -z "$(bash "$LATEST" pending $R $S)" ] || fail "nothing pending once the highest is out"
refs v0.1.6059-ko.1
[ -z "$(bash "$LATEST" pending $R $S)" ] || fail "nothing pending below the releases"
: > "$T/tags"
[ "$(bash "$LATEST" pending $R $S)" = v0.1.6059-ko.1 ] || fail "the first tag is pending"
refs v0.1.6059
[ -z "$(bash "$LATEST" pending $R $S)" ] || fail "a tag that is not Korean is not pending"

# gh failing to list fails the script: never a guess
printf '#!/usr/bin/env bash\necho "HTTP 502" >&2; exit 1\n' > "$T/gh2"
mv "$T/gh" "$T/gh.ok"; mv "$T/gh2" "$T/gh"; chmod +x "$T/gh"
if bash "$LATEST" is-newest $R v0.1.6059-ko.1 >/dev/null 2>&1; then fail "a failed list decided"; fi
if bash "$LATEST" before $R v0.1.6059-ko.1 >/dev/null 2>&1; then fail "a failed list said nothing before"; fi
if bash "$LATEST" stable $R 0.1.6059 >/dev/null 2>&1; then fail "a failed list said no stable"; fi
if bash "$LATEST" pending $R $S >/dev/null 2>&1; then fail "a failed read said nothing pending"; fi

echo "latest-test: ok"
