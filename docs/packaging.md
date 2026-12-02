# Packaging

## What the package holds

`dannan-boost<major.minor>-dev` installs one Boost release under
`/opt/dannan/boost-<version>`:

- `include/boost/`: every Boost header, as Boost's own `b2 --with-headers install` lays
  it out. Boost.JSON's source is `include/boost/json/src.hpp`, which a project includes in
  exactly one translation unit.
- `lib/cmake/`: Boost's CMake package configuration, `Boost-<version>/BoostConfig.cmake`
  and `boost_headers-<version>/`. It locates the headers relative to itself.

No compiled library, no `.so` and no `.a`, is in it; the build refuses one. The package is
architecture-independent (`Architecture: all`, `Multi-Arch: foreign`).

## How it is built

`tools/build-deb.sh` on Debian 13:

1. Reads the version from `debian/changelog`: Boost's version, then the packaging
   revision (`1.92.0-1`). A change to the packaging alone raises the revision.
2. Fetches `boost_<version>.tar.bz2` from `archives.boost.io` into `upstream/`, unless
   it is there already.
3. Runs `dpkg-buildpackage -b`. `debian/rules`:
   - checks the tarball against `upstream/SHA256SUMS`, the SHA-256 Boost publishes
     beside it (`boost_<version>.tar.bz2.json`), and refuses it on any mismatch;
   - bootstraps b2 and installs the headers into the staging prefix;
   - rewrites the one place b2's CMake files record that prefix to the installed one,
     then refuses the build if the build path appears anywhere in the tree;
   - builds and runs `test/consumer` against the staged tree (skipped with
     `DEB_BUILD_OPTIONS=nocheck`).

The package lands in `build-deb/`.

## The consumer test

`test/consumer` is what a stack project does: `find_package(Boost <version> EXACT CONFIG
COMPONENTS headers)`, then one use each of Asio's io context, Beast's HTTP parser,
Boost.JSON compiled from its source, and Boost.MQTT5's client. A `static_assert` ties
`BOOST_VERSION` to the packaged version, so a build that found another Boost fails to
compile. `tools/ci.sh deb` runs it twice: inside the package build against the staged
tree, and after installing the package against `/opt/dannan/boost-<version>`.

## Taking a new Boost release

1. Read the release notes for what the stack uses (Asio, Beast, MQTT5, JSON) and say what
   changes for each project before anything moves.
2. Add the new tarball's SHA-256, from Boost's published `.json`, to
   `upstream/SHA256SUMS`, and the new version to `debian/changelog` with revision 1.
3. Rename the package in `debian/control`, `debian/*.lintian-overrides` and the prefix
   in the description to the new major.minor; `tools/ci.sh check` refuses any that
   disagree.
4. Build, test and stage as above. A new series installs beside the old one, so
   projects move one at a time.

## Continuous integration

`.github/workflows/ci.yml` runs `tools/ci.sh check` and `tools/ci.sh deb` in a
`debian:trixie` container, `deb` on x86-64 and arm64, and keeps each package as an
artifact. `tools/ci.sh install-deb <tag>` builds and installs a tagged package for a
dependant's CI.
