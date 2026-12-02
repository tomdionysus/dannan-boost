#!/bin/sh
#
# Dannan Boost - Boost for the Stack
#
# Copyright (C) 2026 Tom Cully <mail@tomcully.com>
# Licensed under the GNU GPLv3 - see <https://www.gnu.org/licenses/gpl-3.0.html>
#
# One CI step on Debian 13, in GitHub's runner or a local container.
#
#   tools/ci.sh check      the header block on every script and source, clang-format,
#                          and the package's name, prefix and checksum agreeing
#   tools/ci.sh deb        the package (tools/build-deb.sh, its consumer test inside), linted,
#                          then installed and the consumer built against the installed tree
#   tools/ci.sh install-deb <tag>
#                          for a dependant's CI: builds the tag's package (consumer test
#                          skipped) and installs it; DANNAN_BOOST_REPOSITORY names another
#                          clone source
#
# Needs git and dpkg-dev; check needs clang-format; deb and install-deb need curl,
# lintian (deb), and root or sudo for apt.

set -eu

top=$(cd "$(dirname "$0")/.." && pwd)
out=${DANNAN_BOOST_CI_OUT:-$top/build-ci}
step=${1:-}
sudo=
if [ "$(id -u)" -ne 0 ]; then sudo=sudo; fi

case "$step" in
  check)
    cd "$top"
    missing=0
    for f in $(git ls-files '*.sh' '*.cpp' 'debian/rules' '*CMakeLists.txt' '.github/workflows/*.yml'); do
      if ! head -3 "$f" | grep -qE '^(//|#) Dannan Boost - Boost for the Stack$'; then
        echo "no header block: $f"
        missing=1
      fi
    done
    [ "$missing" = 0 ]
    git ls-files '*.cpp' '*.h' | xargs clang-format --dry-run -Werror
    version=$(dpkg-parsechangelog -S Version)
    upstream=${version%-*}
    grep -qx "Package: dannan-boost${upstream%.*}-dev" debian/control
    grep -qF "/opt/dannan/boost-$upstream," debian/control
    grep -q " boost_$(echo "$upstream" | tr . _).tar.bz2\$" upstream/SHA256SUMS
    grep -q "release/$upstream/" debian/copyright
    ;;
  deb)
    cd "$top"
    $sudo apt-get build-dep -y ./
    tools/build-deb.sh
    lintian --fail-on error,warning build-deb/*.changes
    version=$(dpkg-parsechangelog -S Version)
    upstream=${version%-*}
    $sudo apt-get install -y ./build-deb/dannan-boost*_"$version"_all.deb
    rm -rf "$out/installed"
    cmake -S test/consumer -B "$out/installed" -DCMAKE_BUILD_TYPE=Release \
      -DBoost_ROOT="/opt/dannan/boost-$upstream" -DEXPECTED_BOOST_VERSION="$upstream"
    cmake --build "$out/installed"
    "$out/installed/consumer"
    ;;
  install-deb)
    tag=${2:?usage: tools/ci.sh install-deb <tag>}
    repository=${DANNAN_BOOST_REPOSITORY:-https://github.com/tomdionysus/dannan-boost.git}
    work="$out/install-deb"
    rm -rf "$work"
    mkdir -p "$work"
    git clone --quiet --depth 1 --branch "$tag" "$repository" "$work/src"
    $sudo apt-get install -y --no-install-recommends dpkg-dev curl ca-certificates
    $sudo apt-get build-dep -y "$work/src"
    (cd "$work/src" && DEB_BUILD_OPTIONS="${DEB_BUILD_OPTIONS:+$DEB_BUILD_OPTIONS }nocheck" tools/build-deb.sh)
    $sudo apt-get install -y "$work"/src/build-deb/dannan-boost*_all.deb
    dpkg-query -W -f='${Package} ${Version}\n' 'dannan-boost*'
    ;;
  *)
    echo "usage: tools/ci.sh check|deb|install-deb <tag>" >&2
    exit 2
    ;;
esac
