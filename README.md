# Dannan Boost

[![CI](https://github.com/tomdionysus/dannan-boost/actions/workflows/ci.yml/badge.svg)](https://github.com/tomdionysus/dannan-boost/actions/workflows/ci.yml)
[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](https://www.gnu.org/licenses/gpl-3.0)

The Boost C++ libraries at exactly the version the Dannan stack builds against, as one
Debian package: `dannan-boost1.92-dev`, Boost 1.92.0.

It holds all of Boost's headers (Asio, Beast, MQTT5 and Boost.JSON's source among them)
and Boost's own CMake package configuration, under `/opt/dannan/boost-1.92.0`. It installs
beside Debian's `libboost-dev` and changes nothing of it. No compiled Boost library is
included: Boost.JSON is compiled once, inside libdannan.

## Install

From the tomcully.com apt repository:

```
sudo curl -fsSLo /etc/apt/sources.list.d/tomcully.sources https://tomcully.com/apt/tomcully.sources
sudo apt update
sudo apt install dannan-boost1.92-dev
```

`libdannan-dev` depends on it, so installing Dannan's development package brings it in.

## Use

A project that links `dannan::dannan` needs nothing more: Dannan's CMake configuration
finds this Boost. A project that uses Boost directly names the prefix:

```cmake
find_package(Boost 1.92.0 EXACT CONFIG REQUIRED COMPONENTS headers)
target_link_libraries(app PRIVATE Boost::headers)
```

```
cmake -S . -B build -DBoost_ROOT=/opt/dannan/boost-1.92.0
```

## More

- [docs/packaging.md](docs/packaging.md): how the package is built, checked and tested, and
  how a new Boost release is taken.
- [CONTRIBUTING.md](CONTRIBUTING.md): the rules for changes.

## Licence

The packaging (`debian/`, `tools/`, `test/`) is GPLv3, see [LICENSE](LICENSE). Boost itself
is under the Boost Software License 1.0, carried in the package's `copyright` file.
