#!/usr/bin/env bash
# Build the multi-agent survey PDF: like build_brief_pdf.sh but with a TOC.
#   bash build_survey_pdf.sh <FILE>.md [CSS]
set -euo pipefail
SRC="${1:?usage: build_survey_pdf.sh <FILE>.md [CSS]}"
[ -f "$SRC" ] || { echo "No such file: $SRC" >&2; exit 1; }
DIR="$(cd "$(dirname "$SRC")" && pwd)"
BASE="$(basename "$SRC" .md)"
OUT="$DIR/$BASE.pdf"
ASSETS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CSS="${2:-$ASSETS/pdf_brief_mas.css}"
[ -f "$CSS" ] || { echo "No such CSS: $CSS" >&2; exit 1; }
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
[ -x "$CHROME" ] || { echo "Chrome not found" >&2; exit 1; }
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
printf '<style>\n' > "$TMP/head.html"; cat "$CSS" >> "$TMP/head.html"; printf '\n</style>\n' >> "$TMP/head.html"
pandoc "$SRC" -f gfm+tex_math_dollars -t html5 -s --katex \
  --toc --toc-depth=2 \
  --include-in-header="$TMP/head.html" -o "$TMP/brief.html"
"$CHROME" --headless --disable-gpu --no-pdf-header-footer --virtual-time-budget=30000 \
  --print-to-pdf="$TMP/out.pdf" "file://$TMP/brief.html" >/dev/null 2>&1 || true
[ -f "$TMP/out.pdf" ] || { echo "Chrome failed to produce a PDF" >&2; exit 1; }
cp "$TMP/out.pdf" "$OUT"
echo "Built $OUT ($(wc -c < "$OUT" | tr -d ' ') bytes)"
