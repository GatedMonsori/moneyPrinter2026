Here is a cleaned-up README. Same content, better structure, less noise, plus a **dedicated VestingWallet deploy section**.

---

# Foundry Project

This repository uses **Foundry**, a fast and portable toolkit for Ethereum smart contract development.

## Tooling

Foundry includes:

* **Forge**
  Build system and testing framework for Solidity.

* **Cast**
  CLI tool for interacting with EVM chains and contracts.

* **Anvil**
  Local Ethereum node for development and testing.

* **Chisel**
  Solidity REPL.

---

## Prerequisites

* Foundry installed
* An RPC endpoint for Sepolia
* A funded wallet on Sepolia

---

## Usage

### Build

```bash
forge build
```

### Test

```bash
forge test
```

### Format

```bash
forge fmt
```

### Gas Snapshot

```bash
forge snapshot
```

### Local Node

```bash
anvil
```

### Help

```bash
forge --help
anvil --help
cast --help
```

---

## Environment Setup

Create a `.env` file and load it:

```bash
source .env
```

Example variables:

```bash
RPC_URL="https://sepolia.drpc.org"
PRIVATE_KEY=YOUR_PRIVATE_KEY
ERC20_TOKEN_ADDRESS=0xTOKEN_ADDRESS
```

---

## Deploying the VestingWallet

### Step 1. Choose an ERC20 token

You need an ERC20 token address on Sepolia.

* Use an existing token, for example WETH Sepolia.

Set the address:

```bash
export ERC20_TOKEN_ADDRESS=0xYourERC20Address
```

---

### Step 2. Run the deployment script

```bash

forge script script/DeployVestingWallet.s.sol:DeployVestingWallet \
    --rpc-url $RPC_URL \
    --chain-id 2025 \
    --broadcast \
    --private-key $PRIVATE_KEY \
    --gas-limit 2000000 \
    -vvvv
```

---

### Step 3. Verify deployment

After deployment, copy the transaction hash printed in the console and paste it into:

[https://sepolia.etherscan.io/](https://sepolia.etherscan.io/)

The deployed `VestingWallet` address will appear in the transaction details.

---

## Notes

* The deployer becomes the contract owner.
* Only the owner can create vesting schedules.
* The contract must hold enough ERC20 tokens before beneficiaries can claim.