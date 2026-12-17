# CMake for Offload

An independent Apache-2.0 extension for CMake, GCC, Clang, Ninja, CTest and ccache. The editor and source tree stay local. The remote build directory and compiler cache survive runs.

## Setup

Version 1.0.0-beta.3 needs Offload Core 1.0.0-beta.5 or later on the client and worker. The first build asks to install `offload/ccache.cmake` and share compilation entries. Remote builds work without a local compiler. Native reuse needs compatible local tools.

Run `offload setup user@host` with [Offload](https://github.com/AgentKosticka/Offload) on an amd64 server. From your project directory run

```sh
offload extension install cmake
offload build
```

Docker pulls the digest-pinned public toolchain on first use. Allow several GiB for images and caches. The optional `prepare.sh` helper is for custom environments only.

From your own project root, run `offload build --input compiler=clang++ --input mode=Debug` or accept the g++ and Release defaults. Run `offload clean` before switching compilers. The test action configures and builds before CTest, including on a fresh worker. Ninja removes obsolete outputs after configuration. Identical successful runs can reuse verified downloads. Build tracks `dist/cmake.check_cache` even for library-only projects. Clean invalidates both actions. Native CMake uses a separate build tree. Only ccache entries are exchanged. Ninja files and CMake configuration stay on their original host. Executables in `build/bin` and test results are returned under `dist`. Projects with custom output locations can add `--output 'build/myapp=dist/myapp'`. Build network access is disabled unless you explicitly add `--network`.

## Share compilation results with native CMake

After approving the integration on the first remote build, use the installed initial cache script on a trusted Linux checkout. Use CMake 3.21 or later, Ninja and ccache with file storage. The worker currently uses ccache 4.7.5. Run the configure command again after a remote build to import its new entries.

```sh
cmake -C offload/ccache.cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_CXX_COMPILER=g++
cmake --build build
ctest --test-dir build
```

The next changed Offload build or test uploads reusable entries from `.cache/offload/`. The worker returns entries under `dist/ccache/`. Ignore `.cache/`, `build/` and `dist/` in version control. To stop sharing, configure a new native build tree without the initial cache script. Remove the project exchange directory when you no longer need its entries.

The launcher compares compiler contents and preprocessed inputs, normalizes locale and uses relative source paths. The two hosts need compatible compilers, flags, headers, target and ccache formats. Debug paths, system headers or a different compiler can cause a normal cache miss. Linking and CTest remain native to each host. Only share entries with trusted workers and projects.

Run `bash tests/reuse.sh /path/to/unused-folder` with matching tools to verify a worker-to-native hit, a header edit, a native-to-worker hit and cleanup.

## Develop

Use `offload extension test .` and `offload extension pack .` from this repository. A release attaches the reviewed package as `extension.offload` with an Ed25519 signature. No core source changes are necessary.
