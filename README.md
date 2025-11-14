
A blockchain-based platform that allows professionals to build verified career portfolios where employers can directly validate achievements, work history, and credentials without intermediaries.

## Overview

This system solves the problem of resume fraud and credential verification by storing career achievements on-chain. Professionals can add their accomplishments, previous employers can verify them, and potential employers can query verified information instantly.

## Core Features

### For Professionals
- **Portfolio Creation**: Establish your on-chain career profile with basic information
- **Achievement Submission**: Add work experiences, certifications, projects, and skills
- **Verification Requests**: Request validation from previous employers or institutions
- **Portfolio Visibility**: Control who can view your verified credentials

### For Verifiers (Employers/Institutions)
- **Verification Rights**: Authorized entities can validate submitted achievements
- **Reputation System**: Build credibility through verified validations
- **Endorsement Recording**: Leave on-chain attestations for quality work

### For Hiring Managers
- **Instant Verification**: Check candidate credentials without third-party services
- **Historical Access**: View complete verified work history
- **Authenticity Guarantee**: Trust blockchain-verified achievements

## Key Concepts

**Portfolio**: A professional's complete on-chain profile containing personal info and achievement IDs

**Achievement**: Individual career accomplishment (job, certification, project) with verification status

**Verification**: On-chain attestation from an authorized verifier confirming achievement authenticity

**Verifier Status**: Trusted entities (companies, institutions) authorized to validate claims

## Smart Contract Functions

### Portfolio Management
- Create and update professional portfolios
- Add biographical and contact information
- Track achievement count and verification stats

### Achievement Tracking
- Submit new achievements with descriptions and dates
- Link achievements to portfolios
- Store achievement metadata (title, company, role, duration)

### Verification System
- Request verification from specific entities
- Approve or reject achievement claims
- Record verifier details and timestamps

### Verifier Management
- Register as authorized verifier
- Build verification history
- Track verifier reputation score

### Query Functions
- Retrieve portfolio details
- List all achievements for a portfolio
- Check verification status
- Query verifier credentials

## Technical Details

**Language**: Clarity (Stacks blockchain)

**Storage**: Maps for portfolios, achievements, verifications, and verifiers

**Security**: Principal-based authentication, verification controls, status tracking

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Basic understanding of Clarity smart contracts

### Installation

```bash
cd career-portfolio-verification
clarinet check
```

### Testing

```bash
clarinet test
```

## Usage Example

1. Professional creates portfolio
2. Professional adds achievement (e.g., "Software Engineer at TechCorp, 2020-2023")
3. Professional requests verification from TechCorp
4. TechCorp (registered verifier) validates the achievement
5. New employer queries portfolio and sees verified work history

## Data Structures

- **Portfolio Map**: Principal → Portfolio data
- **Achievement Map**: Achievement ID → Achievement details
- **Verification Map**: (Achievement ID + Verifier) → Verification data
- **Verifier Map**: Principal → Verifier credentials

## Benefits

- **No Resume Fraud**: Blockchain-verified credentials
- **Instant Verification**: No waiting for background checks
- **Transparent History**: Complete, immutable career record
- **Cost Effective**: Eliminates third-party verification services
- **Professional Control**: Individuals own their career data

## Future Enhancements

- Skills endorsement from colleagues
- Achievement scoring and ranking
- Integration with credential issuance platforms
- Privacy controls for sensitive information
- Multi-signature verification for sensitive roles

## License

MIT
