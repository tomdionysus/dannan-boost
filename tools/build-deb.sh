#!/bin/sh
#
# Dannan Boost - Boost for the Stack
#
# Copyright (C) 2026 Tom Cully <mail@tomcully.com>
# Licensed under the GNU GPLv3 - see <https://www.gnu.org/licenses/gpl-3.0.html>
#
# Builds dannan-boost<major.minor>-dev on Debian trixie from a git checkout. The
# version is debian/changelog's: Boost's own, then the packaging's revision. The
# release tarball is fetched into upstream/ when it is not there already, and
# debian/rules refuses it unless it matches upstream/SHA256SUMS. The package is
# written to build-deb/.
#
#   sudo apt install dpkg-dev curl && sudo apt build-dep ./
#   tools/build-deb.sh [dpkg-buildpackage options]
#
# DEB_BUILD_OPTIONS=nocheck skips the consumer test; parallel=N sets b2's and
# the test's jobs, one per CPU when not given.

set -eu

top=$(git rev-parse --show-toplevel)
cd "$top"

version=$(dpkg-parsechangelog -S Version)
upstream=${version%-*}
series=${upstream%.*}
name=boost_$(echo "$upstream" | tr . _)
package=$(sed -n 's/^Package: \(dannan-boost[0-9].*\)/\1/p' debian/control)
if [ "$package" != "dannan-boost$series-dev" ]; then
  echo "build-deb.sh: debian/control names $package and debian/changelog says $upstream" >&2
  exit 1
fi
if ! grep -q " $name.tar.bz2\$" upstream/SHA256SUMS; then
  echo "build-deb.sh: upstream/SHA256SUMS has no checksum for $name.tar.bz2" >&2
  exit 1
fi

if [ ! -f "upstream/$name.tar.bz2" ]; then
  curl -fsSL --retry 3 -o "upstream/$name.tar.bz2.part" "https://archives.boost.io/release/$upstream/source/$name.tar.bz2"
  mv "upstream/$name.tar.bz2.part" "upstream/$name.tar.bz2"
fi

case " ${DEB_BUILD_OPTIONS:-} " in
  *" parallel="*) ;;
  *) export DEB_BUILD_OPTIONS="${DEB_BUILD_OPTIONS:+$DEB_BUILD_OPTIONS }parallel=$(nproc)" ;;
esac

dpkg-buildpackage -us -uc -b "$@"

mkdir -p build-deb
for f in ../"$package"_"$version"_all.deb ../dannan-boost_"$version"_*.buildinfo ../dannan-boost_"$version"_*.changes; do
  if [ -e "$f" ]; then mv "$f" build-deb/; fi
done
ls -l build-deb/*"$version"*
