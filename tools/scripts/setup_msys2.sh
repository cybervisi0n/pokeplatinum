#!/bin/bash

echo Setting up MSys2 environment!

pacman -S --noconfirm make p7zip git python3 flex bison ninja unzip mingw-w64-ucrt-x86_64-gcc \
 mingw-w64-ucrt-x86_64-SDL2 mingw-w64-ucrt-x86_64-nasm mingw-w64-ucrt-x86_64-enet  \
 mingw-w64-ucrt-x86_64-arm-none-eabi-gcc zip mingw-w64-ucrt-x86_64-libpng mingw-w64-ucrt-x86_64-pkg-config \
 mingw-w64-ucrt-x86_64-libsystre

# Ensure p7zip is installed, somehow in the CI environment it was skipped
pacman -S --noconfirm p7zip

# Install the non-ucrt version so it doesnt mess up the build
pacman -S  --noconfirm mingw-w64-x86_64-gdb

# Set git options
git config --global core.autocrlf true