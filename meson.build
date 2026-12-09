project('pokeplatinum', ['c', 'cpp', 'nasm'],
    version: '1.0',
    meson_version: '>=1.12.0',
    default_options : [
        'buildtype=plain',
        'warning_level=0'
    ]
)

fs = import('fs')
build_target = get_option('build_target')

############################################################
###                    INCLUDE PATHS                     ###
############################################################
public_includes = include_directories('include', 'asm')
toplevel_includes = include_directories('.')


############################################################
###                    COMPILER FLAGS                    ###
############################################################
if (build_target == 'arm')
shared_args = [
    '-proc', 'arm946e',
    '-enum', 'int',
    '-Cpp_exceptions', 'off',
    '-gccext,on',
    '-msgstyle', 'gcc',
    '-ipa', 'file',
    '-interworking',
    '-inline', 'on,noauto',
    '-char', 'signed',
    '-nosyspath',
    '-stdinc',
    '-sym', 'on',
    '-DPOKEPLATINUM_GENERATED_ENUM',
    '-D_MSL_RESTRICT=',
]
else
shared_args = ['-DPOKEPLATINUM_GENERATED_ENUM', '-g']
endif

if get_option('revision') == '0'
    shared_args += [
        '-DPOKEPLATINUM_REVISION=0'
    ]
else
    shared_args += [
        '-DPOKEPLATINUM_REVISION=1'
    ]
endif

if (build_target == 'win64')
	shared_args += [
		'-w'
	]
endif

if (build_target == 'arm')
if get_option('gdb_debugging')
    shared_args += [
        '-O1,p',
#        '-inline', 'off' todo: figure out why this makes the rom crash after the copyright screen
    ]
else
    shared_args += '-O4,p'
endif
endif

if get_option('tracy_enable')
    shared_args += '-DTRACY_ENABLE'
endif

if (build_target == 'nx')
    shared_args += [ '-D__SWITCH__' ]

    if(get_option('tracy_enable'))
    add_global_arguments(['-D__SWITCH__', 
                          '-DTRACY_ENABLE',        
                          '-I/opt/devkitpro/portlibs/switch/include',
                          '-I/opt/devkitpro/libnx/include'],
        language: 'cpp',
        native: false
    )
    else
    add_global_arguments(['-D__SWITCH__',         
                          '-I/opt/devkitpro/portlibs/switch/include',
                          '-I/opt/devkitpro/libnx/include'],
        language: 'cpp',
        native: false
    )
    endif

endif


c_args = []
cpp_args = []
if (build_target == 'arm')
    c_args = shared_args + ['-lang', 'c99']
    cpp_args = shared_args + ['-RTTI', 'off']
else
    c_args = shared_args
    cpp_args = shared_args
endif

add_global_arguments(c_args,
    language: 'c',
    native: (build_target == 'linux' or build_target == 'win64')
)

add_global_arguments(cpp_args,
    language: 'cpp',
    native: (build_target == 'linux' or build_target == 'win64')
)

pokeplatinum_args = [
    '-DPM_KEEP_ASSERTS',
    '-DGAME_VERSION=VERSION_PLATINUM',
    '-DGAME_LANGUAGE=LANGUAGE_ENGLISH'
]

if(build_target != 'arm')
    pokeplatinum_args += [
        '-std=c99'
    ]
endif

if(build_target == 'nx' or build_target == 'ounce')
    pokeplatinum_args += '-fPIC'
endif

if get_option('gdb_debugging')
    pokeplatinum_args += '-DGDB_DEBUGGING'
endif

if get_option('logging_enabled')
    pokeplatinum_args += [
        '-DLOGGING_ENABLED',
    ]
endif

asm_args = [
    '-proc', 'arm5TE',
    '-16',
    '-gccinc'
]

