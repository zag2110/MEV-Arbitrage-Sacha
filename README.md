# 💰 Bot d'Arbitrage MEV sur Sepolia

> Projet réalisé dans le cadre du cours de Blockchain Programming à l'ESILV - Exploitation du MEV (Maximal Extractable Value) sur Ethereum

## 🎯 Vue d'Ensemble

Ce projet explore et démontre concrètement l'extraction de valeur MEV à travers un système d'arbitrage automatisé déployé sur le testnet Sepolia. L'objectif était de comprendre les mécaniques d'arbitrage en conditions réelles et d'implémenter un bot rentable.

### 🎓 Objectifs Pédagogiques
- ✅ Maîtriser les concepts MEV et leur application pratique
- ✅ Développer des smart contracts Solidity complexes et interdépendants
- ✅ Déployer et tester sur une infrastructure publique (Sepolia)
- ✅ Analyser l'impact des arbitrages sur les marchés DeFi

## 🏛️ Structure du Système

Le système se compose de trois couches principales :

**Couche Token** 
- MockUSDC & MockDAI : Tokens ERC20 de test avec différentes décimales

**Couche Exchange**
- SimpleDEX : DEX minimaliste avec formule AMM (x × y = k)
- 2 pools indépendants avec spreads différents
- Frais de swap : 0.3%

**Couche Arbitrage**
- ArbitrageBot : Détection et exécution atomique des opportunités
- Protection contre les pertes (revert automatique)
- Calcul de profitabilité pré-exécution

## � Déploiement sur Sepolia

### 📍 Adresses des Contrats

| Contrat | Adresse Sepolia | Etherscan |
|---------|----------------|-----------|
| **MockUSDC** | `0xC75b20E45b9b2B06eE297E8568eE625D5B3cF9BC` | [🔍 Explorer](https://sepolia.etherscan.io/address/0xC75b20E45b9b2B06eE297E8568eE625D5B3cF9BC) |
| **MockDAI** | `0xAd6185a9e91C5f5d9088D9AF83af771df3E0D4A9` | [🔍 Explorer](https://sepolia.etherscan.io/address/0xAd6185a9e91C5f5d9088D9AF83af771df3E0D4A9) |
| **SimpleDEX** | `0xB178C387Cdc36363B1912e6e75C5305c4cf5bD0d` | [🔍 Explorer](https://sepolia.etherscan.io/address/0xB178C387Cdc36363B1912e6e75C5305c4cf5bD0d) |
| **ArbitrageBot** | `0x3fDe46D729B5D1a088aB84D5Ea44f4b3c1C92ACc` | [🔍 Explorer](https://sepolia.etherscan.io/address/0x3fDe46D729B5D1a088aB84D5Ea44f4b3c1C92ACc) |

### ⚙️ Configuration des Pools

Deux pools ont été initialisés avec un spread volontaire de **5%** pour créer une opportunité d'arbitrage :

| Pool | Liquidité DAI | Liquidité USDC | Prix DAI | Spread |
|------|---------------|----------------|----------|--------|
| Pool 1 | 10,000 | 10,000 | 1.00 USDC | Baseline |
| Pool 2 | 10,000 | 10,500 | 1.05 USDC | +5% |

### 📈 Résultats de l'Arbitrage

**Transaction Etherscan** : [`0xc319bd...003738`](https://sepolia.etherscan.io/tx/0xc319bde4e10203a085290adba6aea93087f07d320b818aa2a4f7e66af0003738)

#### Performance Réalisée

| Métrique | Valeur | Notes |
|----------|--------|-------|
| 💵 Capital investi | 100 USDC | Montant de test |
| ✅ Profit net | 2 USDC | Après frais de swap (0.3% × 2) |
| 📊 ROI | **2.0%** | Sur une seule transaction |
| ⛽ Coût en gas | 0.000175 ETH | ~$0.50 au prix actuel |
| 🎯 Spread final | 0.94% | Réduction de 80% du spread initial |
| ⚡ Temps d'exécution | ~12 secondes | Confirmation sur Sepolia |

## 🛠️ Installation and Usage

### Prerequisites
� Installation et Utilisation

### Prérequis

| Outil | Version | Installation |
|-------|---------|--------------|
| Foundry | Latest | [getfoundry.sh](https://book.getfoundry.sh/getting-started/installation) |
| Git | 2.0+ | Inclus dans Windows/Linux |
| ETH Sepolia | ~0.1 ETH | [Faucet Alchemy](https://sepoliafaucet.com/) |

### 📥 Installation

```bash
# Cloner le repository
git clone https://github.com/zag2110/MEV-Arbitrage-Sacha.git
cd MEV-Arbitrage-Sacha

# Installer les dépendances Foundry
forge install

# Compiler les contrats
forge build
```

### 🔐 Configuration

Créez un fichier `.env` à la racine (voir `.env.example`) :

```bash
# RPC URL Alchemy Sepolia
SEPOLIA_RPC_URL=https://eth-sepolia.g.alchemy.com/v2/VOTRE_CLE_API

# Clé privée de votre wallet (sans le préfixe 0x)
PRIVATE_KEY=votre_cle_privee_sans_0x

# Optionnel : pour vérifier les contrats
ETHERSCAN_API_KEY=votre_cle_etherscan
```

### 🧪 Tests

```bash
# Exécuter la suite de tests complète
forge test -vv

# Tests spécifiques avec traces
forge test --match-test testExecuteArbitrageProfitable -vvvv
```

### 🚀 Déploiement Étape par Étape

#### Étape 1 : Déployer les tokens

```bash
forge script script/DeployTokens.s.sol \
  --rpc-url $SEPOLIA_RPC_URL \
  --broadcast \
  --private-key $PRIVATE_KEY
```

**Note** : Sauvegarder les adresses retournées pour l'étape suivante

#### Étape 2 : Déployer le système (DEX + Bot)

```bash
forge script script/DeployArbitrage.s.sol \
  --rpc-url $SEPOLIA_RPC_URL \
  --broadcast \
  --private-key $PRIVATE_KEY
```

#### Étape 3 : Exécuter unript/ExecuteArbitrage.s.sol \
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

## 📄 License

This project is developed for educational purposes at ESILV.

---

**⚠️ Note**: This project is developed for educational purposes on testnet. Never use real private keys or funds on mainnet without appropriate security measures.
