#!/usr/bin/env bash
set -euo pipefail

# HW06: awk pipelines for Amazon reviews
# Produces out/task1.tsv ... out/task10.tsv
# Default INPUT points to the reviews.tsv you reported exists.
# If your reviews.tsv is somewhere else, run with:
#   INPUT=/path/to/reviews.tsv bash hw6_awk.sh

INPUT="${INPUT:-/mnt/scratch/CS131_jelenag/reviews.tsv}"

# script dir (out will be placed next to this script)
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT_DIR="$script_dir/out"
mkdir -p "$OUT_DIR"

if [ ! -f "$INPUT" ]; then
  echo "ERROR: input file not found: $INPUT" >&2
  exit 1
fi

echo "Using input: $INPUT"
echo "Writing results to: $OUT_DIR"

# -------------------------
# Task 1
# -------------------------
task1(){
  out="$OUT_DIR/task1.tsv"
  echo -e "review_id\tproduct_id\tproduct_category\tstar_rating\thelpful_votes\ttotal_votes" > "$out"
  awk 'BEGIN{FS="\t";OFS="\t"} NR>1{print $3,$4,$7,$8,$9,$10}' "$INPUT" >> "$out"
  echo "Wrote $out"
}

# -------------------------
# Task 2
# -------------------------
task2(){
  out="$OUT_DIR/task2.tsv"
  echo -e "review_id\tproduct_id\tproduct_category\tstar_rating\thelpful_votes\ttotal_votes" > "$out"
  awk 'BEGIN{FS="\t";OFS="\t"}
    NR>1{
      s=$14; gsub(/^ +| +$/,"",s);
      if($12=="Y" && length(s) >= 30) print $3,$4,$7,$8,$9,$10;
    }' "$INPUT" >> "$out"
  echo "Wrote $out"
}

# -------------------------
# Task 3
# -------------------------
task3(){
  tmp="$(mktemp)"
  awk 'BEGIN{FS="\t";OFS="\t"}
    NR>1{
      hv = ($9+0); tv = ($10+0);
      if(tv == 0) band="NA";
      else if(hv == 0) band="ZERO";
      else { r=hv/tv; if(r>=0.8) band="HI"; else if(r>=0.5) band="MID"; else band="LO" }
      cnt[band]++
    }
    END{ for(b in cnt) print b, cnt[b] }' "$INPUT" > "$tmp"
  out="$OUT_DIR/task3.tsv"
  echo -e "band\tcount" > "$out"
  sort -t$'\t' -nr -k2,2 "$tmp" >> "$out"
  rm -f "$tmp"
  echo "Wrote $out"
}

# -------------------------
# Task 4
# -------------------------
task4(){
  tmp="$(mktemp)"
  awk 'BEGIN{FS="\t";OFS="\t"}
    NR>1{
      pid=$4; sum[pid]+=($8+0); cnt[pid]++
    }
    END{
      for(p in cnt) if(cnt[p] >= 50){
        avg = sum[p]/cnt[p];
        printf("%s\t%d\t%.2f\n", p, cnt[p], avg);
      }
    }' "$INPUT" > "$tmp"
  out="$OUT_DIR/task4.tsv"
  echo -e "product_id\tcount\tavg_star_rating" > "$out"
  sort -t$'\t' -k3,3nr -k2,2nr "$tmp" >> "$out"
  rm -f "$tmp"
  echo "Wrote $out"
}

# -------------------------
# Task 5
# -------------------------
task5(){
  tmp="$(mktemp)"
  awk 'BEGIN{FS="\t";OFS="\t"}
    NR>1 && $12=="Y"{
      cat=$7; s=int($8);
      counts[cat,s]++; tot[cat]++
    }
    END{
      for(c in tot){
        printf("%s", c);
        for(i=1;i<=5;i++) printf(OFS "%d", counts[c,i]+0);
        printf(OFS "%d\n", tot[c]);
      }
    }' "$INPUT" > "$tmp"
  out="$OUT_DIR/task5.tsv"
  echo -e "product_category\tstar_1\tstar_2\tstar_3\tstar_4\tstar_5\ttotal" > "$out"
  sort -t$'\t' -k7,7nr "$tmp" >> "$out"
  rm -f "$tmp"
  echo "Wrote $out"
}

