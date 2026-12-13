# CMake for Offload

An independent Apache-2.0 extension for CMake, GCC, Clang, Ninja, CTest and ccache. The editor and source tree stay local. The remote build directory and compiler cache survive runs.

## Setup

Install [Offload](https://github.com/AgentKosticka/Offload) and select your default server. Then install this extension and prepare the environment once. Replace `user@server` with the SSH destination of that same rootless Docker account.

```sh
offload extension install cmake
git clone --branch v1.0.0-beta.1 https://github.com/AgentKosticka/offload-cmake
cd offload-cmake
bash prepare.sh user@server
cd fixtures/hello
offload build
offload test
./dist/bin/hello
```

Read `environments/Dockerfile` and `prepare.sh` before running them. The helper sends only the Dockerfile over SSH, builds the image on the server and binds its immutable image ID to this extension on your default server. The manifest's example image digest is for a preloaded reference environment. The beta does not require access to any private registry.

From your own project root, run `offload build --input compiler=clang++ --input mode=Debug` or accept the g++ and Release defaults. Run `offload clean` before switching compilers. The test action uses the configured build tree. Executables in `build/bin` and test results are returned under `dist`. Projects with custom output locations can add `--output 'build/myapp=dist/myapp'`. Build network access is disabled unless you explicitly add `--network`.

## Develop

Use `offload extension test .` and `offload extension pack .` from this repository. A release attaches the reviewed package as `extension.offload` with an Ed25519 signature. No core source changes are necessary.
