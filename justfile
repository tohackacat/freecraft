# Show available recipes
default:
    @just --list

# Build the project
build:
    cargo build

# Build in release mode
build-release:
    cargo build --release

# Run the project
run *ARGS:
    cargo run -- {{ARGS}}

# Run with dynamic linking (fast recompile)
run-dev *ARGS:
    cargo run --features dev -- {{ARGS}}

# Run tests
test *ARGS:
    cargo nextest run {{ARGS}}

# Run doc tests
test-doc:
    cargo test --doc

# Run all tests
test-all: test test-doc

# Check formatting
fmt-check:
    cargo fmt --all --check

# Format code
fmt:
    cargo fmt --all

# Run clippy
lint:
    cargo clippy --workspace --all-targets

# Run all checks (fmt + clippy + tests)
check: fmt-check lint test

# Watch for changes and rebuild
watch:
    cargo watch -x build

# Watch for changes and run with dynamic linking
watch-dev:
    cargo watch -x 'run --features dev'

# Watch for changes and run tests
watch-test:
    cargo watch -x 'nextest run'

# Run cargo audit
audit:
    cargo audit

# Run cargo deny
deny:
    cargo deny check

# CI pipeline (all checks + audit)
ci: check audit deny

# Nix build
nix-build:
    nix build

# Nix checks
nix-check:
    nix flake check

# Generate changelog
changelog:
    git cliff -o CHANGELOG.md

# Check commit messages
commit-check:
    cog check

# Set up git hooks
setup:
    #!/usr/bin/env bash
    if command -v cog &>/dev/null; then
        cog install-hook --overwrite commit-msg
        echo "Installed cocogitto commit-msg hook"
    elif [ -f scripts/commit-msg ]; then
        mkdir -p .git/hooks
        cp scripts/commit-msg .git/hooks/commit-msg
        chmod +x .git/hooks/commit-msg
        echo "Installed fallback commit-msg hook"
    fi

# Clean build artifacts
clean:
    cargo clean