if (build_target == 'arm')
link_args = [
    '-w', 'off',
    '-proc', 'arm946e',
    '-nopic',
    '-nopid',
    '-interworking',
    '-map', 'closure,unused',
    '-symtab', 'sort',
    '-msgstyle' ,'gcc',
    '-m', '_start',
    '-force_active', 'DGTi_hash2_arm4_small',
    '-sym', 'on'
]
elif (build_target == 'nx')
link_args = [
    '-specs=/opt/devkitpro/libnx/switch.specs',
    '-g',
    '-march=armv8-a+crc+crypto',
    '-mtune=cortex-a56',
    '-mtp=soft',
    '-fPIE',
    '--verbose',
    '-Wl,-Map=main.map'
]
elif (build_target == 'ounce')
link_args = [
    '-specs=/opt/devkitpro/libounce/switch.specs',
    '-g',
    '-mtp=soft',
    '-fPIE',
    '--verbose',
    '-Wl,-Map=main.map'
]
elif (build_target == 'orbis')
link_args = [
    '-fuse-ld=lld',
    '-pie',
    '-nostdlib',
    '-isysroot',
    meson.global_source_root() + '/orbis-deps/OpenOrbis/PS4Toolchain',
    '-Wl,--script',
    meson.global_source_root() + '/orbis/link.x',
    '-L' + meson.global_source_root() + '/orbis-deps/OpenOrbis/PS4Toolchain/lib',
    '-lkernel',
    '-lSceAudioOut',
    '-lScePad',
    '-lScePigletv2VSH',
    '-lSceUserService',
    '-lSceVideoOut',
    meson.global_source_root() + '/orbis-deps/OpenOrbis/PS4Toolchain/lib/libc.a',
    meson.global_source_root() + '/orbis-deps/OpenOrbis/PS4Toolchain/lib/libc++.a',
    meson.global_source_root() + '/orbis-deps/OpenOrbis/PS4Toolchain/lib/crtlib.o',
    meson.global_source_root() + '/orbis-deps/OpenOrbis/PS4Toolchain/lib/crt1.o'
]
elif (build_target == 'prospero')
link_args = [
    '-nostartfiles',
    '-T' + meson.global_source_root() + '/' + 'prospero/ps5-elf.ld',
    '-e',
    '_start',
    '-Wl,--version-script=' + meson.global_source_root() + '/' + 'prospero/ps5-app-symbols.map',
    '-pthread',
    # Vulkan dispatch will be messed up without this
    '-L' + meson.global_source_root() + '/prospero-deps/lib',
    '-Wl,--whole-archive',
    '-lvulkan_radeon',
    '-Wl,--no-whole-archive',
    '-Wl,--wrap=malloc',
    '-Wl,--wrap=calloc',
    '-Wl,--wrap=realloc',
    '-Wl,--wrap=free',
    '-Wl,--wrap=posix_memalign',
    '-Wl,--wrap=aligned_alloc',
    '-Wl,--wrap=memalign',
    '-Wl,--wrap=malloc_usable_size',
    '-Wl,--wrap=reallocf',
    '-Wl,--wrap=reallocarray'
]
else
link_args = [
]
endif

############################################################
###                     DEPENDENCIES                     ###
############################################################
libntr_prj = subproject('libntr',
    default_options: [
        'card_game_code=CPUE',
        'card_maker_code=01'
    ])

nitrosdk_dep = dependency('NitroSDK',
    default_options: {
        'mwrap_sdk': '2.0/sp1p2',
        'sp1p3_conditionals': true,
    }
)

nitrosystem_dep = dependency('NitroSystem',
    default_options: {
        'mwrap_sdk': '2.0/sp2',
    }
)

nitrowifi_dep = dependency('NitroWiFi',
    default_options: {
        'mwrap_sdk': '2.0/sp1p2',
        'sp1p3_conditionals': true,
    }
)

nitrodwc_dep = dependency('NitroDWC',
    default_options: {
        'mwrap_sdk': '2.0/sp2p2',
        'link_ppwlobby': true,
    }
)

libvct_dep = dependency('libvct')
if (build_target == 'arm')
libsyscall_dep = dependency('libsyscall')
endif

############################################################
###                       CONSTS                         ###
############################################################
subdir('generated')


############################################################
###                        TOOLS                         ###
############################################################
subdir('tools')


############################################################
###                      SPEC FILES                      ###
############################################################
subdir('platinum.us')


############################################################
###                  INTERNAL LIBRARIES                  ###
############################################################
subdir('lib')


############################################################
###                     FILE SYSTEM                      ###
############################################################
subdir('res')

############################################################
###                     ARM9 BINARY                      ###
############################################################
subdir('src')

trainer_ai_extra_defines = []

if(build_target == 'prospero')
    trainer_ai_extra_defines += ['-DSDK_BUILD_PROSPERO']
endif

