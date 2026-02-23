# 1. Load the .env file (the - prevents errors if the file is missing)
-include .env
export

export TF_VAR_kestra_user := $(SUPER_ADMIN_USER)
export TF_VAR_kestra_pass := $(SUPER_ADMIN_PASS)
export TF_VAR_genai_api_key := $(GEMINI_API_KEY)
export TF_VAR_pylon_api_key := $(PYLON_API_KEY)
export VAULT_TOKEN ?= root
export VAULT_ADDR ?= http://localhost:8200
.PHONY: install clean

## install: Starts the Docker container and initializes/applies Terraform
install:
	@echo "Starting Docker container with version ..."
	# We use  here which is passed via CLI or loaded from .env
	KESTRA_VERSION=$(VER) STORAGE_TYPE=$(STORAGE) IMAGE=registry.kestra.io/docker/kestra-ee docker compose up -d
	@until curl -s -f http://localhost:8080 > /dev/null; do \
		echo "Waiting for Kestra to start. Retrying in 5s..."; \
		sleep 5; \
	done
	@echo "Executing OpenTofu install..."
	tofu init
	tofu apply -auto-approve
install-oss:
	@echo "Starting Docker container with version ..."
	# We use  here which is passed via CLI or loaded from .env
	KESTRA_VERSION=$(VER) STORAGE_TYPE=$(STORAGE) IMAGE=kestra/kestra docker compose up -d
	@until curl -s -f http://localhost:8080 > /dev/null; do \
                echo "Waiting for Kestra to start. Retrying in 5s..."; \
                sleep 5; \
        done
## clean: Stops the container and removes Terraform state files
clean:
	vault delete secret/metadata/main/support
	vault delete secret/metadata/main	
	docker compose down
	@echo "Removing Terraform state and local files..."
	rm -rf .terraform/
	rm -f terraform.tfstate*
	rm -f .terraform.lock.hcl
