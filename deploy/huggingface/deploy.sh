#!/usr/bin/env bash
# Publish the current commit to a Hugging Face Space.
#
#   HF_SPACE=<user>/<space> [HF_TOKEN=<write token>] bash deploy/huggingface/deploy.sh
#   DRY_RUN=1 HF_SPACE=x/y bash deploy/huggingface/deploy.sh   # list what would be pushed
#
# Without HF_TOKEN, git asks you to sign in to Hugging Face (use a
# write token as the password). Used by .github/workflows/deploy-space.yml.
set -euo pipefail

: "${HF_SPACE:?Set HF_SPACE to <username>/<space-name>}"

ROOT="$(git rev-parse --show-toplevel)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

echo "Assembling Space contents from $(git -C "$ROOT" rev-parse --short HEAD)…"

# Only tracked files of the current commit (no .env, venv or caches).
git -C "$ROOT" archive HEAD | tar -x -C "$WORK"

# The Space needs its Dockerfile, ignore rules and card at the root.
cp "$ROOT/deploy/huggingface/Dockerfile" "$WORK/Dockerfile"
cp "$ROOT/deploy/huggingface/Dockerfile.dockerignore" "$WORK/.dockerignore"
cp "$ROOT/deploy/huggingface/README.md" "$WORK/README.md"

# Not needed to run the app.
rm -rf "$WORK/docs" "$WORK/tests" "$WORK/scripts" "$WORK/.github" \
       "$WORK/data/documents/old_development" "$WORK/data/raw"

cd "$WORK"
git init -q -b main
git lfs install --local > /dev/null
# Hugging Face stores binary files with Git LFS / Xet.
git lfs track "*.pdf" "*.docx" "*.png" "*.jpg" > /dev/null
git add -A
git -c user.name="${GIT_AUTHOR_NAME:-Koushik Immidi}" \
    -c user.email="${GIT_AUTHOR_EMAIL:-197044106+koushikimmidi@users.noreply.github.com}" \
    commit -q -m "Deploy $(git -C "$ROOT" rev-parse --short HEAD)"

if [ -n "${DRY_RUN:-}" ]; then
    echo "Dry run: would push $(git ls-files | wc -l) files ($(git lfs ls-files | wc -l) via LFS):"
    git ls-files | sed 's#/.*##' | sort | uniq -c
    exit 0
fi

if [ -n "${HF_TOKEN:-}" ]; then
    REMOTE="https://hf-user:${HF_TOKEN}@huggingface.co/spaces/${HF_SPACE}"
else
    REMOTE="https://huggingface.co/spaces/${HF_SPACE}"
fi

echo "Pushing to https://huggingface.co/spaces/${HF_SPACE} …"
git push --force "$REMOTE" main 2>&1 | sed "s#${HF_TOKEN:-__no_token__}#***#g"

echo "Done. The Space rebuilds automatically: https://huggingface.co/spaces/${HF_SPACE}"
