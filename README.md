# OrbitData

A decentralized IP registry smart contract for tokenizing, managing, and licensing satellite imagery and geospatial data intellectual property on the Stacks blockchain.

## Overview

OrbitData provides a blockchain-based solution for registering geospatial data assets as non-fungible tokens (NFTs), enabling creators to maintain ownership rights, transfer assets, and grant time-bound licenses to third parties. The platform is designed for satellite imagery providers, geospatial data companies, and research institutions seeking to monetize and protect their data assets.

## Features

- **NFT-Based Asset Registration**: Register satellite imagery and geospatial data as unique non-fungible tokens with comprehensive metadata
- **Ownership Management**: Full ownership transfer capabilities with complete historical tracking
- **Flexible Licensing System**: Grant time-bound licenses for commercial, research, or personal use
- **Provider Verification**: Quality assurance through verified data provider status
- **Platform Fee System**: Built-in fee collection mechanism (default 2.5%) for sustainable platform operations
- **Transparent History**: Complete ownership and transfer history tracking for each asset
- **Dynamic Pricing**: Asset owners can update licensing prices as market conditions change
- **License Revocation**: Asset owners maintain control with the ability to revoke licenses

## Technical Specifications

- **Blockchain**: Stacks (Layer-1 Bitcoin blockchain)
- **Smart Contract Language**: Clarity (version 3)
- **Token Standard**: Non-fungible token (NFT)
- **Contract Epoch**: Latest
- **Fee Structure**: Basis points (250 = 2.5%, max 1000 = 10%)

### Supported Data Types

