#!/bin/bash

# Run me from the root of the repo!

TOOLCHAIN_URL=https://github.com/OpenOrbis/OpenOrbis-PS4-Toolchain/releases/latest/download/toolchain-llvm-18.tar.gz

mkdir -p orbis-deps/

wget $TOOLCHAIN_URL
tar -xf ./toolchain-llvm-18.tar.gz -C ./orbis-deps
rm -f toolchain-llvm-18.tar.gz
