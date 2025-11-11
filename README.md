# Blockchain-Based Student Project Submission System

A decentralized system that allows students to submit academic projects securely, proving authorship, timestamping submissions, and preventing plagiarism or data loss.

## Overview

This system leverages blockchain technology to create an immutable record of student project submissions. By storing cryptographic hashes of project files and metadata on-chain, students can prove authorship and timestamp their work, while institutions can verify originality and prevent plagiarism.

## Features

### Project Registry
- **Secure Submission**: Students can submit project metadata and cryptographic hashes
- **Timestamping**: All submissions are timestamped on the blockchain for proof of originality
- **Immutable Records**: Once submitted, project records cannot be altered or deleted
- **Metadata Storage**: Store project titles, descriptions, student IDs, and file hashes

### Authorship Verification
- **Ownership Proof**: Verify project ownership through blockchain transactions
- **Duplicate Detection**: Check if project content has been submitted before
- **Plagiarism Prevention**: Compare submission hashes to detect copied work
- **Historical Tracking**: View complete submission history for any project

## Smart Contracts

### 1. Project Registry Contract
Manages the storage of project submissions and their metadata.

**Key Functions**:
- Submit new projects with metadata and file hashes
- Retrieve project information by ID or student
- Update project status (submitted, graded, archived)
- Search projects by various criteria

### 2. Authorship Verification Contract
Handles ownership verification and duplicate detection.

**Key Functions**:
- Verify project ownership by wallet address
- Check for duplicate submissions by hash comparison
- Generate proof of authorship certificates
- Flag potential plagiarism cases

## Technical Architecture

### Data Structure
```
Project Submission:
- Project ID (unique identifier)
- Student Wallet Address
- Project Title
- Description
- File Hash (SHA-256)
- Submission Timestamp
- Status (pending, approved, rejected)
- Grade (optional)
```

### Security Features
- Cryptographic hashing ensures file integrity
- Blockchain immutability prevents tampering
- Student wallet signatures prove authorship
- Distributed ledger prevents single point of failure

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- Node.js (v14 or higher)
- Git

### Installation

1. Clone the repository:
```bash
git clone https://github.com/chineduajoko-maker/blockchain-based-student-project-submission-system.git
cd blockchain-based-student-project-submission-system
```

2. Install dependencies:
```bash
npm install
```

3. Check contract syntax:
```bash
clarinet check
```

4. Run tests:
```bash
clarinet test
```

### Usage

#### For Students

1. **Submit a Project**:
   - Generate SHA-256 hash of your project files
   - Call `submit-project` with title, description, and file hash
   - Receive confirmation with unique project ID

2. **Verify Ownership**:
   - Use your project ID to retrieve submission details
   - Share verification link to prove authorship

#### For Instructors

1. **Review Submissions**:
   - Query projects by student address or date range
   - Verify file integrity by comparing hashes
   - Update project status and grades

2. **Check for Plagiarism**:
   - Compare file hashes across all submissions
   - Identify duplicate or similar content
   - View submission timelines for dispute resolution

## Development

### Project Structure
```
blockchain-based-student-project-submission-system/
├── contracts/
│   ├── project-registry.clar
│   └── authorship-verification-contract.clar
├── tests/
│   ├── project-registry.test.ts
│   └── authorship-verification-contract.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

### Testing

Run the test suite:
```bash
npm test
```

Run specific contract tests:
```bash
clarinet test tests/project-registry.test.ts
```

### Deployment

1. Configure deployment settings in `settings/` directory
2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

3. Deploy to mainnet (production):
```bash
clarinet deploy --mainnet
```

## Use Cases

### Academic Institutions
- Prevent academic dishonesty
- Streamline project submission workflows
- Create verifiable academic records
- Enable transparent grading processes

### Students
- Prove authorship and originality
- Protect intellectual property
- Build verifiable portfolio of work
- Timestamp creative ideas and research

### Researchers
- Establish priority of discoveries
- Collaborate with proof of contribution
- Share work with tamper-proof attribution
- Create audit trail for research integrity

## Benefits

### Transparency
All submissions are recorded on a public blockchain, creating complete transparency while maintaining student privacy through pseudonymous addresses.

### Security
Cryptographic hashing and blockchain immutability ensure that submissions cannot be altered after the fact, protecting both students and institutions.

### Efficiency
Automated verification reduces manual plagiarism checking and streamlines the submission review process.

### Trust
Blockchain-based records eliminate disputes about submission times and authorship, creating a trusted system for all parties.

## Roadmap

- [x] Core smart contract development
- [x] Basic submission and verification functionality
- [ ] Web interface for students and instructors
- [ ] Integration with popular LMS platforms
- [ ] Advanced plagiarism detection algorithms
- [ ] Multi-file project support
- [ ] Peer review functionality
- [ ] Token-based incentive system

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For questions or support:
- Open an issue on GitHub
- Contact the development team
- Check the documentation wiki

## Acknowledgments

Built with [Clarinet](https://github.com/hirosystems/clarinet) and the Stacks blockchain ecosystem.

---

**Note**: This is an educational project demonstrating blockchain applications in academic settings. Always consult with your institution's policies before implementing such systems.
