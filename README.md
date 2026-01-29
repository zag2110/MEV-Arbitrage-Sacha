# 🤖 MEV Arbitrage Bot - Blockchain Programming Project

MEV (Maximal Extractable Value) arbitrage bot developed as part of the Blockchain Programming course at ESILV.

## 📋 Project Description

This project implements a complete MEV arbitrage system on Ethereum Sepolia testnet, demonstrating the fundamental concepts of maximal extractable value in blockchains.

### Objectives
- Understand MEV mechanics
- Implement a functional arbitrage bot
- Deploy and test on a public testnet (Sepolia)
- Demonstrate price discrepancy exploitation between pools

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────┐
│              MEV Arbitrage System                │
└─────────────────────────────────────────────────┘
                      │
        ┌─────────────┼─────────────┐
        │             │             │
        ▼             ▼             ▼
   MockTokens    SimpleDEX    ArbitrageBot
   (DAI/USDC)    (2 Pools)   (Detection + Exec)
```

### Components

#### 1. **ERC20 Tokens** (`src/`)
- `MockUSDC.sol` - Stablecoin with 6 decimals
- `MockDAI.sol` - Stablecoin with 18 decimals

#### 2. **SimpleDEX** (`src/SimpleDEX.sol`)
- Minimalist DEX with AMM formula: `x × y = k`
- 2 independent pools with different prices
- Swap fees: 0.3%
- Price and spread calculation functions

#### 3. **ArbitrageBot** (`src/ArbitrageBot.sol`)
- Automatic price discrepancy detection
- Atomic execution (single transaction)
- Loss protection (reverts if not profitable)
- Pre-execution simulation

## 📊 Sepolia Testnet Results

### Deployment

| Contract | Address | Transaction |
|---------|---------|-------------|
| MockUSDC | `0xC75b20E45b9b2B06eE297E8568eE625D5B3cF9BC` | [View](https://sepolia.etherscan.io/address/0xC75b20E45b9b2B06eE297E8568eE625D5B3cF9BC) |
| MockDAI | `0xAd6185a9e91C5f5d9088D9AF83af771df3E0D4A9` | [View](https://sepolia.etherscan.io/address/0xAd6185a9e91C5f5d9088D9AF83af771df3E0D4A9) |
| SimpleDEX | `0xB178C387Cdc36363B1912e6e75C5305c4cf5bD0d` | [View](https://sepolia.etherscan.io/address/0xB178C387Cdc36363B1912e6e75C5305c4cf5bD0d) |
| ArbitrageBot | `0x3fDe46D729B5D1a088aB84D5Ea44f4b3c1C92ACc` | [View](https://sepolia.etherscan.io/address/0x3fDe46D729B5D1a088aB84D5Ea44f4b3c1C92ACc) |

### Pool Configuration

**Pool 1**: 1:1 Ratio
- 10,000 DAI + 10,000 USDC
- Price: 1 DAI = 1.00 USDC

**Pool 2**: 1:1.05 Ratio
- 10,000 DAI + 10,500 USDC  
- Price: 1 DAI = 1.05 USDC

**Initial Spread**: 5% (500 basis points)

### Arbitrage Execution

```
Transaction: 0xc319bde4e10203a085290adba6aea93087f07d320b818aa2a4f7e66af0003738

📊 Results:
- Amount invested: 100 USDC
- Profit realized: 2 USDC
- ROI: 2%
- Spread after: 0.94%
- Gas cost: 0.000175 ETH
```

[View transaction](https://sepolia.etherscan.io/tx/0xc319bde4e10203a085290adba6aea93087f07d320b818aa2a4f7e66af0003738)

## 🛠️ Installation and Usage

### Prerequisites

- [Foundry](https://book.getfoundry.sh/getting-started/installation)
- Node.js v16+ (optional)
- Sepolia testnet ETH ([faucet](https://sepoliafaucet.com/))

### Installation

```bash
# Clone the repo
git clone https://github.com/your-username/mev-arbitrage-sepolia.git
cd mev-arbitrage-sepolia

