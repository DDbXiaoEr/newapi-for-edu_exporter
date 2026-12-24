.PHONY: build build-linux build-linux-amd64 build-linux-arm64 dockerbuild run clean test lint

BINARY_NAME=newapi-exporter
BUILD_DIR=bin
DOCKER ?= docker
DOCKER_ARCH ?= amd64
DOCKER_IMAGE ?= $(BINARY_NAME):$(VERSION)
VERSION ?= $(shell git describe --tags --always --dirty 2>/dev/null || echo "dev")
COMMIT ?= $(shell git rev-parse --short HEAD 2>/dev/null || echo "unknown")
BUILD_TIME ?= $(shell date -u '+%Y-%m-%d_%H:%M:%S')

LDFLAGS = -s -w \
	-X 'main.Version=$(VERSION)' \
	-X 'main.Commit=$(COMMIT)' \
	-X 'main.BuildTime=$(BUILD_TIME)'

build:
	go build -ldflags="$(LDFLAGS)" -o $(BUILD_DIR)/$(BINARY_NAME) .

build-linux: build-linux-amd64 build-linux-arm64

build-linux-amd64:
	CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -ldflags="$(LDFLAGS)" -o $(BUILD_DIR)/$(BINARY_NAME)-linux-amd64 .

build-linux-arm64:
	CGO_ENABLED=0 GOOS=linux GOARCH=arm64 go build -ldflags="$(LDFLAGS)" -o $(BUILD_DIR)/$(BINARY_NAME)-linux-arm64 .

dockerbuild: build-linux-$(DOCKER_ARCH)
	$(DOCKER) build --build-arg TARGETARCH=$(DOCKER_ARCH) -t $(DOCKER_IMAGE) .

run: build
	./$(BUILD_DIR)/$(BINARY_NAME)

test:
	go test ./... -v

clean:
	rm -rf $(BUILD_DIR) output

lint:
	go vet ./...
