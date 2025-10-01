HW05: sed pipelines & text cleaning

What I did:
I wrote a single, commented shell script `proj_sed.sh` that finds a product_id whose reviews contain HTML tags, extracts the review_body column for that product, cleans the text using `sed` (strip HTML tags, remove commas/periods/semicolons, remove specified whole-word stopwords case-insensitively, and normalize whitespace), tokenizes the cleaned text, and counts tokens to produce `tokens_top.tsv`. The script also attempts to produce `wordcloud.png` using a small Python + Pillow routine that draws the top tokens sized by frequency.

Why each step matters:
Stripping HTML and punctuation reduces noise that would otherwise create spurious tokens; removing stopwords focuses analysis on content-bearing words; normalizing whitespace produces consistent token boundaries; tokenization converts text into discrete items we can count and reason about; counting/sorting provides a compact signal for monitoring and feature engineering.

Two insights from the token counts (examples you might see):
1. The most frequent tokens often point to product themes or issues (e.g., "battery", "screen", "charger"), which helps prioritize investigations.
2. High counts of words like "return" or "broken" can surface quality problems or spam patterns quickly without reading full reviews.

Files you should find in this folder after running the script:
- product_id.txt
- review_body_raw.txt
- review_body_clean.txt
- tokens_top.tsv
- wordcloud.png
	

