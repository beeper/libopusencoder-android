#!/bin/bash
set -euo pipefail

# Sets the publication version, commits it and creates the android-<version>
# tag that the android release workflow publishes from.

usage() {
  echo "Usage: $0 <version>, e.g. $0 1.6.1-2" >&2
  exit 1
}

[ $# -eq 1 ] || usage
VERSION=$1
[[ ${VERSION} =~ ^[0-9]+(\.[0-9]+)*-[0-9]+$ ]] || usage
TAG="android-${VERSION}"
PROPERTIES_FILE=gradle.properties

cd "$(dirname "$0")"

if [ -n "$(git status --porcelain)" ]; then
  echo "The working tree has uncommitted changes." >&2
  exit 1
fi
if ! git symbolic-ref -q HEAD > /dev/null; then
  echo "HEAD is detached; check out the branch to release from." >&2
  exit 1
fi
if git rev-parse -q --verify "refs/tags/${TAG}" > /dev/null; then
  echo "Tag ${TAG} already exists." >&2
  exit 1
fi
if [ "$(grep -c '^VERSION_NAME=' "${PROPERTIES_FILE}")" -ne 1 ]; then
  echo "Expected exactly one VERSION_NAME line in ${PROPERTIES_FILE}." >&2
  exit 1
fi

sed -i.bak "s/^VERSION_NAME=.*$/VERSION_NAME=${VERSION}/" "${PROPERTIES_FILE}"
rm "${PROPERTIES_FILE}.bak"
if [ -n "$(git status --porcelain)" ]; then
  git commit -q -m "Android: publish as ${VERSION}" -- "${PROPERTIES_FILE}"
fi
git tag -a "${TAG}" -m "Android ${VERSION}"

echo "Tagged ${TAG}. Publish it with:"
echo "  git push --atomic origin HEAD ${TAG}"
