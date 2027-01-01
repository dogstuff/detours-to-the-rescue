set(CMAKE_SYSTEM_NAME Windows)
set(CMAKE_SYSTEM_PROCESSOR i686)

set(CMAKE_C_COMPILER i686-w64-mingw32-gcc)
set(CMAKE_CXX_COMPILER i686-w64-mingw32-g++)
set(CMAKE_RC_COMPILER i686-w64-mingw32-windres)

find_program(CMAKE_AR i686-w64-mingw32-gcc-ar REQUIRED)
find_program(CMAKE_RANLIB i686-w64-mingw32-gcc-ranlib REQUIRED)
set(CMAKE_CROSSCOMPILING_EMULATOR wine)

# Link the compiler runtime into test executables as well as the distribution.
add_link_options(-static)

# The setup task links this file into the directory containing the Windows SDKs.
set(DTTR_TOOLCHAIN_DIR "${CMAKE_CURRENT_LIST_DIR}")
set(DTTR_SIDECAR_CACHED_SDL3GPU_SHADER_DIR "${DTTR_TOOLCHAIN_DIR}/shaders")

# Keep host tools on PATH, but never link the host's SDL or cmocka.
set(CMAKE_FIND_ROOT_PATH "${DTTR_TOOLCHAIN_DIR}")
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)

set(sdl "${DTTR_TOOLCHAIN_DIR}/sdl3/i686-w64-mingw32")
set(mixer "${DTTR_TOOLCHAIN_DIR}/sdl3_mixer/i686-w64-mingw32")
set(ENV{PKG_CONFIG_PATH} "")
set(ENV{PKG_CONFIG_LIBDIR} "${sdl}/lib/pkgconfig:${mixer}/lib/pkgconfig")
