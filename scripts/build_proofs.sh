#!/bin/zsh
# Build the visual proofs into proofs/ from the vault sources (study repo tools).
# Libraries go once into proofs/vendor/; each proof links them. Run from anywhere.
set -euo pipefail
STUDY=~/claude-projects/study
VAULT=~/Library/Mobile\ Documents/com~apple~CloudDocs/v2/study
ROOT=${0:A:h:h}
OUT=$ROOT/proofs
mkdir -p $OUT/vendor/fonts
cp $STUDY/vendor/{jsxgraph.css,jsxgraphcore.js,katex.min.css,katex.min.js,auto-render.min.js} $OUT/vendor/
cp $STUDY/vendor/fonts/*.woff2 $OUT/vendor/fonts/
cd $STUDY
for src in $VAULT/*/demos/*.src.html; do
  grep -q '<steps>' $src || continue
  uv run build_demo.py $src --link-vendor vendor -o $OUT/${${src:t}%.src.html}.html > /dev/null
done
uv run proof_index.py $OUT/index.html --flat --link-vendor vendor --home ../index.html
ls $OUT/*.html | wc -l
# Every proof the app links to must exist.
for slug in $(awk '/^const CONCEPT_PROOFS/,/^};/' $ROOT/index.html | grep -o "\['[a-z0-9-]*', '" | sed "s/\['//; s/', '//" | sort -u); do
  [[ -f $OUT/$slug.html ]] || { echo "missing proof: $slug" >&2; exit 1; }
done
