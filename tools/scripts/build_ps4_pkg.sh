#!/bin/bash

# Usage build_ps4_pkg.sh {build_root} {title id}

BUILD_ROOT=$1
TITLE_ID=$2


export DOTNET_SYSTEM_GLOBALIZATION_INVARIANT=1
export LD_LIBRARY_PATH=$LD_LIBRARY_PATH:$OO_PS4_TOOLCHAIN/bin/linux/


cd $BUILD_ROOT/$TITLE_ID
$OO_PS4_TOOLCHAIN/bin/linux/PkgTool.Core pkg_build $TITLE_ID.gp4 $BUILD_ROOT
