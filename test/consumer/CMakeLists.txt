#
# Dannan Boost - Boost for the Stack
#
# Copyright (C) 2026 Tom Cully <mail@tomcully.com>
# Licensed under the GNU GPLv3 - see <https://www.gnu.org/licenses/gpl-3.0.html>
#
# A consumer of the packaged tree, as a stack project uses it: Boost found by its
# own CMake configuration at exactly the packaged version, its headers alone.
# Boost_DIR or Boost_ROOT names the tree; Debian's libboost-dev, if installed
# too, is never what it finds.

cmake_minimum_required(VERSION 3.24)
project(dannan_boost_consumer LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${PROJECT_BINARY_DIR})

if(NOT EXPECTED_BOOST_VERSION)
  message(FATAL_ERROR "EXPECTED_BOOST_VERSION names the packaged version, such as 1.92.0")
endif()
find_package(Boost ${EXPECTED_BOOST_VERSION} EXACT CONFIG REQUIRED COMPONENTS headers)
find_package(Threads REQUIRED)
message(STATUS "Boost ${Boost_VERSION} from ${Boost_DIR}")

string(REPLACE "." ";" parts "${EXPECTED_BOOST_VERSION}")
list(GET parts 0 major)
list(GET parts 1 minor)
list(GET parts 2 patch)
math(EXPR expected "${major} * 100000 + ${minor} * 100 + ${patch}")

add_executable(consumer consumer.cpp)
target_link_libraries(consumer PRIVATE Boost::headers Threads::Threads)
target_compile_definitions(consumer PRIVATE EXPECTED_BOOST_VERSION=${expected})
target_compile_options(consumer PRIVATE -Wall -Wextra -Wpedantic -Werror)
