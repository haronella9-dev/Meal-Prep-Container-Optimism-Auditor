# Meal Prep Container Optimism Auditor

A blockchain-based reality check system that tracks the gap between meal prep ambitions and actual eating habits.

## Overview

The Meal Prep Container Optimism Auditor is a Clarity smart contract system designed to audit and analyze the disconnect between Sunday meal prep intentions and the reality of Wednesday takeout receipts. This project provides transparent, immutable tracking of meal preparation commitments versus actual outcomes.

## Problem Statement

Every Sunday, people invest in groceries and containers with the best intentions of healthy eating. By Wednesday, those containers often sit forgotten in the back of the fridge while takeout receipts pile up. This system provides accountability through blockchain transparency.

## Architecture

The system consists of two core smart contracts:

### 1. Container Graveyard Census
Tracks and inventories meal prep containers and their lifecycle from fresh prep to forgotten fridge resident.

**Key Features:**
- Register new meal prep containers with prep date and intended consumption timeline
- Track container status (fresh, aging, forgotten, disposed)
- Record container locations and last access times
- Generate statistics on container abandonment rates
- Maintain historical records of container lifecycles

### 2. Grocery to Garbage Time Delta
Measures and analyzes the time between purchasing groceries with healthy intentions and eventually throwing out unused produce.

**Key Features:**
- Log grocery purchase events with item details and freshness expectations
- Track produce lifecycle from purchase to disposal
- Calculate time deltas between optimistic purchase and realistic disposal
- Monitor "eating healthy this week" declarations vs actual outcomes
- Generate insights on waste patterns and habit formation

## Smart Contract Features

### Data Integrity
- Immutable records of meal prep intentions and outcomes
- Transparent tracking of container and produce lifecycles
- Historical data for pattern analysis

### User Privacy
- Data owned and controlled by individual users
- No cross-contract dependencies
- Simple, self-contained contract architecture

### Accountability Metrics
- Time-based performance tracking
- Container utilization rates
- Waste reduction goal monitoring
- Habit formation analytics

## Use Cases

1. **Personal Accountability**: Track your own meal prep habits and identify patterns
2. **Waste Reduction Goals**: Set and monitor food waste reduction targets
3. **Habit Formation**: Use data to build better meal planning habits
4. **Budget Awareness**: Understand the financial impact of unused groceries
5. **Community Challenges**: Compare anonymized metrics with others

## Technical Stack

- **Language**: Clarity
- **Platform**: Stacks Blockchain
- **Development Tool**: Clarinet
- **Testing Framework**: Clarinet built-in testing

## Getting Started

### Prerequisites
- Clarinet installed ([Installation Guide](https://docs.hiro.so/clarinet/installation))
- Basic understanding of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone https://github.com/haronella9-dev/Meal-Prep-Container-Optimism-Auditor.git

# Navigate to project directory
cd Meal-Prep-Container-Optimism-Auditor

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

### Contract Deployment

```bash
# Deploy to Devnet
clarinet integrate

# Deploy to Testnet (requires configuration)
clarinet deploy --testnet
```

## Contract Interactions

### Container Graveyard Census

```clarity
;; Register a new container
(contract-call? .container-graveyard-census register-container 
  "sunday-batch-001" 
  u7)

;; Update container status
(contract-call? .container-graveyard-census update-status 
  u1 
  "forgotten")

;; Check container stats
(contract-call? .container-graveyard-census get-container-stats tx-sender)
```

### Grocery to Garbage Time Delta

```clarity
;; Log grocery purchase
(contract-call? .grocery-to-garbage-time-delta log-purchase 
  "organic-spinach" 
  u7)

;; Record disposal
(contract-call? .grocery-to-garbage-time-delta record-disposal 
  u1)

;; Get waste statistics
(contract-call? .grocery-to-garbage-time-delta get-waste-stats tx-sender)
```

## Development Roadmap

- [x] Core contract architecture
- [x] Basic tracking functionality
- [ ] Advanced analytics functions
- [ ] Mobile-friendly interface
- [ ] Community comparison features
- [ ] Integration with meal planning apps

## Contributing

Contributions are welcome! This project aims to help people build better habits through transparency and accountability.

### Development Process
1. Fork the repository
2. Create a feature branch
3. Implement changes with tests
4. Submit pull request for review

## Project Structure

```
Meal-Prep-Container-Optimism-Auditor/
├── contracts/
│   ├── container-graveyard-census.clar
│   └── grocery-to-garbage-time-delta.clar
├── tests/
│   ├── container-graveyard-census.test.ts
│   └── grocery-to-garbage-time-delta.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Testing

```bash
# Run all tests
clarinet test

# Run specific test file
clarinet test tests/container-graveyard-census.test.ts

# Check contract syntax
clarinet check
```

## Security Considerations

- All data is user-specific and isolated
- No admin privileges or centralized control
- Read-only functions for safe data querying
- Input validation on all public functions

## License

MIT License - Feel free to use this project to improve your meal prep accountability!

## Acknowledgments

Built with Clarity on the Stacks blockchain. Inspired by the universal struggle between meal prep optimism and takeout reality.

## Contact

For questions, issues, or suggestions, please open an issue on GitHub.

---

**Remember**: The first step to changing habits is acknowledging them. Let the blockchain hold you accountable! 🥗📦
