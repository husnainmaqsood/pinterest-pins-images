#!/bin/bash
# Double-click me (or run ./push-pins.command) to push any new pins to GitHub.
cd "$(dirname "$0")" || exit 1

REPO_RAW="https://raw.githubusercontent.com/husnainmaqsood/pinterest-pins-images/main"

git pull --quiet --rebase origin main 2>/dev/null

# Stage only new/changed images
git add -- '*.png' '*.jpg' '*.jpeg' '*.webp' '*.gif' '*.PNG' '*.JPG' '*.JPEG' '*.WEBP' '*.GIF' 2>/dev/null
NEW=$(git diff --cached --name-only --diff-filter=A)

if [ -z "$(git diff --cached --name-only)" ]; then
  echo "No new pins found. Drop a folder of images in here and run again."
  read -n 1 -s -r -p "Press any key to close..."; exit 0
fi

# Write raw image URLs (for Pinterest bulk-upload CSV "Media URL" column)
if [ -n "$NEW" ]; then
  STAMP=$(date +%Y-%m-%d_%H-%M-%S)
  mkdir -p urls
  OUT="urls/new-pins_$STAMP.csv"
  echo "file,media_url" > "$OUT"
  while IFS= read -r f; do
    enc=$(python3 -c 'import sys,urllib.parse;print(urllib.parse.quote(sys.argv[1]))' "$f")
    echo "\"$f\",$REPO_RAW/$enc" >> "$OUT"
  done <<< "$NEW"
  git add "$OUT"
fi

COUNT=$(echo "$NEW" | grep -c .)
git commit --quiet -m "Add $COUNT pin(s) $(date +%Y-%m-%d)" && git push --quiet -u origin main \
  && { echo "Pushed $COUNT new pin(s)."; [ -n "$OUT" ] && echo "URLs saved to: $OUT" && open "$OUT"; } \
  || echo "Push failed. See the error above."

read -n 1 -s -r -p "Press any key to close..."
