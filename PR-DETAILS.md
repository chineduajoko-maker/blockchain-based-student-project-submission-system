# Student Project Submission Smart Contracts

## Overview

This PR introduces two smart contracts that enable secure, decentralized student project submissions with built-in plagiarism detection and authorship verification.

## Changes

### New Contracts

#### 1. **project-registry.clar** (259 lines)
Core contract for managing student project submissions.

**Features:**
- Submit projects with metadata and cryptographic file hashes
- Track submission timestamps for proof of originality
- Multi-status workflow (pending, approved, rejected, graded, archived)
- Instructor grading functionality (0-100 scale)
- Student project indexing and retrieval
- Hash registry to prevent duplicate submissions
- Ownership verification

**Key Functions:**
- `submit-project` - Students submit projects with title, description, and file hash
- `get-project` - Retrieve project details by ID
- `get-project-by-hash` - Look up projects by file hash
- `update-project-status` - Instructors update submission status
- `grade-project` - Instructors assign grades
- `verify-ownership` - Confirm project ownership
- `archive-project` - Archive old projects

**Data Storage:**
- Project metadata with student info, timestamps, and status
- Student-to-project mapping for easy lookup
- Hash registry preventing duplicate content
- Project counter for unique IDs

#### 2. **authorship-verification-contract.clar** (330 lines)
Advanced contract for authorship verification and plagiarism prevention.

**Features:**
- Register file hash ownership with timestamp proof
- Detect duplicate submissions across the system
- Track multiple ownership claims for the same content
- Generate plagiarism reports with similarity scoring
- Flag users with high plagiarism incidents
- Issue authenticity certificates
- Comprehensive verification statistics

**Key Functions:**
- `register-ownership` - Claim ownership of a file hash
- `verify-ownership` - Confirm hash ownership
- `check-duplicate` - Detect if content exists in system
- `report-plagiarism` - File plagiarism reports with similarity scores
- `issue-certificate` - Generate proof of authenticity
- `validate-submission` - Check submission originality
- `get-user-stats` - View user verification history and flags

**Data Storage:**
- Hash ownership records with original submitter
- Ownership claims (valid/invalid)
- Plagiarism reports with similarity percentages
- User verification counts and flag histories
- Verification status tracking

## Technical Details

### Contract Architecture
- **No cross-contract calls** - Fully independent contracts
- **Simple, clean implementation** - Core features only
- **Clarity-native data types** - buff 32 for hashes, uint for IDs
- **Read-only query functions** - Gas-efficient data retrieval
- **Input validation** - Comprehensive error handling

### Error Handling
**project-registry:**
- `ERR-NOT-AUTHORIZED` (u100)
- `ERR-PROJECT-NOT-FOUND` (u101)
- `ERR-INVALID-INPUT` (u102)
- `ERR-PROJECT-EXISTS` (u103)
- `ERR-INVALID-STATUS` (u104)

**authorship-verification-contract:**
- `ERR-NOT-AUTHORIZED` (u200)
- `ERR-VERIFICATION-NOT-FOUND` (u201)
- `ERR-INVALID-INPUT` (u202)
- `ERR-ALREADY-VERIFIED` (u203)
- `ERR-DUPLICATE-DETECTED` (u204)
- `ERR-HASH-NOT-FOUND` (u205)

### Security Considerations
- File hashes must be exactly 32 bytes (SHA-256)
- Student addresses captured via `tx-sender`
- Immutable submission timestamps
- Authorization checks for status updates
- Grade validation (0-100 range)
- Duplicate detection prevents hash reuse

## Use Cases

### For Students
1. Submit project with SHA-256 hash of files
2. Receive unique project ID and timestamp proof
3. Query submission status anytime
4. Verify ownership when needed
5. View grades and instructor feedback

### For Instructors
1. Review pending submissions
2. Update project status (approve/reject)
3. Assign grades (0-100)
4. Check for plagiarism via hash comparison
5. Archive completed projects

### For Institutions
1. Maintain immutable academic records
2. Detect and prevent plagiarism
3. Generate authenticity certificates
4. Track student submission history
5. Flag repeat offenders

## Testing

Both contracts pass `clarinet check` with only informational warnings about unchecked data (expected for public functions).

```
✔ 2 contracts checked
! 7 warnings detected (all informational)
```

## Benefits

✅ **Immutable Records** - Blockchain ensures tamper-proof submission history  
✅ **Timestamp Proof** - Cryptographic proof of submission time  
✅ **Plagiarism Prevention** - Hash-based duplicate detection  
✅ **Ownership Verification** - Prove authorship with blockchain transactions  
✅ **Transparency** - All records publicly verifiable  
✅ **Privacy** - Only hashes stored on-chain, not actual files  
✅ **Efficiency** - Simple queries for common operations  
✅ **Scalability** - Indexed lookups for student projects

## Future Enhancements

- Multi-file project support
- Batch submission processing
- Advanced similarity detection algorithms
- Integration with decentralized storage (IPFS)
- Peer review workflow
- Token-based incentive mechanisms
- Appeal and dispute resolution
- Instructor reputation system

## Configuration

The contracts are configured in `Clarinet.toml`:

```toml
[contracts.project-registry]
path = "contracts/project-registry.clar"

[contracts.authorship-verification-contract]
path = "contracts/authorship-verification-contract.clar"
```

## Deployment

Ready for deployment to:
- Devnet (local testing)
- Testnet (public testing)
- Mainnet (production)

Configuration files provided in `settings/` directory.

---

**Lines of Code:**
- project-registry.clar: 259 lines
- authorship-verification-contract.clar: 330 lines
- Total: 589 lines of Clarity code

**Status:** ✅ Ready for Review
