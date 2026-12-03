#!/usr/bin/env bash
# Prints every build() in lib/ with its length in lines, longest first.
# A build() starts at "Widget build(" and ends at the first line that closes
# it at the same indentation ("  }" or "  );" for => bodies).
cd "$(dirname "$0")/.." || exit 1
find lib -name '*.dart' | while read -r f; do
  awk -v f="$f" '
    /^  Widget build\(/ { start = NR; next }
    start && (/^  }$/ || /^  \);$/) { print NR - start + 1, f ":" start; start = 0 }
  ' "$f"
done | sort -rn
