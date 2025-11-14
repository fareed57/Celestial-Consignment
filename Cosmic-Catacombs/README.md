# CosmicBazaar: Decentralized Celestial Artifacts Exchange

## Overview

CosmicBazaar is a blockchain-based marketplace smart contract that enables collectors to securely trade celestial artifacts and cosmic relics. Built on the Stacks blockchain using Clarity, it provides a complete peer-to-peer trading platform with built-in escrow protection, reputation tracking, dispute resolution, and automated settlements.

## Features

### Core Functionality
- **Artifact Listings**: Dealers can list cosmic relics for sale with custom pricing and provenance
- **Secure Acquisitions**: Collectors can acquire artifacts with automatic escrow protection
- **Escrow System**: One-week protection period for collectors after acquisition
- **Dispute Resolution**: Built-in claim management handled by the Cosmic Curator
- **Reputation System**: Track deals, acquisitions, endorsements, and ratings
- **Internal Credit System**: Deposit and withdraw STX tokens from contract balance

### Celestial Artifact Types
The contract supports four categories of cosmic relics:
1. **Stellar Fragment Relic** (Type 1): Fragment from dying stars
2. **Void Essence Artifact** (Type 2): Condensed dark matter essence
3. **Nebula Crystal Shard** (Type 3): Crystallized nebula formations
4. **Quantum Resonator Device** (Type 4): Device for dimensional manipulation

## Contract Architecture

### Key Constants
- **Exchange Levy Rate**: 2% platform fee on all transactions
- **Guarantee Lockup Cycles**: 604,800 seconds (1 week) for collector protection
- **Cosmic Curator**: Contract deployer with administrative privileges

### Data Structures

#### Cosmic Relic Inventory
Stores available artifact listings with dealer details, artifact type, resonance lifespan, price, and availability status.

#### Collector Credit Accounts
Maintains internal STX balances for each collector within the contract.

#### Celestial Acquisitions
Records all artifacts acquired by collectors, including acquisition details and attunement status.

#### Bazaar Trader Credentials
Tracks reputation metrics: deals closed, acquisitions made, total endorsement points, endorsement count, and average rating.

#### Transaction Endorsement Logs
User-generated endorsements with ratings and commentary for completed transactions.

#### Secured Credit Holds
Escrow holdings for active transactions during the protection period.

#### Transaction Claim Files
Dispute records with documentation, status, and resolution details.

## Public Functions

### Marketplace Operations

#### list-cosmic-artifact
```clarity
(list-cosmic-artifact (artifact-type uint) (resonance-duration uint) (credit-price uint) (provenance-description (string-ascii 256)))
```
List a new celestial artifact for sale. Returns the inventory slot.

**Parameters**:
- artifact-type: Type of artifact (1-4)
- resonance-duration: Duration in blocks before artifact resonance decays
- credit-price: Price in microSTX
- provenance-description: Artifact history (max 256 characters)

#### acquire-artifact-with-guarantee
```clarity
(acquire-artifact-with-guarantee (inventory-slot uint))
```
Acquire an artifact with escrow protection. Returns the certificate ID.

**Process**:
1. Validates collector eligibility and sufficient balance
2. Transfers payment to contract escrow
3. Marks artifact as sold
4. Creates acquisition certificate
5. Updates reputation for both parties

#### release-held-credits
```clarity
(release-held-credits (collector-principal principal) (certificate-number uint))
```
Release escrowed funds to dealer. Can be called by collector or automatically after one week.

#### attune-to-artifact
```clarity
(attune-to-artifact (certificate-number uint))
```
Activate an acquired artifact. Can only be attuned once before resonance decay.

#### delist-cosmic-artifact
```clarity
(delist-cosmic-artifact (inventory-slot uint))
```
Remove an artifact listing from the bazaar. Dealer only.

### Dispute Management

#### file-transaction-claim
```clarity
(file-transaction-claim (certificate-number uint) (claim-documentation (string-ascii 1000)))
```
Create a dispute for a problematic transaction. Must be within escrow period.

#### arbitrate-claim-file
```clarity
(arbitrate-claim-file (claim-number uint) (arbitration-outcome uint) (resolution-brief (string-ascii 1000)))
```
Administrative function to resolve disputes. Cosmic Curator only.

