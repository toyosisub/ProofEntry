# ProofEntry Smart Contract

A comprehensive Clarity smart contract for the Stacks blockchain that enables users to create, manage, and verify proof entries with cryptographic hashes and metadata.

## Overview

ProofEntry is a decentralized proof-of-existence system built on the Stacks blockchain. It allows users to create immutable records of data existence by storing cryptographic hashes along with metadata, providing a transparent and verifiable way to prove that certain information existed at a specific point in time.

### Use Cases

- **Document Timestamping**: Prove when a document was created
- **Intellectual Property Protection**: Establish creation dates for creative works
- **Supply Chain Verification**: Track product authenticity and origin
- **Academic Research**: Timestamp research findings and publications
- **Legal Evidence**: Create immutable records for legal proceedings

## Features

- ✅ **Proof Creation**: Submit cryptographic hashes with metadata
- ✅ **User Verification**: Community-driven verification system
- ✅ **Admin Controls**: Contract owner administrative functions
- ✅ **Duplicate Prevention**: Automatic prevention of duplicate proof hashes
- ✅ **User Tracking**: Track all entries per user (up to 100 entries)
- ✅ **Metadata Updates**: Allow creators to update entry metadata
- ✅ **Contract Pause**: Emergency pause/unpause functionality
- ✅ **Timestamp Recording**: Automatic block height timestamping

## Contract Architecture

### Data Structures

#### Entries Map
```clarity
(define-map entries
    { entry-id: uint }
    {
        creator: principal,
        proof-hash: (buff 32),
        metadata: (string-utf8 256),
        timestamp: uint,
        verified: bool,
        verifier: (optional principal)
    }
)
```

#### User Entries Map
```clarity
(define-map user-entries
    { user: principal }
    { entry-count: uint, entry-ids: (list 100 uint) }
)
```

#### Proof Hashes Map
```clarity
(define-map proof-hashes
    { hash: (buff 32) }
    { entry-id: uint, exists: bool }
)
```

### State Variables

- `contract-paused`: Boolean flag for emergency contract pause
- `entry-counter`: Global counter for entry IDs
- `CONTRACT-OWNER`: Immutable contract owner principal

