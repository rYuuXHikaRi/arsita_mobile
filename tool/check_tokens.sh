#!/usr/bin/env bash
# Token guard: no hardcoded colours, sizes, radii, durations or Indonesian text in lib/ui.
#
#   tool/check_tokens.sh                  check against tool/token_baseline.txt
#   tool/check_tokens.sh --list           also print every violation line
#   tool/check_tokens.sh --write-baseline rewrite the baseline from the current counts
#
# Rules (see .agents/reboot/03-kit/README.md, "Token rules"):
#   - a file's violation count may never go up from its baseline entry;
#   - a file with no baseline entry must have zero;
#   - lib/ui/core/themes/, lib/ui/core/strings/ and *_strings.dart are exempt (they are where
#     tokens and text live);
#   - files listed in tool/token_allowlist.txt are skipped; every entry needs a reason.
#
# What counts as a violation (one per match):
#   Color(0x..), Color.fromARGB/fromRGBO, Colors.<name> except Colors.transparent,
#   fontSize:, BorderRadius.circular(<number>), Duration(milliseconds ...),
#   EdgeInsets.all/symmetric/only/fromLTRB with a non-zero number literal argument,
#   SizedBox with width:/height: number literal,
#   quoted Indonesian-looking text (heuristic: a quoted literal that has a letter and either a
#   space or a capital first letter, outside comments, imports and identifier-like strings).
#
# ARSITA_TOKEN_ROOT overrides the repository root (used by the self-check test).
set -euo pipefail

root="${ARSITA_TOKEN_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
baseline="$root/tool/token_baseline.txt"
allowlist="$root/tool/token_allowlist.txt"
mode="${1:-check}"

