#!/bin/bash
# Puts fresh KwikEngage CSVs on the GitHub dashboard.
# Usage: bash publish.sh <folder holding flows.csv, campaigns.csv and flow_daily.csv>
# The scheduled Claude task runs this after each refresh. GitHub Pages then
# republishes the site within a minute or two.
set -euo pipefail

REPO="$(cd "$(dirname "$0")" && pwd)"
SRC="${1:?Give the folder that holds flows.csv, campaigns.csv and flow_daily.csv}"

for f in flows.csv campaigns.csv flow_daily.csv; do
  [ -s "$SRC/$f" ] || { echo "Missing or empty: $SRC/$f"; exit 1; }
done

cd "$REPO"
export GIT_TERMINAL_PROMPT=0   # never wait for a password prompt; fail instead

git pull --rebase --quiet origin main 2>/dev/null || true
cp "$SRC/flows.csv" "$SRC/campaigns.csv" "$SRC/flow_daily.csv" docs/data/
[ -f "$SRC/drafts.csv" ] && cp "$SRC/drafts.csv" docs/data/   # campaigns not sent yet (drafts); optional
printf '{"at":"%s"}\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" > docs/data/updated.json

git add docs/data
git diff --cached --quiet || git commit --quiet -m "Data $(date -u +%Y-%m-%dT%H:%MZ)"
git push --quiet origin main
echo "Pushed to GitHub: $(git rev-parse --short HEAD)"
