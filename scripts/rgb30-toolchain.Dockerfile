# Build image for the rgb30 platform: the Powkiddy RGB30 under NextUI on dArkOS.
#
# There is no LoveRetro toolchain image for rgb30. NextUI's rgb30 platform runs
# on top of dArkOS, which is Debian 13 (trixie) for arm64, so the pak builds
# natively in trixie against the same glibc (2.41) and SDL2 (2.32) the device
# has. On an arm64 host this needs no emulation; elsewhere Docker runs it under
# qemu.
#
# It sets the variables the LoveRetro images export from ~/.bashrc and the
# Makefile reads: CROSS_ROOT (only its include/ is used, and /usr/include there
# would break libstdc++'s #include_next, so it is an empty directory), an
# empty CMAKE_TOOLCHAIN_FILE for a native build, CC for dsp-pad-guid and
# READELF for check-abi.sh. libvulkan-dev supplies only the headers for the
# Vulkan tier: DSperate dlopens libvulkan on the device, which dArkOS ships
# with the Mali-G52 blob as its driver (rk_vk.json).
FROM --platform=linux/arm64 debian:trixie-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential cmake ninja-build pkg-config git ca-certificates wget \
        libsdl2-dev libvulkan-dev \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /opt/rgb30/include

ENV UNION_PLATFORM=rgb30 \
    CROSS_ROOT=/opt/rgb30 \
    CMAKE_TOOLCHAIN_FILE= \
    CC=gcc \
    READELF=readelf
