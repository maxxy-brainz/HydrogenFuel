# HydrogenFuel

A comprehensive DeFi protocol for hydrogen economy synthetic assets with price feeds, staking rewards, and technology milestone tracking on the Stacks blockchain.

## Overview

HydrogenFuel is a synthetic assets smart contract that tracks hydrogen economy and fuel cell technology development. The protocol enables users to mint, trade, and stake tokens representing various aspects of the hydrogen economy, from fuel cells to hydrogen production and storage technologies.

## Features

- **Synthetic Asset Management**: Create and manage synthetic assets representing different hydrogen economy sectors
- **H2 Token**: Native fungible token with minting and transfer capabilities
- **Staking Rewards**: Stake H2 tokens to earn block-based rewards
- **Price Oracle System**: Authorized oracle network for real-time price updates
- **Technology Milestones**: Track and reward hydrogen technology development milestones
- **Multi-Category Support**: Support for fuel cells, hydrogen production, storage, and other categories
- **Emergency Controls**: Owner-controlled pause functionality for security

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 2
- **Epoch**: 2.5
- **Contract Type**: Fungible Token with DeFi Features

## Architecture

### Core Components

1. **H2 Token (h2-token)**: Primary fungible token for the ecosystem
2. **Synthetic Assets**: Tokenized representations of hydrogen economy sectors
3. **Staking System**: Reward mechanism for token holders
4. **Oracle Network**: Price feed system for synthetic assets
5. **Milestone Tracking**: Technology development progress system

### Data Structures

- **synthetic-assets**: Asset metadata including name, symbol, supply, price, and category
- **user-balances**: User holdings across different synthetic assets
- **staking-positions**: User staking data with rewards tracking
- **price-oracles**: Authorized oracle addresses
- **technology-milestones**: Development milestone tracking
- **milestone-contributors**: Contribution and reward data

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) for local development
- [Stacks CLI](https://docs.stacks.co/docs/write-smart-contracts/cli-wallet-quickstart) for deployment
- Node.js (if using the included package.json)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd HydrogenFuel
```

2. Install Clarinet (if not already installed):
```bash
npm install -g @hirosystems/clarinet
```

3. Initialize the project:
```bash
cd HydrogenFuel_contract
clarinet integrate
```

4. Run tests:
```bash
clarinet test
```

## Usage Examples

### Initialize Contract

```clarity
;; Initialize with 1,000,000 H2 tokens
(contract-call? .HydrogenFuel initialize-contract u1000000)
```

### Create Synthetic Asset

```clarity
;; Create a fuel cell synthetic asset
(contract-call? .HydrogenFuel create-synthetic-asset
  "Hydrogen Fuel Cell Index"
  "HFC"
  u100000
  u50000000
  "fuel-cell")
```

### Stake H2 Tokens

```clarity
;; Stake 1000 H2 tokens
(contract-call? .HydrogenFuel stake-tokens u1000)
```

### Update Asset Price (Oracle)

```clarity
;; Update asset price (oracle only)
(contract-call? .HydrogenFuel update-asset-price u1 u55000000)
```

### Create Technology Milestone

```clarity
;; Create a new milestone
(contract-call? .HydrogenFuel create-milestone
  "Advanced Fuel Cell Efficiency"
  "Achieve 70% fuel cell efficiency in automotive applications"
  u1000000  ;; target block height
  u50000    ;; reward pool
  "fuel-cell")
```

## Contract Functions

### Public Functions

#### Administrative Functions
- `initialize-contract(initial-supply)`: Initialize contract with H2 token supply
- `add-oracle(oracle)`: Add authorized price oracle
- `remove-oracle(oracle)`: Remove price oracle authorization
- `toggle-contract-pause()`: Emergency pause/unpause contract

#### Asset Management
- `create-synthetic-asset(name, symbol, initial-supply, initial-price, category)`: Create new synthetic asset
- `mint-synthetic-asset(asset-id, amount, recipient)`: Mint synthetic asset tokens
- `update-asset-price(asset-id, new-price)`: Update asset price (oracle only)

#### Staking System
- `stake-tokens(amount)`: Stake H2 tokens for rewards
- `claim-rewards()`: Claim accumulated staking rewards

#### Milestone System
- `create-milestone(title, description, target-date, reward-pool, category)`: Create technology milestone
- `complete-milestone(milestone-id)`: Mark milestone as completed

### Read-Only Functions

- `get-asset-details(asset-id)`: Get synthetic asset information
- `get-user-asset-balance(user, asset-id)`: Get user's asset balance
- `get-staking-position(user)`: Get user's staking position
- `get-pending-rewards(user)`: Calculate pending staking rewards
- `get-milestone-details(milestone-id)`: Get milestone information
- `get-total-supply()`: Get total H2 token supply
- `is-oracle-authorized(oracle)`: Check oracle authorization status
- `get-contract-status()`: Get overall contract status

## Deployment Guide

### Local Development (Devnet)

1. Start local Stacks node:
```bash
clarinet integrate
```

2. Deploy contract:
```bash
clarinet deploy --devnet
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`
2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`
2. Ensure thorough testing completion
3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

## Security Features

### Access Control
- **Owner-only functions**: Critical functions restricted to contract owner
- **Oracle authorization**: Price updates limited to authorized oracles
- **Emergency pause**: Owner can pause contract operations if needed

### Input Validation
- **Amount validation**: All amounts must be greater than zero
- **Price validation**: Asset prices must be positive values
- **Balance checks**: Sufficient balance verification for all transfers

### Error Handling
- Comprehensive error codes for different failure scenarios
- Safe arithmetic operations to prevent overflow/underflow
- Proper assertion checks throughout contract functions

## Security Notes

### Best Practices Implemented
1. **Principle of Least Privilege**: Functions restricted to appropriate roles
2. **Input Sanitization**: All inputs validated before processing
3. **Safe Math**: Protected against arithmetic overflow/underflow
4. **Emergency Controls**: Pause functionality for crisis management
5. **Oracle Security**: Multi-oracle system prevents single point of failure

### Recommendations for Users
1. **Verify Oracle Authorization**: Always check oracle status before trusting price data
2. **Monitor Contract Status**: Check if contract is paused before transactions
3. **Validate Transactions**: Review all transaction parameters before execution
4. **Regular Audits**: Periodic security reviews recommended for production use

### Known Limitations
1. **Centralized Ownership**: Contract owner has significant control
2. **Oracle Dependency**: Price accuracy depends on oracle reliability
3. **Block Height Rewards**: Staking rewards tied to block progression

## Development

### Project Structure
```
HydrogenFuel_contract/
├── contracts/
│   └── HydrogenFuel.clar     # Main contract
├── settings/
│   ├── Devnet.toml           # Local development settings
│   ├── Testnet.toml          # Testnet configuration
│   └── Mainnet.toml          # Mainnet configuration
├── Clarinet.toml             # Project configuration
└── package.json              # Node.js dependencies
```

### Testing

Run the test suite:
```bash
clarinet test
```

### Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## License

This project is open source. Please refer to the license file for details.

## Support

For questions, issues, or contributions, please open an issue in the project repository or contact the development team.