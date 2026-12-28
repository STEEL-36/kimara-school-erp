.PHONY: dev dev-docker bootstrap help

help:
	@echo "Targets:"
	@echo "  make dev         - One command: API + Flutter (in-memory DB)"
	@echo "  make dev-docker  - Same, plus MySQL/Redis containers"
	@echo "  make bootstrap   - Install deps + start MySQL/Redis only"

dev:
	@chmod +x scripts/dev.sh
	@./scripts/dev.sh

dev-docker:
	@chmod +x scripts/dev.sh
	@./scripts/dev.sh --docker

bootstrap:
	@chmod +x scripts/bootstrap.sh
	@./scripts/bootstrap.sh