- Satellite imagery
- LiDAR data
- Radar data
- Multispectral imagery
- Custom geospatial data types

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- [Node.js](https://nodejs.org/) (v16 or higher)
- [Stacks CLI](https://docs.stacks.co/docs/command-line-interface) (optional, for deployment)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd OrbitData
```

2. Navigate to the contract directory:
```bash
cd OrbitData_contract
```

3. Install dependencies:
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Registering a Geospatial Asset

```clarity
;; Register a satellite image
(contract-call? .OrbitData register-asset
    "satellite-image"           ;; data-type
    u1700000000                 ;; capture-date (Unix timestamp)
    "abc123...def456"           ;; location-hash
    "1m"                        ;; resolution
    "ipfs://Qm..."             ;; metadata-uri
    u5000000                    ;; price in microSTX (5 STX)
)
;; Returns: (ok u1) - the new token ID
```

### Transferring Asset Ownership

```clarity
;; Transfer asset to another principal
(contract-call? .OrbitData transfer-asset
    u1                                      ;; token-id
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; recipient
)
;; Returns: (ok true)
```

### Granting a License

```clarity
;; Grant a 6-month commercial license (approximately 4320 blocks)
(contract-call? .OrbitData grant-license
    u1                                      ;; token-id
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; licensee
    u4320                                   ;; duration in blocks
    "commercial"                            ;; license-type
)
;; Note: Licensee must have sufficient STX for payment
;; Returns: (ok true)
```

### Checking Asset Details

```clarity
;; Get asset information
(contract-call? .OrbitData get-asset u1)

;; Check current owner
(contract-call? .OrbitData get-asset-owner u1)

;; Verify license validity
(contract-call? .OrbitData is-license-valid
    u1
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
)
```

### Updating Asset Price

```clarity
;; Update licensing price for your asset
(contract-call? .OrbitData update-price
    u1          ;; token-id
    u10000000   ;; new price (10 STX)
)
;; Returns: (ok true)
```

## Contract Functions Documentation

### Public Functions

#### register-asset
Registers a new geospatial data asset as an NFT.

**Parameters:**
- `data-type` (string-ascii 50): Type of geospatial data
- `capture-date` (uint): Unix timestamp of data capture
- `location-hash` (string-ascii 64): Hash of geographic coordinates/area
- `resolution` (string-ascii 20): Data resolution (e.g., "30m", "1m")
- `metadata-uri` (string-ascii 256): URI to detailed metadata (IPFS recommended)
- `price` (uint): License price in microSTX

**Returns:** `(ok uint)` - New token ID

**Errors:**
- `u105`: Invalid parameters (empty required fields)

#### transfer-asset
Transfers asset ownership to another principal.

**Parameters:**
- `token-id` (uint): Asset token ID
- `recipient` (principal): New owner address

**Returns:** `(ok true)`

**Errors:**
- `u101`: Caller is not the token owner
- `u103`: Token not found

#### grant-license
Grants a time-bound license to use the geospatial data.

**Parameters:**
- `token-id` (uint): Asset token ID
- `licensee` (principal): License recipient address
- `duration-blocks` (uint): License duration in Stacks blocks
- `license-type` (string-ascii 20): License category (e.g., "commercial", "research")

**Returns:** `(ok true)`

**Errors:**
- `u101`: Caller is not the token owner
- `u103`: Token not found
- `u107`: License already exists for this user

#### revoke-license
Revokes an active license (owner only).

**Parameters:**
- `token-id` (uint): Asset token ID
- `licensee` (principal): Licensee to revoke

**Returns:** `(ok true)`

**Errors:**
- `u101`: Caller is not the token owner
- `u103`: Token not found
- `u108`: License not found

#### update-price
Updates the licensing price for an asset.

**Parameters:**
- `token-id` (uint): Asset token ID
- `new-price` (uint): New price in microSTX

**Returns:** `(ok true)`

**Errors:**
- `u101`: Caller is not the token owner
- `u103`: Token not found

#### verify-provider
Marks a data provider as verified (contract owner only).

**Parameters:**
- `provider` (principal): Provider address to verify

**Returns:** `(ok true)`

**Errors:**
- `u100`: Caller is not the contract owner

#### unverify-provider
Removes verified status from a provider (contract owner only).

**Parameters:**
- `provider` (principal): Provider address to unverify

**Returns:** `(ok true)`

**Errors:**
- `u100`: Caller is not the contract owner

#### update-platform-fee
Updates the platform fee percentage (contract owner only).

**Parameters:**
- `new-fee-percentage` (uint): New fee in basis points (max 1000 = 10%)

**Returns:** `(ok true)`

**Errors:**
- `u100`: Caller is not the contract owner
- `u105`: Invalid parameters (exceeds 10% maximum)

### Read-Only Functions

#### get-asset
Retrieves complete asset metadata.

**Parameters:**
- `token-id` (uint): Asset token ID

**Returns:** `(ok (optional {...}))` - Asset details or none

#### get-asset-owner
Gets the current owner of an asset.

**Parameters:**
- `token-id` (uint): Asset token ID

**Returns:** `(ok (optional principal))` - Owner address or none

#### get-license
Retrieves license details for a specific licensee.

**Parameters:**
- `token-id` (uint): Asset token ID
- `licensee` (principal): Licensee address

**Returns:** `(ok (optional {...}))` - License details or none

#### is-license-valid
Checks if a license is currently active and not expired.

**Parameters:**
- `token-id` (uint): Asset token ID
- `licensee` (principal): Licensee address

**Returns:** `(ok bool)` - true if valid, false otherwise

#### get-ownership-history
Retrieves a specific ownership history entry.

**Parameters:**
- `token-id` (uint): Asset token ID
- `index` (uint): History index (0 = original owner)

**Returns:** `(ok (optional {...}))` - Ownership record or none

#### get-transfer-count
Gets the total number of transfers for an asset.

**Parameters:**
- `token-id` (uint): Asset token ID

**Returns:** `(ok uint)` - Number of transfers

#### is-verified-provider
Checks if a provider has verified status.

**Parameters:**
- `provider` (principal): Provider address

**Returns:** `(ok bool)` - Verification status

#### get-last-token-id
Returns the most recently created token ID.

**Returns:** `(ok uint)` - Last token ID

#### get-platform-fee
Returns the current platform fee percentage.

**Returns:** `(ok uint)` - Fee in basis points

#### get-contract-owner
Returns the contract owner address.

**Returns:** `(ok principal)` - Owner address

## Deployment Guide

### Local Development (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
::deploy .OrbitData
```

3. Test contract functions in the console.

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`:
```toml
[OrbitData]
deployer = "your-testnet-address"
```

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply -p deployments/testnet.plan.yaml
```

### Mainnet Deployment

1. Review and test thoroughly on testnet first.

2. Configure mainnet settings in `settings/Mainnet.toml`:
```toml
[OrbitData]
deployer = "your-mainnet-address"
```

3. Generate deployment plan:
```bash
clarinet deployments generate --mainnet
```

4. Review the generated deployment plan carefully.

5. Deploy to mainnet:
```bash
clarinet deployments apply -p deployments/mainnet.plan.yaml
```

**Important:** Mainnet deployments are immutable. Ensure thorough testing before deployment.

## Security Considerations

### Access Control
- **Owner-Only Functions**: Contract owner can verify providers and adjust platform fees
- **Asset Owner Rights**: Only asset owners can transfer ownership, grant/revoke licenses, and update prices
- **License Validation**: Automatic expiration checks ensure time-bound access

### Payment Security
- **Atomic Transactions**: License payments and grants occur in a single transaction
- **Fee Distribution**: Platform fees automatically transferred to contract owner
- **Payment Validation**: Insufficient balance errors prevent incomplete transactions

### Data Integrity
- **Immutable Registration**: Asset metadata cannot be altered after registration (except price)
- **Complete History**: All ownership transfers tracked with block height timestamps
- **License Tracking**: Active and expired licenses maintained for audit trail

### Best Practices

1. **Metadata Storage**: Store detailed asset metadata on IPFS or similar decentralized storage for persistence
2. **Location Hashing**: Use consistent hashing algorithms for location data to enable discovery
3. **Price Setting**: Consider market rates and competition when setting initial prices
4. **License Duration**: Set appropriate durations based on use case (research vs. commercial)
5. **Provider Verification**: Seek verified status to increase trust with potential licensees
6. **Regular Monitoring**: Check license expiration and renewal opportunities
7. **Backup Keys**: Secure your private keys; asset ownership cannot be recovered if lost

### Known Limitations

- Contract owner is set at deployment and cannot be changed
- Asset metadata (except price) is immutable after registration
- No built-in dispute resolution mechanism
- License renewal requires new grant (cannot extend existing license)
- No automated license expiration enforcement (checked at validation time)

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Operation requires contract owner privileges |
| u101 | err-not-token-owner | Operation requires asset ownership |
| u102 | err-token-exists | Token ID already exists |
| u103 | err-token-not-found | Token ID does not exist |
| u104 | err-unauthorized | Unauthorized operation |
| u105 | err-invalid-parameters | Invalid function parameters |
| u106 | err-transfer-failed | Transfer operation failed |
| u107 | err-already-licensed | License already exists for this user |
| u108 | err-license-not-found | License does not exist |

## License

This project is licensed under the terms specified in the LICENSE file.

## Contributing

Contributions are welcome! Please ensure all changes include:
- Comprehensive tests
- Updated documentation
- Clear commit messages
- Security considerations

## Support

For questions, issues, or feature requests, please open an issue in the repository.

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language, bringing Bitcoin-level security to geospatial data IP management.