if (build_target == 'arm')
trainer_ai_o = custom_target(
    'trainer_ai_script.o',
    output: 'trainer_ai_script.o',
    input: files('src/battle/trainer_ai/script.s'),
    command: [
        make_script_bin_sh,
        '-i', meson.global_source_root() / 'include',
        '-i', meson.global_source_root() / 'asm',
        '-i', meson.global_build_root(),
        '--depfile', '@DEPFILE@',
        '--enumproc', enumproc_exe,
        '--assembler', arm_none_eabi_gcc_exe,
        '--compile-only',
        '--output', '@OUTPUT@',
        '@INPUT@',
    ],
    depfile: '@BASENAME@.d',
)
elif(build_target == 'nx' or build_target == 'ounce')
trainer_ai_ss = custom_target(
    'trainer_ai_script.ss',
    output: 'trainer_ai_script.ss',
    input: files('src/battle/trainer_ai/script.s'),
    command: [
        'gcc',
        '-D__ASSEMBLER__',
        '-I', meson.global_source_root() / 'asm',
        '-I', meson.global_build_root(),
        '-I', meson.global_source_root() / 'include',
        '-MD', '-MF', '@DEPFILE@',
        '-E', '-nostdinc', '-'
    ],
    depfile: '@BASENAME@.d',
    capture: true,
    feed: true
)

trainer_ai_enumproc_ss = custom_target(
    'trainer_ai_script.enumproc.ss',
    output: 'trainer_ai_script.enumproc.ss',
    input: trainer_ai_ss,
    command: [
        enumproc_exe
    ],
    capture: true,
    feed: true
)

trainer_ai_o = custom_target(
    'trainer_ai_script.o',
    output: 'trainer_ai_script.o',
    input: trainer_ai_enumproc_ss,
    command: [
        '/opt/devkitpro/devkitA64/bin/aarch64-none-elf-as',
        '-I', meson.global_source_root() / 'asm',
        '-I', meson.global_build_root(),
        '-o', '@OUTPUT@',
        '@INPUT@',
    ],
    depfile: '@BASENAME@.d'
)
else
trainer_ai_ss = custom_target(
    'trainer_ai_script.ss',
    output: 'trainer_ai_script.ss',
    input: files('src/battle/trainer_ai/script.s'),
    command: [
        'gcc',
        '-D__ASSEMBLER__',
        trainer_ai_extra_defines,
        '-I', meson.global_source_root() / 'asm',
        '-I', meson.global_build_root(),
        '-I', meson.global_source_root() / 'include',
        '-MD', '-MF', '@DEPFILE@',
        '-E', '-nostdinc', '-'
    ],
    depfile: '@BASENAME@.d',
    capture: true,
    feed: true
)

trainer_ai_enumproc_ss = custom_target(
    'trainer_ai_script.enumproc.ss',
    output: 'trainer_ai_script.enumproc.ss',
    input: trainer_ai_ss,
    command: [
        enumproc_exe
    ],
    capture: true,
    feed: true
)

trainer_ai_o = custom_target(
    'trainer_ai_script.o',
    output: 'trainer_ai_script.o',
    input: trainer_ai_enumproc_ss,
    command: [
        'as',
        '-I', meson.global_source_root() / 'asm',
        '-I', meson.global_build_root(),
        '-o', '@OUTPUT@',
        '@INPUT@',
    ],
    depfile: '@BASENAME@.d'
)
endif

pokeplatinum_port_c = files(
    'src/port/sim_config_prj.c'
)

if(build_target != 'arm')
pokeplatinum_port_c += files(
    'src/port/charcode_convert.c',
    'src/port/debug_field.c',
    'src/port/savedata_upgrade.c',
    'src/port/sim_gui_prj.cpp',
    'src/port/gui_cheats.cpp',
    'src/port/gui_configPrj.cpp',
    'src/port/gui_createitem.cpp',
    'src/port/gui_createitem_utils.c',
    'src/port/gui_createmon.cpp',
    'src/port/gui_createmon_utils.c',
    'src/port/gui_mapjump.cpp',
    'src/port/gui_mapjump_utils.c'
)

if(build_target == 'linux')
pokeplatinum_port_c += files(
    'src/port/sim_icon.cpp'
)
endif
endif

if (build_target == 'arm')
libmslc = fs.copyfile('tools/metroskrew/lib/metroskrew/sdk/ds/2.0/sp2/msl/MSL_C/MSL_ARM/Lib/MSL_C_NITRO_Ai_LE.a')
libmslcpp = fs.copyfile('tools/metroskrew/lib/metroskrew/sdk/ds/2.0/sp2/msl/MSL_C++/MSL_ARM/Lib/MSL_CPP_NITRO_Ai_LE.a')

