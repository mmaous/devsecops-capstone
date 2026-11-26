REGISTRY    ?= ghcr.io
OWNER       ?= mmaous
REPO        ?= devsecops-capstone
TAG         ?= $(shell git rev-parse --short HEAD 2>/dev/null || echo "latest")
ENGINE      ?= $(shell which podman 2>/dev/null || which docker 2>/dev/null || echo "podman")

IMAGE_FRONTEND ?= $(REGISTRY)/$(OWNER)/$(REPO)/frontend
IMAGE_PAYMENTS ?= $(REGISTRY)/$(OWNER)/$(REPO)/payments-service
IMAGE_LEDGER   ?= $(REGISTRY)/$(OWNER)/$(REPO)/ledger-service

VAULT_NS       ?= hcp-vault
VAULT_POD      ?= vault-0
KEYS_FILE      ?= secrets/keys.env

.PHONY: all help build-all build-frontend build-payments build-ledger push-all push-frontend push-payments push-ledger vault-status vault-unseal clean

all: build-all

help:
	@echo "Available targets:"
	@echo "  make build-all       - Build all 3 service images for GHCR"
	@echo "  make build-frontend  - Build React/Nginx frontend image"
	@echo "  make build-payments  - Build Payments Spring Boot image"
	@echo "  make build-ledger    - Build Ledger Spring Boot image"
	@echo "  make push-all        - Push all images to ghcr.io"
	@echo "  make push-frontend   - Push frontend image to ghcr.io"
	@echo "  make push-payments   - Push payments-service image to ghcr.io"
	@echo "  make push-ledger     - Push ledger-service image to ghcr.io"
	@echo "  make vault-status    - Check Vault seal status in $(VAULT_NS)"
	@echo "  make vault-unseal    - Unseal Vault using $(KEYS_FILE)"
	@echo ""
	@echo "Variables (override as needed):"
	@echo "  ENGINE   = $(ENGINE) (podman or docker)"
	@echo "  REGISTRY = $(REGISTRY)"
	@echo "  OWNER    = $(OWNER)"
	@echo "  TAG      = $(TAG)"

build-frontend:
	@echo "Building $(IMAGE_FRONTEND):$(TAG)..."
	$(ENGINE) build -t $(IMAGE_FRONTEND):$(TAG) -t $(IMAGE_FRONTEND):latest ./frontend

build-payments:
	@echo "Building $(IMAGE_PAYMENTS):$(TAG)..."
	$(ENGINE) build -t $(IMAGE_PAYMENTS):$(TAG) -t $(IMAGE_PAYMENTS):latest ./payments-service

build-ledger:
	@echo "Building $(IMAGE_LEDGER):$(TAG)..."
	$(ENGINE) build -t $(IMAGE_LEDGER):$(TAG) -t $(IMAGE_LEDGER):latest ./ledger-service

build-all: build-frontend build-payments build-ledger
	@echo "All images built successfully."

push-frontend:
	@echo "Pushing $(IMAGE_FRONTEND)..."
	$(ENGINE) push $(IMAGE_FRONTEND):$(TAG)
	$(ENGINE) push $(IMAGE_FRONTEND):latest

push-payments:
	@echo "Pushing $(IMAGE_PAYMENTS)..."
	$(ENGINE) push $(IMAGE_PAYMENTS):$(TAG)
	$(ENGINE) push $(IMAGE_PAYMENTS):latest

push-ledger:
	@echo "Pushing $(IMAGE_LEDGER)..."
	$(ENGINE) push $(IMAGE_LEDGER):$(TAG)
	$(ENGINE) push $(IMAGE_LEDGER):latest

push-all: push-frontend push-payments push-ledger
	@echo "All images pushed to $(REGISTRY)."

clean:
	@echo "Removing locally built images..."
	-$(ENGINE) rmi $(IMAGE_FRONTEND):$(TAG) $(IMAGE_FRONTEND):latest
	-$(ENGINE) rmi $(IMAGE_PAYMENTS):$(TAG) $(IMAGE_PAYMENTS):latest
	-$(ENGINE) rmi $(IMAGE_LEDGER):$(TAG) $(IMAGE_LEDGER):latest

vault-status:
	@kubectl exec -n $(VAULT_NS) $(VAULT_POD) -- vault status

vault-unseal:
	@test -f "$(KEYS_FILE)" || { echo "Missing $(KEYS_FILE)"; exit 1; }
	@echo "Unsealing Vault ($(VAULT_NS)/$(VAULT_POD))..."
	@keys=$$(grep -iE '^(export[[:space:]]+)?[A-Z0-9_]*UNSEAL[A-Z0-9_]*=' "$(KEYS_FILE)" | head -n 3 | cut -d= -f2- | tr -d "\"' \r"); \
	if [ -z "$$keys" ]; then \
		keys=$$(grep -i 'Unseal Key' "$(KEYS_FILE)" | head -n 3 | awk -F: '{print $$NF}' | tr -d ' \r'); \
	fi; \
	if [ -z "$$keys" ]; then \
		keys=$$(grep -iE '^(export[[:space:]]+)?KEY_?[1-5]=' "$(KEYS_FILE)" | head -n 3 | cut -d= -f2- | tr -d "\"' \r"); \
	fi; \
	test -n "$$keys" || { echo "No unseal keys found in $(KEYS_FILE)"; exit 1; }; \
	for k in $$keys; do \
		kubectl exec -n $(VAULT_NS) $(VAULT_POD) -- vault operator unseal "$$k" >/dev/null; \
	done
	@kubectl exec -n $(VAULT_NS) $(VAULT_POD) -- vault status
