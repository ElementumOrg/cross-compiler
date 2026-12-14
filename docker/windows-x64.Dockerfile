FROM elementumorg/cross-compiler:base

RUN apt-get update && apt-get -y install --no-install-recommends \
    g++-mingw-w64-x86-64 \
    zlib1g-dev \
    libcurl4-openssl-dev \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

ENV CROSS_TRIPLE="x86_64-w64-mingw32"
ENV CROSS_ROOT="/usr/${CROSS_TRIPLE}"
ENV PATH="${PATH}:${CROSS_ROOT}/bin:${CROSS_ROOT}/go/bin"
ENV LD_LIBRARY_PATH="${CROSS_ROOT}/lib"
ENV PKG_CONFIG_PATH="${CROSS_ROOT}/lib/pkgconfig"

# The posix thread model: the default win32 one has no std::thread / std::mutex (needed by libtorrent 1.2)
RUN update-alternatives --set ${CROSS_TRIPLE}-gcc /usr/bin/${CROSS_TRIPLE}-gcc-posix && \
    update-alternatives --set ${CROSS_TRIPLE}-g++ /usr/bin/${CROSS_TRIPLE}-g++-posix && \
    cd /usr/bin && \
    ln -s ${CROSS_TRIPLE}-gcc ${CROSS_TRIPLE}-cc
