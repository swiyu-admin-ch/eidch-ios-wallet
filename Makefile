.DEFAULT_GOAL := open

# ANSI color codes
RESET := \033[0m
GREEN := \033[0;32m
BLUE := \033[0;34m
RED := \033[0;31m

# Main setup target
setup: .install-mise .install-mise-tools
	mise run setup
	@printf "$(GREEN)=> Setup completed successfully!$(RESET)\n"
	@printf "$(BLUE)=> Available tasks (mise run <task>)$(RESET)\n"
	@mise tasks
	@printf "$(BLUE)=> Opening up swiyu$(RESET)\n"
	@printf "$(BLUE)=> Note: From now on, you can simply use make to open the project$(RESET)\n"
	mise run open

setup-ci: .install-mise .install-mise-tools
	@printf "$(GREEN)=> Setup CI completed successfully!$(RESET)\n"

# Check if mise is installed, install it with Homebrew if not
.install-mise:
	@if command -v mise >/dev/null 2>&1; then \
		printf "$(BLUE)=> Mise is already installed, skipping installation$(RESET)\n"; \
		mise self-update -y || true; \
	elif command -v brew >/dev/null 2>&1; then \
		printf "$(GREEN)=> Installing mise with Homebrew$(RESET)\n"; \
		brew install mise; \
		shell_name=$$(basename "$${SHELL:-/bin/zsh}"); \
		case "$$shell_name" in \
			zsh|bash) \
				rc="$$HOME/.$${shell_name}rc"; \
				grep -qs 'mise activate' "$$rc" || echo 'eval "$$(mise activate '"$$shell_name"')"' >> "$$rc"; \
				printf "$(BLUE)=> Mise activation added to $$rc, run 'exec $$shell_name' to apply it$(RESET)\n"; \
				;; \
			*) \
				printf "$(BLUE)=> Add 'mise activate $$shell_name' to your shell config to activate mise$(RESET)\n"; \
				;; \
		esac; \
		mise doctor || true; \
		printf "$(GREEN)=> Mise installed successfully!$(RESET)\n"; \
	else \
		printf "$(RED)=> Homebrew is required to install mise automatically.$(RESET)\n"; \
		printf "$(RED)=> Install Homebrew (https://brew.sh) or mise (https://mise.jdx.dev/installing-mise.html), then run make setup again.$(RESET)\n"; \
		exit 1; \
	fi

# Install tools defined in mise configuration
.install-mise-tools:
	@printf "$(GREEN)=> Installing tools$(RESET)\n"
	mise trust
	mise install

open:
	mise run open

# Help target - only public target besides setup
help:
	@echo "Available targets:"
	@echo "  setup                    - Project setup"
	@echo "  open (default)           - Generate & Open project"
	@echo "  clean-swiftpm            - Remove all .build and .swiftpm directories in the repo"
	@echo "  help                     - Show this help message"
	@echo "Everything else: mise tasks"

clean-swiftpm:
	@.resources/scripts/clean_swiftpm_dirs.sh

.PHONY: setup setup-ci open help clean-swiftpm
