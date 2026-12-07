#!/usr/bin/env bash
# Scan a text file for banned words/patterns. Exit 1 if any hit.
# Skips lines containing "lint-ok", fenced code blocks and inline `code`.
# Skipped text is blanked, not removed, so reported line numbers match the file.
set -u
file="${1:?usage: lint.sh <file>}"
dir="$(cd "$(dirname "$0")/.." && pwd)"
hits=0

body="$(awk '
  /^[[:space:]]*(```|~~~)/ { fence = !fence; print ""; next }
  fence || /lint-ok/       { print ""; next }
  { gsub(/`[^`]*`/, ""); print }
' "$file")"

# Banned words/phrases: every `backticked` term in banned-words.md
while IFS= read -r term; do
  [ -z "$term" ] && continue
  out="$(printf '%s\n' "$body" | grep -n -i -w -F -- "$term" || true)"
  if [ -n "$out" ]; then
    echo "[word] '$term':"; printf '%s\n' "$out" | sed 's/^/  /'; hits=1
  fi
done < <(grep -o '`[^`]*`' "$dir/banned-words.md" | tr -d '`' | sort -u)

check() { # label, ERE
  local out
  out="$(printf '%s\n' "$body" | grep -n -i -E -- "$2" || true)"
  if [ -n "$out" ]; then echo "[pattern] $1:"; printf '%s\n' "$out" | sed 's/^/  /'; hits=1; fi
}

check "contrast framing" "not (just|only|merely)[^.]{0,60}(but|,)|it'?s not [^.]{1,60}, it'?s"
check "whether-you're" "whether you('| a)re"
check "stock openers" "here'?s the (thing|kicker|catch)|the truth is|let'?s be honest|ever wondered"
check "closing restate" "^(in conclusion|overall|ultimately|to sum up)[,:]"
check "emoji in heading/bullet" "^(#+|[-*]) .*[☀-➿🌀-🫿]"

dashes="$(printf '%s\n' "$body" | grep -o '—' | wc -l | tr -d ' ')"
if [ "$dashes" -gt 1 ]; then echo "[pattern] em dashes: $dashes (max 1)"; hits=1; fi

[ "$hits" -eq 0 ] && echo "lint clean" || { echo "lint FAILED"; exit 1; }
