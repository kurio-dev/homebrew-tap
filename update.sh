#!/bin/bash
# Writes the newest release of Kurio into the cask: its version and the
# SHA-256 of its Kurio.dmg. Changes nothing when the cask has them already.
set -euo pipefail
cask="$(dirname "$0")/Casks/kurio.rb"

tag=$(gh api repos/kurio-dev/releases/releases/latest --jq .tag_name)
version=${tag#v}
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "Not a version: $tag" >&2; exit 1; }
if grep -qxF "  version \"$version\"" "$cask"; then
  echo "Kurio $version is the newest"
  exit
fi

dmg=$(mktemp)
trap 'rm -f "$dmg"' EXIT
curl -fsSL --retry 3 -o "$dmg" "https://github.com/kurio-dev/releases/releases/download/$tag/Kurio.dmg"
sha=$(openssl dgst -sha256 -r "$dmg" | cut -d' ' -f1)
# What was downloaded is what GitHub says the release holds.
[[ "sha256:$sha" == "$(gh api "repos/kurio-dev/releases/releases/tags/$tag" --jq '.assets[] | select(.name == "Kurio.dmg").digest')" ]] || { echo "Kurio.dmg is not the release's" >&2; exit 1; }

perl -pi -e "s/^  version \".*\"/  version \"$version\"/; s/^  sha256 \".*\"/  sha256 \"$sha\"/" "$cask"
grep -qxF "  version \"$version\"" "$cask" && grep -qxF "  sha256 \"$sha\"" "$cask"
echo "Kurio $version"
