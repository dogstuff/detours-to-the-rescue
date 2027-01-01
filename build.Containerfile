FROM docker.io/library/debian:trixie-slim AS build

ENV MISE_DATA_DIR=/opt/mise

RUN echo 'APT::Install-Recommends "false";' > /etc/apt/apt.conf.d/99build \
    && apt-get update && apt-get install -y ca-certificates curl git \
    && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL --retry 3 -o mise.tar.gz \
        https://github.com/jdx/mise/releases/download/v2026.12.23/mise-v2026.12.23-linux-x64.tar.gz \
    && echo "cf101073270391efedef26d4045b2b5b6a7f03972de11ba0ae62f10a31e4244b  mise.tar.gz" | sha256sum -c - \
    && tar -xzf mise.tar.gz -C /usr/local/bin --strip-components=2 mise/bin/mise \
    && rm mise.tar.gz

WORKDIR /opt/dttr
COPY mise.toml mise.lock ./

RUN mise trust && mise install --locked \
    && apt-get update && mise bootstrap packages apply --manager apt --yes \
    && rm -rf /var/lib/apt/lists/*

COPY mingw.toml requirements.txt ./
COPY scripts/setup-mingw.py scripts/

# Each pipeline supplies its own shaders from the current checkout.
RUN DTTR_SKIP_SHADERS=1 UV_NO_CACHE=1 mise run setup \
    && ln -s "$(mise which just)" /usr/local/bin/just \
    && ln -s "$(dirname "$(mise which node)")" /opt/node-bin

ENV PATH="/opt/dttr/.venv/bin:/opt/node-bin:$PATH" \
    VIRTUAL_ENV=/opt/dttr/.venv \
    DTTR_MISE=1 \
    DTTR_TOOLCHAIN_DIR=/opt/dttr/.toolchain/mise \
    DTTR_USE_CACHED_SDL3GPU_SHADERS=ON

WORKDIR /workspace

FROM build AS test

RUN dpkg --add-architecture i386 \
    && apt-get update && apt-get install -y graphviz wine wine32:i386 \
    && rm -rf /var/lib/apt/lists/*

ENV WINEARCH=win32 WINEDEBUG=-all WINEDLLOVERRIDES="mscoree,mshtml="

# Debian 13's glab predates securefile download.
COPY --from=registry.gitlab.com/gitlab-org/cli:v1.141.0 /usr/bin/glab /usr/local/bin/glab
