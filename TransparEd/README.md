# TransparEd - Educational Transparency Platform

## Overview

TransparEd is a decentralized educational credential management system built on the Stacks blockchain using Clarity smart contracts. The platform provides a transparent, immutable, and verifiable way to issue, store, and verify educational credentials such as degrees, diplomas, and certificates.

## Features

### 🎓 Institution Management
- Register educational institutions on the blockchain
- Verification system for authentic institutions
- Public transparency of institution credentials

### 👨‍🎓 Student Registration
- Secure student enrollment by verified institutions
- Unique student identification system
- Permanent enrollment records

### 📜 Credential Issuance
- Issue verifiable educational credentials
- Support for multiple credential types (degrees, diplomas, certificates)
- IPFS integration for document storage
- Immutable credential records

### 🔍 Verification & Transparency
- Public verification of all credentials
- Query credentials by student or institution
- Complete audit trail with blockchain timestamps
- No central authority required for verification

## Architecture

### Data Structures

#### Institutions
```clarity
{
  name: string-ascii 100,
  registration-number: string-ascii 50,
  verified: bool,
  registered-at: uint
}
```

#### Students
```clarity
{
  full-name: string-ascii 100,
  student-id: string-ascii 50,
  institution: principal,
  enrolled-at: uint
}
```

#### Credentials
```clarity
{
  student: principal,
  institution: principal,
  credential-type: string-ascii 50,
  degree-name: string-ascii 100,
  major: string-ascii 100,
  issue-date: uint,
  completion-date: uint,
  grade: string-ascii 10,
  verified: bool,
  ipfs-hash: string-ascii 100
}
```

## Installation

### Prerequisites

- Node.js (v16 or higher)
- Clarinet (Clarity development tool)
- Stacks Wallet (for deployment and interaction)

### Setup

1. Clone the repository:
```bash
git clone https://github.com/yourusername/transpar-ed.git
cd transpar-ed
```

2. Initialize Clarinet project:
```bash
clarinet new transpar-ed
cd transpar-ed
```

3. Create the contract file:
```bash
# Place the TransparEd contract in contracts/transpar-ed.clar
```

4. Install dependencies:
```bash
npm install
```

## Contract Deployment

### Local Testing with Clarinet

1. Check the contract syntax:
```bash
clarinet check
```

2. Run the Clarinet console:
```bash
clarinet console
```

3. Deploy to local testnet:
```bash
clarinet integrate
```

### Testnet Deployment

1. Configure your testnet credentials in `Clarinet.toml`

2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Ensure thorough testing is completed
2. Configure mainnet settings
3. Deploy using:
```bash
clarinet deploy --mainnet
```

## Usage Guide

### For Contract Owner

#### Verify an Institution

