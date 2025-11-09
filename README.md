# Trade License Verification

A contractor compliance platform built on Stacks blockchain for verifying trade licenses, insurance coverage, and bonding requirements for construction projects.

## Overview

The Trade License Verification platform ensures construction project compliance by maintaining a transparent, immutable record of contractor licenses, insurance policies, and bonding information. Built with Clarity smart contracts, this system provides automated verification and expiration tracking for all compliance requirements.

## Features

### Core Functionality
- **License Verification**: Validate contractor trade licenses with real-time status checks
- **Insurance Coverage Tracking**: Confirm active insurance policies and coverage amounts
- **Bond Validation**: Verify bonding requirements and bond status
- **Expiration Monitoring**: Automated tracking of expiration dates for licenses, insurance, and bonds
- **Compliance Reporting**: Generate comprehensive compliance reports for construction projects
- **Multi-Stakeholder Access**: Support for contractors, project managers, and regulatory bodies

### Smart Contract Capabilities
- Decentralized record keeping for all compliance documents
- Immutable audit trail of verification activities
- Automated alerts for expiring credentials
- Role-based access control for data management
- Integration-ready architecture for third-party verification services

## Architecture

The platform uses Clarity smart contracts deployed on the Stacks blockchain to ensure:
- **Transparency**: All verification records are publicly auditable
- **Security**: Cryptographic proof of credential authenticity
- **Reliability**: Decentralized storage eliminates single points of failure
- **Compliance**: Automated enforcement of regulatory requirements

## Contract Structure

### license-verifier
The primary contract managing all verification operations:
- Contractor registration and profile management
- License verification and status tracking
- Insurance policy validation
- Bond requirement verification
- Expiration date monitoring
- Compliance status reporting

## Use Cases

1. **Construction Project Managers**: Verify contractor compliance before project commencement
2. **Contractors**: Maintain up-to-date credential records accessible to clients
3. **Regulatory Bodies**: Monitor industry compliance and identify violations
4. **Insurance Companies**: Validate coverage requirements for construction projects
5. **Bonding Agencies**: Track bond issuance and validity status

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for contract deployment
- Node.js and npm for testing

### Installation

```bash
# Clone the repository
git clone https://github.com/flyergirl1/Trade-license-verification.git

# Navigate to project directory
cd Trade-license-verification

# Install dependencies
npm install

# Run contract checks
clarinet check
```

### Testing

```bash
# Run all tests
npm test

# Run specific contract tests
clarinet test
```

### Deployment

```bash
# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

## Data Models

### Contractor Profile
- Contractor ID (principal address)
- Business name and registration details
- Contact information
- Verification status

### License Record
- License number and type
- Issuing authority
- Issue and expiration dates
- Status (active/expired/suspended)

### Insurance Record
- Policy number and type
- Coverage amount
- Insurance provider
- Policy period and expiration date

### Bond Record
- Bond number and type
- Bond amount
- Bonding agency
- Validity period and expiration date

## API Reference

### Read-Only Functions
- `get-contractor-status`: Retrieve contractor verification status
- `check-license-validity`: Verify license is current and valid
- `check-insurance-coverage`: Confirm insurance policy is active
- `check-bond-status`: Validate bond requirements are met
- `get-expiring-credentials`: List credentials expiring within specified timeframe

### Public Functions
- `register-contractor`: Add new contractor to the system
- `update-license`: Update license information
- `update-insurance`: Update insurance policy details
- `update-bond`: Update bond information
- `verify-compliance`: Execute full compliance check

## Security Considerations

- All sensitive data is hashed before storage
- Access controls limit modification rights to authorized parties
- Multi-signature requirements for critical operations
- Regular security audits of smart contract code

## Compliance Standards

The platform supports verification against:
- State and local licensing requirements
- OSHA safety standards
- Industry-specific bonding requirements
- Insurance coverage minimums per jurisdiction

## Contributing

Contributions are welcome! Please follow these guidelines:
1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with detailed description

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For issues, questions, or feature requests:
- Open an issue on GitHub
- Contact the development team
- Review documentation at [project wiki]

## Roadmap

- [ ] Integration with state licensing databases
- [ ] Mobile application for field verification
- [ ] Real-time alerts for expiring credentials
- [ ] API for third-party integrations
- [ ] Multi-language support
- [ ] Advanced analytics dashboard

## Acknowledgments

Built with Clarity smart contracts on Stacks blockchain, leveraging Bitcoin's security for construction industry compliance.