main = executable('main',
    sources: [
        pokeplatinum_c,
        pokeplatinum_port_c,
        c_consts_generators,
        naix_headers,
        h_headers,
        embed_headers,
    ],
    objects: trainer_ai_o,
    c_args: [
        pokeplatinum_args,
        '-thumb',
        '-requireprotos'
    ],
    c_pch: 'include/pch/global_pch.h',
    include_directories: [
        public_includes,
        libcrypto_public_includes,
        libgds_public_includes,
        libspl_public_includes,
        ppwlobby_public_includes,
    ],
    dependencies: [
        nitrosdk_dep,
        nitrosystem_dep,
        nitrowifi_dep,
        nitrodwc_dep,
        libvct_dep,
        libsyscall_dep,
    ],
    link_with: [
        libcrypto_ov97,
        libcrypto_static,
        libgds,
        libspl,
        libmslc,
        libmslcpp,
        libdwcenc,
        libdwcppwlobby,
        libdwcilobby
    ],
    link_args: [
        link_args,
        'platinum.us/main.lcf'
    ],
    link_depends: main_lcf,
    native: false
)
endif
if (build_target == 'linux')
main = executable('main',
    sources: [
        pokeplatinum_c,
        pokeplatinum_port_c,
        c_consts_generators,
        naix_headers,
        h_headers,
        embed_headers,
    ],
    objects: trainer_ai_o,
    c_args: [
        pokeplatinum_args,
    ],
    c_pch: 'include/pch/global_pch.h',
    include_directories: [
        public_includes,
        libcrypto_public_includes,
        libgds_public_includes,
        libspl_public_includes,
        ppwlobby_public_includes,
    ],
    dependencies: [
        nitrosdk_dep,
        nitrosystem_dep,
        nitrowifi_dep,
        nitrodwc_dep,
        libvct_dep,
    ],
    link_with: [
        libspl,
        libcrypto_ov97,
        libcrypto_static,
        libgds,
        libdwcenc,
        libdwcppwlobby,
        libdwcilobby,
    ],
    link_args: [
        link_args,
    ],
    native: true
)
endif
if (build_target == 'win64')
ws2_32_lib = meson.get_compiler('c').find_library('ws2_32')

ws2_32_dep = declare_dependency(dependencies: [ws2_32_lib])

main = executable('main',
    sources: [
        pokeplatinum_c,
        pokeplatinum_port_c,
        c_consts_generators,
        naix_headers,
        h_headers,
        embed_headers,
        win64_icon_o
    ],
    objects: trainer_ai_o,
    c_args: [
        pokeplatinum_args,
    ],
    c_pch: 'include/pch/global_pch.h',
    include_directories: [
        public_includes,
        libcrypto_public_includes,
        libgds_public_includes,
        libspl_public_includes,
        ppwlobby_public_includes,
    ],
    dependencies: [
        nitrosdk_dep,
        nitrosystem_dep,
        nitrowifi_dep,
        nitrodwc_dep,
        libvct_dep,
        ws2_32_dep,
    ],
    link_with: [
        libspl,
        libcrypto_ov97,
        libcrypto_static,
        libgds,
        libdwcenc,
        libdwcppwlobby,
        libdwcilobby,
    ],
    link_args: [
        link_args,
    ],
    native: true
)
endif
if (build_target == 'nx' or build_target == 'ounce')
main = executable('main',
    sources: [
        pokeplatinum_c,
        pokeplatinum_port_c,
        c_consts_generators,
        naix_headers,
        h_headers,
        embed_headers,
    ],
    objects: trainer_ai_o,
    c_args: [
        pokeplatinum_args,
    ],
    c_pch: 'include/pch/global_pch.h',
    include_directories: [
        public_includes,
        libcrypto_public_includes,
        libgds_public_includes,
        libspl_public_includes,
        ppwlobby_public_includes,
    ],
    dependencies: [
        nitrosdk_dep,
        nitrosystem_dep,
        nitrowifi_dep,
        nitrodwc_dep,
        libvct_dep,
    ],
    link_with: [
        libspl,
        libcrypto_ov97,
        libcrypto_static,
        libgds,
    ],
    link_args: [
        link_args,
    ],
    native: false
)
endif
if(build_target == 'orbis')
main = executable('main',
    sources: [
        pokeplatinum_c,
        pokeplatinum_port_c,
        c_consts_generators,
        naix_headers,
        h_headers,
        embed_headers,
    ],
    objects: trainer_ai_o,
    c_args: [
        pokeplatinum_args,
    ],
    c_pch: 'include/pch/global_pch.h',
    include_directories: [
        public_includes,
        libcrypto_public_includes,
        libgds_public_includes,
        libspl_public_includes,
        ppwlobby_public_includes,
    ],
    dependencies: [
        nitrosdk_dep,
        nitrosystem_dep,
        nitrowifi_dep,
        nitrodwc_dep,
        libvct_dep
    ],
    link_with: [
        libspl,
        libcrypto_ov97,
        libcrypto_static,
        libgds,
    ],
    link_args: [
        link_args,
    ],
    native: false
)
endif
if (build_target == 'prospero')
subdir('prospero')

