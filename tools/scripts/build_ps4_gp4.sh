#!/bin/bash

# Usage build_ps4_gp4.sh {repo root} {eboot.bin} {sce_sys source dir} {title_id} {label}

REPO_ROOT=$1
EBOOT_BIN=$2
SCE_SYS_SOURCE_DIR=$3
TITLE_ID=$4
LABEL=$5
OUTPUT_DIR=$4

export DOTNET_SYSTEM_GLOBALIZATION_INVARIANT=1

LABEL="$(printf '%s' "$LABEL" | tr '[:lower:]' '[:upper:]' | tr -cd 'A-Z0-9')"
LABEL="$(printf '%-16s' "${LABEL:0:16}" | tr ' ' '0')"

CONTENT_ID="IV0000-${TITLE_ID}_00-${LABEL}"

# Eboot
mkdir -p $OUTPUT_DIR
cp $EBOOT_BIN $OUTPUT_DIR/eboot.bin

# scePiglet and libc.prx
mkdir -p $OUTPUT_DIR/sce_module
cp $OO_PS4_TOOLCHAIN/samples/piglet/sce_module/libc.prx $OUTPUT_DIR/sce_module/libc.prx
cp $OO_PS4_TOOLCHAIN/samples/piglet/sce_module/libSceFios2.prx $OUTPUT_DIR/sce_module/libSceFios2.prx

# sce_sys
mkdir -p $OUTPUT_DIR/sce_sys
cp $SCE_SYS_SOURCE_DIR/icon0.png $OUTPUT_DIR/sce_sys/icon0.png

# Build param.sfo
SFO=$OUTPUT_DIR/sce_sys/param.sfo
$OO_PS4_TOOLCHAIN/bin/linux/PkgTool.Core sfo_new "$SFO"
set_entry() { "$OO_PS4_TOOLCHAIN/bin/linux/PkgTool.Core" sfo_setentry "$SFO" "$1" --type "$2" --maxsize "$3" --value "$4" >/dev/null; }
set_entry APP_TYPE Integer 4 0
set_entry ATTRIBUTE Integer 4 0x20814016
set_entry ATTRIBUTE2 Integer 4 0x6
set_entry CATEGORY Utf8 4 gde
set_entry FORMAT Utf8 4 obs
set_entry SYSTEM_VER Integer 4 0x3fc

# App specific sfo entries
set_entry APP_VER Utf8 8 "00.01"
set_entry CONTENT_ID Utf8 48 "$CONTENT_ID"
set_entry DOWNLOAD_DATA_SIZE Integer 4 0
set_entry TITLE Utf8 128 "Pokémon Platinum"
set_entry TITLE_ID Utf8 12 "$TITLE_ID"
set_entry VERSION Utf8 8 "00.01"


cp -u $REPO_ROOT/res/pc_port/header.bin $OUTPUT_DIR/header.bin
cp -u $REPO_ROOT/res/pc_port/dwc_nv.bin $OUTPUT_DIR/firmware.bin

rm -f $OUTPUT_DIR/$TITLE_ID.gp4

cd $OUTPUT_DIR
$OO_PS4_TOOLCHAIN/bin/linux/create-gp4 -out $TITLE_ID.gp4 --content-id="$CONTENT_ID" --files "eboot.bin sce_sys/param.sfo sce_sys/icon0.png sce_module/libSceFios2.prx sce_module/libc.prx"