#!/bin/bash

# Run me from the root of the repo!

TOOLCHAIN_URL=https://github.com/OpenOrbis/OpenOrbis-PS4-Toolchain/releases/latest/download/toolchain-llvm-18.tar.gz

mkdir -p orbis-deps/

wget $TOOLCHAIN_URL
tar -xf ./toolchain-llvm-18.tar.gz -C ./orbis-deps
rm -f toolchain-llvm-18.tar.gz

# Copy the old openssl
cp orbis/libssl11/x86_64-linux-gnu/libcrypto.so.1.1 orbis-deps/OpenOrbis/PS4Toolchain/bin/linux/libcrypto.so.1.1
cp orbis/libssl11/x86_64-linux-gnu/libssl.so.1.1 orbis-deps/OpenOrbis/PS4Toolchain/bin/linux/libssl.so.1.1