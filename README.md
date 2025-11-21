# ckcoin

A simple [Clarity](https://docs.stacks.co/docs/write-smart-contracts/clarity-overview) fungible-token style smart contract called **ckcoin**, built and managed with [Clarinet](https://github.com/hirosystems/clarinet).

## Project structure

- `Clarinet.toml` – Clarinet project configuration
- `contracts/ckcoin.clar` – ckcoin smart contract implementation
- `README.md` – Project documentation (this file)
- `LICENSE` – Project license

## Prerequisites

- Rust toolchain (for installing Clarinet via Cargo)
- Clarinet CLI (`clarinet`)

You already have Clarinet available if `clarinet --version` prints a version (for example `clarinet 3.10.0`).

To install or update Clarinet via Cargo:

```bash path=null start=null
cargo install clarinet --locked
```

> If you installed Clarinet another way (e.g. from binaries or a package manager), follow that method’s upgrade instructions instead.

## Using this project

From the project root (`ckcoin/`):

### 1. Check the contract

Run Clarinet’s static checks on the contract:

```bash path=null start=null
clarinet check
```

This validates the Clarity syntax and the `Clarinet.toml` configuration.

### 2. Open a console (optional)

You can experiment with the contract in a local Clarinet console:

```bash path=null start=null
clarinet console
```

Inside the console, you can call the contract’s public functions, for example:

```clarity path=null start=null
(contract-call? .ckcoin initialize tx-sender)
(contract-call? .ckcoin mint u1000 tx-sender)
(contract-call? .ckcoin get-balance tx-sender)
```

### 3. Key contract functions

The `ckcoin` contract exposes a few important entrypoints:

- `initialize (owner principal)` – Sets the contract owner **once**. Subsequent calls return an error.
- `mint (amount uint, recipient principal)` – Mints `amount` tokens to `recipient`. Only the owner may call this.
- `transfer (amount uint, sender principal, recipient principal)` – Moves tokens from `sender` to `recipient`. The caller must be `sender` and must have sufficient balance.
- `get-balance (account principal)` – Read-only; returns the balance for `account`.
- `get-total-supply ()` – Read-only; returns the total minted supply.
- `get-name ()`, `get-symbol ()`, `get-decimals ()` – Read-only metadata helpers.

### 4. Error handling

The contract uses simple error codes wrapped in `err` responses:

- `u100` – Not authorized (caller is not the owner or not the expected sender)
- `u101` – Insufficient balance for a transfer
- `u102` – Contract already initialized
- `u103` – Contract not initialized

### 5. Next steps

- Add Clarinet tests under a `tests/` directory to exercise minting and transfers.
- Wire the contract into a frontend or integration environment using Clarinet’s `integrate` and `devnet` tools.
- Extend the contract to fully implement the SIP-010 fungible token trait if you plan to use it with existing tooling.
