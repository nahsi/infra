#!/usr/bin/env bash
set -euo pipefail

case "${1:-}" in
  '') push=false ;;
  --push) push=true ;;
  --help|-h)
    printf '%s\n' \
      'Usage: nix develop --command ./containers/hermes-bundle/build.sh [--push]' \
      'Builds for linux/amd64 using host Docker with Buildx.' \
      'Without --push, loads the image into local Docker. --push publishes to registry.nahsi.dev.' \
      'The tag is the short SHA of the last commit touching this bundle. Authenticate with docker login registry.nahsi.dev before pushing.'
    exit 0 ;;
  *) printf 'Unknown argument: %s\n' "$1" >&2; exit 1 ;;
esac
[[ $# -le 1 ]] || { printf 'Expected at most one argument\n' >&2; exit 1; }

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
tag=$(git -C "$root" log -1 --format=%h -- .)
[[ -n "$tag" ]] || { printf 'Commit the bundle before building it\n' >&2; exit 1; }
image="registry.nahsi.dev/nahsilabs/hermes-bundle:$tag"

if "$push"; then
  dirty=$(git -C "$root" status --porcelain -- .)
  [[ -z "$dirty" ]] || { printf 'Commit bundle changes before pushing\n' >&2; exit 1; }
  command -v crane >/dev/null
  docker buildx build --platform linux/amd64 --tag "$image" --push "$root"
  digest=$(crane digest "$image")
  printf '%s@%s\n' "$image" "$digest"
else
  docker buildx build --platform linux/amd64 --tag "$image" --load "$root"
fi
