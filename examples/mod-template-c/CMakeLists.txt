cmake_minimum_required(VERSION 3.20)

set(CMAKE_CONFIGURATION_TYPES "debug;release" CACHE STRING "Available build configurations" FORCE)

project(minimal VERSION 0.1.0 LANGUAGES C)

set(CMAKE_C_STANDARD 17)
set(CMAKE_C_STANDARD_REQUIRED ON)

find_package(DTTRSDK CONFIG QUIET)
if(NOT DTTRSDK_FOUND)
    message(FATAL_ERROR
        "Could not find the DttR SDK.\n"
        "Run ./scripts/fetch-dttr.sh on Linux/macOS/Nix, "
        "run ./scripts/fetch-dttr.ps1 on Windows, "
        "or configure with -DDTTRSDK_DIR=/path/to/dttr/sdk."
    )
endif()

set(sdk_header "${DTTRSDK_DIR}/include/dttr_sdk.h")
set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS "${sdk_header}")
file(STRINGS "${sdk_header}" abi_define REGEX "^#define DTTR_SDK_ABI_VERSION ")
if(NOT abi_define MATCHES "^#define DTTR_SDK_ABI_VERSION +([0-9]+)u?$")
    message(FATAL_ERROR "Could not read DTTR_SDK_ABI_VERSION from ${sdk_header}")
endif()
set(mod_abi_version "${CMAKE_MATCH_1}")

add_library(dttr_minimal_mod SHARED
    src/mod.c
)

set_target_properties(dttr_minimal_mod PROPERTIES
    PREFIX ""
    OUTPUT_NAME "${PROJECT_NAME}-v${PROJECT_VERSION}-abiv${mod_abi_version}"
)

target_compile_definitions(dttr_minimal_mod PRIVATE
    MOD_NAME="${PROJECT_NAME}"
    MOD_VERSION="${PROJECT_VERSION}"
)
target_link_libraries(dttr_minimal_mod PRIVATE DTTR::sdk)
