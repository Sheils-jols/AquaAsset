# AquaAsset

AquaAsset is a comprehensive smart contract system built on the Stacks blockchain that tokenizes water rights, enables desalination infrastructure tracking, and facilitates water conservation through decentralized markets. The platform addresses global water scarcity by creating transparent, tradeable water rights tokens backed by real desalination capacity and conservation efforts.

## Overview

Water scarcity is a critical global challenge affecting billions of people. AquaAsset leverages blockchain technology to create a transparent marketplace for water rights, incentivize desalination infrastructure development, and fund conservation projects. The system tracks regional and global water scarcity indices, allowing stakeholders to make informed decisions about water resource allocation.

## Features

### Water Rights Tokenization
- SIP-010 compliant fungible tokens representing water rights (AQUA)
- Token generation based on desalination infrastructure capacity and efficiency
- Secure transfer and balance management for water rights holders
- 6 decimal precision for accurate fractional ownership

### Desalination Infrastructure Management
- Registration system for desalination facilities with capacity tracking
- Efficiency rating-based water rights generation
- Location-based asset tracking
- Operational status monitoring
- Automatic token minting based on infrastructure specifications

### Water Rights Marketplace
- Decentralized peer-to-peer trading of water rights
- Price discovery through open market listings
- Secure escrow mechanism for trades
- Listing creation, purchase, and cancellation functionality
- Protection against self-trading

### Conservation Project Funding
- Transparent conservation project registration
- Community-driven funding mechanism
- Progress tracking for water savings
- Scarcity impact reduction measurement
- Direct funding transfers to project initiators

### Scarcity Index System
- Global water scarcity tracking (0-1000 scale)
- Regional scarcity indices for location-specific assessment
- Administrative controls for index updates
- Data-driven decision making support

### Governance and Administration
- Contract owner controls for critical functions
- Market status management (open/close)
- Operator authorization system for delegated management
- Scarcity index update capabilities

## Technical Specifications

### Blockchain Platform
- **Network**: Stacks
- **Language**: Clarity
- **Clarity Version**: 2
- **Epoch**: 2.5

### Token Details
- **Name**: AquaAsset Water Rights
- **Symbol**: AQUA
- **Decimals**: 6
- **Standard**: SIP-010 Fungible Token Trait

### Contract Constants
- **Max Scarcity Index**: 1000 (extreme scarcity)
- **Min Scarcity Index**: 0 (no scarcity)
- **Default Global Scarcity Index**: 500 (moderate scarcity)

### Data Structures

#### Desalination Assets
- Owner principal
- Daily capacity in liters
- Efficiency rating (0-100)
- Location identifier (up to 100 characters)
- Operational status
- Generated water rights amount

#### Water Rights Listings
- Seller principal
- Token amount
- Price per unit in microSTX
- Associated asset ID
- Active status

#### Conservation Projects
- Initiator principal
- Project description (up to 256 characters)
- Target water savings in liters
- Current water savings progress
- Expected scarcity impact reduction
- Funding requirements and received amounts
- Active status

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed on your system
- Node.js and npm (for testing and development)
- Stacks wallet for deployment

### Setup Instructions

1. Clone the repository:
```bash
git clone <repository-url>
cd AquaAsset
```

2. Navigate to the contract directory:
```bash
cd AquaAsset_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the contract setup:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Registering a Desalination Asset

Register a new desalination facility and receive water rights tokens based on its capacity and efficiency:

```clarity
;; Register a desalination plant with 100,000 liters/day capacity and 85% efficiency
(contract-call? .AquaAsset register-desalination-asset u100000 u85 "California-Coast-Plant-01")

;; This generates: (100,000 * 85) / 100 = 85,000 water rights tokens
;; Returns: (ok u1) ;; Asset ID 1
```

### Creating a Water Rights Listing

List your water rights tokens for sale on the marketplace:

```clarity
;; List 10,000 water rights tokens at 5 microSTX per unit from asset ID 1
(contract-call? .AquaAsset create-listing u10000 u5 u1)

;; Returns: (ok u1) ;; Listing ID 1
```

### Purchasing Water Rights

Buy water rights from an existing marketplace listing:

```clarity
;; Purchase all tokens from listing ID 1
(contract-call? .AquaAsset buy-listing u1)

