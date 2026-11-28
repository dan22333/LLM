#!/usr/bin/env bash
# Build a brief-style PDF from a markdown source using pdf_brief.css.
#   bash build_brief_pdf.sh <FILE>.md
set -euo pipefail
SRC="${1:?usage: build_brief_pdf.sh <FILE>.md [CSS]}"
[ -f "$SRC" ] || { echo "No such file: $SRC" >&2; exit 1; }
DIR="$(cd "$(dirname "$SRC")" && pwd)"
BASE="$(basename "$SRC" .md)"
OUT="$DIR/$BASE.pdf"
ASSETS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CSS="${2:-$ASSETS/pdf_brief.css}"
[ -f "$CSS" ] || { echo "No such CSS: $CSS" >&2; exit 1; }
command -v pandoc >/dev/null || { echo "pandoc not found" >&2; exit 1; }
CHROME=""
for c in "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
  "/Applications/Chromium.app/Contents/MacOS/Chromium" \
  "$(command -v google-chrome 2>/dev/null || true)" \
  "$(command -v chromium 2>/dev/null || true)"; do
  [ -n "$c" ] && [ -x "$c" ] && { CHROME="$c"; break; }
done
[ -n "$CHROME" ] || { echo "Chrome/Chromium not found" >&2; exit 1; }
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
printf '<style>\n' > "$TMP/head.html"; cat "$CSS" >> "$TMP/head.html"; printf '\n</style>\n' >> "$TMP/head.html"
pandoc "$SRC" -f gfm+tex_math_dollars -t html5 -s --katex \
  --include-in-header="$TMP/head.html" -o "$TMP/brief.html"
"$CHROME" --headless --disable-gpu --no-pdf-header-footer --virtual-time-budget=25000 \
  --print-to-pdf="$TMP/out.pdf" "file://$TMP/brief.html" >/dev/null 2>&1 || true
[ -f "$TMP/out.pdf" ] || { echo "Chrome failed to produce a PDF" >&2; exit 1; }
cp "$TMP/out.pdf" "$OUT"
echo "Built $OUT ($(wc -c < "$OUT" | tr -d ' ') bytes)"
