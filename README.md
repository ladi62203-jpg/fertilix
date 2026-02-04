## Overview

Fertilix is a Clarity smart contract system designed to track and manage fertilizer subsidies for farmers on the Stacks blockchain. The system provides transparent, immutable tracking of subsidy distributions, ensuring accountability and preventing fraud in agricultural subsidy programs.

## Features

### Core Functionality
- **Farmer Registration**: Register farmers with their details and verification status
- **Subsidy Distribution**: Allocate and distribute fertilizer subsidies to registered farmers
- **Transparent Tracking**: All transactions are recorded on-chain for full transparency
- **Admin Controls**: Government administrators can manage the subsidy program
- **Audit Trail**: Complete history of all subsidy distributions and farmer activities

### Key Components
- **Farmer Management**: Registration, verification, and profile management
- **Subsidy Pool**: Management of available subsidy funds
- **Distribution Logic**: Fair and transparent distribution mechanisms
- **Reporting**: Built-in functions for generating reports and statistics

## Architecture

The Fertilix system consists of a single main contract that handles:

1. **Data Storage**
   - Farmer profiles and verification status
   - Subsidy allocation records
   - Distribution history
   - Administrative controls

2. **Core Functions**
   - Farmer registration and verification
   - Subsidy allocation and distribution
   - Balance tracking and reporting
   - Administrative management

3. **Security Features**
   - Role-based access control
   - Input validation
   - State consistency checks
   - Fraud prevention mechanisms

## Contract Structure

### Data Maps
- `farmers`: Stores farmer profiles and verification status
- `subsidies`: Tracks individual subsidy allocations
- `distributions`: Records completed subsidy distributions
- `admin-settings`: Administrative configuration and controls

### Public Functions
- `register-farmer`: Register a new farmer in the system
- `verify-farmer`: Verify a farmer's eligibility (admin only)
- `allocate-subsidy`: Allocate subsidy to verified farmers (admin only)
- `claim-subsidy`: Allow farmers to claim their allocated subsidies
- `update-farmer-info`: Update farmer profile information
- `get-farmer-info`: Retrieve farmer profile and subsidy information

### Read-Only Functions
- `get-total-subsidies`: Get total subsidies in the system
- `get-farmer-balance`: Check farmer's available subsidy balance
- `get-distribution-history`: View complete distribution history
- `get-system-stats`: Get overall system statistics

## Getting Started

### Prerequisites
- [Clarinet](https://docs.hiro.so/clarinet) installed
- Node.js (for testing)
- Stacks wallet for deployment

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd fertilix
```

2. Install dependencies:
```bash
npm install
```

3. Check contracts:
```bash
clarinet check
```

4. Run tests:
```bash
clarinet test
```

### Usage

#### For Administrators
1. Deploy the contract to the blockchain
2. Set initial subsidy pool amounts
3. Register and verify farmers
4. Allocate subsidies based on need and eligibility

#### For Farmers
1. Register in the system with required documentation
2. Wait for admin verification
3. Claim allocated subsidies when available
4. Track subsidy history and balance

## Testing

The project includes comprehensive tests for all major functionality:

- Farmer registration and verification
- Subsidy allocation and distribution
- Access control and permissions
- Error handling and edge cases

Run tests with:
```bash
clarinet test
```

## Deployment

### Testnet Deployment
```bash
clarinet publish --testnet
```

### Mainnet Deployment
```bash
clarinet publish --mainnet
```

## API Reference

### Core Functions

#### `register-farmer`
Registers a new farmer in the system.

**Parameters:**
- `farmer-id` (uint): Unique farmer identifier
- `name` (string-ascii): Farmer's name
- `location` (string-ascii): Farm location
- `farm-size` (uint): Size of farm in acres

#### `verify-farmer`
Verifies a farmer's eligibility (admin only).

**Parameters:**
- `farmer-id` (uint): Farmer identifier to verify

#### `allocate-subsidy`
Allocates subsidy to verified farmers (admin only).

**Parameters:**
- `farmer-id` (uint): Target farmer
- `amount` (uint): Subsidy amount in micro-STX

#### `claim-subsidy`
Allows farmers to claim their allocated subsidies.

**Parameters:**
- `amount` (uint): Amount to claim

## Security Considerations

- All admin functions are protected by access control
- Input validation prevents invalid data entry
- State consistency is maintained across all operations
- Audit trails provide full transparency
- Smart contract code is immutable once deployed

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support and questions:
- Open an issue in the GitHub repository
- Contact the development team
- Check the documentation

## Acknowledgments

- Stacks blockchain community
- Clarinet development tools
- Agricultural technology partners

---

**Note**: This is a demonstration smart contract for educational and development purposes. Ensure proper security audits and testing before deploying to production environments.