subproject('ps5-app-crt')
ps5_app_crt_dep = dependency('ps5-app-crt')

main = executable('main',
    sources: [
        pokeplatinum_c,
        pokeplatinum_port_c,
        c_consts_generators,
        naix_headers,
        h_headers,
        embed_headers,
    ],
    objects: trainer_ai_o,
    c_args: [
        pokeplatinum_args,
    ],
    c_pch: 'include/pch/global_pch.h',
    include_directories: [
        public_includes,
        libcrypto_public_includes,
        libgds_public_includes,
        libspl_public_includes,
        ppwlobby_public_includes,
    ],
    dependencies: [
        nitrosdk_dep,
        nitrosystem_dep,
        nitrowifi_dep,
        nitrodwc_dep,
        libvct_dep,
        ps5_app_crt_dep
    ],
    link_with: [
        libspl,
        libcrypto_ov97,
        libcrypto_static,
        libgds,
    ],
    link_args: [
        link_args,
    ],
    native: false
)
endif

############################################################
###                    ARM7 BINARIES                     ###
############################################################
ichneumon_sub = libntr_prj.get_variable('ichneumon_sub')
ichneumon_sub_defs = []


############################################################
###                        DS ROM                        ###
############################################################
if(build_target == 'arm')
pokeplatinum_nds = custom_target('pokeplatinum.us.nds',
    output: 'pokeplatinum.us.nds',
    input: [
        main,
        rom_header_template,
        icon_png,
        ichneumon_sub,
        nitrofs_files,
    ],
    command : [
        nitrorom_exe,
        'pack',
        '-DHEADER_TEMPLATE=@INPUT1@', # rom_header_template
        '-DICON_PNG=@INPUT2@',        # icon_png
        '-DARM7_NEF=@INPUT3@',        # ichneumon_sub
        '--output=@OUTPUT0@',         # pokeplatinum.us.nds
        rom_ini,
        filesys_csv,
    ],
    depends: map_data_stamp,
    build_by_default: true
)
elif (build_target == 'nx' or build_target == 'ounce')
copy_files_script = files('tools/scripts/copy_pc_files.sh')

pokeplatinum_nds = custom_target('pokeplatinum.us',
    output: 'pokeplatinum.us',
    input: [
        main,
        rom_header_template,
        icon_png,
        ichneumon_sub,
        ichneumon_sub_defs,
        nitrofs_files,
    ],
    command : [
        copy_files_script,
        meson.global_build_root(),
        filesys_csv,
        'pokeplatinum',
        '-nx'
    ],
    build_by_default: true
)
elif(build_target == 'orbis')
# Orbis authoring
orbis_title_id = 'PKMN02008'
orbis_label = 'POKEMONPL'

create_fself_exe = find_program('orbis-deps/OpenOrbis/PS4Toolchain/bin/linux/create-fself', native: true)
build_gp4_sh = find_program('tools/scripts/build_ps4_gp4.sh', native: true)
build_pkg_sh = find_program('tools/scripts/build_ps4_pkg.sh', native: true)

eboot_bin = custom_target(
    'eboot.bin',
    output: 'eboot.bin',
    depends: [
        main
    ],
    command: [
        create_fself_exe,
        '-in',
        main,
        '-out',
        'eboot.elf',
        '--eboot',
        'eboot.bin',
        '--paid',
        '0x3100000000000002'
    ]
)