# -------------------------
# Task 6
# -------------------------
task6(){
  tmp="$(mktemp)"
  awk 'BEGIN{FS="\t";OFS="\t"}
    NR>1{
      m = substr($15,1,7);
      cnt[m]++; sum[m]+=($8+0)
    }
    END{
      for(m in cnt) printf("%s\t%d\t%.2f\n", m, cnt[m], sum[m]/cnt[m]);
    }' "$INPUT" > "$tmp"
  out="$OUT_DIR/task6.tsv"
  echo -e "month\tcount\tavg_star_rating" > "$out"
  sort -t$'\t' -k1,1 "$tmp" >> "$out"
  rm -f "$tmp"
  echo "Wrote $out"
}

# -------------------------
# Task 7
# -------------------------
task7(){
  tmp="$(mktemp)"
  awk 'BEGIN{FS="\t";OFS="\t"}
    NR>1 && $12=="Y"{
      body=tolower($14);
      if(body ~ /broken/) k="broken";
      else if(body ~ /defect/) k="defect";
      else if(body ~ /return/) k="return";
      else if(body ~ /refund/) k="refund";
      else next;
      cnt[k]++
    }
    END{ for(k in cnt) print k, cnt[k] }' "$INPUT" > "$tmp"
  out="$OUT_DIR/task7.tsv"
  echo -e "keyword\tcount" > "$out"
  sort -t$'\t' -k2,2nr "$tmp" >> "$out"
  rm -f "$tmp"
  echo "Wrote $out"
}

# -------------------------
# Task 8
# -------------------------
task8(){
  tmp="$(mktemp)"
  awk 'BEGIN{FS="\t";OFS="\t"}
    NR>1{
      key=$2 SUBSEP $15; cnt[key]++
    }
    END{
      for(k in cnt) if(cnt[k] >= 5){
        split(k,a,SUBSEP);
        printf("%s\t%s\t%d\n", a[1], a[2], cnt[k]);
      }
    }' "$INPUT" > "$tmp"
  out="$OUT_DIR/task8.tsv"
  echo -e "customer_id\tdate\tcount" > "$out"
  sort -t$'\t' -k3,3nr -k2,2 "$tmp" >> "$out"
  rm -f "$tmp"
  echo "Wrote $out"
}

# -------------------------
# Task 9
# -------------------------
task9(){
  tmp="$(mktemp)"
  awk 'BEGIN{FS="\t";OFS="\t"}
    NR>1{
      c=$7; total[c]++; if($12=="Y") verified[c]++
    }
    END{
      for(cat in total){
        pct = (verified[cat]+0)/total[cat]*100;
        printf("%s\t%d\t%.1f%%\n", cat, total[cat], pct);
      }
    }' "$INPUT" > "$tmp"
  out="$OUT_DIR/task9.tsv"
  echo -e "product_category\tcount_all\tpct_verified" > "$out"
  # strip percent for numeric sort then restore
  awk -F"\t" 'NR==1{print; next} {p=$3; sub(/%$/,"",p); print $1"\t"$2"\t"p"\t"$3}' "$tmp" | \
    sort -t$'\t' -k3,3nr -k2,2nr | awk -F"\t" 'BEGIN{OFS="\t"} {print $1,$2,$4}' >> "$out"
  rm -f "$tmp"
  echo "Wrote $out"
}

# -------------------------
# Task 10
# -------------------------
task10(){
  tmp="$(mktemp)"
  awk 'BEGIN{FS="\t";OFS="\t"}
    NR>1{
      pid=$4; total_reviews[pid]++; tv=($10+0); hv=($9+0);
      if(tv>0){ sumratio[pid]+=hv/tv; cnt_with_votes[pid]++ }
    }
    END{
      for(p in total_reviews) if(total_reviews[p] >= 100 && cnt_with_votes[p] > 0){
        avg = sumratio[p]/cnt_with_votes[p];
        printf("%s\t%d\t%.2f\n", p, total_reviews[p], avg)
      }
    }' "$INPUT" > "$tmp"
  out="$OUT_DIR/task10.tsv"
  echo -e "product_id\tcount_all\tavg_helpfulness_ratio" > "$out"
  sort -t$'\t' -k3,3nr -k2,2nr "$tmp" >> "$out"
  rm -f "$tmp"
  echo "Wrote $out"
}

# Run tasks
task1
task2
task3
task4
task5
task6
task7
task8
task9
task10

echo "All done. Files in $OUT_DIR"
for f in "$OUT_DIR"/task*.tsv; do
  printf "%-25s %6d lines\n" "$(basename "$f")" "$(wc -l < "$f")"
done

