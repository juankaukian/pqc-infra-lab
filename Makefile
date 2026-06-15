SHELL := /bin/bash
COMPOSE ?= docker compose
HOST ?= example.com
PORT ?= 443

.PHONY: help build list-algorithms classical-certs pq-certs up-classical up-pq test-classical test-pq test-hybrid-kex scan compare-sizes report clean clean-certs release-check down check-env

help:
	@printf "pqc-infra-lab targets:\n"
	@printf "  make build\n"
	@printf "  make list-algorithms\n"
	@printf "  make classical-certs\n"
	@printf "  make pq-certs\n"
	@printf "  make up-classical | make test-classical | make down\n"
	@printf "  make up-pq        | make test-pq        | make down\n"
	@printf "  make test-hybrid-kex\n"
	@printf "  make scan HOST=example.com PORT=443\n"
	@printf "  make compare-sizes\n"
	@printf "  make report\n"
	@printf "  make clean | make clean-certs\n"
	@printf "  make release-check\n"

check-env:
	@./scripts/check-env.sh

build: check-env
	docker build -t pqc-infra-lab-oqs-openssl:local docker/oqs-openssl
	$(COMPOSE) build client nginx-pq

list-algorithms:
	$(COMPOSE) run --rm client ./scripts/list-algorithms.sh

classical-certs:
	$(COMPOSE) run --rm client ./scripts/generate-classical-ca.sh
	$(COMPOSE) run --rm client ./scripts/generate-classical-leaf.sh

pq-certs:
	$(COMPOSE) run --rm client ./scripts/generate-pq-ca.sh
	$(COMPOSE) run --rm client ./scripts/generate-pq-leaf.sh

up-classical:
	CERT_MODE=classical $(COMPOSE) up -d nginx-pq

up-pq:
	CERT_MODE=pq $(COMPOSE) up -d nginx-pq

test-classical: up-classical
	$(COMPOSE) run --rm client ./scripts/run-classical-tls-test.sh

test-pq: up-pq
	$(COMPOSE) run --rm client ./scripts/run-pq-cert-test.sh

test-hybrid-kex:
	$(COMPOSE) run --rm client ./scripts/generate-hybrid-test-config.sh
	$(COMPOSE) run --rm client ./scripts/run-hybrid-kex-test.sh

scan:
	$(COMPOSE) run --rm client ./scripts/scan-endpoint.sh "$(HOST)" "$(PORT)"

compare-sizes:
	$(COMPOSE) run --rm client ./scripts/compare-cert-sizes.sh

report:
	$(COMPOSE) run --rm client ./scripts/generate-report.sh

down:
	$(COMPOSE) down

clean:
	$(COMPOSE) down --remove-orphans

clean-certs:
	./scripts/clean-certs.sh

release-check:
	./scripts/release-check.sh