;; Total cost: 10,000 tokens * 5 microSTX = 50,000 microSTX (0.05 STX)
;; Returns: (ok true)
```

### Canceling a Listing

Cancel your own active listing and reclaim tokens:

```clarity
;; Cancel listing ID 1 (only seller can cancel)
(contract-call? .AquaAsset cancel-listing u1)

;; Returns: (ok true)
;; Tokens returned to seller's balance
```

### Creating a Conservation Project

Initiate a water conservation project seeking funding:

```clarity
;; Create a project targeting 1 million liters saved
(contract-call? .AquaAsset create-conservation-project
    "Rainwater harvesting system for agricultural region"
    u1000000
    u50
    u1000000000)

;; Returns: (ok u1) ;; Project ID 1
```

### Funding a Conservation Project

Support a conservation initiative with STX funding:

```clarity
;; Fund project ID 1 with 100 STX (100,000,000 microSTX)
(contract-call? .AquaAsset fund-conservation-project u1 u100000000)

;; Returns: (ok true)
;; Funds transferred to project initiator
```

### Transferring Water Rights

Transfer tokens between principals:

```clarity
;; Transfer 5,000 tokens from sender to recipient
(contract-call? .AquaAsset transfer
    u5000
    tx-sender
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
    none)

;; Returns: (ok true)
```

### Querying Scarcity Index

Check global or regional water scarcity levels:

```clarity
;; Get global scarcity index
(contract-call? .AquaAsset get-global-scarcity-index)
;; Returns: (ok u500)

;; Get regional scarcity for a specific location
(contract-call? .AquaAsset get-regional-scarcity "California-Coast")
;; Returns: (ok u650) or global index if not set
```

### Checking Token Balance

View water rights token balance for any principal:

```clarity
;; Check balance for a specific address
(contract-call? .AquaAsset get-balance 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
;; Returns: (ok u85000)
```

### Updating Asset Status

Update the operational status of a desalination facility:

```clarity
;; Set asset ID 1 to non-operational
(contract-call? .AquaAsset update-asset-status u1 false)

;; Returns: (ok true)
;; Only owner or authorized operator can update
```

## Contract Functions Documentation

### Read-Only Functions

#### SIP-010 Standard Functions

**get-name**
```clarity
(define-read-only (get-name))
```
Returns the token name.
- Returns: `(ok "AquaAsset Water Rights")`

**get-symbol**
```clarity
(define-read-only (get-symbol))
```
Returns the token symbol.
- Returns: `(ok "AQUA")`

**get-decimals**
```clarity
(define-read-only (get-decimals))
```
Returns the number of decimal places.
- Returns: `(ok u6)`

**get-balance**
```clarity
(define-read-only (get-balance (account principal)))
```
Returns the water rights token balance for a given account.
- Parameters:
  - `account`: The principal to query
- Returns: `(ok uint)` - Balance in smallest token units

**get-total-supply**
```clarity
(define-read-only (get-total-supply))
```
Returns the total supply of water rights tokens.
- Returns: `(ok uint)` - Total supply in circulation

**get-token-uri**
```clarity
(define-read-only (get-token-uri))
```
Returns the token metadata URI.
- Returns: `(ok (some "https://aquaasset.io/metadata"))`

#### Scarcity Index Functions

**get-global-scarcity-index**
```clarity
(define-read-only (get-global-scarcity-index))
```
Returns the current global water scarcity index.
- Returns: `(ok uint)` - Value between 0-1000

**get-regional-scarcity**
```clarity
(define-read-only (get-regional-scarcity (location (string-ascii 100))))
```
Returns the scarcity index for a specific region.
- Parameters:
  - `location`: ASCII string identifying the region
- Returns: `(ok uint)` - Regional index or global index if not set

#### Asset and Listing Query Functions

**get-desalination-asset**
```clarity
(define-read-only (get-desalination-asset (asset-id uint)))
```
Returns complete details of a desalination asset.
- Parameters:
  - `asset-id`: Unique asset identifier
- Returns: `(ok (optional {...}))` - Asset data or none if not found

**get-listing**
```clarity
(define-read-only (get-listing (listing-id uint)))
```
Returns details of a marketplace listing.
- Parameters:
  - `listing-id`: Unique listing identifier
- Returns: `(ok (optional {...}))` - Listing data or none if not found

**get-conservation-project**
```clarity
(define-read-only (get-conservation-project (project-id uint)))
```
Returns details of a conservation project.
- Parameters:
  - `project-id`: Unique project identifier
- Returns: `(ok (optional {...}))` - Project data or none if not found

**is-market-open**
```clarity
(define-read-only (is-market-open))
```
Checks if the marketplace is currently accepting trades.
- Returns: `(ok bool)` - true if market is open

**is-operator**
```clarity
(define-read-only (is-operator (owner principal) (operator principal)))
```
Checks if an operator is authorized to manage an owner's assets.
- Parameters:
  - `owner`: Asset owner principal
  - `operator`: Potential operator principal
- Returns: `(ok bool)` - Authorization status

### Public Functions

#### Token Management

**transfer**
```clarity
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34)))))
```
Transfers water rights tokens between principals.
- Parameters:
  - `amount`: Number of tokens to transfer
  - `sender`: Source principal (must be tx-sender)
  - `recipient`: Destination principal
  - `memo`: Optional transfer memo
- Returns: `(ok true)` on success
- Errors:
  - `ERR-NOT-AUTHORIZED (u100)`: Sender is not tx-sender
  - `ERR-INVALID-AMOUNT (u101)`: Amount is zero
  - `ERR-INSUFFICIENT-BALANCE (u102)`: Sender lacks sufficient tokens

**mint**
```clarity
(define-public (mint (amount uint) (recipient principal)))
```
Mints new water rights tokens (contract owner only).
- Parameters:
  - `amount`: Number of tokens to mint
  - `recipient`: Principal to receive tokens
- Returns: `(ok true)` on success
- Errors:
  - `ERR-NOT-AUTHORIZED (u100)`: Caller is not contract owner
  - `ERR-INVALID-AMOUNT (u101)`: Amount is zero

#### Desalination Asset Management

**register-desalination-asset**
```clarity
(define-public (register-desalination-asset
  (capacity-liters-per-day uint)
  (efficiency-rating uint)
  (location (string-ascii 100))))
