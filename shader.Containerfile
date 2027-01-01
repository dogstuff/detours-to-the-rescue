# Forky ships the vkd3d compiler that shadercross needs for DXBC.
FROM docker.io/library/debian:forky-slim AS compiler

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates cmake curl gcc libc6-dev libsdl3-dev libspirv-cross-c-shared-dev make

WORKDIR /src

RUN curl -fsSL --retry 3 -o dxc.tar.gz \
        https://github.com/microsoft/DirectXShaderCompiler/releases/download/v1.10.2611/linux_dxc_2026_11_25.x86_x64.tar.gz \
    && echo "71ee050836a94a9086dd8dfae37c7aa82e7bec55743f4601c3c38d6fb648f005  dxc.tar.gz" | sha256sum -c - \
    && tar -xzf dxc.tar.gz -C /usr/local

RUN curl -fsSL --retry 3 -o shadercross.tar.gz \
        https://codeload.github.com/libsdl-org/SDL_shadercross/tar.gz/6b06e55c7c5d7e7a09a8a14f76e866dcfad5ab99 \
    && echo "2281ee0e2ccccd068777e0987dfdf2013d8164a80267bc515f5f9b0d875fb9fa  shadercross.tar.gz" | sha256sum -c - \
    && tar -xzf shadercross.tar.gz --strip-components=1 \
    && cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_LIBDIR=lib -DSDLSHADERCROSS_INSTALL=ON \
    && cmake --build build --parallel 2 --target install

FROM docker.io/library/debian:forky-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
        glslc libsdl3-0 libspirv-cross-c-shared0 libvkd3d-utils1 xxd \
    && rm -rf /var/lib/apt/lists/*

COPY --from=compiler /usr/local/bin/shadercross /usr/local/bin/
COPY --from=compiler /usr/local/lib/ /usr/local/lib/
RUN ldconfig

WORKDIR /workspace
