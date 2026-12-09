#!/bin/bash
# The claim under test: the screens in this corpus are drawn by one runtime, the
# player's, and no sample carries a renderer of its own. Copies drift; one does not.
set -uo pipefail
cd "$(dirname "$0")"
bash survey.sh > /dev/null
S="captures/survey.txt"
COPIES=$(awk -F': ' '/runtime copies inside the corpus/ {print $2}' "$S" | tr -d ' ')
APPS=$(awk -F': ' '/flutter apps inside the corpus/ {print $2}' "$S" | tr -d ' ')
[ "$COPIES" = "0" ] || { echo "   $COPIES runtime copies found — a sample carries its own renderer"; exit 1; }
[ "$APPS" = "0" ] || { echo "   $APPS flutter apps found — a sample draws for itself"; exit 1; }
SAMPLES=$(awk '/^runtime copies/{exit} NR>3 && NF>=4 {n++} END{print n+0}' "$S")
[ "$SAMPLES" -ge 30 ] || { echo "   only $SAMPLES samples surveyed"; exit 1; }
MAJORS=$(awk '/^runtime copies/{exit} NR>3 && NF>=5 && $5 ~ /^\^/ {split($5, v, "."); print v[1]}' "$S" | sort -u | wc -l | tr -d ' ')
[ "$MAJORS" -eq 1 ] || { echo "   the servers span $MAJORS major versions of mcp_server"; exit 1; }
echo "   $SAMPLES samples · 0 runtime copies · 0 flutter apps · one major of mcp_server · one player draws them all"

# The devices behind those screens must not be alike, or one renderer is
# trivially enough. "hardware" counts code that opens a serial port to a real
# board; the survey reads the code, so no board has to be attached.
KINDS=$(awk '/^what is behind/{f=1; next} /^what the player drew/{f=0} f && NF>=3 && $1 != "sample" {print $2}' "$S" | sort -u | tr '\n' ' ')
NKIND=$(echo $KINDS | wc -w | tr -d ' ')
[ "$NKIND" -ge 3 ] || { echo "   only $NKIND kind(s) of device: $KINDS"; exit 1; }
grep -q '^[^ ]* *hardware ' "$S" || { echo "   no sample drives a real board"; exit 1; }
echo "   $NKIND kinds of device behind them: $KINDS(a real board over a serial port included)"

# Every sample whose check opens AppPlayer keeps at least one capture of what
# the player drew; a screen that was written but never drawn fails here.
DRAWN=$(awk '/^what the player drew/{f=1; next} f && NF==2 && $1 != "sample" {n++} END{print n+0}' "$S")
BLANK=$(awk '/^what the player drew/{f=1; next} f && NF==2 && $1 != "sample" && $2 == 0 {print $1}' "$S" | tr '\n' ' ')
PNG=$(awk '/^what the player drew/{f=1; next} f && NF==2 && $1 != "sample" {n+=$2} END{print n+0}' "$S")
[ -z "$BLANK" ] || { echo "   opened in AppPlayer but nothing drawn: $BLANK"; exit 1; }
echo "   $DRAWN of $DRAWN samples drawn in AppPlayer keep a capture of what was drawn · $PNG rendered captures"
