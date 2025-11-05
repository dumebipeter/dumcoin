# Dumcoin

A simple SIP-010-like fungible token written in Clarity and managed with Clarinet.

## Prerequisites
- Clarinet >= 3.x
- Linux/macOS shell

If Clarinet is not installed, install it:

```bash
curl -fsSL https://get.clarinet.systems/install.sh | sh
# then ensure: $HOME/.clarinet/bin on your PATH
```

Verify:

```bash
clarinet --version
```

## Project structure
- `Clarinet.toml` — Clarinet manifest
- `contracts/dumcoin.clar` — Dumcoin smart contract

## Build and check

```bash
clarinet check
```

## Contract interface
Read-only functions:
- `get-name() -> (response (string-ascii 32) uint)`
- `get-symbol() -> (response (string-ascii 10) uint)`
- `get-decimals() -> (response uint uint)`
- `get-balance(who: principal) -> (response uint uint)`
- `get-total-supply() -> (response (optional uint) uint)`

Public functions:
- `mint(amount: uint, recipient: principal, memo: (optional (buff 34))) -> (response bool uint)` — only contract owner can mint
- `transfer(amount: uint, sender: principal, recipient: principal, memo: (optional (buff 34))) -> (response bool uint)` — must be called by `sender`
- `burn(amount: uint, sender: principal, memo: (optional (buff 34))) -> (response bool uint)` — sender can burn own tokens; owner can burn from others

## Quick usage in console

```bash
clarinet console
```

Inside the console (example addresses vary):

```clarity
;; Mint 1,000,000 DUM to wallet_1 (as the contract owner)
(contract-call? .dumcoin mint u1000000 tx-sender none)

;; Transfer 100 DUM from wallet_1 to wallet_2
(contract-call? .dumcoin transfer u100 wallet_1 wallet_2 none)

;; Check balances
(contract-call? .dumcoin get-balance wallet_1)
(contract-call? .dumcoin get-balance wallet_2)
```

## Notes
- This contract follows SIP-010 function signatures but does not `impl-trait` an external trait contract.
- Adjust decimals, symbol, and access controls as needed for your use case.