**Arbitration Outcomes**:
- 1: Pending arbitration
- 2: Collector vindicated (full refund)
- 3: Dealer vindicated (full payment)
- 4: Compromise settled (50/50 split)

### Credit Account Management

#### fund-credit-account
```clarity
(fund-credit-account (funding-amount uint))
```
Add STX to internal contract balance.

#### withdraw-credit-funds
```clarity
(withdraw-credit-funds (withdrawal-amount uint))
```
Withdraw STX from internal contract balance.

#### claim-bazaar-treasury
```clarity
(claim-bazaar-treasury)
```
Withdraw accumulated platform fees. Cosmic Curator only.

## Read-Only Functions

### Data Retrieval

- `fetch-relic-inventory-entry`: Get artifact listing details
- `check-credit-account-balance`: Check collector's internal balance
- `fetch-acquisition-certificate`: Get acquired artifact information
- `fetch-trader-credentials`: View trader's reputation metrics
- `fetch-endorsement-log`: Get endorsement details
- `fetch-credit-hold-details`: Check escrow status
- `fetch-claim-file-details`: View dispute information
- `get-bazaar-metrics`: Get platform statistics

### Utility Functions

- `compute-exchange-levy`: Calculate platform fee for a transaction
- `verify-artifact-classification`: Validate artifact type
- `calculate-elevated-credentials`: Compute enhanced reputation score
- `verify-trusted-dealer-status`: Check if dealer qualifies as trusted (35+ credentials, 5+ deals)
- `get-artifact-nomenclature`: Get human-readable artifact type name

## Error Codes

- 100: Unauthorized access
- 101: Resource already exists
- 102: Resource not found
- 103: Insufficient balance
- 104: Invalid amount specified
- 105: Item already sold
- 106: Cannot purchase own listing
- 107: Invalid time duration
- 108: Invalid price amount
- 109: Review already exists
- 110: Cannot review own item
- 111: Invalid rating value
- 112: Dispute already created
- 113: Dispute not found
- 114: Dispute already resolved
- 115: Escrow time expired
- 116: Escrow still active

## Usage Examples

### List an Artifact
```clarity
(contract-call? .cosmic-bazaar list-cosmic-artifact u1 u1000 u5000000 "Authentic stellar fragment from Betelgeuse supernova")
```

### Acquire an Artifact
```clarity
;; First deposit funds
(contract-call? .cosmic-bazaar fund-credit-account u5000000)

;; Then acquire
(contract-call? .cosmic-bazaar acquire-artifact-with-guarantee u1)
```

### Attune to an Artifact
```clarity
(contract-call? .cosmic-bazaar attune-to-artifact u1)
```

### File a Claim
```clarity
(contract-call? .cosmic-bazaar file-transaction-claim u1 "Artifact does not match provenance description provided")
```

## Security Features

1. **Escrow Protection**: One-week holding period for all payments
2. **Authorization Checks**: Strict validation of caller permissions
3. **Balance Verification**: Ensures sufficient funds before transactions
4. **Dispute System**: Fair arbitration mechanism for problematic trades
5. **Immutable Records**: All transactions permanently recorded on blockchain

## Contract Deployment

The contract deployer automatically becomes the Cosmic Curator with administrative privileges including:
- Arbitrating disputes
- Claiming platform fees
- Contract initialization

## Platform Economics

- **Platform Fee**: 2% of all transactions
- **Fee Distribution**: Automatically collected and claimable by Cosmic Curator
- **Pricing**: Dealers set their own artifact prices
- **Refunds**: Available through dispute arbitration system

## Reputation System

### Trader Credentials
- Successful deals closed (as dealer)
- Successful acquisitions made (as collector)
- Cumulative endorsement score
- Number of endorsements received
- Average credential rating

### Elevated Credentials Calculation
Base credentials are enhanced by:
- Dealer elevation: Up to 5 points based on deals closed (1 point per 10 deals)
- Collector elevation: Up to 3 points based on acquisitions (1 point per 20 acquisitions)

### Trusted Dealer Status
Achieved with:
- Elevated credentials of 35 or higher
- At least 5 successful deals closed

## Development Status

This is a functional smart contract suitable for deployment on Stacks blockchain testnet or mainnet. Thorough testing is recommended before mainnet deployment.