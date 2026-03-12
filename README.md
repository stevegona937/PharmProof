
PharmProof is a comprehensive blockchain-based pharmaceutical verification system built on the Stacks blockchain using Clarity smart contracts. It provides a secure, transparent, and immutable way to validate drug authenticity throughout the pharmaceutical supply chain.

## 🎯 Overview

PharmProof addresses the critical problem of counterfeit medications by creating an on-chain verification system that allows:

- **Manufacturers** to register drugs and create authenticated batches
- **Pharmacies** to verify drug authenticity before dispensing
- **Consumers & Healthcare Providers** to validate medication authenticity
- **Regulators** to monitor and track pharmaceutical supply chains

## 🏗️ System Architecture

### Core Components

1. **Drug Registry**: Central repository for registered pharmaceutical products
2. **Batch Management**: Tracks individual drug batches with unique verification codes
3. **Manufacturer Authorization**: Controls which entities can register drugs
4. **Pharmacy Registration**: Manages licensed pharmacy verification capabilities
5. **Verification Records**: Immutable audit trail of all verification activities
6. **Authenticity Alerts**: Community-driven reporting system for suspicious drugs

## 📋 Features

### For Manufacturers
- ✅ Register new pharmaceutical products
- ✅ Create authenticated drug batches with unique verification codes
- ✅ Track production and expiry dates
- ✅ Maintain batch status throughout lifecycle

### For Pharmacies
- ✅ Register as authorized verification entity
- ✅ Verify drug batch authenticity using verification codes
- ✅ Access verification history and statistics
- ✅ Report suspicious or counterfeit medications

### For Public/Consumers
- ✅ Verify drug authenticity using batch ID and verification code
- ✅ Check drug information including manufacturer and expiry
- ✅ Report authenticity concerns and alerts
- ✅ Access public verification records

### System Administration
- ✅ Authorize new manufacturers
- ✅ Monitor system statistics
- ✅ Manage verification fees
- ✅ Track total registrations and verifications

## 🔧 Smart Contract Functions

### Public Functions

#### Drug Management
- `register-drug` - Register a new pharmaceutical product
- `create-batch` - Create a new drug batch with verification code
- `verify-batch` - Verify drug batch authenticity
- `report-authenticity-alert` - Report suspicious drugs

#### Entity Management
- `authorize-manufacturer` - Authorize new manufacturers (admin only)
- `register-pharmacy` - Register pharmacy for verification privileges

### Read-Only Functions

#### Information Retrieval
- `get-drug-info` - Retrieve drug registration details
- `get-batch-info` - Get batch information and status
- `get-verification-record` - Access verification history
- `get-system-stats` - System-wide statistics

#### Verification & Validation
- `verify-batch-authenticity` - Public batch authenticity check
- `is-manufacturer-authorized` - Check manufacturer authorization
- `is-pharmacy-registered` - Verify pharmacy registration
- `get-pharmacy-info` - Pharmacy registration details
- `get-manufacturer-info` - Manufacturer authorization details
- `get-authenticity-alert` - Alert information retrieval

## 🚀 Getting Started

### Prerequisites
- [Clarinet CLI](https://github.com/hirosystems/clarinet) installed
- Node.js and npm for testing
- Stacks wallet for blockchain interactions

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd PharmProof
   ```

2. **Install dependencies**
   ```bash
   npm install
   ```

3. **Verify contract syntax**
   ```bash
   clarinet check
   ```

4. **Run tests**
   ```bash
   npm test
   ```

### Deployment

1. **Deploy to testnet**
   ```bash
   clarinet deploy --testnet
   ```

2. **Deploy to mainnet**
   ```bash
   clarinet deploy --mainnet
   ```

## 📖 Usage Examples

### Manufacturer Workflow

1. **Get authorized by system admin**
2. **Register a new drug**
   ```clarity
   (contract-call? .pharmacy-verification register-drug 
     \"DRUG001\" 
     \"Aspirin 500mg\" 
     \"Acetylsalicylic Acid\" 
     \"500mg\" 
     \"Analgesic\")
   ```

3. **Create drug batch**
   ```clarity
   (contract-call? .pharmacy-verification create-batch 
     \"BATCH001\" 
     \"DRUG001\" 
     u1640995200 
     u1703980800 
     u1000 
     \"VERIFY123ABC\")
   ```

### Pharmacy Workflow

1. **Register as pharmacy**
   ```clarity
   (contract-call? .pharmacy-verification register-pharmacy 
     \"City Pharmacy\" 
     \"PHAR001\")
   ```

2. **Verify drug batch**
   ```clarity
   (contract-call? .pharmacy-verification verify-batch 
     \"BATCH001\" 
     \"DRUG001\" 
     \"VERIFY123ABC\" 
     \"Verified authentic batch\")
   ```

### Public Verification

```clarity
(contract-call? .pharmacy-verification verify-batch-authenticity 
  \"BATCH001\" 
  \"DRUG001\" 
  \"VERIFY123ABC\")
```

## 🔒 Security Features

- **Authorization Control**: Only authorized manufacturers can register drugs
- **Verification Code Matching**: Secure batch verification using unique codes
- **Expiry Date Validation**: Prevents verification of expired medications
- **Immutable Records**: Blockchain-based audit trail
- **Access Control**: Role-based permissions for different user types

## 📊 Error Codes

| Code | Error | Description |
|------|-------|-------------|
| 100 | ERR-NOT-AUTHORIZED | Insufficient permissions |
| 101 | ERR-DRUG-NOT-FOUND | Drug not registered |
| 102 | ERR-ALREADY-VERIFIED | Batch already verified |
| 103 | ERR-INVALID-BATCH | Invalid batch parameters |
| 104 | ERR-EXPIRED-DRUG | Drug batch expired |
| 105 | ERR-INSUFFICIENT-PERMISSIONS | User lacks required permissions |
| 108 | ERR-BATCH-ALREADY-EXISTS | Batch ID already exists |
| 109 | ERR-INVALID-VERIFICATION-CODE | Verification code mismatch |
| 110 | ERR-DRUG-ALREADY-EXISTS | Drug already registered |
| 111 | ERR-MANUFACTURER-NOT-AUTHORIZED | Manufacturer not authorized |

## 🧪 Testing

The project includes comprehensive test suites:

```bash
# Run all tests
npm test

# Run specific test file
npm test -- pharmacy-verification.test.ts

# Run with coverage
npm run test:coverage
```

## 📁 Project Structure

```
PharmProof/
├── contracts/
│   └── pharmacy-verification.clar    # Main smart contract
├── tests/
│   └── pharmacy-verification.test.ts # Test suite
├── settings/
│   ├── Devnet.toml                   # Development settings
│   ├── Testnet.toml                  # Testnet settings
│   └── Mainnet.toml                  # Mainnet settings
├── docs/                             # Documentation
├── Clarinet.toml                     # Clarinet configuration
├── package.json                      # Node.js dependencies
└── README.md                         # This file
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🆘 Support

For support and questions:
- Create an issue on GitHub
- Contact the development team
- Review the documentation

## 🔮 Future Enhancements

- **Mobile App Integration**: QR code scanning for quick verification
- **API Gateway**: RESTful API for third-party integrations
- **Analytics Dashboard**: Real-time monitoring and reporting
- **Multi-language Support**: International pharmaceutical standards
- **Regulatory Integration**: Direct connections to health authorities

---

**PharmProof** - Ensuring pharmaceutical authenticity through blockchain technology 🔒💊