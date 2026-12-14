ifeq ($(OS),Windows_NT)
    DETECTED_OS := Windows
    SHELL := cmd.exe
else
    DETECTED_OS := Linux
endif

.PHONY: setup check-env lint test-unit test-integration build verify

# Ejecutar una sola vez tras clonar el repo (configura los git hooks compartidos)
setup:
	git config core.hooksPath .githooks
	@echo Environment configured on $(DETECTED_OS)

# Verifica prerequisitos locales del harness
check-env:
	@echo Checking local harness prerequisites on $(DETECTED_OS)...
	git --version
	gh --version
	gh auth status
	git config --get core.hooksPath

# Validacion rapida durante desarrollo
# Reemplaza el cuerpo de lint, test-unit, test-integration y build con tu toolchain
# Ejemplos: npm run lint / uv run ruff check . / go vet ./...
lint:
	@echo [1/4] Running linter and typecheck...

test-unit:
	@echo [2/4] Running unit tests...

# Validacion completa equivalente al pipeline de CI
test-integration:
	@echo [3/4] Running integration tests...

build:
	@echo [4/4] Building project...

# Gate obligatorio antes de git push o abrir PR
verify: lint test-unit test-integration build
	@echo [OK] Local verification passed. Safe to push and open PR.
