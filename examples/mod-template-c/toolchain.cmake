set(CMAKE_SYSTEM_NAME Windows)
set(CMAKE_SYSTEM_PROCESSOR i686)
set(CMAKE_C_COMPILER i686-w64-mingw32-gcc)

if(CMAKE_HOST_WIN32)
    set(CMAKE_RC_COMPILER windres)
else()
    set(CMAKE_RC_COMPILER i686-w64-mingw32-windres)
endif()
