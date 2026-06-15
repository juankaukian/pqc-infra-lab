FROM ubuntu:24.04 AS builder

ARG DEBIAN_FRONTEND=noninteractive
ARG OPENSSL_VERSION=3.4.1
ARG OPENSSL_SHA256=002a2d6b30b58bf4bea46c43bdd96365aaf8daa6c428782aa4feee06da197df3
ARG LIBOQS_REF=0.15.0
ARG OQS_PROVIDER_REF=0.11.0

ENV OQS_PREFIX=/opt/oqs
ENV OPENSSL_CONF=/opt/oqs/ssl/openssl.cnf
ENV LD_LIBRARY_PATH=/opt/oqs/lib64:/opt/oqs/lib
ENV PATH=/opt/oqs/bin:${PATH}

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential ca-certificates cmake curl git ninja-build perl pkg-config \
    bash coreutils grep sed gawk procps netcat-openbsd \
  && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /usr/local/src /opt/oqs

WORKDIR /usr/local/src
RUN curl -fsSLO "https://www.openssl.org/source/openssl-${OPENSSL_VERSION}.tar.gz" \
  && printf '%s  %s\n' "${OPENSSL_SHA256}" "openssl-${OPENSSL_VERSION}.tar.gz" | sha256sum -c - \
  && tar xzf "openssl-${OPENSSL_VERSION}.tar.gz" \
  && cd "openssl-${OPENSSL_VERSION}" \
  && ./config shared --prefix="${OQS_PREFIX}" --openssldir="${OQS_PREFIX}/ssl" \
  && make -j"$(nproc)" \
  && make install_sw install_ssldirs

RUN git clone --depth 1 --branch "${LIBOQS_REF}" https://github.com/open-quantum-safe/liboqs.git \
  && cmake -S liboqs -B liboqs/build -GNinja \
      -DCMAKE_INSTALL_PREFIX="${OQS_PREFIX}" \
      -DBUILD_SHARED_LIBS=ON \
      -DOQS_BUILD_ONLY_LIB=ON \
  && cmake --build liboqs/build \
  && cmake --install liboqs/build

RUN git clone --depth 1 --branch "${OQS_PROVIDER_REF}" https://github.com/open-quantum-safe/oqs-provider.git \
  && cmake -S oqs-provider -B oqs-provider/build -GNinja \
      -DCMAKE_INSTALL_PREFIX="${OQS_PREFIX}" \
      -DOPENSSL_ROOT_DIR="${OQS_PREFIX}" \
      -DCMAKE_PREFIX_PATH="${OQS_PREFIX}" \
  && cmake --build oqs-provider/build \
  && cmake --install oqs-provider/build

RUN set -eux; \
  provider_dir="$(openssl version -m | awk -F'"' '{print $2}')"; \
  mkdir -p "${provider_dir}"; \
  for provider_src in "${OQS_PREFIX}/lib/ossl-modules/oqsprovider.so" "${OQS_PREFIX}/lib64/ossl-modules/oqsprovider.so"; do \
    if [ -f "${provider_src}" ] && [ "${provider_src}" != "${provider_dir}/oqsprovider.so" ]; then \
      cp "${provider_src}" "${provider_dir}/oqsprovider.so"; \
    fi; \
  done; \
  test -f "${provider_dir}/oqsprovider.so"; \
  { \
    printf '%s\n' 'openssl_conf = openssl_init'; \
    printf '%s\n' ''; \
    printf '%s\n' '[openssl_init]'; \
    printf '%s\n' 'providers = provider_sect'; \
    printf '%s\n' 'ssl_conf = ssl_sect'; \
    printf '%s\n' ''; \
    printf '%s\n' '[provider_sect]'; \
    printf '%s\n' 'default = default_sect'; \
    printf '%s\n' 'oqsprovider = oqsprovider_sect'; \
    printf '%s\n' ''; \
    printf '%s\n' '[default_sect]'; \
    printf '%s\n' 'activate = 1'; \
    printf '%s\n' ''; \
    printf '%s\n' '[oqsprovider_sect]'; \
    printf '%s\n' 'activate = 1'; \
    printf '%s\n' ''; \
    printf '%s\n' '[ssl_sect]'; \
    printf '%s\n' 'system_default = system_default_sect'; \
    printf '%s\n' ''; \
    printf '%s\n' '[system_default_sect]'; \
    printf '%s\n' 'MinProtocol = TLSv1.2'; \
  } > "${OPENSSL_CONF}"

RUN find "${OQS_PREFIX}" -type f \( -name '*.a' -o -name '*.la' \) -delete \
  && find "${OQS_PREFIX}" -type f -perm /111 -exec strip --strip-unneeded {} + 2>/dev/null || true \
  && find "${OQS_PREFIX}" -type f -name '*.so*' -exec strip --strip-unneeded {} + 2>/dev/null || true \
  && rm -rf "${OQS_PREFIX}/share/doc" "${OQS_PREFIX}/share/man" /usr/local/src/*

FROM ubuntu:24.04

ARG DEBIAN_FRONTEND=noninteractive

ENV OQS_PREFIX=/opt/oqs
ENV OPENSSL_CONF=/opt/oqs/ssl/openssl.cnf
ENV LD_LIBRARY_PATH=/opt/oqs/lib64:/opt/oqs/lib
ENV PATH=/opt/oqs/bin:${PATH}

RUN apt-get update && apt-get install -y --no-install-recommends \
    bash ca-certificates coreutils gawk grep netcat-openbsd procps sed \
  && rm -rf /var/lib/apt/lists/*

COPY --from=builder /opt/oqs /opt/oqs

WORKDIR /lab
CMD ["openssl", "version", "-a"]
