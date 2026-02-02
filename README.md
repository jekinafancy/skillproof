## Overview

SkillProof is a decentralized blockchain-based apprenticeship program that provides proof-of-skill verification through a transparent and immutable training system. The platform enables mentors to create training programs, apprentices to enroll and complete skill-based milestones, and employers to verify genuine skill attestations on-chain.

## Core Features

### 1. Mentor Management
- Register as a verified mentor with specialization areas
- Create structured apprenticeship programs with defined skill milestones
- Set program requirements and duration
- Manage apprentice enrollment and progress

### 2. Apprenticeship Programs
- Define multiple skill milestones within each program
- Set completion criteria for each milestone
- Track program enrollment and completion rates
- Maintain program metadata and requirements

### 3. Apprentice Progress Tracking
- Enroll in available apprenticeship programs
- Submit proof of work for milestone completion
- Receive skill attestations from mentors
- Build verifiable skill portfolio on-chain

### 4. Skill Verification & Attestation
- Mentors verify and attest to completed skills
- Immutable proof-of-skill records stored on blockchain
- Third parties can verify skill authenticity
- Transparent tracking of all skill acquisitions

### 5. Incentive & Reward System
- Earn rewards for milestone completion
- Mentors receive compensation for successful apprentice graduations
- Bonus rewards for outstanding performance
- Platform fees support ecosystem sustainability

## Smart Contract Architecture

The SkillProof contract implements:
- Mentor registration and reputation system
- Program creation and management
- Apprentice enrollment and progress tracking
- Milestone submission and verification workflow
- Skill attestation and certificate issuance
- Reward distribution mechanism
- Administrative controls and emergency functions

## Key Data Structures

- **Mentors**: Profile, specializations, reputation score, active programs
- **Programs**: Details, milestones, requirements, enrollment status
- **Apprentices**: Enrolled programs, completed milestones, earned certificates
- **Milestones**: Requirements, submissions, verification status
- **Attestations**: Skill proofs, verification timestamps, issuer details

## Security Features

- Only verified mentors can create programs
- Milestone verification requires mentor authorization
- Immutable skill attestation records
- Admin controls for platform governance
- Protection against double-enrollment and duplicate attestations

## Use Cases

1. **Technical Bootcamps**: Blockchain developers completing coding challenges
2. **Trade Skills**: Apprentices learning specialized crafts with proof of competency
3. **Professional Certifications**: Verifiable completion of industry-specific training
4. **Credential Verification**: Employers validating candidate skill claims
5. **Continuous Learning**: Building lifelong learning portfolios with blockchain proof

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Basic understanding of Clarity smart contracts
- Stacks wallet for transactions

### Installation

```bash
git clone <repository-url>
cd skillproof
clarinet check
```

### Testing

```bash
clarinet test
```

### Deployment

```bash
clarinet deploy
```

## Contract Functions

### Public Functions
- `register-mentor`: Become a verified mentor
- `create-program`: Create new apprenticeship program
- `add-milestone`: Add milestones to programs
- `enroll-apprentice`: Join an apprenticeship program
- `submit-milestone`: Submit proof of milestone completion
- `verify-milestone`: Mentor verification of apprentice work
- `issue-attestation`: Issue skill certificate upon completion
- `claim-rewards`: Claim earned rewards

### Read-Only Functions
- `get-mentor-info`: Retrieve mentor details
- `get-program-details`: Get program information
- `get-apprentice-progress`: Check apprentice status
- `get-milestone-info`: View milestone details
- `verify-skill-attestation`: Verify skill certificate authenticity
- `get-program-stats`: View program statistics

## Configuration

Edit `Clarinet.toml` to customize:
- Contract deployment settings
- Network configurations
- Test parameters

## Contributing

Contributions are welcome! Please ensure:
- Code follows Clarity best practices
- All tests pass with `clarinet check`
- Documentation is updated

## License

MIT License - See LICENSE file for details

## Contact & Support

For questions, issues, or suggestions, please open an issue in the repository.

---

**Built with Clarity on Stacks Blockchain**
