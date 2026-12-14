#!/usr/bin/env bash
# Regression tests for the TUM SRM Pandoc templates.
# Needs: pandoc (>= 2.19.1), xelatex, pdftotext (poppler-utils). Run from anywhere:
#   tests/run-tests.sh
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="$ROOT/build/tests"
mkdir -p "$OUT"
PASS=0; FAIL=0
ok()   { echo "  ok   $1"; PASS=$((PASS+1)); }
bad()  { echo "  FAIL $1"; FAIL=$((FAIL+1)); }
check(){ if eval "$2"; then ok "$1"; else bad "$1"; fi; }

FILTER="$ROOT/filters/tum-srm.lua"
CSL="$ROOT/csl/tum-srm-author-year.csl"

# build <markdown> <template: proposal|thesis> <output.pdf> [extra pandoc args...]
build() {
  local md="$1" tpl="$2" out="$3"; shift 3
  local div=section; [ "$tpl" = thesis ] && div=chapter
  ( cd "$(dirname "$md")" && pandoc "$(basename "$md")" \
      --lua-filter "$FILTER" --citeproc --csl "$CSL" \
      --template "$ROOT/templates/tum-srm-$tpl.tex" \
      --number-sections --top-level-division=$div \
      --pdf-engine=xelatex "$@" -o "$out" ) > "$out.log" 2>&1
}
# PDF text is extracted once into <pdf>.txt; checks grep that file (no pipes, so no SIGPIPE issues)
txt() { [ -f "$1.txt" ] || pdftotext -layout "$1" "$1.txt" 2>/dev/null; cat "$1.txt"; }
has() { txt "$1" >/dev/null; grep -qE "$2" "$1.txt"; }

echo "== Tools"
for t in pandoc xelatex pdftotext; do
  check "$t available" "command -v $t >/dev/null"
done
echo "   $(pandoc --version | head -1)"

echo "== Templates: shared block identical"
shared() { sed -n '/===== SHARED BLOCK/,/===== END OF SHARED BLOCK/p' "$1"; }
check "proposal and thesis share the same block" \
  "diff <(shared '$ROOT/templates/tum-srm-proposal.tex') <(shared '$ROOT/templates/tum-srm-thesis.tex') >/dev/null"

echo "== Proposal example"
P="$OUT/proposal.pdf"
check "builds" "build '$ROOT/examples/proposal/proposal.md' proposal '$P'"
check "no missing citations" "! grep -q 'citation .* not found' '$P.log'"
check "no missing characters (nullfont)" "! grep -q 'Missing character' '$P.log'"
check "title page labels" "has '$P' 'Presented to the Supervisor'"
check "chapter numbering '1. Problem Statement'" "has '$P' '1\. Problem Statement'"
check "reference list filled" "has '$P' 'Hardin, G\. \(1968\)'"
check "declaration + AI table" "has '$P' 'Declaration on the use of AI-based tools'"
check "question box present" "has '$P' 'Question 1 to the supervisor'"
P2="$OUT/proposal-final.pdf"
check "builds with draft-notes: false" "build '$ROOT/examples/proposal/proposal.md' proposal '$P2' -M draft-notes=false"
check "final version has no question boxes" "! has '$P2' 'Question 1'"

echo "== Thesis example"
T="$OUT/thesis.pdf"
check "builds (title page template 1)" "build '$ROOT/examples/thesis/thesis.md' thesis '$T'"
check "title page template 1 text" "has '$T' 'in partial fulfilment of the requirements'"
check "table of contents" "has '$T' 'Contents'"
T2="$OUT/thesis-style2-twoside.pdf"
check "builds (template 2, two-sided)" "build '$ROOT/examples/thesis/thesis.md' thesis '$T2' -M titlepage-style2=true -M twoside=true"
check "title page template 2 text" "has '$T2' 'Thesis for obtaining the degree'"

echo "== Feature example"
F="$OUT/features.pdf"
check "builds" "build '$ROOT/examples/features/features.md' proposal '$F'"
check "typed heading numbers removed" "! has '$F' '1\. *1\. Headings'"
check "multilevel list 1.2.1" "has '$F' '1\.2\.1 *Scope'"
check "list starting at 3" "has '$F' '3\. *third item'"
check "question numbering" "has '$F' 'Question 2 to the co-supervisor'"
check "question agenda" "has '$F' 'Open Questions for Discussion'"
check "inline note" "has '$F' 'Q: which rate is standard'"
check "figure caption" "has '$F' 'Figure 1: Example figure'"
txt "$F" >/dev/null
check "refs-all lists uncited EEA report" "sed -n '/All Sources of the Library/,\$p' '$F.txt' | grep -c 'EEA (2021)' | grep -qv '^0$'"
check "cited list does not contain uncited EEA report" \
  "[ \"\$(sed -n '/^ *[0-9]*\.* *References/,/All Sources of the Library/p' '$F.txt' | grep -c 'EEA (2021)')\" = 0 ]"

echo "== Newer Pandoc output (simulated)"
# Pandoc >= 3.1.8 writes \bibitem/\citeproc, >= 3.5 wraps uncaptioned tables in \def\LTcaptype{none}.
SIM="$OUT/simulated.tex"
( cd "$ROOT/examples/proposal" && pandoc proposal.md --lua-filter "$FILTER" --citeproc --csl "$CSL" \
    --template "$ROOT/templates/tum-srm-proposal.tex" --number-sections -o "$SIM" ) 2>/dev/null
python3 - "$SIM" <<'PY'
import re, sys
p = sys.argv[1]; s = open(p, encoding="utf-8").read()
s = re.sub(r"\\leavevmode\\vadjust pre\{\\hypertarget\{((?:all-)?ref-[^}]+)\}\{\}\}%", r"\\bibitem[\\citeproctext]{\1}", s)
s = s.replace(r"\hyperlink{ref-", r"\citeproc{ref-")
def wrap(m):
    t = m.group(0)
    return t if "\\caption" in t else "{\\def\\LTcaptype{none} % uncaptioned table, as Pandoc >= 3.5 writes it\n" + t + "\n}"
s, n = re.subn(r"\\begin\{longtable\}\[\].*?\\end\{longtable\}", wrap, s, flags=re.S)
s = s.replace("\\begin{document}", "\\begin{document}\nUnresolved: \\citeproc{ref-missing}{(missing?)}", 1)
open(p, "w", encoding="utf-8").write(s)
PY
check "compiles with \\bibitem, \\citeproc and \\LTcaptype{none}" \
  "( cd '$ROOT/examples/proposal' && xelatex -interaction=nonstopmode -halt-on-error -output-directory='$OUT' '$SIM' >/dev/null 2>&1 )"

echo
echo "$PASS passed, $FAIL failed. Logs and PDFs: build/tests/"
[ "$FAIL" -eq 0 ]
