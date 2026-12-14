#!/usr/bin/env bash
# Publish both decks to the gh-pages branch, each under its own path:
#   https://leesahanders.github.io/5-ways-not-to-upgrade-posit-team/            -> landing page
#   https://leesahanders.github.io/5-ways-not-to-upgrade-posit-team/long-form/  -> long form
#   https://leesahanders.github.io/5-ways-not-to-upgrade-posit-team/short-form/ -> short form
#
# Usage (from the repo root):
#   ./publish.sh          # build and commit to gh-pages locally, so you can check it
#   ./publish.sh --push   # same, then push gh-pages to GitHub (goes live)
#
# Each deck is rendered in a temporary copy, so the deck folders are never modified.
# Only the rendered HTML, its libraries, and img/ are published: no .qmd, no story sources.
#
# Don't use `quarto publish gh-pages` any more: it replaces the whole branch with one deck.

set -euo pipefail

REPO="$(cd "$(dirname "$0")" && pwd)"
PUSH="${1:-}"
WORK="$(mktemp -d)"
SITE="$WORK/site"
trap 'git -C "$REPO" worktree remove --force "$SITE" >/dev/null 2>&1 || true; rm -rf "$WORK"' EXIT

# name-of-path-on-site : source folder
DECKS=(
  "long-form:long-form-presentation"
  "short-form:short-form-presentation"
)

render_deck() {
  local src="$1" out="$2" tmp="$WORK/build-$(basename "$1")"
  mkdir -p "$tmp"
  # Copy the project, minus caches, old output, and anything internal.
  tar -C "$REPO/$src" \
      --exclude=.quarto --exclude=Presentation_files --exclude=Presentation.html \
      --exclude='story-sources*' \
      -cf - . | tar -C "$tmp" -xf -
  (cd "$tmp" && quarto render Presentation.qmd --to revealjs >/dev/null)
  mkdir -p "$out"
  cp "$tmp/Presentation.html" "$out/index.html"
  cp -r "$tmp/Presentation_files" "$out/"
  [ -d "$tmp/img" ] && cp -r "$tmp/img" "$out/"
  echo "  rendered $src"
}

echo "Fetching gh-pages..."
git -C "$REPO" fetch -q origin gh-pages
git -C "$REPO" worktree add -q -B gh-pages "$SITE" origin/gh-pages

# Start from an empty site (keeps git history, replaces all files).
find "$SITE" -mindepth 1 -maxdepth 1 ! -name .git -exec rm -rf {} +
touch "$SITE/.nojekyll"

echo "Rendering decks..."
for entry in "${DECKS[@]}"; do
  render_deck "${entry#*:}" "$SITE/${entry%%:*}"
done

cp "$REPO/site/index.html" "$SITE/index.html"
# Old direct links to Presentation.html also go to the long form.
cat > "$SITE/Presentation.html" <<'EOF'
<!doctype html><meta charset="utf-8"><title>Moved</title>
<script>location.replace("long-form/" + location.hash);</script>
<a href="long-form/">This presentation has moved here.</a>
EOF

# Safety net: never publish internal material.
if find "$SITE" -path "$SITE/.git" -prune -o \( -name '*.qmd' -o -name 'story-sources*' \) -print | grep -q .; then
  echo "ERROR: source or story-sources files ended up in the site. Not committing." >&2
  exit 1
fi

cd "$SITE"
git add -A
if git diff --cached --quiet; then
  echo "No changes to publish."
  exit 0
fi
git commit -q -m "Publish long-form and short-form decks"
echo "Committed to local gh-pages: $(git log --oneline -1)"

if [ "$PUSH" = "--push" ]; then
  git push -q origin gh-pages
  echo "Pushed. Live in a minute or two at https://leesahanders.github.io/5-ways-not-to-upgrade-posit-team/"
else
  echo "Not pushed. Check it with: git log gh-pages -1 --stat"
  echo "Then run ./publish.sh --push (or: git push origin gh-pages) to go live."
fi
