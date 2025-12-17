# cMarket - Simple Marketplace on Celo

[![Solidity](https://img.shields.io/badge/Solidity-^0.8.28-blue.svg)](https://soliditylang.org/)
[![Foundry](https://img.shields.io/badge/Built%20with-Foundry-FF6B35.svg)](https://getfoundry.sh/)
[![Celo](https://img.shields.io/badge/Network-Celo-35D07F.svg)](https://celo.org/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

A secure, decentralized marketplace smart contract built for the Celo blockchain. Sellers can list items for sale, and buyers can purchase them using either native CELO or cUSD stablecoin. Features comprehensive testing and documentation.

## 🚀 Features

- **Dual Payment Support**: Accept payments in native CELO or cUSD ERC-20 tokens
- **Secure Listings**: Create, cancel, and purchase marketplace listings with robust validation
- **Gas Optimized**: Efficient smart contract design with modifier logic wrapped for reduced bytecode size
- **Comprehensive Testing**: 100% test coverage with Foundry, including edge cases and reverts
- **Production Ready**: Custom errors, NatSpec documentation, and checks-effects-interactions pattern
- **Multi-Network Deployment**: Automated deployment scripts for Celo testnet and mainnet

## 📋 Table of Contents

- [Prerequisites](#prerequisites)
- [Installation](#installation)
- [Project Structure](#project-structure)
- [Usage](#usage)
- [API Documentation](#api-documentation)
- [Testing](#testing)
- [Deployment](#deployment)
- [Contributing](#contributing)
- [Security](#security)
- [License](#license)

## 📋 Prerequisites

- [Foundry](https://getfoundry.sh/) - Ethereum development toolkit
- [Git](https://git-scm.com/) - Version control
- [Node.js](https://nodejs.org/) (optional, for additional tooling)

## 🛠 Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/cypherpulse/cMarket-Contract.git
   cd cMarket-Contract
   ```

2. **Install dependencies**
   ```bash
   forge install
   ```

3. **Set up environment variables**
   Create a `.env` file in the root directory:
   ```env
   CELO_SEPOLIA_RPC_URL=https://forno.celo-sepolia.celo-testnet.org
   CELO_MAINNET_RPC_URL=https://forno.celo.org
   CELOSCAN_API_KEY=your_celoscan_api_key_here
   ```

4. **Build the project**
   ```bash
   forge build
   ```

## 📁 Project Structure

```
cmarket-Contract/
├── src/
│   └── cMarket.sol          # Main marketplace contract
├── script/
│   └── DeploycMarket.s.sol  # Deployment script
├── test/
│   └── cMarket.t.sol        # Comprehensive test suite
├── lib/
│   ├── forge-std/           # Foundry standard library
│   └── openzeppelin-contracts/  # OpenZeppelin contracts
├── foundry.toml             # Foundry configuration
├── README.md                # This file
└── .env                     # Environment variables (create this)
```

## 💻 Usage

### Local Development

1. **Start local node**
   ```bash
   anvil
   ```

2. **Run tests**
   ```bash
   forge test
   ```

3. **Run with coverage**
   ```bash
   forge coverage
   ```

4. **Format code**
   ```bash
   forge fmt
   ```

### Smart Contract Interaction

The cMarket contract provides the following main functions:

- `createListing(string title, string description, uint256 price, uint8 paymentAsset)` - Create a new listing
- `buyListing(uint256 listingId)` - Purchase an active listing
- `cancelListing(uint256 listingId)` - Cancel your own listing
- `getListing(uint256 listingId)` - Get listing details
- `isActive(uint256 listingId)` - Check if listing is active

Payment assets:
- `0` = CELO (native token)
- `1` = cUSD (ERC-20 token)

## 📚 API Documentation

### Core Functions

#### `createListing`
```solidity
function createListing(
    string memory title,
    string memory description,
    uint256 price,
    uint8 paymentAsset
) external
```
Creates a new marketplace listing.

**Parameters:**
- `title`: Item title
- `description`: Item description
- `price`: Price in specified asset (wei for CELO, smallest unit for cUSD)
- `paymentAsset`: 0 for CELO, 1 for cUSD

**Events:** Emits `ListingCreated`

#### `buyListing`
```solidity
function buyListing(uint256 listingId) external payable
```
Purchases an active listing.

**Requirements:**
- Listing must exist and be active
- For CELO payments: `msg.value` must equal listing price
- For cUSD payments: Buyer must have approved contract and have sufficient balance

**Events:** Emits `ListingPurchased`

#### `cancelListing`
```solidity
function cancelListing(uint256 listingId) external
```
Cancels an active listing (only by seller).

**Events:** Emits `ListingCancelled`

### View Functions

#### `getListing`
```solidity
function getListing(uint256 listingId) external view returns (Listing memory)
```
Returns complete listing information.

#### `isActive`
```solidity
function isActive(uint256 listingId) external view returns (bool)
```
Quick check for listing status.

## 🧪 Testing

Run the comprehensive test suite:

```bash
forge test
```

Run tests with verbose output:
```bash
forge test -v
```

Run specific test:
```bash
forge test --match-test testCreateListing
```

Test coverage:
```bash
forge coverage
```

### Test Coverage

The test suite covers:
- ✅ Listing creation with valid/invalid parameters
- ✅ CELO and cUSD payment flows
- ✅ Purchase reverts (inactive, wrong amount, etc.)
- ✅ Cancellation by seller only
- ✅ Edge cases and security checks

## 🚀 Deployment

### Celo Sepolia Testnet

```bash
forge script script/DeploycMarket.s.sol \
  --rpc-url $CELO_SEPOLIA_RPC_URL \
  --account celoKey \
  --broadcast \
  --verify \
  --etherscan-api-key $CELOSCAN_API_KEY
```

### Celo Mainnet

```bash
forge script script/DeploycMarket.s.sol \
  --rpc-url $CELO_MAINNET_RPC_URL \
  --account celoKey \
  --broadcast \
  --verify \
  --etherscan-api-key $CELOSCAN_API_KEY
```

The deployment script automatically detects the network and uses the correct cUSD token address.

## 🤝 Contributing

We welcome contributions! Please follow these guidelines:

### Development Process

1. **Fork the repository**
2. **Create a feature branch**
   ```bash
   git checkout -b feature/amazing-feature
   ```
3. **Make your changes**
4. **Run tests**
   ```bash
   forge test
   ```
5. **Format code**
   ```bash
   forge fmt
   ```
6. **Commit your changes**
   ```bash
   git commit -m 'Add amazing feature'
   ```
7. **Push to the branch**
   ```bash
   git push origin feature/amazing-feature
   ```
8. **Open a Pull Request**

### Code Style

- Follow the [Solidity Style Guide](https://docs.soliditylang.org/en/latest/style-guide.html)
- Use NatSpec comments for all public functions
- Custom errors instead of require strings
- Comprehensive test coverage for new features
- Gas optimization considerations

### Reporting Issues

- Use GitHub Issues for bug reports and feature requests
- Include detailed reproduction steps
- Specify your environment (Solidity version, Foundry version, etc.)

## 🔒 Security

This contract has been built following security best practices:

- **Checks-Effects-Interactions Pattern**: Prevents re-entrancy attacks
- **Custom Errors**: Gas-efficient error handling
- **Access Control**: Only sellers can cancel their listings
- **Input Validation**: Comprehensive parameter checking
- **Safe External Calls**: Using low-level calls with success checks

### Security Considerations

- The contract holds no funds permanently - payments are forwarded immediately
- cUSD transfers use `transferFrom` with proper approvals
- CELO transfers use the recommended `call{value: }("")` pattern
- No owner/admin functions that could compromise user funds

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- [OpenZeppelin](https://openzeppelin.com/) for secure contract libraries
- [Foundry](https://getfoundry.sh/) for the excellent development toolkit
- [Celo](https://celo.org/) for the innovative blockchain platform

## 📞 Support

For questions or support:
- Open an issue on GitHub
- Join the discussion in our Discord/Telegram channels
- Check the [Celo Documentation](https://docs.celo.org/) for network-specific information

---

Built with ❤️ for the Celo ecosystem
$ forge script script/Counter.s.sol:CounterScript --rpc-url <your_rpc_url> --private-key <your_private_key>
```

### Cast

```shell
$ cast <subcommand>
```

### Help

```shell
$ forge --help
$ anvil --help
$ cast --help
```