```clarity
(contract-call? .transpar-ed verify-institution 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### For Educational Institutions

#### 1. Register Your Institution

```clarity
(contract-call? .transpar-ed register-institution 
  "Harvard University" 
  "REG-2024-001"
)
```

#### 2. Register a Student

```clarity
(contract-call? .transpar-ed register-student 
  'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG
  "John Doe"
  "STU-2024-12345"
)
```

#### 3. Issue a Credential

```clarity
(contract-call? .transpar-ed issue-credential
  'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG
  "Bachelor Degree"
  "Bachelor of Science"
  "Computer Science"
  u144000  ;; completion block height
  "A"
  "QmXoypizjW3WknFiJnKLwHCnL72vedxjQkDDP1mXWo6uco"
)
```

### For Students and Verifiers

#### Query Student Credentials

```clarity
(contract-call? .transpar-ed get-student-credentials 
  'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG
)
```

#### Verify a Specific Credential

```clarity
(contract-call? .transpar-ed get-credential u1)
```

#### Check Institution Verification Status

```clarity
(contract-call? .transpar-ed check-institution-verified 
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
)
```

## Function Reference

### Public Functions

#### `register-institution`
Registers a new educational institution on the platform.

**Parameters:**
- `name` (string-ascii 100): Institution name
- `reg-number` (string-ascii 50): Registration number

**Returns:** `(response bool uint)`

**Example:**
```clarity
(register-institution "MIT" "REG-MIT-2024")
```

---

#### `verify-institution`
Verifies an institution (contract owner only).

**Parameters:**
- `institution` (principal): Institution's principal address

**Returns:** `(response bool uint)`

**Authorization:** Contract owner only

---

#### `register-student`
Registers a student under a verified institution.

**Parameters:**
- `student` (principal): Student's principal address
- `full-name` (string-ascii 100): Student's full name
- `student-id` (string-ascii 50): Unique student ID

**Returns:** `(response bool uint)`

**Authorization:** Verified institutions only

---

#### `issue-credential`
Issues an educational credential to a student.

**Parameters:**
- `student` (principal): Student's principal address
- `credential-type` (string-ascii 50): Type of credential
- `degree-name` (string-ascii 100): Name of the degree
- `major` (string-ascii 100): Field of study
- `completion-date` (uint): Block height of completion
- `grade` (string-ascii 10): Final grade
- `ipfs-hash` (string-ascii 100): IPFS hash of the document

**Returns:** `(response uint uint)` - Credential ID on success

**Authorization:** Verified institutions only

---

### Read-Only Functions

#### `get-institution`
Retrieves institution details.

**Parameters:**
- `institution` (principal): Institution address

**Returns:** `(response (optional {...}) uint)`

---

#### `get-student`
Retrieves student details.

**Parameters:**
- `student` (principal): Student address

**Returns:** `(response (optional {...}) uint)`

---

#### `get-credential`
Retrieves credential details by ID.

**Parameters:**
- `credential-id` (uint): Credential ID

**Returns:** `(response (optional {...}) uint)`

---

#### `get-student-credentials`
Retrieves all credential IDs for a student.

**Parameters:**
- `student` (principal): Student address

**Returns:** `(response (optional (list 100 uint)) uint)`

---

#### `get-institution-credentials`
Retrieves all credential IDs issued by an institution.

**Parameters:**
- `institution` (principal): Institution address

**Returns:** `(response (optional (list 1000 uint)) uint)`

---

#### `get-institution-count`
Returns total number of registered institutions.

**Returns:** `(response uint uint)`

---

#### `get-credential-count`
Returns total number of issued credentials.

**Returns:** `(response uint uint)`

---

#### `get-student-count`
Returns total number of registered students.

**Returns:** `(response uint uint)`

---

#### `check-institution-verified`
Checks if an institution is verified.

**Parameters:**
- `institution` (principal): Institution address

**Returns:** `(response bool uint)`

---

#### `get-contract-owner`
Returns the contract owner's principal.

**Returns:** `(response principal uint)`

---

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `err-owner-only` | Action restricted to contract owner |
| u101 | `err-not-authorized` | Unauthorized access attempt |
| u102 | `err-institution-exists` | Institution already registered |
| u103 | `err-institution-not-found` | Institution does not exist |
| u104 | `err-student-not-found` | Student does not exist |
| u105 | `err-credential-exists` | Credential already exists |
| u106 | `err-credential-not-found` | Credential does not exist |
| u107 | `err-invalid-status` | Invalid status value |
| u108 | `err-already-verified` | Already verified |
| u109 | `err-not-institution` | Caller is not a verified institution |

## Security Considerations

### Access Control
- Only the contract owner can verify institutions
- Only verified institutions can register students and issue credentials
- All verification checks are performed before state changes

### Data Integrity
- All data is immutable once written to the blockchain
- Credentials cannot be deleted or modified after issuance
- Block heights provide tamper-proof timestamps

### Privacy Considerations
- All data on Stacks blockchain is public
- Consider storing sensitive information off-chain (IPFS)
- Use IPFS hashes for document references

### Best Practices
- Always verify institution status before trusting credentials
- Implement additional off-chain verification for high-stakes credentials
- Regular audits of institution verification status
- Monitor for fraudulent registration attempts

## Testing

### Unit Tests

Create test file `tests/transpar-ed_test.ts`:

```typescript
import { Clarinet, Tx, Chain, Account, types } from 'https://deno.land/x/clarinet@v1.0.0/index.ts';
import { assertEquals } from 'https://deno.land/std@0.90.0/testing/asserts.ts';

Clarinet.test({
    name: "Test institution registration",
    async fn(chain: Chain, accounts: Map<string, Account>) {
        const deployer = accounts.get('deployer')!;
        const institution = accounts.get('wallet_1')!;
        
        let block = chain.mineBlock([
            Tx.contractCall('transpar-ed', 'register-institution', 
                [types.ascii("Harvard University"), types.ascii("REG-001")], 
                institution.address
            )
        ]);
        
        block.receipts[0].result.expectOk().expectBool(true);
    }
});
```

Run tests:
```bash
clarinet test
```

### Integration Tests

Test complete workflows:
1. Institution registration and verification
2. Student enrollment
3. Credential issuance
4. Credential verification

## Use Cases

### 1. University Degree Verification
Universities can issue blockchain-verified degrees that employers can instantly verify without contacting the institution.

### 2. Professional Certifications
Professional bodies can issue tamper-proof certifications that remain verifiable throughout a professional's career.

### 3. Continuous Education Credits
Track and verify continuous education credits across multiple institutions and courses.

### 4. International Credential Recognition
Enable cross-border verification of educational credentials without complex bureaucratic processes.

### 5. Academic Transcript Management
Students maintain ownership of their complete academic records with instant verification capabilities.

## Roadmap

- [ ] Multi-signature support for credential issuance
- [ ] Credential revocation mechanism
- [ ] Integration with major identity verification systems
- [ ] Mobile app for credential management
- [ ] API for third-party integrations
- [ ] Support for micro-credentials and badges
- [ ] Analytics dashboard for institutions

## Contributing

We welcome contributions! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

### Development Guidelines
- Follow Clarity best practices
- Include comprehensive tests
- Update documentation
- Maintain code comments

## FAQ

**Q: Can credentials be revoked?**
A: Currently, credentials cannot be revoked. This is by design to ensure immutability. Future versions may include revocation mechanisms.

**Q: What happens if an institution's verification is removed?**
A: Previously issued credentials remain valid, but the institution cannot issue new ones.

**Q: How much does it cost to use TransparEd?**
A: Users pay standard Stacks transaction fees. No additional platform fees are charged.

**Q: Can students issue their own credentials?**
A: No. Only verified institutions can issue credentials to maintain trust and authenticity.

## Support

For support and questions:
- Open an issue on GitHub
- Join our Discord community
- Email: support@transpar-ed.io
- Documentation: https://docs.transpar-ed.io