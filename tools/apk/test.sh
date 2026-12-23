#!/bin/sh
# test.sh - install the packages of build.sh in a clean Alpine container
# and run a test command.
#
# Usage: test.sh COMMAND
#
# Run it in an Alpine container of the target arch and branch, with the
# repository at /work and the packages in /work/out/. apk checks the
# signatures with the key in /work/out/keys/.
set -eu

arch=$(apk --print-arch)
cp /work/out/keys/*.pub /etc/apk/keys/
apk add --quiet openrc
apk add /work/out/apk/"$arch"/*.apk
sh -euc "${1:-true}"
echo "test.sh: $(cat /etc/alpine-release) $arch: the packages install and the test passes"
