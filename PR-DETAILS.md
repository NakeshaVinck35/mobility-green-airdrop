## Overview

This PR introduces the airdrop-registry contract, providing a comprehensive system for managing token airdrops with privacy protections, proof-based eligibility, and verifiable claim tracking.

## Changes

### Contracts Added

**airdrop-registry.clar** (310 lines)
- Registry system for creating and managing airdrop campaigns
- Eligibility verification with proof hashes
- Claim processing with anti-double-claim protection
- Time-bound airdrop windows with block height tracking

## Key Features

- **Airdrop Creation**: Deploy campaigns with configurable amounts, time windows, and proof requirements
- **Eligibility Management**: Register eligible users individually or in batches with proof hashes
- **Claim Processing**: Secure claim mechanism with eligibility verification and double-claim prevention
- **Time Windows**: Start and end block heights for controlling airdrop availability
- **Lifecycle Management**: Pause, resume, and complete airdrops as needed
- **Participant Tracking**: Maintain lists of claimants and user participation history

## Contract Functions

### Public Functions
- `create-airdrop`: Create new airdrop campaign with parameters
- `register-eligible-user`: Register single user with proof hash
- `register-batch-users`: Register multiple users at once (up to 100)
- `claim`: Claim airdrop tokens (requires eligibility)
- `pause-airdrop`: Temporarily pause an airdrop (creator or admin)
- `resume-airdrop`: Resume a paused airdrop (creator or admin)
- `complete-airdrop`: Mark airdrop as completed (creator or admin)
- `set-paused`: Admin function to pause/unpause entire contract

### Read-Only Functions
- `get-airdrop`: Retrieve airdrop details by ID
- `is-eligible`: Check if user is eligible for an airdrop
- `has-claimed`: Check if user has already claimed
- `get-claim-info`: Get detailed claim information for user
- `get-airdrop-participants`: Get list of all claimants
- `get-user-airdrops`: Get airdrops user has participated in
- `get-airdrop-nonce`: Get current airdrop counter
- `is-paused`: Check if contract is paused
- `get-remaining-amount`: Get unclaimed amount for airdrop
- `is-airdrop-active`: Check if airdrop is currently active

## Technical Details

- **Airdrop States**: Active, Paused, Completed, Cancelled
- **Proof System**: 32-byte hash proofs for eligibility verification
- **Time Windows**: Block-height based start and end times
- **Batch Registration**: Support for registering up to 100 users per transaction
- **Participant Limits**: Up to 500 participants per airdrop
- **User History**: Track up to 50 airdrops per user
- **Anti-Double-Claim**: Strict validation to prevent duplicate claims

## Testing

Contract passes `clarinet check` with only standard warnings about unchecked principals and data (expected for user inputs and proof hashes).

## Security Considerations

- Proof-based eligibility verification prevents unauthorized claims
- Double-claim protection with strict validation
- Creator and admin authorization for management functions
- Time-bound windows prevent early or late claims
- Balance tracking ensures sufficient funds for claims
- Pause mechanism for emergency situations
- Per-user amount limits prevent over-claiming
