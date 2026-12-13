#!/usr/bin/env bash
set -euo pipefail
host=$1
[[ $host != -* && -n $host ]]
ssh -T "$host" 'docker build -t offload-cmake:1 -' < environments/Dockerfile
digest=$(ssh -T "$host" 'docker image inspect offload-cmake:1 --format "{{.Id}}"')
offload extension bind cmake "$digest"
