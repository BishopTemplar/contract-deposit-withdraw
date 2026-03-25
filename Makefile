-include .env

.PHONY: test test-v test-vv test-fork build clean fmt snapshot

# Build
build:
	forge build

# Clean
clean:
	forge clean

# Format
fmt:
	forge fmt

# Snapshot gas
snapshot:
	forge snapshot

# Run all tests (uses public RPC by default)
test:
	forge test

# Verbose output
test-v:
	forge test -v

# Extra verbose (shows logs)
test-vv:
	forge test -vv

# Very verbose (shows traces on fail)
test-vvv:
	forge test -vvv

# Show full traces for all tests
test-vvvv:
	forge test -vvvv

# Run specific test by name
# Usage: make test-match TEST=test_deposit
test-match:
	forge test --match-test $(TEST) -vvv

# Fork test with custom RPC (reads from .env if set)
test-fork:
	ARBITRUM_RPC_URL=$(ARBITRUM_RPC_URL) forge test -vv

# Gas report
gas:
	forge test --gas-report
