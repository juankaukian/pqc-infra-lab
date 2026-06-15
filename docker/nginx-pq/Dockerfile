ARG OQS_BASE_IMAGE=pqc-infra-lab-oqs-openssl:local
FROM ${OQS_BASE_IMAGE} AS builder

ARG DEBIAN_FRONTEND=noninteractive
ARG NGINX_VERSION=1.26.3
ARG NGINX_SHA256=69ee2b237744036e61d24b836668aad3040dda461fe6f570f1787eab570c75aa

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential ca-certificates curl libpcre2-dev make perl zlib1g-dev \
  && rm -rf /var/lib/apt/lists/*

WORKDIR /usr/local/src
RUN curl -fSLO --retry 3 --retry-delay 2 "https://nginx.org/download/nginx-${NGINX_VERSION}.tar.gz" \
  && printf '%s  %s\n' "${NGINX_SHA256}" "nginx-${NGINX_VERSION}.tar.gz" | sha256sum -c - \
  && tar xzf "nginx-${NGINX_VERSION}.tar.gz" \
  && cd "nginx-${NGINX_VERSION}" \
  && ./configure \
      --prefix=/etc/nginx \
      --sbin-path=/usr/sbin/nginx \
      --conf-path=/etc/nginx/nginx.conf \
      --pid-path=/var/run/nginx.pid \
      --lock-path=/var/run/nginx.lock \
      --with-http_ssl_module \
      --with-http_v2_module \
      --with-cc-opt="-I/opt/oqs/include" \
      --with-ld-opt="-L/opt/oqs/lib64 -L/opt/oqs/lib -Wl,-rpath,/opt/oqs/lib64 -Wl,-rpath,/opt/oqs/lib" \
  && make -j"$(nproc)" \
  && make install \
  && strip --strip-unneeded /usr/sbin/nginx

FROM ${OQS_BASE_IMAGE}

ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    libpcre2-8-0 zlib1g \
  && rm -rf /var/lib/apt/lists/*

COPY --from=builder /usr/sbin/nginx /usr/sbin/nginx
COPY --from=builder /etc/nginx /etc/nginx
COPY nginx.conf /etc/nginx/nginx.conf
COPY entrypoint.sh /usr/local/bin/pqc-nginx-entrypoint

RUN mkdir -p /etc/nginx/certs /usr/share/nginx/html \
  && printf '%s\n' '<!doctype html><title>pqc-infra-lab</title><h1>pqc-infra-lab TLS endpoint</h1>' > /usr/share/nginx/html/index.html \
  && chmod 0755 /usr/local/bin/pqc-nginx-entrypoint

CMD ["/usr/local/bin/pqc-nginx-entrypoint"]
