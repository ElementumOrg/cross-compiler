FROM elementumorg/cross-compiler:base

# Fail a RUN when any command in a pipe fails (e.g. a broken download piped into tar)
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ENV CROSS_TRIPLE="arm-linux-gnueabihf"
ENV CROSS_ROOT="/usr/${CROSS_TRIPLE}"
ENV PATH="${PATH}:${CROSS_ROOT}/bin:${CROSS_ROOT}/go/bin"
ENV LD_LIBRARY_PATH="${CROSS_ROOT}/lib"
ENV PKG_CONFIG_PATH="${CROSS_ROOT}/lib/pkgconfig"

# Raspberry Pi is ARMv6+VFP2, Debian armhf is ARMv7+VFP3, so Debian's cross compiler does not fit.
# The Raspberry Pi Linaro toolchain is GCC 4.8 (no C++14, needed by libtorrent 1.2), so this is a Bootlin
# toolchain: GCC 9.3, glibc 2.31 (as Raspberry Pi OS Bullseye) and an armv6 libstdc++.
ARG TOOLCHAIN=armv6-eabihf--glibc--stable-2020.08-1
ARG TOOLCHAIN_SHA256=539e31b3bdcf76c3d6710951c74fbe682e2de8da4d110b981e9108b656890f4a
RUN wget -qO /tmp/toolchain.tar.bz2 "https://toolchains.bootlin.com/downloads/releases/toolchains/armv6-eabihf/tarballs/${TOOLCHAIN}.tar.bz2" && \
    echo "${TOOLCHAIN_SHA256}  /tmp/toolchain.tar.bz2" | sha256sum -c - && \
    tar -xjf /tmp/toolchain.tar.bz2 -C /usr && \
    mv "/usr/${TOOLCHAIN}" /usr/armv6-eabihf && \
    /usr/armv6-eabihf/relocate-sdk.sh && \
    rm /tmp/toolchain.tar.bz2

# Keep the ${CROSS_TRIPLE}-* tool names the builds use. Wrappers, not symlinks: the Bootlin compiler
# wrapper finds its real binary by the name it is called with.
RUN mkdir -p ${CROSS_ROOT}/bin && \
    for tool in /usr/armv6-eabihf/bin/arm-buildroot-linux-gnueabihf-*; do \
        name=${tool##*/arm-buildroot-linux-gnueabihf-}; \
        case ${name} in *.br_real) continue ;; esac; \
        printf '#!/bin/sh\nexec %s "$@"\n' "${tool}" > /usr/bin/${CROSS_TRIPLE}-${name}; \
        chmod +x /usr/bin/${CROSS_TRIPLE}-${name}; \
    done && \
    ln -sf ${CROSS_TRIPLE}-gcc /usr/bin/${CROSS_TRIPLE}-cc && \
    ${CROSS_TRIPLE}-c++ --version
