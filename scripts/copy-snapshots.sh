#!/usr/bin/env bash
set -euo pipefail

# Copies prerender snapshot pages and logo/favicons from `web/` into `docs/`.
# Safe to run locally and in CI after `flutter build web`.

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
WEB_DIR="$ROOT_DIR/web"
DOCS_DIR="$ROOT_DIR/docs"

echo "Copy snapshots and static icons from $WEB_DIR -> $DOCS_DIR"

if [ -d "$WEB_DIR/screens" ]; then
  mkdir -p "$DOCS_DIR/screens"
  rsync -a --delete "$WEB_DIR/screens/" "$DOCS_DIR/screens/"
  echo "Copied web/screens -> docs/screens"
else
  echo "No web/screens directory found; skipping snapshots copy"
fi

# Copy root-level logo/favicons if present in web/
for f in Logo.png favicon.png favicon.ico; do
  if [ -f "$WEB_DIR/$f" ]; then
    cp -f "$WEB_DIR/$f" "$DOCS_DIR/$f"
    echo "Copied $f to docs/"
  fi
done

# If there is an assets/Logo.png but no web/Logo.png, copy that too
if [ ! -f "$WEB_DIR/Logo.png" ] && [ -f "$WEB_DIR/assets/Logo.png" ]; then
  cp -f "$WEB_DIR/assets/Logo.png" "$DOCS_DIR/Logo.png"
  echo "Copied web/assets/Logo.png -> docs/Logo.png"
fi

echo "Copy complete."