# Prints "<count>\t<line>:<kind>" lines for one file.
scan_file() {
  perl -0777 -ne '
    my $src = $_;
    $src =~ s{(^|\s)//[^\n]*}{$1}mg;   # comments never count (newlines are kept, so line numbers hold)
    $src =~ s{/\*.*?\*/}{my $c = $&; $c =~ s/[^\n]//g; $c}gse;
    my @out;
    my $line = sub { my $pos = shift; return 1 + (substr($src, 0, $pos) =~ tr/\n//); };
    sub add { push @out, [@_]; }
    while ($src =~ /Color\(0x/g) { add($line->($-[0]), "Color(0x") }
    while ($src =~ /Color\.from(?:ARGB|RGBO)\(/g) { add($line->($-[0]), "Color.from") }
    while ($src =~ /(?<![A-Za-z])Colors\.(?!transparent\b)[A-Za-z0-9]+/g) { add($line->($-[0]), "Colors.") }
    while ($src =~ /\bfontSize:/g) { add($line->($-[0]), "fontSize") }
    while ($src =~ /BorderRadius\.circular\(\s*(?:[1-9]|0\.[0-9]*[1-9])/g) { add($line->($-[0]), "BorderRadius.circular") }
    while ($src =~ /Duration\(\s*milliseconds/g) { add($line->($-[0]), "Duration(milliseconds") }
    while ($src =~ /EdgeInsets\.(?:all|symmetric|only|fromLTRB)\(([^)]*)\)/g) {
      my ($pos, $args) = ($-[0], $1);
      add($line->($pos), "EdgeInsets") if $args =~ /(?:^|[\s(:,])(?:[1-9][0-9]*(?:\.[0-9]+)?|0\.[0-9]*[1-9])(?=[\s,)]|$)/;
    }
    while ($src =~ /SizedBox\(([^)]*)\)/g) {
      my ($pos, $args) = ($-[0], $1);
      add($line->($pos), "SizedBox") if $args =~ /(?:width|height):\s*(?:[1-9]|0\.[0-9]*[1-9])/;
    }
    my $n = 0;
    for my $text (split /\n/, $src) {
      $n++;
      next if $text =~ /^\s*(?:\/\/|import |export |part )/;
      while ($text =~ /(\x27|")((?:(?!\1)[^\\\n]|\\.)*)\1/g) {
        my $s = $2;
        (my $plain = $s) =~ s/\$\{[^}]*\}|\$[A-Za-z_][A-Za-z0-9_]*//g;   # interpolations are not text
        next unless $plain =~ /[A-Za-z]/;
        next if $s =~ /^[a-z0-9_.\-\/:]+$/;           # identifiers, keys, paths
        next if $s =~ /^(?:package:|dart:|assets\/|\/)/;
        next unless $s =~ / / || $s =~ /^[A-Z]/;
        add($n, "text");
      }
    }
    print "$_->[0]\t$_->[1]\n" for sort { $a->[0] <=> $b->[0] } @out;
  ' "$1"
}

is_exempt() {
  case "$1" in
    lib/ui/core/themes/*|lib/ui/core/strings/*|*_strings.dart) return 0 ;;
  esac
  return 1
}

allowed_files() {
  [ -f "$allowlist" ] || return 0
  grep -vE '^\s*(#|$)' "$allowlist" | cut -d'|' -f1 | sed 's/[[:space:]]*$//'
}

# Every allowlist entry needs a reason.
if [ -f "$allowlist" ]; then
  while IFS= read -r entry; do
    case "$entry" in ''|'#'*) continue ;; esac
    reason="${entry#*|}"
    if [ "$reason" = "$entry" ] || [ -z "${reason//[[:space:]]/}" ]; then
      echo "FAIL: token_allowlist.txt entry has no reason: $entry" >&2
      exit 1
    fi
  done < "$allowlist"
fi

mapfile -t allow < <(allowed_files)
declare -A counts=() details=()
cd "$root"
while IFS= read -r file; do
  rel="${file#./}"
  is_exempt "$rel" && continue
  skip=0
  for a in "${allow[@]:-}"; do [ "$a" = "$rel" ] && skip=1; done
  [ "$skip" = 1 ] && continue
  out="$(scan_file "$rel")"
  [ -z "$out" ] && continue
  counts["$rel"]="$(printf '%s\n' "$out" | wc -l)"
  details["$rel"]="$out"
done < <(find lib/ui -name '*.dart' | sort)

if [ "$mode" = "--write-baseline" ]; then
  {
    echo "# Violations per file when the guard was introduced (F0). Counts may only go down."
    echo "# Regenerate with: tool/check_tokens.sh --write-baseline (human only, after review)."
    for f in $(printf '%s\n' "${!counts[@]}" | sort); do echo "$f ${counts[$f]}"; done
  } > "$baseline"
  echo "Wrote $baseline (${#counts[@]} files)."
  exit 0
fi

declare -A base=()
if [ -f "$baseline" ]; then
  while read -r f n; do
    case "$f" in ''|'#'*) continue ;; esac
    base["$f"]="$n"
  done < "$baseline"
fi

fail=0
for f in $(printf '%s\n' "${!counts[@]}" | sort); do
  have="${counts[$f]}"
  allowed="${base[$f]:-0}"
  if [ "$have" -gt "$allowed" ]; then
    fail=1
    echo "FAIL: $f has $have hardcoded values, allowed $allowed:" >&2
    printf '%s\n' "${details[$f]}" | awk -F'\t' -v f="$f" '{ printf "  %s:%s  %s\n", f, $1, $2 }' >&2
  elif [ "$mode" = "--list" ]; then
    echo "$f: $have (allowed $allowed)"
    printf '%s\n' "${details[$f]}" | awk -F'\t' -v f="$f" '{ printf "  %s:%s  %s\n", f, $1, $2 }'
  fi
done

if [ "$fail" = 1 ]; then
  echo "Use AppColors, AppText, AppSpacing, AppRadii, AppSizes, AppMotion or the strings files." >&2
  exit 1
fi
echo "OK: token guard passed (${#counts[@]} files with baseline violations)."
