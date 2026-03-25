# AaveDepositWithdraw

A Solidity smart contract that deposits and withdraws USDC via Aave V3 on Arbitrum.

## Overview

`AaveDepositWithdraw` is a simple contract that lets users supply USDC to Aave V3's lending pool and withdraw it later. Aave mints aUSDC tokens to the user on deposit, which accrue interest over time.

### Contract Addresses (Arbitrum)

| Contract | Address |
|----------|---------|
| USDC | `0xaf88d065e77c8cC2239327C5EDb3A432268e5831` |
| Aave V3 Pool | `0x794a61358D6845594F94dc1DB02A252b5b4814aD` |

### Functions

- **`deposit(uint256 amount)`** — Transfers USDC from the caller, approves the Aave pool, and calls `pool.supply()`. The caller receives aUSDC directly.
- **`withdraw(uint256 amount)`** — Calls `pool.withdraw()` to redeem aUSDC and return USDC to the caller. The caller must first approve this contract to spend their aUSDC.

### Security

- Uses OpenZeppelin's `ReentrancyGuard` (`nonReentrant` modifier)
- Follows the Checks-Effects-Interactions pattern
- Uses `SafeERC20` for safe token transfers
- Uses `forceApprove` to avoid approval front-running issues

## Getting Started

### Prerequisites

- [Foundry](https://book.getfoundry.sh/getting-started/installation)

### Build

```bash
forge build
```

### Test

Tests run against an Arbitrum mainnet fork. Set `ARBITRUM_RPC_URL` for a reliable RPC, or the default public endpoint will be used:

```bash
# Using default public RPC
forge test -vvv

# Using a custom RPC
ARBITRUM_RPC_URL=https://arb-mainnet.g.alchemy.com/v2/YOUR_KEY forge test -vvv
```

### Deploy

```bash
forge create src/AaveDepositWithdraw.sol:AaveDepositWithdraw --rpc-url <ARBITRUM_RPC_URL> --private-key <PRIVATE_KEY>
```

## Usage

1. Approve the contract to spend your USDC
2. Call `deposit(amount)` to supply USDC to Aave
3. aUSDC tokens are minted to your address (earning yield)
4. Approve the contract to spend your aUSDC
5. Call `withdraw(amount)` to get USDC back