pkmn_gp4 = custom_target(
    'PKMN02008.gp4',
    output: 'PKMN02008.gp4',
    depends: [
        eboot_bin
    ],
    command: [
        build_gp4_sh,
        meson.global_source_root(),
        eboot_bin,
        meson.global_source_root() + '/orbis/sce_sys',
        orbis_title_id,
        orbis_label,
    ]
)

pkmn_pkg = custom_target(
    'PKMN02008.pkg',
    output: 'PKMN02008.pkg',
    depends: [
        pkmn_gp4
    ],
    build_by_default: true,
    command: [
        build_pkg_sh,
        meson.global_build_root(),
        orbis_title_id,
    ]
)

elif(build_target == 'prospero')
# Create eboot and PPSA app folder
eboot_elf = custom_target(
    'eboot.elf',
    output: 'eboot.elf',
    depends: [
        main, 
        sce_agc_lib, 
        sce_agc_driver_lib
    ],
    command: [
        ps5_native_tool_exe,
        'link',
        '--in',
        main,
        '--out',
        '@OUTPUT@',
        '--stub-dir',
        meson.global_source_root() + '/prospero-deps/ps5-payload-sdk/target/lib',
        '--stub',
        sce_agc_lib,
        '--stub',
        sce_agc_driver_lib,
        '--module-sdk',
        '0x02000009',
        '--companion_sdk',
        '0x08050001',
        '--file-name',
        'eboot.elf'
    ]
)

# Sign eboot.elf to eboot.bin
eboot_bin = custom_target(
    'eboot.bin',
    output: 'eboot.bin',
    depends: [eboot_elf],
    command: [ ps5_native_tool_exe, 
               'self',
               '--sign',
               '--in',
               eboot_elf,
               '--out',
               '@OUTPUT@' ]
)

# Generate libc.prx stub (required by PS5 loader)
libc_prx = custom_target(
    'libc.prx',
    output: 'libc.prx',
    depends: [libc_elf],
    command: [ ps5_native_tool_exe, 
               'self',
               '--sign',
               '--in',
               libc_elf,
               '--out',
               '@OUTPUT@' ]
)

build_app_folder_sh = files('tools/scripts/build_ps5_folder.sh')
sce_sys_source = meson.project_source_root() + '/prospero/sce_sys'
app_folder = custom_target(
    'PPSA92008',
    output: 'PPSA92008',
    build_by_default: true,
    depends: [libc_prx, eboot_bin],
    command: [
        build_app_folder_sh,
        meson.project_source_root(),
        eboot_bin,
        libc_prx,
        sce_sys_source,
        '@OUTPUT@'
    ],
)

else
# Copy files into 'pc' folder
copy_files_script = files('tools/scripts/copy_pc_files.sh')

pokeplatinum_nds = custom_target('pokeplatinum.us',
    output: 'pokeplatinum.us',
    input: [
        main,
        rom_header_template,
        icon_png,
        ichneumon_sub,
        ichneumon_sub_defs,
        nitrofs_files,
    ],
    command : [
        copy_files_script,
        meson.global_build_root(),
        filesys_csv,
        'pokeplatinum'
    ],
    build_by_default: true
)
endif

############################################################
###                   GDB HELPERS                        ###
############################################################
nef_fixer = custom_target('debug.nef',
    output: [
        'debug.nef'
    ],
    input: [
        main
    ],
    command : [
        nef_fixer_py, '@INPUT@', '@OUTPUT@'
    ]
)

ovly_mapper = custom_target('overlay.map',
    output: [
        'overlay.map'
    ],
    input: [
        main_lsf
    ],
    command : [
        overlay_mapper_py, '@INPUT@', '@OUTPUT@'
    ]
)


############################################################
###                        TESTS                         ###
############################################################
sha1sum = find_program(['sha1sum', 'shasum'], native: true)

test('SBIN Checksums - Shared',
    sha1sum,
    args: ['-c', '--quiet', sbins_sha1]
)

test('SBIN Checksums - For Revision',
    sha1sum,
    args: ['-c', '--quiet', sbins_for_rev_sha1]
)

test('SBIN Checksums - ARM7',
    sha1sum,
    args: ['-c', '--quiet', sbins_arm7_sha1]
)

test('Filesystem Checksums',
    sha1sum,
    args: ['-c', '--quiet', filesys_sha1]
)

test('ROM Checksum',
    sha1sum,
    args: ['-c', '--quiet', rom_sha1]
)


############################################################
###                       POSTCONF                       ###
############################################################
meson.add_postconf_script(postconf_py)
