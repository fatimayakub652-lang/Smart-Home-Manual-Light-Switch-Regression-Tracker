# Smart Home Manual Light Switch Regression Tracker

## Overview

The Smart Home Manual Light Switch Regression Tracker is a smart contract system designed to measure and analyze the point at which smart home automation becomes more frustrating than traditional manual switches. This project provides a humorous yet scientifically-grounded approach to tracking the automation paradox in modern smart homes.

## Description

This system measures how many automations must exist before you start flipping switches again out of frustration. It implements two core analytical contracts that help smart home enthusiasts understand the breaking points of their automated systems.

## Core Contracts

### 1. Voice Command Latency vs Limb Movement Threshold

This contract determines when saying "turn on light" becomes slower than simply using your finger to flip a switch. It tracks:

- Voice command response times
- Physical switch actuation times
- User frustration levels
- Crossover threshold calculations

**Key Features:**
- Real-time latency measurements
- Statistical analysis of command processing
- Threshold breach detection
- Historical performance tracking

### 2. Routine Cascade Failure Simulator

This contract simulates how one broken routine can collapse the entire smart home automation stack. It models:

- Interdependent automation chains
- Failure propagation patterns
- System resilience metrics
- Recovery time estimations

**Key Features:**
- Cascade failure modeling
- Dependency graph management
- Impact assessment
- Failure prediction algorithms

## Technical Specifications

### Built With
- **Language:** Clarity
- **Platform:** Stacks Blockchain
- **Tool:** Clarinet

### Requirements
- Clarinet CLI
- Node.js (for testing)
- Git

## Installation

```bash
# Clone the repository
git clone https://github.com/fatimayakub652-lang/Smart-Home-Manual-Light-Switch-Regression-Tracker.git

# Navigate to project directory
cd Smart-Home-Manual-Light-Switch-Regression-Tracker

# Install dependencies
npm install

# Check contract syntax
clarinet check
```

## Usage

### Development

The contracts are located in the `contracts/` directory:
- `voice-command-latency-vs-limb-movement-threshold.clar`
- `routine-cascade-failure-simulator.clar`

### Testing

```bash
# Run all tests
npm test

# Check contract syntax
clarinet check
```

### Deployment

Follow the Clarinet deployment guidelines for deploying to testnet or mainnet.

## Contract Architecture

The system uses a modular architecture where each contract operates independently:

- **No cross-contract calls:** Each contract maintains its own state and logic
- **No trait usage:** Direct implementation for maximum clarity
- **Clean separation:** Contracts can be deployed and used independently

## Data Models

### Voice Command Latency Contract
- Tracks command timestamps
- Measures response durations
- Calculates threshold crossovers
- Stores user preference data

### Cascade Failure Simulator
- Models automation dependencies
- Simulates failure scenarios
- Tracks system health metrics
- Generates failure reports

## API Reference

Detailed function references for each contract are available in the contract source files with inline documentation.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is open source and available under the MIT License.

## Support

For issues, questions, or contributions, please open an issue on GitHub.

## Acknowledgments

Built with Clarinet and the Stacks blockchain ecosystem.

---

**Note:** This is a conceptual project that humorously explores the intersection of smart home automation and user experience degradation.
