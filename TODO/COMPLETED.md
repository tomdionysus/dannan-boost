# Dannan Boost - Completed

The record, newest first, with what shipped and the gate results.

## 1.92.0-1 built and tested, 2026-12-02

The repository made (Tom's decisions of 2026-12-02 in `ACTIVE.md`) and its first package
built on the build cluster (arm64, in a clean `debian:trixie` container), by
`tools/ci.sh check` then `tools/ci.sh deb`:

- `check`: header blocks, format, and the package name, prefix, checksum and copyright
  source agreeing with `debian/changelog`.
- The tarball `boost_1_92_0.tar.bz2: OK` against `upstream/SHA256SUMS` (Boost's published
  `5c1d40cb...3cbc6c`).
- b2 `--with-headers install`: all headers, `lib/cmake/Boost-1.92.0`,
  `boost_headers-1.92.0`, `BoostDetectToolset-1.92.0.cmake`, and Boost.Predef's
  `share/boost_predef`; no compiled library; the build path recorded nowhere.
- The consumer (Asio, Beast, Boost.JSON from its source, Boost.MQTT5's client;
  `BOOST_VERSION` asserted) passes against the staged tree and, after installing the
  package, against `/opt/dannan/boost-1.92.0`.
- lintian clean with two overrides, each with its reason: `dir-or-file-in-opt` (the
  stack's own prefix) and `initial-upload-closes-no-bugs` (never uploaded to Debian).
- `dannan-boost1.92-dev_1.92.0-1_all.deb`, 11.5 MB, 160.7 MB installed, SHA-256
  `e8604b8e...a4de4fe`, kept in `build-deb/`.

Found on the way, each fixed before the green run: `dh_prep` empties `debian/tmp`
between the tests and `dh_install`, so the tree stages under `debian/build/stage`; the
build-path check matched `/src` inside header names when the tree was built at `/src`,
so it now looks for the build directory itself; the consumer's Beast parser needed
`eager(true)` to take header and body from one buffer. b2 prints "No best alternative
... histogram/install-libraries-shared" lines with `--with-headers`; they are upstream's,
b2 exits 0, and the install is complete.

Hosted CI's first run on `develop` (46794338812, 9905f0e): check, deb (x86-64) and deb
(arm64) all green, so the package builds, lints clean and serves the consumer on both
architectures. The remote `tomdionysus/dannan-boost` was made public and `develop` pushed
on Tom's word (2026-12-02).
