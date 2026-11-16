REGISTRY    ?= ghcr.io
OWNER       ?= mmaous
REPO        ?= devsecops-capstone
TAG         ?= $(shell git rev-parse --short HEAD 2>/dev/null || echo "latest")
ENGINE      ?= $(shell which podman 2>/dev/null || which docker 2>/dev/null || echo "podman")

IMAGE_FRONTEND ?= $(REGISTRY)/$(OWNER)/$(REPO)/frontend
IMAGE_PAYMENTS ?= $(REGISTRY)/$(OWNER)/$(REPO)/payments-service
IMAGE_LEDGER   ?= $(REGISTRY)/$(OWNER)/$(REPO)/ledger-service

.PHONY: all help build-all build-frontend build-payments build-ledger push-all push-frontend push-payments push-ledger clean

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
	@echo ""
	@echo "Variables (override as needed):"
	@echo "  ENGINE   = $(ENGINE) (podman or docker)"
	@echo "  REGISTRY = $(REGISTRY)"
	@echo "  OWNER    = $(OWNER)"
	@echo "  TAG      = $(TAG)"

build-frontend:
	@echo "==> Building $(IMAGE_FRONTEND):$(TAG)..."
	$(ENGINE) build -t $(IMAGE_FRONTEND):$(TAG) -t $(IMAGE_FRONTEND):latest ./frontend

build-payments:
	@echo "==> Building $(IMAGE_PAYMENTS):$(TAG)..."
	$(ENGINE) build -t $(IMAGE_PAYMENTS):$(TAG) -t $(IMAGE_PAYMENTS):latest ./payments-service

build-ledger:
	@echo "==> Building $(IMAGE_LEDGER):$(TAG)..."
	$(ENGINE) build -t $(IMAGE_LEDGER):$(TAG) -t $(IMAGE_LEDGER):latest ./ledger-service

build-all: build-frontend build-payments build-ledger
	@echo "==> All images built successfully."

push-frontend:
	@echo "==> Pushing $(IMAGE_FRONTEND)..."
	$(ENGINE) push $(IMAGE_FRONTEND):$(TAG)
	$(ENGINE) push $(IMAGE_FRONTEND):latest

push-payments:
	@echo "==> Pushing $(IMAGE_PAYMENTS)..."
	$(ENGINE) push $(IMAGE_PAYMENTS):$(TAG)
	$(ENGINE) push $(IMAGE_PAYMENTS):latest

push-ledger:
	@echo "==> Pushing $(IMAGE_LEDGER)..."
	$(ENGINE) push $(IMAGE_LEDGER):$(TAG)
	$(ENGINE) push $(IMAGE_LEDGER):latest

push-all: push-frontend push-payments push-ledger
	@echo "==> All images pushed to $(REGISTRY)."

clean:
	@echo "==> Removing locally built images..."
	-$(ENGINE) rmi $(IMAGE_FRONTEND):$(TAG) $(IMAGE_FRONTEND):latest
	-$(ENGINE) rmi $(IMAGE_PAYMENTS):$(TAG) $(IMAGE_PAYMENTS):latest
	-$(ENGINE) rmi $(IMAGE_LEDGER):$(TAG) $(IMAGE_LEDGER):latest
