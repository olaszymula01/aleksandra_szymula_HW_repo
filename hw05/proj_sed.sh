#!/usr/bin/env bash
# HW05: sed pipelines & text cleaning (TSV)
# Single-file pipeline that:
#  - Finds a product_id with HTML-containing reviews
#  - Extracts review_body for that product
#  - Cleans text with sed (HTML -> punctuation -> stopwords -> whitespace)
#  - Tokenizes and counts tokens -> tokens_top.tsv
#  - Generates a wordcloud.png (via Python + PIL if available)
#
# Assumptions:
#  - reviews.tsv is a simple tab-separated file with header and columns:
#    marketplace customer_id review_id product_id product_parent product_title product_category star_rating helpful_votes total_votes vine verified_purchase review_headline review_body review_date
#  - No embedded tabs inside fields.
#  - Tools available: sed, cut, grep, sort, uniq, head, tail, tr, wc, tee, python.

# === Edit these ===
INPUT_TSV="../reviews.tsv"   # path to the TSV on the IBM machine

set -euo pipefail

mkdir -p hw05
cd hw05

echo "HW05: starting…"

echo "[0/4] Choose a product (search for reviews containing HTML tags)..."

# Strategy:
#  - skip header, keep cols 4 (product_id) & 14 (review_body)
#  - find rows where review_body contains '<' (a simple heuristic for HTML tags)
#  - count occurrences per product_id and pick a product with multiple such reviews
#
# Note: this prints the top candidates to stdout and writes the chosen product_id to product_id.txt.
#
# Command explanation is intentionally included in the script (as required).

if [ ! -f "../${INPUT_TSV}" ] && [ ! -f "${INPUT_TSV}" ]; then
  echo "ERROR: ${INPUT_TSV} not found in current or parent directory. Please place reviews.tsv here."
  exit 1
fi

if [ -f "../${INPUT_TSV}" ]; then
  DATA="../${INPUT_TSV}"
else
  DATA="${INPUT_TSV}"
fi

# Show top product_ids whose review bodies contain '<' (HTML tags). This helps us pick a product that meets the requirement.
echo "Top product_id candidates with HTML in review_body (count, product_id):"
tail -n +2 "${DATA}" \
  | cut -f4,14 \
  | grep -i '<' \
  | cut -f1 \
  | sort \
  | uniq -c \
  | sort -nr \
  | head -n 10 \
  | tee candidates_with_html.txt

# Choose the top candidate automatically and write it to product_id.txt
head -n 1 candidates_with_html.txt \
  | sed -E 's/^[[:space:]]*([0-9]+)[[:space:]]+(.*)$/\2/' > hw05/product_id.txt

PRODUCT_ID=$(< hw05/product_id.txt)
echo "Selected PRODUCT_ID=${PRODUCT_ID} (written to product_id.txt)"

echo "[1/4] Extract review_body for product_id=${PRODUCT_ID} …"

# Extract rows matching PRODUCT_ID in column 4 (product_id), then keep col 14 (review_body).
# Skip header with tail -n +2.
# Save one review_body per line to review_body_raw.txt
tail -n +2 "${DATA}" \
  | cut -f4,14 \
  | grep -F "${PRODUCT_ID}" \
  | cut -f2 \
  > review_body_raw.txt

# Basic sanity checks
echo "  - extracted $(wc -l < review_body_raw.txt) review lines for product ${PRODUCT_ID}"
echo "  - sample (first 3 review bodies):"
head -n 3 review_body_raw.txt | sed -n '1,3p' | sed 's/^/    /'

echo "[2/4] Clean review text with sed (HTML → punct → stopwords → whitespace)…"

# Step A: Strip HTML tags (including self-closing like <br />)
#         Replace any <...> sequence with nothing.
# Keep each sed step separate for clarity.

# We'll produce review_body_clean.txt
cat review_body_raw.txt \
  | sed -E 's/<[^>]*>//g' \
  > review_step1_strip_html.txt

# Step B: Remove punctuation: commas, dots (periods), semicolons.
# (Specifically requested: commas, dots, semicolons.)
cat review_step1_strip_html.txt \
  | sed -E 's/[,.;]//g' \
  > review_step2_remove_punct.txt

# Step C: Remove whole-word stopwords (case-insensitive):
#   and or if in it the a an
# We remove whole words only, preserving surrounding whitespace.
# Use a regex replacement that keeps surrounding spaces to avoid joining words incorrectly.
cat review_step2_remove_punct.txt \
  | sed -E 's/(^|[[:space:]])(and|or|if|in|it|the|a|an)([[:space:]]|$)/\1\3/Ig' \
  > review_step3_remove_stopwords.txt

# Step D: Normalize whitespace: trim leading/trailing; collapse internal runs to a single space
cat review_step3_remove_stopwords.txt \
  | sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//; s/[[:space:]]+/ /g' \
  > review_body_clean.txt