```
Registers a new desalination infrastructure and mints corresponding water rights.
- Parameters:
  - `capacity-liters-per-day`: Daily water production capacity
  - `efficiency-rating`: Efficiency percentage (0-100)
  - `location`: Geographic identifier
- Returns: `(ok uint)` - New asset ID
- Errors:
  - `ERR-INVALID-PARAMETERS (u110)`: Invalid capacity or efficiency
- Side effects: Mints tokens equal to (capacity * efficiency / 100)

**update-asset-status**
```clarity
(define-public (update-asset-status (asset-id uint) (operational bool)))
```
Updates the operational status of a desalination asset.
- Parameters:
  - `asset-id`: Asset to update
  - `operational`: New operational status
- Returns: `(ok true)` on success
- Errors:
  - `ERR-ASSET-NOT-FOUND (u103)`: Asset does not exist
  - `ERR-NOT-AUTHORIZED (u100)`: Caller is not owner or operator

#### Marketplace Functions

**create-listing**
```clarity
(define-public (create-listing (amount uint) (price-per-unit uint) (asset-id uint)))
```
Creates a new marketplace listing for selling water rights.
- Parameters:
  - `amount`: Number of tokens to sell
  - `price-per-unit`: Price in microSTX per token
  - `asset-id`: Associated desalination asset ID
- Returns: `(ok uint)` - New listing ID
- Errors:
  - `ERR-MARKET-CLOSED (u106)`: Market is not open
  - `ERR-INVALID-AMOUNT (u101)`: Amount is zero
  - `ERR-INVALID-PRICE (u107)`: Price is zero
  - `ERR-INSUFFICIENT-BALANCE (u102)`: Seller lacks sufficient tokens
- Side effects: Locks seller's tokens in escrow

**buy-listing**
```clarity
(define-public (buy-listing (listing-id uint)))
```
Purchases all tokens from an active listing.
- Parameters:
  - `listing-id`: Listing to purchase
- Returns: `(ok true)` on success
- Errors:
  - `ERR-LISTING-NOT-FOUND (u108)`: Listing does not exist or is inactive
  - `ERR-CANNOT-BUY-OWN-LISTING (u109)`: Buyer is the seller
- Side effects: Transfers STX to seller, transfers tokens to buyer

**cancel-listing**
```clarity
(define-public (cancel-listing (listing-id uint)))
```
Cancels an active listing and returns tokens to seller.
- Parameters:
  - `listing-id`: Listing to cancel
- Returns: `(ok true)` on success
- Errors:
  - `ERR-LISTING-NOT-FOUND (u108)`: Listing does not exist or is inactive
  - `ERR-NOT-AUTHORIZED (u100)`: Caller is not the seller
- Side effects: Returns escrowed tokens to seller

#### Conservation Project Functions

**create-conservation-project**
```clarity
(define-public (create-conservation-project
  (description (string-ascii 256))
  (target-water-saved-liters uint)
  (scarcity-impact-reduction uint)
  (funding-required uint)))