# Install dependencies
forge install
```

### Configuration

Create a `.env` file:

```env
SEPOLIA_RPC_URL=https://eth-sepolia.g.alchemy.com/v2/YOUR_API_KEY
PRIVATE_KEY=0xyour_private_key_here
```

### Compilation

```bash
forge build
```

### Testing

```bash
forge test -vv
```

### Deployment on Sepolia

#### 1. Deploy tokens

```bash
forge script script/DeployTokens.s.sol \
  --rpc-url $SEPOLIA_RPC_URL \
  --broadcast \
  --private-key $PRIVATE_KEY
```

#### 2. Deploy arbitrage system

```bash
forge script script/DeployArbitrage.s.sol \
  --rpc-url $SEPOLIA_RPC_URL \
  --broadcast \
  --private-key $PRIVATE_KEY
```

#### 3. Execute arbitrage

```bash
forge script script/ExecuteArbitrage.s.sol \
  --rpc-url $SEPOLIA_RPC_URL \
  --broadcast \
  --private-key $PRIVATE_KEY
```

## 📚 MEV Concepts Demonstrated

### 1. Frontrunning
The bot detects arbitrage opportunities by analyzing pool prices before any other actor.

### 2. Sandwich Attack (not implemented)
Although not used here, the code demonstrates how an attacker could exploit user transactions.

### 3. Atomic Execution
The entire arbitrage happens in a single transaction:
- Buy on Pool 1 (cheaper)
- Sell on Pool 2 (more expensive)
- Automatic revert if not profitable

### 4. Price Impact
Arbitrage naturally reduces the price gap between pools (from 5% to 0.94%).

## 🔍 Code Analysis

### SimpleDEX - AMM Formula

```solidity
// Base formula: x × y = k
uint256 newReserveA = pool.reserveA + amountInWithFee;
uint256 newReserveB = pool.k / newReserveA;
amountOut = pool.reserveB - newReserveB;
```

### ArbitrageBot - Profit Logic

```solidity
// Atomic profit verification
require(amountBOut > amountB, "Loss!");
return amountBOut - amountB;
```

## 📈 Performance Metrics

| Metric | Value |
|--------|-------|
| Profit per trade | 2 USDC |
| ROI | 2% |
| Average gas cost | 0.000003 ETH |
| Execution time | ~15 seconds |
| Spread reduction | 80% (5% → 0.94%) |

## 🎓 Key Learnings

1. **MEV Understanding**: Value extraction through transaction order manipulation
2. **Solidity Smart Contracts**: Development of complex contracts with multiple interactions
3. **AMM (Automated Market Makers)**: Implementation of `x × y = k` formula
4. **Foundry**: Using modern Ethereum development tools
5. **Testnet Deployment**: Deployment and testing on public infrastructure

## ⚠️ Limitations and Future Improvements

### Current Limitations
- Manually controlled pools (no real Uniswap V2/V3 integration)
- No flash loans (arbitrage limited to available capital)
- Manual opportunity detection (no automatic monitoring)

### Possible Improvements
- [ ] Integration with real Uniswap V2/V3 on Sepolia
- [ ] Flash loans implementation (Aave, dYdX)
- [ ] Automatic off-chain monitoring bot
- [ ] Multi-pool support (more than 2 pools)
- [ ] Gas optimization
- [ ] Web interface for visualization

## 📖 Resources

- [Flashbots Documentation](https://docs.flashbots.net/)
- [MEV Explained](https://ethereum.org/en/developers/docs/mev/)
- [Uniswap V2 Whitepaper](https://uniswap.org/whitepaper.pdf)
- [Foundry Book](https://book.getfoundry.sh/)

## 👤 Author

**Aline SPANO** - Master 2 Fintech, ESILV
- Specialization: Blockchain Programming
- Course: CM02 - MEV Concepts & Strategies

## 📄 License

This project is developed for educational purposes at ESILV.

---

**⚠️ Note**: This project is developed for educational purposes on testnet. Never use real private keys or funds on mainnet without appropriate security measures.
