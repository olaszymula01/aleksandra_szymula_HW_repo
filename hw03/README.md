# HW03: UNIX Data Wrangling

**Name:** Aleksandra Szymula  
**Course:** CS131 — Fall 2025  
**Instructor:** Jelena Gligorijevic  

---

## Overview
This homework focused on practicing basic UNIX command-line tools for data wrangling and summarization. I used commands like `gzip`, `cut`, `sort`, `uniq -c`, `wc`, redirection (`>`), and text editors (`vi`) to explore and summarize a dataset of Amazon product reviews.

The dataset was provided on the IBM server as `reviews.tsv` (originally from `amazon_reviews_multilingual_US_v1_00.tsv.zip`). I copied it into my scratch directory and created a random 10,000-row sample that included a header.

---

## Commands Used
- `cp`, `ls`, `head`, and `wc -l` to inspect and copy the dataset.
- `shuf` and `tail -n +2` to generate a random 10K sample while keeping the header row.
- `cut` to extract specific columns for analysis (e.g., `star_rating`, `customer_id`, `product_id`, etc.).
- `sort | uniq -c | sort -nr` to create frequency tables (histograms).
- `head -n` and redirection (`>`, `>>`) to save the outputs into text files.
- `vi` to create this README file.
- `script` to capture the full terminal session into `hw03_session.txt`.

---

## Results Summary
###  Counts
- Total lines including header: **10001**  
- Total data lines excluding header: **10000**

###  Star Rating Distribution
| Rating | Count |
|---------|--------|
| 5 | 7096 |
| 4 | 1410 |
| 3 | 569 |
| 1 | 519 |
| 2 | 406 |

**Observation:** The majority of reviews (about 70%) gave 5-star ratings, showing strong positive bias in user feedback.

###  Top 10 Customers
| Reviews | Customer ID |
|----------|--------------|
| 37 | 51048555 |
| 30 | 52567415 |
| 26 | 52932081 |
| 22 | 52678050 |
| 20 | 52779944 |
| 19 | 51922459 |
| 13 | 52684657 |
| 13 | 52065727 |
| 13 | 51310395 |
| 10 | 51814776 |

**Observation:** A few customers are very active reviewers, contributing dozens of reviews each.

###  Top 10 Products
| Reviews | Product ID | Product Title |
|----------|-------------|----------------|
| 115 | 0399143904 | Rainbow Six |
| 84 | B00000DGUG | Supposed Former Infatuation Junkie |
| 84 | 0684874350 | Angela's Ashes (The Frank McCourt Memoirs) |
| 81 | 0385484518 | Tuesdays with Morrie |
| 80 | 0385493800 | The Testament |
| 75 | 0375707972 | The Reader |
| 73 | B00000ADG2 | The Miseducation Of Lauryn Hill |
| 63 | 0812550706 | Ender's Game |
| 58 | B00000IQMT | Star Wars Episode I Soundtrack |
| 58 | B00000DHRZ | Americana |

**Observation:** Books and music albums dominate the top products, showing these categories generate the most engagement.

###  Category Histogram
| Category | Count |
|-----------|--------|
| Music | 5919 |
| Books | 3956 |
| Electronics | 74 |
| Video | 32 |
| Video DVD | 19 |

**Observation:** Most reviews are concentrated in **Music** and **Books**, with only a small number in other categories.

---

## Reflection
This assignment helped reinforce my understanding of shell pipelines and text processing. I learned how to chain simple UNIX commands to perform meaningful data analysis without specialized software. Using `cut`, `sort`, and `uniq -c` effectively replaced what would normally be SQL group-by or spreadsheet pivot operations.

---

## Deliverables
All required files are included in the `hw03/` folder:
- `hw03_session.txt`
- `hw03_history.txt`
- `counts.txt`
- `hist_star_rating.txt`
- `top_customers.txt`
- `top_products.txt`
- `hist_categories.txt`
- `README.md`

---

**End of README**

