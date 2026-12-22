COMPOSE ?= podman-compose
COMPOSE_FILE := compose.yaml
VALID_STACKS := rust go php java node bun python

.DEFAULT_GOAL := help
.PHONY: help check-stack init build up up-db shell down down-db ps

help:
	@echo "Training workspace Podman commands:"
	@echo "  make init [STACK=<stack>]   Interactively build image, set up Tier 1, and start stack"
	@echo "  make build STACK=<stack>    Build container image for a stack"
	@echo "  make up STACK=<stack>       Start a stack container"
	@echo "  make up-db STACK=<stack>    Start postgres + redis + stack container"
	@echo "  make shell STACK=<stack>    Open bash inside the running stack container"
	@echo "  make down STACK=<stack>     Stop and remove stack container"
	@echo "  make down-db STACK=<stack>  Stop and remove stack + db containers"
	@echo "  make ps                     List running compose services"
	@echo ""
	@echo "Valid STACK values: $(VALID_STACKS)"

check-stack:
	@if [ -z "$(STACK)" ]; then \
		echo "Error: STACK is required. Valid values: $(VALID_STACKS)" >&2; \
		exit 1; \
	fi
	@case " $(VALID_STACKS) " in \
		*" $(STACK) "*) ;; \
		*) echo "Error: invalid STACK='$(STACK)'. Valid values: $(VALID_STACKS)" >&2; exit 1 ;; \
	esac

init:
	@if [ -n "$(STACK)" ]; then \
		case " $(VALID_STACKS) " in \
			*" $(STACK) "*) ;; \
			*) echo "Error: invalid STACK='$(STACK)'. Valid values: $(VALID_STACKS)" >&2; exit 1 ;; \
		esac; \
	fi
	COMPOSE="$(COMPOSE)" ./scripts/init-stack.sh $(STACK)

build: check-stack
	$(COMPOSE) -f $(COMPOSE_FILE) --profile $(STACK) build

up: check-stack
	$(COMPOSE) -f $(COMPOSE_FILE) --profile $(STACK) up -d

up-db: check-stack
	$(COMPOSE) -f $(COMPOSE_FILE) --profile db --profile $(STACK) up -d

shell: check-stack
	$(COMPOSE) -f $(COMPOSE_FILE) --profile $(STACK) exec $(STACK) bash

down: check-stack
	$(COMPOSE) -f $(COMPOSE_FILE) --profile $(STACK) down

down-db: check-stack
	$(COMPOSE) -f $(COMPOSE_FILE) --profile db --profile $(STACK) down

ps:
	$(COMPOSE) -f $(COMPOSE_FILE) ps