## Installation & Deployment

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) CLI tool
- [Stacks CLI](https://github.com/blockstack/stacks-blockchain/tree/master/src/chainstate/stacks/cli)
- Node.js (v14 or higher)

### Local Development

1. **Clone the repository:**
```bash
git clone <repository-url>
cd proof-entry-contract
```

2. **Initialize Clarinet project:**
```bash
clarinet new proof-entry
cd proof-entry
```

3. **Add the contract:**
```bash
# Copy the contract file to contracts/proof-entry.clar
```

4. **Configure Clarinet.toml:**
```toml
[contracts.proof-entry]
path = "contracts/proof-entry.clar"
```

5. **Run tests:**
```bash
clarinet test
```

### Testnet Deployment

```bash
# Deploy to testnet
clarinet deploy --testnet
```

### Mainnet Deployment

```bash
# Deploy to mainnet (ensure thorough testing first)
clarinet deploy --mainnet
```

## Usage

### Creating a Proof Entry

```clarity
;; Create a new proof entry
(contract-call? .proof-entry create-proof-entry 
    0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
    u"My important document proof")
```

### Verifying an Entry

```clarity
;; Verify an existing entry
(contract-call? .proof-entry verify-entry u1)
```

### Retrieving Entry Information

```clarity
;; Get entry details
(contract-call? .proof-entry get-entry u1)

;; Check if proof hash exists
(contract-call? .proof-entry proof-exists 
    0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef)
```

### Updating Metadata

```clarity
;; Update entry metadata (only by creator)
(contract-call? .proof-entry update-entry-metadata u1 u"Updated metadata")
```

## API Reference

### Public Functions

#### `create-proof-entry`
Creates a new proof entry with the provided hash and metadata.

**Parameters:**
- `proof-hash` (buff 32): Cryptographic hash of the data
- `metadata` (string-utf8 256): Descriptive metadata

**Returns:** `(response uint uint)` - Entry ID on success

**Errors:**
- `ERR-CONTRACT-PAUSED`: Contract is currently paused
- `ERR-INVALID-DATA`: Invalid input data
- `ERR-ENTRY-ALREADY-EXISTS`: Proof hash already exists

#### `verify-entry`
Verifies an existing entry, marking it as verified by the caller.

**Parameters:**
- `entry-id` (uint): ID of the entry to verify

**Returns:** `(response bool uint)`

#### `update-entry-metadata`
Updates the metadata of an existing entry (only by creator).

**Parameters:**
- `entry-id` (uint): ID of the entry to update
- `new-metadata` (string-utf8 256): New metadata

**Returns:** `(response bool uint)`

### Read-Only Functions

#### `get-entry`
Retrieves entry details by ID.

**Parameters:**
- `entry-id` (uint): Entry ID

**Returns:** Entry object or none

#### `get-user-entries`
Gets all entries for a specific user.

**Parameters:**
- `user` (principal): User address

**Returns:** User entries object with count and ID list

#### `proof-exists`
Checks if a proof hash already exists.

**Parameters:**
- `proof-hash` (buff 32): Hash to check

**Returns:** `bool`

#### `get-entry-by-hash`
Retrieves entry by proof hash.

**Parameters:**
- `proof-hash` (buff 32): Proof hash

**Returns:** Entry object or none

#### `get-total-entries`
Gets the total number of entries created.

**Returns:** `uint`

#### `is-contract-paused`
Checks if the contract is currently paused.

**Returns:** `bool`

### Admin Functions

#### `pause-contract`
Pauses the contract (owner only).

**Returns:** `(response bool uint)`

#### `unpause-contract`
Unpauses the contract (owner only).

**Returns:** `(response bool uint)`

#### `admin-verify-entry`
Admin verification of an entry (owner only).

**Parameters:**
- `entry-id` (uint): Entry ID to verify

**Returns:** `(response bool uint)`

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 100 | `ERR-NOT-AUTHORIZED` | Caller not authorized for this action |
| 101 | `ERR-ENTRY-NOT-FOUND` | Entry with specified ID not found |
| 102 | `ERR-ENTRY-ALREADY-EXISTS` | Entry with this hash already exists |
| 103 | `ERR-INVALID-DATA` | Invalid input data provided |
| 104 | `ERR-CONTRACT-PAUSED` | Contract is currently paused |

## Security Considerations

### Access Control
- Only entry creators can update their entry metadata
- Only contract owner can pause/unpause contract
- Only contract owner can perform admin verifications

### Data Validation
- Proof hashes must be non-empty 32-byte buffers
- Metadata limited to 256 UTF-8 characters
- Duplicate proof hashes are prevented

### Rate Limiting
- Users limited to 100 entries each to prevent spam
- Entry counter prevents ID collision

### Emergency Controls
- Contract pause functionality for emergency situations
- Owner-controlled admin verification system

## Testing

### Unit Tests

Create test files in the `tests/` directory:

```clarity
;; tests/proof-entry_test.ts

import { Clarinet, Tx, Chain, Account, types } from 'https://deno.land/x/clarinet@v1.0.0/index.ts';
import { assertEquals } from 'https://deno.land/std@0.90.0/testing/asserts.ts';

Clarinet.test({
    name: "Can create proof entry",
    async fn(chain: Chain, accounts: Map<string, Account>) {
        const deployer = accounts.get('deployer')!;
        const proofHash = '0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef';
        
        let block = chain.mineBlock([
            Tx.contractCall('proof-entry', 'create-proof-entry', [
                types.buff(proofHash),
                types.utf8("Test metadata")
            ], deployer.address)
        ]);
        
        assertEquals(block.receipts.length, 1);
        assertEquals(block.receipts[0].result.expectOk(), types.uint(1));
    },
});
```

### Integration Tests

Test contract interactions and edge cases:

```bash
# Run all tests
clarinet test

# Run specific test file
clarinet test tests/proof-entry_test.ts
```

### Test Coverage

Ensure comprehensive testing of:
- ✅ Entry creation and validation
- ✅ Verification workflows
- ✅ Error handling and edge cases
- ✅ Admin functions
- ✅ Access control mechanisms
- ✅ Data integrity checks

## Best Practices

### For Developers
1. **Hash Generation**: Use SHA-256 or similar cryptographic hash functions
2. **Metadata**: Keep metadata concise but descriptive
3. **Error Handling**: Always check for errors in contract calls
4. **Gas Optimization**: Batch operations when possible

### For Users
1. **Backup Hashes**: Keep backup copies of original data and hashes
2. **Verification**: Verify entries through multiple sources when possible
3. **Metadata Privacy**: Avoid including sensitive information in metadata

## Gas Costs

Estimated STX costs for operations:

| Operation | Estimated Cost |
|-----------|----------------|
| Create Entry | ~0.002 STX |
| Verify Entry | ~0.001 STX |
| Update Metadata | ~0.001 STX |
| Read Operations | Free |

*Costs may vary based on network conditions*

## Roadmap

### Version 1.1
- [ ] Bulk entry creation
- [ ] Entry categories/tags
- [ ] Enhanced search functionality

### Version 1.2
- [ ] Entry expiration dates
- [ ] Batch verification
- [ ] Integration with external verification services

### Version 2.0
- [ ] NFT integration for premium entries
- [ ] Decentralized verification network
- [ ] Cross-chain proof verification

## Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/new-feature`
3. Write tests for your changes
4. Ensure all tests pass: `clarinet test`
5. Submit a pull request

### Development Guidelines
- Follow Clarity coding standards
- Write comprehensive tests
- Update documentation
- Add error handling for edge cases