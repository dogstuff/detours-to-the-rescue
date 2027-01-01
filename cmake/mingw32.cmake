set(CMAKE_SYSTEM_NAME Windows)
set(CMAKE_SYSTEM_PROCESSOR i686)

set(CMAKE_C_COMPILER i686-w64-mingw32-gcc)
set(CMAKE_CXX_COMPILER i686-w64-mingw32-g++)

if(CMAKE_HOST_WIN32)
    set(CMAKE_RC_COMPILER windres)
else()
    set(CMAKE_RC_COMPILER i686-w64-mingw32-windres)
    set(CMAKE_CROSSCOMPILING_EMULATOR wine)
endif()

find_program(CMAKE_AR i686-w64-mingw32-gcc-ar REQUIRED)
find_program(CMAKE_RANLIB i686-w64-mingw32-gcc-ranlib REQUIRED)

# Link the compiler runtime into test executables as well as the distribution.
add_link_options(-static)

if(DEFINED ENV{DTTR_TOOLCHAIN_DIR})
    # Containers keep libraries in the image and read shaders from the checkout.
    set(DTTR_TOOLCHAIN_DIR "$ENV{DTTR_TOOLCHAIN_DIR}")
else()
    get_filename_component(DTTR_TOOLCHAIN_DIR "${CMAKE_CURRENT_LIST_DIR}/../.toolchain/mise" ABSOLUTE)
    set(DTTR_SIDECAR_CACHED_SDL3GPU_SHADER_DIR "${DTTR_TOOLCHAIN_DIR}/shaders")
endif()

# Keep host tools on PATH, but never link the host's SDL or cmocka.
set(CMAKE_FIND_ROOT_PATH "${DTTR_TOOLCHAIN_DIR}")
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)

set(sdl "${DTTR_TOOLCHAIN_DIR}/sdl3/i686-w64-mingw32")
set(mixer "${DTTR_TOOLCHAIN_DIR}/sdl3_mixer/i686-w64-mingw32")
set(ENV{PKG_CONFIG_PATH} "")
cmake_path(CONVERT "${sdl}/lib/pkgconfig;${mixer}/lib/pkgconfig" TO_NATIVE_PATH_LIST pkg_dirs)
set(ENV{PKG_CONFIG_LIBDIR} "${pkg_dirs}")
