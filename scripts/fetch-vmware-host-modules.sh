#!/usr/bin/env bash

# This is an AI-generated script

set -euo pipefail

REPO_DEFAULT="orestiskor/vmware-host-modules"
REPO="${2:-$REPO_DEFAULT}"

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

VERSION=$1

CANDIDATE_TAGS=(
  "w${VERSION}"
  "workstation-${VERSION}"
  "${VERSION}"
)

TMP_DIR="$(mktemp -d)"
cleanup() {
  rm -rf "$TMP_DIR"
}
trap cleanup EXIT

found_url=""
found_tag=""
archive_path="$TMP_DIR/upstream.tar.gz"
for tag in "${CANDIDATE_TAGS[@]}"; do
  url="https://github.com/${REPO}/archive/refs/tags/${tag}.tar.gz"
  if curl -fsL "$url" -o "$archive_path"; then
    found_url="$url"
    found_tag="$tag"
    break
  fi
done

if [[ -z "$found_url" ]]; then
    archive_path="$TMP_DIR/upstream.zip"
    for tag in "${CANDIDATE_TAGS[@]}"; do
	url="https://github.com/${REPO}/archive/refs/heads/${tag}.zip"
	if curl -fsL "$url" -o "$archive_path"; then
	    found_url="$url"
	    found_tag="$tag"
	    break
	fi
    done
fi

if [[ -z "$found_url" ]]; then
  echo "No matching tag found for version '${VERSION}' in ${REPO}." >&2
  echo "Tried tags: ${CANDIDATE_TAGS[*]}" >&2
  echo "You can override with: $0 <version> <owner/repo>" >&2
  exit 1
fi

echo "Fetching ${REPO} tag ${found_tag} ..."

if [[ ! -s "$archive_path" ]]; then
  curl -fL "$found_url" -o "$archive_path"
fi

echo "path = ${archive_path:-4} +"

if [ "${archive_path%.zip}" != "${archive_path}" ]
then
    unzip "$archive_path" -d "$TMP_DIR"
else
    tar -xzf "$archive_path" -C "$TMP_DIR"
fi
extracted_dir="$(find "$TMP_DIR" -mindepth 1 -maxdepth 1 -type d | head -n1)"

if [[ ! -f "$extracted_dir/Makefile" ]]; then
  echo "Downloaded tarball does not look like vmware-host-modules (Makefile missing)." >&2
  exit 1
fi

rm -rf vmware-host-modules
mv "$extracted_dir" vmware-host-modules

echo "modules from $found_url" >README.source

echo "Updated vmware-host-modules from ${REPO} tag ${found_tag}."
echo "Now run: debuild -us -uc"
