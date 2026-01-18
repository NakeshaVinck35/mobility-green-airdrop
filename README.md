# Mobility Green Airdrop

Smart contract suite for airdrop with a focus on user privacy, verifiability, and low-friction UX.

## Overview

Mobility Green Airdrop provides a decentralized platform for managing token airdrops on the Stacks blockchain. The system enables privacy-preserving token distribution, verifiable proof of eligibility, and transparent tracking while maintaining an excellent user experience.

## Architecture

### Core Components

- **Airdrop Registry**: On-chain registry maintaining records for airdrops and proofs. Manages eligibility verification, claim tracking, and distribution state.

## Features

- **Privacy-Preserving**: Claims can be made with privacy protections for recipients
- **Proof Verification**: Verifiable eligibility proofs for airdrop claims
- **Registry System**: Centralized tracking of all airdrop campaigns and claims
- **Low-Friction Claims**: Simplified claim process for better user experience
- **Transparent Tracking**: All distributions and claims recorded on-chain
- **Anti-Fraud**: Protection against double-claims and unauthorized access

## Smart Contracts

### airdrop-registry

The registry contract manages airdrop campaigns and claims:

- Create and configure airdrop campaigns
- Register eligible participants with proofs
- Process and validate claims
- Track distribution status
- Prevent double-claiming

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime packaged as a CLI
- Node.js 14+

### Installation

```bash
# Clone the repository
git clone https://github.com/NakeshaVinck35/mobility-green-airdrop.git
cd mobility-green-airdrop

# Install dependencies
npm install
```

### Development

```bash
# Check contracts
clarinet check

# Run tests
npm test

# Open Clarinet console
clarinet console
```

## Testing

The project includes comprehensive test coverage for all contract functions. Tests are written using Vitest and the Clarinet SDK.

```bash
npm test
```

## Security

- Proof-based eligibility verification
- Anti-double-claim mechanisms
- Privacy protections for claimants
- Comprehensive input validation
- Registry-based access controls
- Audit trail for all claims

## License

MIT
