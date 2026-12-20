#!/bin/sh

# Downloads the W3C XML conformance suite, unless it's here already, runs it
# and compares the result with run.expected.
#
#   ./check.sh llvm
#   ./check.sh wasm
#   ./check.sh dotnet
#
# The suite isn't in this repository because the terms of some of its files
# don't allow it.

set -eu

cd "$(dirname "$0")"

if [ ! -d suite/xmlconf ]; then
    mkdir -p suite
    curl -fsSL --retry 5 -o suite/xmlts.tar.gz https://www.w3.org/XML/Test/xmlts20130923.tar.gz
    echo "9b61db9f5dbffa545f4b8d78422167083a8568c59bd1129f94138f936cf6fc1f  suite/xmlts.tar.gz" | sha256sum -c - >&2
    tar -xzf suite/xmlts.tar.gz -C suite
fi

# Small pieces put the end of one in the middle of everything.
for size in 11 65536; do
    ghul run --target "$1" -- "$PWD/suite/xmlconf" "$size" | diff run.expected -
done
