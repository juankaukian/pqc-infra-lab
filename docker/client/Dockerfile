ARG OQS_BASE_IMAGE=pqc-infra-lab-oqs-openssl:local
FROM ${OQS_BASE_IMAGE}

RUN apt-get update && apt-get install -y --no-install-recommends \
    bind9-dnsutils iproute2 less \
  && rm -rf /var/lib/apt/lists/*

WORKDIR /lab
CMD ["bash"]
