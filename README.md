# CMake for Offload

An independent Apache-2.0 extension for CMake, GCC, Clang, Ninja, CTest and ccache. The editor and source tree stay local. The remote build directory and compiler cache survive runs.

## Setup

Run `offload setup user@host` with [Offload](https://github.com/AgentKosticka/Offload) on an amd64 server. From your project directory run

```sh
offload extension install cmake
offload build
```

Docker pulls the digest-pinned public toolchain on first use. Allow several GiB for images and caches. The optional `prepare.sh` helper is for custom environments only.

From your own project root, run `offload build --input compiler=clang++ --input mode=Debug` or accept the g++ and Release defaults. Run `offload clean` before switching compilers. The test action uses the configured build tree. Executables in `build/bin` and test results are returned under `dist`. Projects with custom output locations can add `--output 'build/myapp=dist/myapp'`. Build network access is disabled unless you explicitly add `--network`.

## Develop

Use `offload extension test .` and `offload extension pack .` from this repository. A release attaches the reviewed package as `extension.offload` with an Ed25519 signature. No core source changes are necessary.