echo "  - created review_body_clean.txt with $(wc -l < review_body_clean.txt) lines"

echo "[3/4] Tokenize & count → tokens_top.tsv…"

# Tokenize: split on non-alphanumerics to one token per line, lowercase tokens
# We'll use tr to split non-alphanumerics to newlines, then filter empty, lowercase, sort & count.
# Then format uniq -c output to token<TAB>count using sed.

cat review_body_clean.txt \
  | tr '[:upper:]' '[:lower:]' \
  | tr -cs '[:alnum:]' '\n' \
  | sed '/^$/d' \
  | sort \
  | uniq -c \
  | sort -rn \
  | sed -E 's/^[[:space:]]*([0-9]+)[[:space:]]+(.+)$/\2\t\1/' \
  > tokens_top.tsv

echo "  - tokens_top.tsv written (token<TAB>count). Top 10 tokens:"
head -n 10 tokens_top.tsv | sed -n '1,10p' | sed 's/^/    /'

echo "[4/4] Build wordcloud.png from tokens_top.tsv (Python fallback)..."

# Attempt to create a simple word cloud PNG using Python + PIL.
# This script draws the top N tokens with sizes proportional to counts, placed randomly.

python3 - <<'PY' || true
import sys
from pathlib import Path

fn = Path("tokens_top.tsv")
if not fn.exists():
    print("tokens_top.tsv not found; skipping wordcloud generation.", file=sys.stderr)
    sys.exit(0)

# Read top tokens (limit to top 200 to avoid overcrowding)
pairs = []
with fn.open(encoding="utf-8") as f:
    for i, line in enumerate(f):
        if i >= 200:
            break
        line = line.strip()
        if not line:
            continue
        try:
            token, count = line.split("\t")
            count = int(count)
            pairs.append((token, count))
        except Exception as e:
            continue

if not pairs:
    print("No tokens to draw; skipping wordcloud generation.", file=sys.stderr)
    sys.exit(0)

try:
    from PIL import Image, ImageDraw, ImageFont
    import random, math
except Exception as e:
    print("Pillow not available. To auto-generate wordcloud.png install Pillow, e.g.:",
          "   python3 -m pip install --user pillow",
          "Or generate a cloud manually (WordItOut etc.).", sep="\n", file=sys.stderr)
    sys.exit(0)

# Basic image parameters
W, H = 1200, 800
img = Image.new("RGB", (W, H), "white")
draw = ImageDraw.Draw(img)

# Determine font sizes scaled by count
counts = [c for (_, c) in pairs]
minc, maxc = min(counts), max(counts)
def scale_size(c):
    if maxc == minc:
        return 20
    return int(14 + (c - minc) / (maxc - minc) * 140)

# attempt to use a default truetype font if available
try:
    font_path = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
    font = ImageFont.truetype(font_path, 20)
except Exception:
    font = ImageFont.load_default()

occupied = []  # list of bounding boxes to avoid heavy overlap

for token, count in pairs:
    size = scale_size(count)
    try:
        fnt = ImageFont.truetype(font.path, size) if hasattr(font, "path") else ImageFont.load_default()
    except Exception:
        fnt = ImageFont.load_default()
    w, h = draw.textsize(token, font=fnt)
    # random placement with limited trials to avoid overlaps
    placed = False
    for _ in range(200):
        x = random.randint(0, max(0, W - w))
        y = random.randint(0, max(0, H - h))
        box = (x, y, x + w, y + h)
        # check overlap
        ok = True
        for ob in occupied:
            # simple bbox overlap test
            if not (box[2] < ob[0] or box[0] > ob[2] or box[3] < ob[1] or box[1] > ob[3]):
                ok = False
                break
        if ok:
            # choose random gray shade for variety
            shade = int(40 + 160 * random.random())
            draw.text((x, y), token, fill=(shade, shade, shade), font=fnt)
            occupied.append(box)
            placed = True
            break
    if not placed:
        # if cannot place without overlap, just draw at random overlapping position
        x = random.randint(0, max(0, W - w))
        y = random.randint(0, max(0, H - h))
        draw.text((x, y), token, fill="black", font=fnt)

out = Path("wordcloud.png")
img.save(out)
print("  - wordcloud.png created ({} tokens)".format(len(pairs)))
PY

echo "Done. Outputs in $(pwd):"
echo "  - product_id.txt         (selected product id)"
echo "  - review_body_raw.txt    (raw extracted review bodies column 14)"
echo "  - review_body_clean.txt  (after sed cleaning)"
echo "  - tokens_top.tsv         (token<TAB>count, sorted desc)"
echo "  - wordcloud.png          (attempted - requires Pillow)"
echo
echo "Notes:"
echo " - If the Python/Pillow block failed because Pillow is not installed, install it (pip) or"
echo "   create a wordcloud manually at https://worditout.com/word-cloud/create using tokens_top.tsv."


