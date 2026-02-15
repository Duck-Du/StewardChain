# StewardChain

A decentralized governance system for planetary stewardship, enabling communities to vote on regenerative initiatives, track ecological practice adoption, benchmark community impact, and distribute reward tokens to active stewards.

## Overview

StewardChain is a Clarity smart contract built on the Stacks blockchain that creates an ecosystem for environmental stewardship through:

- Decentralized voting on regenerative initiatives
- Ecological practice registry and adoption tracking
- Community-driven verification system
- Reputation scoring for stewards
- Token-based incentive mechanism
- Impact benchmarking and metrics

## Features

### Ecological Practice Management
- Create and register ecological practices with impact scores
- Track practice adoption across the community
- Verify practice implementation through community validators
- Monitor adoption rates and total impact

### Decentralized Governance
- Create proposals for regenerative initiatives
- Link proposals to specific ecological practices
- Community voting with configurable thresholds
- Automatic proposal execution based on quorum and approval requirements

### Steward Profiles and Reputation
- Register as a steward with comprehensive profile tracking
- Accumulate reputation through participation
- Track practices adopted, proposals created, and votes cast
- Community ranking based on verified impact

### Reward Token System
- SIP-010 compliant fungible token (steward-token)
- Automatic token distribution for participation
- Transferable reward tokens
- Transparent token supply tracking

### Community Benchmarking
- Total impact scoring per steward
- Verified practice tracking
- Community ranking system
- Transparent metrics for all participants

## Technical Specifications

### Blockchain Platform
- **Blockchain**: Stacks
- **Language**: Clarity 3
- **Token Standard**: SIP-010 (Fungible Token)

### Contract Parameters

#### Voting Thresholds
- **Proposal Duration**: 1440 blocks (~10 days, assuming 10-minute blocks)
- **Quorum Threshold**: 100 votes minimum
- **Approval Threshold**: 60% approval required

#### Reward Amounts
- **Vote Reward**: 10 tokens per vote
- **Proposal Creation Reward**: 50 tokens
- **Practice Adoption Reward**: 100 tokens per adoption
- **Verification Bonus**: Additional 100 tokens for verified adoptions

#### Reputation Points
- **Practice Creation**: +10 reputation
- **Practice Adoption**: +5 reputation
- **Proposal Creation**: +20 reputation
- **Vote Cast**: +1 reputation

### Data Structures

#### Practices
- Name (max 50 characters)
- Description (max 500 characters)
- Creator principal
- Impact score
- Adoption count
- Creation timestamp

#### Proposals
- Title (max 100 characters)
- Description (max 1000 characters)
- Proposer principal
- Optional linked practice ID
- Vote counts (for/against)
- Start and end blocks
- Execution and approval status

#### Steward Profiles
- Practices adopted count
- Proposals created count
- Votes cast count
- Reputation score
- Join timestamp

