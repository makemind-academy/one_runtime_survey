#!/bin/bash
# survey.sh — measure what the samples in this corpus actually share.
#
# Its subject IS the corpus, so it reads its siblings. It answers one question
# with numbers: across every device in these articles — a microcontroller on a
# USB cable, a board on Wi-Fi, three benchtop instruments, a greenhouse bus, a
# dashcam, a dozen counter apps — how many things draw the screen?
#
# The answer this corpus gives: none of the samples carries a renderer at all.
# Every screen is drawn by the player the reader already has; what a sample
# ships is a server (mcp_server from pub.dev) or a folder of JSON.
set -uo pipefail
cd "$(dirname "$0")/.."
OUT="one-runtime-survey/captures/survey.txt"
mkdir -p one-runtime-survey/captures
: > "$OUT"
{
  echo "what each sample ships, and what draws its screen"
  echo ""
  printf "%-26s %-9s %-9s %-13s %s\n" sample servers bundles runtime_copy mcp_server
  for d in */; do
    s=${d%/}
    [ "$s" = "tools" ] && continue
    servers=$(ls -d "$s"/*_server "$s"/assistant "$s"/bridge_server 2>/dev/null | wc -l | tr -d ' ')
    bundles=$(ls -d "$s"/*.mbd 2>/dev/null | wc -l | tr -d ' ')
    copies=$(ls -d "$s"/vendor 2>/dev/null | wc -l | tr -d ' ')
    ver=$(grep -h '^  mcp_server:' "$s"/*/pubspec.yaml "$s"/pubspec.yaml 2>/dev/null | awk '{print $2}' | sort -u | tr '\n' ' ')
    printf "%-26s %-9s %-9s %-13s %s\n" "$s" "$servers" "$bundles" "$copies" "${ver:--}"
  done
  echo ""
  echo "runtime copies inside the corpus: $(ls -d */vendor 2>/dev/null | wc -l | tr -d ' ')"
  echo "flutter apps inside the corpus: $(grep -l '^  flutter:' */*/pubspec.yaml 2>/dev/null | wc -l | tr -d ' ')"
  echo "the screen is drawn by: AppPlayer (flutter_mcp_ui_runtime, published on pub.dev)"

  # One renderer means something only if what stands behind the screens differs.
  # This reads code, not a bench: "hardware" is a sample whose C opens a serial
  # port to a real board; no board has to be attached to run the survey.
  echo ""
  echo "what is behind each screen — the devices are not alike"
  echo ""
  printf "%-26s %-10s %s\n" sample device backing
  for d in */; do
    s=${d%/}
    [ "$s" = "tools" ] && continue
    if grep -rqs --include='*.c' cfmakeraw "$s"; then
      kind="hardware"; note="$(cd "$s" && grep -rls --include='*.c' cfmakeraw . | sed 's#^\./##' | tr '\n' ' ')(real board over a serial port)"
    elif ls "$s"/*/*.c >/dev/null 2>&1; then
      kind="c-sim"; note="$(cd "$s" && ls */*.c | tr '\n' ' ')"
    elif grep -qs '^  mcp_server:' "$s"/*/pubspec.yaml "$s"/pubspec.yaml; then
      kind="dart"; note="server process"
    else
      continue
    fi
    printf "%-26s %-10s %s\n" "$s" "$kind" "$note"
  done

  # A sample whose check opens AppPlayer keeps the pixels the player drew; a
  # screen that was written but never drawn leaves nothing here.
  echo ""
  echo "what the player drew, for every sample whose check opens AppPlayer"
  echo ""
  printf "%-26s %s\n" sample captures
  for d in */; do
    s=${d%/}
    [ "$s" = "tools" ] && continue
    grep -qsE 'from appplayer|appplayer\.py|APPPLAYER_APP' "$s"/verify.sh "$s"/verify.py || continue
    printf "%-26s %s\n" "$s" "$(ls "$s"/captures/*.png 2>/dev/null | wc -l | tr -d ' ')"
  done
} | tee -a "$OUT"
