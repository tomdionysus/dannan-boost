# Dannan Boost - Active Work

Last updated: 2026-12-02. `COMPLETED.md` is the record.

## Resume here (2026-12-02: 1.92.0-1 built and tested; staging and the remote next)

**State.** The packaging for Boost 1.92.0 is written and its package built green on the
cluster (COMPLETED.md): `build-deb/dannan-boost1.92-dev_1.92.0-1_all.deb`. The remote
`tomdionysus/dannan-boost` (public, as Dannan) was created and `develop` pushed (Tom,
2026-12-02: "Create and push develop"); its default branch is `develop` until `main` exists.

**Next, in order:**
1. Read hosted CI's first run on `develop` when it ends (check, deb on x86-64 and arm64).
   Green, then ask Tom for `main` and the `1.92.0` tag.
2. The apt upload is Tom's (2026-12-02: he publishes it himself from `build-deb/`); nothing
   is staged in `../tomcully-apt` by this session.
3. Dannan moves onto it in 0.14.0 (its own plan): `libdannan-dev` depends on it,
   `DANNAN_BOOST_MINIMUM` is 1.92.0 exactly, Dannan's config finds it under the prefix,
   CI and the Pis install it. Then tell Dagda and AthenaSIP it is staged.

## Decisions

- Tom, 2026-12-02: the package is `dannan-boost1.92-dev`, under `/opt/dannan/boost-1.92.0`,
  with Boost's CMake config in its `lib/cmake`; a repository of its own; all of Boost's
  headers, Boost.JSON's source among them, no compiled libraries; built from the release
  tarball checked against Boost's published SHA-256.
- Tom, 2026-12-02: the version is Boost's plus a Debian revision; the tag is Boost's
  version; a packaging-only fix raises the revision without a new tag. The header
  block's tagline is "Boost for the Stack".
- Boost 1.92.0's published SHA-256 (archives.boost.io, `boost_1_92_0.tar.bz2.json`,
  created 2026-08-05, commit afdfa325): `5c1d40cb...3cbc6c`, in `upstream/SHA256SUMS`.