#### Community Metrics
- Total impact score
- Verified practices count
- Community rank

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime packaged as a CLI
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Git](https://git-scm.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd StewardChain
```

2. Navigate to the contract directory:
```bash
cd StewardChain_contract
```

3. Verify the contract:
```bash
clarinet check
```

4. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Register as a Steward

```clarity
(contract-call? .StewardChain register-steward)
```

### Create an Ecological Practice

```clarity
(contract-call? .StewardChain create-practice
  "Rainwater Harvesting"
  u"Collecting and storing rainwater for irrigation and household use"
  u85)
```

### Adopt a Practice

```clarity
(contract-call? .StewardChain adopt-practice u1)
```

### Create a Proposal

```clarity
(contract-call? .StewardChain create-proposal
  "Community Composting Initiative"
  u"Establish neighborhood composting stations to reduce organic waste"
  (some u1))
```

### Vote on a Proposal

```clarity
;; Vote in favor
(contract-call? .StewardChain vote-on-proposal u1 true)

;; Vote against
(contract-call? .StewardChain vote-on-proposal u1 false)
```

### Execute a Proposal

```clarity
(contract-call? .StewardChain execute-proposal u1)
```

### Verify Practice Adoption

```clarity
;; Contract owner or practice creator can verify
(contract-call? .StewardChain verify-practice-adoption
  u1
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Transfer Reward Tokens

```clarity
(contract-call? .StewardChain transfer
  u100
  tx-sender
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Query Functions

```clarity
;; Get practice details
(contract-call? .StewardChain get-practice u1)

;; Get proposal details
(contract-call? .StewardChain get-proposal u1)

;; Get steward profile
(contract-call? .StewardChain get-steward tx-sender)

;; Check vote status
(contract-call? .StewardChain get-vote u1 tx-sender)

;; Get practice adoption status
(contract-call? .StewardChain get-practice-adoption u1 tx-sender)

;; Get community metrics
(contract-call? .StewardChain get-community-metrics tx-sender)

;; Get token balance
(contract-call? .StewardChain get-balance tx-sender)

;; Get total token supply
(contract-call? .StewardChain get-total-supply)

;; Get proposal count
(contract-call? .StewardChain get-proposal-count)

;; Get practice count
(contract-call? .StewardChain get-practice-count)

;; Check if proposal is active
(contract-call? .StewardChain is-proposal-active u1)

;; Get proposal results
(contract-call? .StewardChain get-proposal-results u1)
```

## Contract Functions Documentation

### Public Functions

#### register-steward
Initializes a steward profile for the caller.
- **Returns**: `(response bool uint)`
- **Errors**:
  - `u106` - Steward already exists

#### create-practice
Creates a new ecological practice entry.
- **Parameters**:
  - `name`: Practice name (string-ascii 50)
  - `description`: Practice description (string-utf8 500)
  - `impact-score`: Impact rating (uint, must be > 0)
- **Returns**: `(response uint uint)` - Practice ID
- **Rewards**: +10 reputation points
- **Errors**:
  - `u107` - Invalid impact score

#### adopt-practice
Records a steward's adoption of an ecological practice.
- **Parameters**:
  - `practice-id`: ID of practice to adopt (uint)
- **Returns**: `(response bool uint)`
- **Rewards**: 100 tokens, +5 reputation
- **Errors**:
  - `u101` - Practice not found
  - `u106` - Already adopted

#### create-proposal
Creates a new governance proposal.
- **Parameters**:
  - `title`: Proposal title (string-ascii 100)
  - `description`: Proposal description (string-utf8 1000)
  - `practice-id`: Optional linked practice (optional uint)
- **Returns**: `(response uint uint)` - Proposal ID
- **Rewards**: 50 tokens, +20 reputation
- **Errors**:
  - `u101` - Practice not found (if practice-id provided)

#### vote-on-proposal
Casts a vote on an active proposal.
- **Parameters**:
  - `proposal-id`: ID of proposal (uint)
  - `vote-for`: Vote direction (bool, true=for, false=against)
- **Returns**: `(response bool uint)`
- **Rewards**: 10 tokens, +1 reputation
- **Errors**:
  - `u101` - Proposal not found
  - `u102` - Already voted
  - `u103` - Proposal expired

#### execute-proposal
Finalizes a proposal after the voting period ends.
- **Parameters**:
  - `proposal-id`: ID of proposal to execute (uint)
- **Returns**: `(response bool uint)`
- **Requirements**:
  - Voting period must be ended
  - Not already executed
  - Quorum of 100 votes
  - 60% approval rate for approval
- **Errors**:
  - `u101` - Proposal not found
  - `u104` - Proposal not ended
  - `u106` - Already executed

#### verify-practice-adoption
Verifies a steward's practice adoption (owner or practice creator only).
- **Parameters**:
  - `practice-id`: ID of practice (uint)
  - `adopter`: Principal of steward to verify (principal)
- **Returns**: `(response bool uint)`
- **Rewards**: Additional 100 tokens to adopter
- **Authorization**: Contract owner or practice creator only
- **Errors**:
  - `u101` - Practice or adoption not found
  - `u108` - Unauthorized

#### transfer
Transfers reward tokens between accounts.
- **Parameters**:
  - `amount`: Number of tokens to transfer (uint)
  - `sender`: Sending principal (principal)
  - `recipient`: Receiving principal (principal)
- **Returns**: `(response bool uint)`
- **Authorization**: Caller must be sender
- **Errors**:
  - `u108` - Unauthorized
  - `u105` - Insufficient balance

### Read-Only Functions

#### get-practice
Retrieves practice details by ID.
- **Parameters**: `practice-id` (uint)
- **Returns**: `(optional {...})` - Practice data

#### get-proposal
Retrieves proposal details by ID.
- **Parameters**: `proposal-id` (uint)
- **Returns**: `(optional {...})` - Proposal data

#### get-steward
Retrieves steward profile.
- **Parameters**: `steward` (principal)
- **Returns**: `(optional {...})` - Steward profile

#### get-vote
Checks if a user voted on a specific proposal.
- **Parameters**:
  - `proposal-id` (uint)
  - `voter` (principal)
- **Returns**: `(optional {...})` - Vote record

#### get-practice-adoption
Retrieves practice adoption status.
- **Parameters**:
  - `practice-id` (uint)
  - `adopter` (principal)
- **Returns**: `(optional {...})` - Adoption record

#### get-community-metrics
Retrieves community metrics for a steward.
- **Parameters**: `steward` (principal)
- **Returns**: `(optional {...})` - Metrics data

#### get-balance
Returns token balance for an account.
- **Parameters**: `account` (principal)
- **Returns**: `(response uint uint)` - Token balance

#### get-total-supply
Returns total minted token supply.
- **Returns**: `(response uint uint)` - Total supply

#### get-proposal-count
Returns total number of proposals created.
- **Returns**: `(response uint uint)` - Proposal count

#### get-practice-count
Returns total number of practices created.
- **Returns**: `(response uint uint)` - Practice count

#### is-proposal-active
Checks if a proposal is currently active.
- **Parameters**: `proposal-id` (uint)
- **Returns**: `(response bool uint)` - Active status

#### get-proposal-results
Calculates and returns proposal voting results.
- **Parameters**: `proposal-id` (uint)
- **Returns**: `(response {...} uint)` - Vote statistics and results

## Deployment Guide

### Local Development (Devnet)

1. Start a local Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
(contract-call? .StewardChain register-steward)
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deployments apply --testnet
```

3. Verify deployment:
```bash
clarinet deployments check --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`

2. Review and audit the contract thoroughly

3. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

4. Important: Mainnet deployments are permanent. Ensure thorough testing on testnet first.

## Security Considerations

### Access Control
- **Contract Owner**: Set at deployment (tx-sender), required for certain verification operations
- **Practice Creators**: Can verify adoptions of their own practices
- **Token Transfers**: Only the token owner can initiate transfers

### Validation Checks
- Practice impact scores must be greater than zero
- Proposals cannot be voted on after expiration
- Users cannot vote twice on the same proposal
- Proposals cannot be executed before voting period ends
- Proposals cannot be executed twice

### Potential Risks

1. **Token Inflation**: Unlimited token minting based on participation could lead to supply inflation. Consider implementing supply caps or decay mechanisms in future versions.

2. **Sybil Attacks**: No built-in Sybil resistance. Malicious actors could create multiple accounts to gain rewards and voting power.

3. **Verification Centralization**: Verification relies on contract owner or practice creators, which could be centralized points of failure.

4. **Practice Creation Spam**: No cost to create practices, which could lead to spam. Consider implementing creation fees or minimum reputation requirements.

5. **Proposal Voting Power**: One account = one vote, regardless of stake or reputation. Consider reputation-weighted voting in future versions.

### Recommendations

- Conduct a professional security audit before mainnet deployment
- Implement rate limiting for practice and proposal creation
- Consider adding time-locks for critical operations
- Implement multi-signature requirements for high-value operations
- Monitor token distribution patterns for anomalies
- Consider implementing governance to update contract parameters

## Error Codes

- `u100` - Owner-only operation
- `u101` - Resource not found
- `u102` - User already voted on this proposal
- `u103` - Proposal voting period has expired
- `u104` - Proposal voting period has not ended
- `u105` - Insufficient token balance
- `u106` - Resource already exists
- `u107` - Invalid amount provided
- `u108` - Unauthorized operation

## Development Roadmap

Future enhancements could include:

- Reputation-weighted voting mechanisms
- Multi-signature verification requirements
- Practice category taxonomies
- Geographic scoping for practices
- Time-based token decay or staking mechanisms
- NFT badges for achievement milestones
- Integration with environmental data oracles
- Mobile-friendly interfaces
- Cross-chain bridge for token utility

## Contributing

Contributions are welcome. Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with detailed description

## License

Please specify the license for this project.

## Contact

For questions, issues, or contributions, please open an issue in the repository.

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language. Designed to support planetary regeneration through decentralized coordination and incentive alignment.