```
Creates a new water conservation project seeking funding.
- Parameters:
  - `description`: Project description
  - `target-water-saved-liters`: Water savings goal
  - `scarcity-impact-reduction`: Expected scarcity index reduction
  - `funding-required`: Total funding needed in microSTX
- Returns: `(ok uint)` - New project ID
- Errors:
  - `ERR-INVALID-PARAMETERS (u110)`: Invalid target amount
  - `ERR-INVALID-SCARCITY-INDEX (u105)`: Impact reduction exceeds maximum

**fund-conservation-project**
```clarity
(define-public (fund-conservation-project (project-id uint) (amount uint)))
```
Contributes STX funding to a conservation project.
- Parameters:
  - `project-id`: Project to fund
  - `amount`: Funding amount in microSTX
- Returns: `(ok true)` on success
- Errors:
  - `ERR-ASSET-NOT-FOUND (u103)`: Project does not exist
  - `ERR-INVALID-PARAMETERS (u110)`: Project is inactive
  - `ERR-INVALID-AMOUNT (u101)`: Amount is zero
- Side effects: Transfers STX to project initiator

**update-conservation-progress**
```clarity
(define-public (update-conservation-progress (project-id uint) (water-saved-liters uint)))
```
Updates the water savings progress for a project (initiator only).
- Parameters:
  - `project-id`: Project to update
  - `water-saved-liters`: Current total water saved
- Returns: `(ok true)` on success
- Errors:
  - `ERR-ASSET-NOT-FOUND (u103)`: Project does not exist
  - `ERR-NOT-AUTHORIZED (u100)`: Caller is not project initiator
  - `ERR-INVALID-PARAMETERS (u110)`: Project is inactive

#### Governance Functions (Owner Only)

**update-global-scarcity-index**
```clarity
(define-public (update-global-scarcity-index (new-index uint)))
```
Updates the global water scarcity index.
- Parameters:
  - `new-index`: New index value (0-1000)
- Returns: `(ok true)` on success
- Errors:
  - `ERR-NOT-AUTHORIZED (u100)`: Caller is not contract owner
  - `ERR-INVALID-SCARCITY-INDEX (u105)`: Index exceeds maximum

**update-regional-scarcity**
```clarity
(define-public (update-regional-scarcity (location (string-ascii 100)) (index uint)))
```
Sets or updates a regional scarcity index.
- Parameters:
  - `location`: Region identifier
  - `index`: Scarcity index value (0-1000)
- Returns: `(ok true)` on success
- Errors:
  - `ERR-NOT-AUTHORIZED (u100)`: Caller is not contract owner
  - `ERR-INVALID-SCARCITY-INDEX (u105)`: Index exceeds maximum

**set-market-status**
```clarity
(define-public (set-market-status (open bool)))
```
Opens or closes the water rights marketplace.
- Parameters:
  - `open`: true to open market, false to close
- Returns: `(ok true)` on success
- Errors:
  - `ERR-NOT-AUTHORIZED (u100)`: Caller is not contract owner

**set-operator**
```clarity
(define-public (set-operator (operator principal) (authorized bool)))
```
Authorizes or revokes an operator for the caller's assets.
- Parameters:
  - `operator`: Principal to authorize/revoke
  - `authorized`: true to authorize, false to revoke
- Returns: `(ok true)` on success

## Deployment Guide

### Deploying to Devnet

1. Start Clarinet in devnet mode:
```bash
clarinet integrate
```

2. The contract will be automatically deployed to the local devnet.

3. Interact with the contract using the Clarinet console:
```bash
clarinet console
```

### Deploying to Testnet

1. Configure your Testnet settings in `settings/Testnet.toml`:
```toml
[network]
name = "testnet"
```

2. Ensure you have testnet STX in your deployment wallet.

3. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

4. Verify deployment on the Stacks testnet explorer.

### Deploying to Mainnet

1. Review and audit all contract code thoroughly.

2. Configure mainnet settings in `settings/Mainnet.toml`.

3. Ensure your deployment wallet has sufficient STX for deployment fees.

4. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

5. Verify the contract deployment on the Stacks mainnet explorer.

6. Document the deployed contract address for user reference.

### Post-Deployment Configuration

After deployment, the contract owner should:

1. Set initial regional scarcity indices for key regions:
```clarity
(contract-call? .AquaAsset update-regional-scarcity "Region-Name" u600)
```

2. Verify market status is appropriate for launch:
```clarity
(contract-call? .AquaAsset is-market-open)
```

3. Optionally adjust the global scarcity index based on current data:
```clarity
(contract-call? .AquaAsset update-global-scarcity-index u550)
```

## Security Notes

### Access Control
- **Contract Owner Privileges**: The contract owner (deployer) has exclusive access to critical governance functions including scarcity index updates, market status control, and token minting. Ensure the deployment wallet private key is secured using hardware wallets or multi-signature schemes.

- **Operator System**: Asset owners can delegate management to operators. Only authorize trusted parties as operators since they can update asset operational status.

### Token Security
- **Escrow Mechanism**: When creating marketplace listings, tokens are immediately locked in the contract to prevent double-spending. Tokens are only released when a listing is purchased or canceled.

- **Transfer Restrictions**: Only the token sender (tx-sender) can initiate transfers, preventing unauthorized token movements.

- **Balance Checks**: All operations verify sufficient balance before executing transfers, preventing negative balances.

### Marketplace Security
- **Self-Trading Prevention**: The contract prevents users from purchasing their own listings, avoiding artificial volume inflation.

- **Price Validation**: All listings require non-zero prices and amounts, preventing zero-value transactions.

- **Active Status Tracking**: Listings can only be purchased once; subsequent attempts will fail.

### Economic Considerations
- **Water Rights Calculation**: Generated water rights are deterministically calculated as `(capacity * efficiency) / 100`. Verify these calculations match real-world desalination capacity.

- **No Fee Mechanism**: The current implementation does not charge platform fees. Consider adding a small transaction fee for marketplace sustainability in production deployments.

- **Funding Transparency**: All conservation project funding is publicly visible on-chain, ensuring accountability.

### Best Practices
1. **Audit Before Mainnet**: Conduct comprehensive security audits before mainnet deployment, especially for functions handling STX transfers.

2. **Test Thoroughly**: Test all edge cases including:
   - Zero-amount transactions
   - Listing cancellations and re-listings
   - Concurrent marketplace operations
   - Scarcity index boundary values (0 and 1000)

3. **Monitor Scarcity Data**: Regularly update scarcity indices based on verified real-world data sources to maintain platform credibility.

4. **Gradual Rollout**: Consider initially limiting marketplace activity or requiring operator approvals for large transactions.

5. **Key Management**: Use hardware wallets or multi-signature wallets for the contract owner account to prevent unauthorized governance actions.

6. **Documentation**: Maintain clear documentation of all registered desalination assets and conservation projects off-chain for verification purposes.

### Known Limitations
- **No Refund Mechanism**: Conservation project funding is immediately transferred to initiators. Consider implementing milestone-based funding for large projects.

- **Static Asset Records**: Desalination asset capacity and efficiency cannot be updated after registration. Plan for asset retirement and re-registration workflows.

- **No Slashing**: There are no penalties for false reporting of conservation progress. Implement external verification mechanisms.

- **Global State**: The contract uses global counters for IDs which cannot be reset. Plan for long-term ID space management.

### Incident Response
In case of discovered vulnerabilities:
1. Use `set-market-status` to immediately pause marketplace trading
2. Communicate transparently with all stakeholders
3. Coordinate with the Stacks community for contract upgrades if needed
4. Document all incidents and resolutions for future reference

## License

This project's license should be specified by the project maintainers. Please refer to the LICENSE file in the repository for details.

## Contributing

Contributions to improve AquaAsset are welcome. Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with a clear description of changes

## Support and Contact

For questions, issues, or collaboration opportunities related to AquaAsset, please open an issue in the project repository or contact the development team.

## Acknowledgments

AquaAsset is built on the Stacks blockchain, leveraging Bitcoin's security for water resource management. Special thanks to the Clarity smart contract language developers and the Stacks community for their tools and support.
