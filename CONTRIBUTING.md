# Contributing

Dannan Boost packages one Boost release, unmodified, for the Dannan stack. The rules:

- **Boost is never changed.** The package is built from Boost's release tarball, checked
  against the SHA-256 Boost publishes, and installed by Boost's own b2. No patch is
  applied to Boost's files. A fault in Boost is reported upstream.
- **Exactly one version per package.** The package's name carries the major.minor
  (`dannan-boost1.92-dev`), its prefix the full version, and every stack project pins
  that version exactly.
- **Versions.** The package version is Boost's, then the packaging revision
  (`1.92.0-1`); a packaging-only change raises the revision and is recorded in
  `debian/changelog`. The repository's tag is Boost's version (`1.92.0`), annotated, no
  `v`, cut from `main` at the series' first release.
- **Branches.** `main` is the last stable state; `develop` is where work happens;
  `feature/<short-name>` branches off `develop` and lands on it as one squash commit.
- **Commits.** Short imperative subjects, no emoji, no ticket prefixes; unrelated changes
  in separate commits.
- **Every script and source file** starts with the project's header block (`tools/ci.sh
  check` enforces it); C++ is formatted by `.clang-format`.

Build and test:

```
sudo apt install dpkg-dev curl lintian && sudo apt build-dep ./
tools/build-deb.sh
lintian --fail-on error,warning build-deb/*.changes
```

Or the whole CI step, in a `debian:trixie` container: `tools/ci.sh deb`.
