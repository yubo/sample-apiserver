# Get the currently used golang install path (in GOPATH/bin, unless GOBIN is set)
ifeq (,$(shell go env GOBIN))
GOBIN=$(shell go env GOPATH)/bin
else
GOBIN=$(shell go env GOBIN)
endif

SHELL = /usr/bin/env bash -o pipefail
.SHELLFLAGS = -ec

TARGETS=bin/sample-apiserver

all: $(TARGETS) ## Build all targets.

.PHONY: clean
clean:
	@echo "Cleaning up..."
	@rm -f $(TARGETS)
	@echo "Done."

##@ General

# The help target prints out all targets with their descriptions organized
# beneath their categories. The categories are represented by '##@' and the
# target descriptions by '##'. The awk command is responsible for reading the
# entire set of makefiles included in this invocation, looking for lines of the
# file as xyz: ## something, and then pretty-format the target and help. Then,
# if there's a line with ##@ something, that gets pretty-printed as a category.
# More info on the usage of ANSI control characters for terminal formatting:
# https://en.wikipedia.org/wiki/ANSI_escape_code#SGR_parameters
# More info on the awk command:
# http://linuxcommand.org/lc3_adv_awk.php

.PHONY: help
help: ## Display this help.
	@awk 'BEGIN {FS = ":.*##"; printf "\nUsage:\n  make \033[36m<target>\033[0m\n"} /^[a-zA-Z_0-9-]+:.*?##/ { printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2 } /^##@/ { printf "\n\033[1m%s\033[0m\n", substr($$0, 5) } ' $(MAKEFILE_LIST)

##@ Development

.PHONY: install
install: $(TARGETS) ## Deploy the sample-apiserver.
	kubectl apply -f artifacts/local.yaml 

.PHONY: uninstall
uninstall: $(TARGETS) ## uninstall the sample-apiserver
	kubectl delete -f artifacts/local.yaml 


.PHONY: run
run: $(TARGETS) ## Run the sample-apiserver.
	./bin/sample-apiserver --secure-port 8443 --etcd-servers http://127.0.0.1:2379 --v=7 \
		--client-ca-file ca.crt \
		--kubeconfig ~/.kube/config \
		--authentication-kubeconfig ~/.kube/config \
		--authorization-kubeconfig ~/.kube/config


.PHONY: update
update: ## Update generated code.
	@echo "Updating generated code..."
	@./hack/update-codegen.sh

bin/sample-apiserver: $(shell find . -name "*.go" -type f) $(LOCALBIN)
	go build -o bin/sample-apiserver .


##@ Build


##@ Dependencies
LOCALBIN ?= $(shell pwd)/bin
$(LOCALBIN):
	mkdir -p $(LOCALBIN)


# go-install-tool will 'go install' any package with custom target and name of binary, if it doesn't exist
# $1 - target path with name of binary
# $2 - package url which can be installed
# $3 - specific version of package
define go-install-tool
@[ -f "$(1)-$(3)" ] || { \
set -e; \
package=$(2)@$(3) ;\
echo "Downloading $${package}" ;\
rm -f $(1) || true ;\
GOBIN=$(LOCALBIN) go install $${package} ;\
mv $(1) $(1)-$(3) ;\
} ;\
ln -sf $(1)-$(3) $(1)
endef
