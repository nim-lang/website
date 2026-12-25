#!/bin/sh
# Adds the documentation of the current stable Nim release to a built site:
#
#   scripts/add_docs.sh jekyll/_site
#
# The HTML files come from the official release archive. The version is
# `nim_version` in jekyll/_config.yml.
set -eu

site=$1
root=$(cd "$(dirname "$0")/.." && pwd)
version=$(sed -n 's/^nim_version: *//p' "$root/jekyll/_config.yml")
releases=$root/jekyll/_data/nim_releases.json

url=$(jq -er --arg v "$version" '.[$v].linux_x64.github_url' "$releases")
digest=$(jq -er --arg v "$version" '.[$v].linux_x64.digest' "$releases")

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
curl -fsSL --retry 3 -o "$tmp/nim.tar.xz" "$url"
echo "${digest#sha256:}  $tmp/nim.tar.xz" | sha256sum -c --quiet -
tar -xJf "$tmp/nim.tar.xz" -C "$tmp" "nim-$version/doc/html"
test -s "$tmp/nim-$version/doc/html/manual.html"

rm -rf "$site/docs"
mv "$tmp/nim-$version/doc/html" "$site/docs"
echo "Added the Nim $version documentation to $site/docs"
