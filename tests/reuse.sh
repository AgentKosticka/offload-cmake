#!/usr/bin/env bash
# Run in a new scratch directory with compatible CMake, Ninja, ccache and GCC.
set -euo pipefail
: "${1:?Supply an unused scratch project path}"
mkdir "$1"
cd "$1"
cat >CMakeLists.txt <<'CMAKE'
cmake_minimum_required(VERSION 3.21)
project(exchange LANGUAGES CXX)
add_executable(exchange main.cpp)
enable_testing()
add_test(NAME exchange COMMAND exchange)
CMAKE
printf '#include "value.h"\nint main() { return value < 0; }\n' >main.cpp
printf 'constexpr int value = %s;\n' "$RANDOM" >value.h
offload build --yes
export CCACHE_DIR="$PWD/.cache/local"
export CCACHE_LOGFILE="$PWD/.cache/native.log"
cmake -C offload/ccache.cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_CXX_COMPILER=g++
cmake --build build
grep 'Result: remote_storage_hit' "$CCACHE_LOGFILE"
ctest --test-dir build --output-on-failure
printf 'constexpr int value = %s;\n' "$((RANDOM + 32768))" >value.h
cmake --build build
grep 'Result: cache_miss' "$CCACHE_LOGFILE"
offload build | tee .cache/worker.log
grep -A1 'Remote storage:' .cache/worker.log | grep -E 'Hits: +1 / 1'
dist/bin/exchange
offload test
offload build | grep 'UP-TO-DATE'
offload clean
test ! -e dist/bin/exchange
