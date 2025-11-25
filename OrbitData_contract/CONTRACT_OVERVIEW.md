# OrbitData Smart Contract

## Overview
OrbitData is a Clarity smart contract for the Stacks blockchain that implements an IP registry for tokenizing satellite imagery and geospatial data intellectual property.

## Key Features

### 1. **NFT-Based IP Registry**
- Each geospatial data asset is minted as a unique NFT (Non-Fungible Token)
- Tracks ownership and provenance of satellite imagery and geospatial data
- Immutable record of intellectual property rights on the blockchain

### 2. **Asset Registration**
Data providers can register geospatial assets with:
- **Data Type**: satellite-image, lidar, radar, multispectral, etc.
- **Capture Date**: When the data was collected
- **Location Hash**: Cryptographic hash of geographic coordinates/area
- **Resolution**: Data resolution (e.g., 30m, 1m, sub-meter)
- **Metadata URI**: Link to detailed metadata (IPFS or other storage)
- **Price**: Licensing fee in microSTX

### 3. **Licensing System**
- **Grant Licenses**: Asset owners can license their data to users
- **Time-Based**: Licenses expire after a specified number of blocks
- **License Types**: Commercial, research, personal use
- **Automated Payments**: Built-in payment distribution with platform fees
- **Revocable**: Owners can revoke licenses if needed

### 4. **Ownership & Transfer**
- Full NFT transfer capabilities
- Complete ownership history tracking
- Transfer count monitoring for each asset

### 5. **Provider Verification**
- Contract owner can verify trusted data providers
- Quality assurance mechanism for the marketplace

### 6. **Platform Economics**
- Configurable platform fee (default 2.5%)
- Maximum fee cap of 10%
- Automatic fee distribution on license sales

## Main Functions

### Public Functions

#### `register-asset`
Register new geospatial data as an NFT
```clarity
(register-asset data-type capture-date location-hash resolution metadata-uri price)
```

#### `transfer-asset`
Transfer asset ownership to another principal
```clarity
(transfer-asset token-id recipient)
```

#### `grant-license`
License your data to another user for a specified duration
```clarity
(grant-license token-id licensee duration-blocks license-type)
```

#### `revoke-license`
Revoke an active license
```clarity
(revoke-license token-id licensee)
```

#### `update-price`
Update the licensing price for your asset
```clarity
(update-price token-id new-price)
```

### Read-Only Functions

- `get-asset`: Retrieve asset metadata
- `get-asset-owner`: Get current owner of an asset
- `get-license`: Get license details
- `is-license-valid`: Check if a license is currently valid
- `get-ownership-history`: View ownership history
- `get-transfer-count`: Get number of times asset was transferred
- `is-verified-provider`: Check if a provider is verified
- `get-last-token-id`: Get the most recent token ID
- `get-platform-fee`: Get current platform fee percentage
- `get-contract-owner`: Get contract owner address

## Use Cases

1. **Satellite Imagery Marketplace**: Companies can tokenize and sell access to their satellite imagery
2. **Research Data Sharing**: Academic institutions can license geospatial data for research purposes
3. **Commercial Applications**: Businesses can acquire licensed geospatial data for commercial projects
4. **IP Protection**: Secure, blockchain-based proof of ownership for geospatial data
5. **Data Provenance**: Complete tracking of data origin and ownership chain

## Security Features

- Owner-only operations protected by assertions
- Input validation on critical parameters
- Error handling with descriptive error codes
- Platform fee cap to prevent excessive fees
- License validation checks

## Contract Status
✅ **Compilation Status**: Successfully compiled with Clarinet
⚠️ **Warnings**: Standard Clarity analyzer warnings for unchecked inputs (expected behavior)

## Next Steps
1. Write comprehensive unit tests
2. Deploy to testnet for integration testing
3. Conduct security audit before mainnet deployment
4. Build frontend interface for user interactions
