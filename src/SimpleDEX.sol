// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title SimpleDEX
 * @notice DEX simplifie avec 2 pools pour demonstrer l'arbitrage MEV
 * @dev Utilise la formule AMM de base : x * y = k
 */
contract SimpleDEX is Ownable {
    
    // Structure d'un pool
    struct Pool {
        address tokenA;
        address tokenB;
        uint256 reserveA;
        uint256 reserveB;
        uint256 k; // Constante du produit
    }
    
    // Les 2 pools
    Pool public pool1;
    Pool public pool2;
    
    // Events
    event LiquidityAdded(uint256 poolId, uint256 amountA, uint256 amountB);
    event Swap(uint256 poolId, address indexed user, address tokenIn, uint256 amountIn, uint256 amountOut);
    event PriceUpdate(uint256 poolId, uint256 priceAtoB);
    
    constructor() Ownable(msg.sender) {}
    
    /**
     * @notice Initialiser le Pool 1 avec de la liquidite
     * @param tokenA Adresse du token A (ex: DAI)
     * @param tokenB Adresse du token B (ex: USDC)
     * @param amountA Montant de token A
     * @param amountB Montant de token B
     */
    function initializePool1(
        address tokenA,
        address tokenB,
        uint256 amountA,
        uint256 amountB
    ) external onlyOwner {
        require(pool1.k == 0, "Pool 1 deja initialise");
        
        // Transferer les tokens
        IERC20(tokenA).transferFrom(msg.sender, address(this), amountA);
        IERC20(tokenB).transferFrom(msg.sender, address(this), amountB);
        
        // Initialiser le pool
        pool1 = Pool({
            tokenA: tokenA,
            tokenB: tokenB,
            reserveA: amountA,
            reserveB: amountB,
            k: amountA * amountB
        });
        
        emit LiquidityAdded(1, amountA, amountB);
        emit PriceUpdate(1, (amountB * 1e18) / amountA);
    }
    
    /**
     * @notice Initialiser le Pool 2 avec un ratio different
     * @param tokenA Adresse du token A (ex: DAI)
     * @param tokenB Adresse du token B (ex: USDC)
     * @param amountA Montant de token A
     * @param amountB Montant de token B (different ratio pour l'arbitrage)
     */
    function initializePool2(
        address tokenA,
        address tokenB,
        uint256 amountA,
        uint256 amountB
    ) external onlyOwner {
        require(pool2.k == 0, "Pool 2 deja initialise");
        
        // Transferer les tokens
        IERC20(tokenA).transferFrom(msg.sender, address(this), amountA);
        IERC20(tokenB).transferFrom(msg.sender, address(this), amountB);
        
        // Initialiser le pool
        pool2 = Pool({
            tokenA: tokenA,
            tokenB: tokenB,
            reserveA: amountA,
            reserveB: amountB,
            k: amountA * amountB
        });
        
        emit LiquidityAdded(2, amountA, amountB);
        emit PriceUpdate(2, (amountB * 1e18) / amountA);
    }
    
    /**
     * @notice Swap des tokens sur le Pool 1
     * @param tokenIn Token a vendre
     * @param amountIn Montant a vendre
     * @return amountOut Montant recu
     */
    function swapPool1(address tokenIn, uint256 amountIn) external returns (uint256 amountOut) {
        return _swap(1, tokenIn, amountIn);
    }
    
    /**
     * @notice Swap des tokens sur le Pool 2
     * @param tokenIn Token a vendre
     * @param amountIn Montant a vendre
     * @return amountOut Montant recu
     */
    function swapPool2(address tokenIn, uint256 amountIn) external returns (uint256 amountOut) {
        return _swap(2, tokenIn, amountIn);
    }
    
    /**
     * @notice Logique interne du swap (formule AMM)
     * @dev Utilise x * y = k, avec fees de 0.3%
     */
    function _swap(uint256 poolId, address tokenIn, uint256 amountIn) internal returns (uint256 amountOut) {
        Pool storage pool = poolId == 1 ? pool1 : pool2;
        
        require(pool.k > 0, "Pool non initialise");
        require(amountIn > 0, "Amount must be > 0");
        require(tokenIn == pool.tokenA || tokenIn == pool.tokenB, "Token invalide");
        
        // Determiner le sens du swap
        bool isAtoB = tokenIn == pool.tokenA;
        
        // Transferer le tokenIn
        IERC20(tokenIn).transferFrom(msg.sender, address(this), amountIn);
        
        // Appliquer les fees de 0.3%
        uint256 amountInWithFee = amountIn * 997 / 1000;
        
        // Calculer amountOut avec la formule AMM
        if (isAtoB) {
            // Vendre A pour acheter B
            // (reserveA + amountIn) * (reserveB - amountOut) = k
            // amountOut = reserveB - k / (reserveA + amountIn)
            uint256 newReserveA = pool.reserveA + amountInWithFee;
            uint256 newReserveB = pool.k / newReserveA;
            amountOut = pool.reserveB - newReserveB;
            
            // Mettre a jour les reserves
            pool.reserveA = newReserveA;
            pool.reserveB = newReserveB;
            
            // Transferer le tokenOut
            IERC20(pool.tokenB).transfer(msg.sender, amountOut);
        } else {
            // Vendre B pour acheter A
            uint256 newReserveB = pool.reserveB + amountInWithFee;
            uint256 newReserveA = pool.k / newReserveB;
            amountOut = pool.reserveA - newReserveA;
            
            // Mettre a jour les reserves
            pool.reserveB = newReserveB;
            pool.reserveA = newReserveA;
            
            // Transferer le tokenOut
            IERC20(pool.tokenA).transfer(msg.sender, amountOut);
        }
        
        emit Swap(poolId, msg.sender, tokenIn, amountIn, amountOut);
        emit PriceUpdate(poolId, (pool.reserveB * 1e18) / pool.reserveA);
    }
    
    /**
     * @notice Calculer le prix dans le Pool 1 (combien de B pour 1 A)
     * @return prix Prix avec 18 decimals
     */
    function getPrice1() external view returns (uint256) {
        require(pool1.k > 0, "Pool 1 non initialise");
        return (pool1.reserveB * 1e18) / pool1.reserveA;
    }
    
    /**
     * @notice Calculer le prix dans le Pool 2 (combien de B pour 1 A)
     * @return prix Prix avec 18 decimals
     */
    function getPrice2() external view returns (uint256) {
        require(pool2.k > 0, "Pool 2 non initialise");
        return (pool2.reserveB * 1e18) / pool2.reserveA;
    }
    
    /**
     * @notice Calculer l'ecart de prix entre les 2 pools (en %)
     * @return spread Ecart en basis points (1% = 100 bp)
     */
    function getPriceSpread() external view returns (uint256) {
        uint256 price1 = (pool1.reserveB * 1e18) / pool1.reserveA;
        uint256 price2 = (pool2.reserveB * 1e18) / pool2.reserveA;
        
        if (price1 > price2) {
            return ((price1 - price2) * 10000) / price2;
        } else {
            return ((price2 - price1) * 10000) / price1;
        }
    }
    
    /**
     * @notice Estimer le montant qu'on recevra pour un swap
     * @param poolId ID du pool (1 ou 2)
     * @param tokenIn Token a vendre
     * @param amountIn Montant a vendre
     * @return amountOut Montant estime
     */
    function getAmountOut(uint256 poolId, address tokenIn, uint256 amountIn) 
        external view returns (uint256 amountOut) 
    {
        Pool memory pool = poolId == 1 ? pool1 : pool2;
        require(pool.k > 0, "Pool non initialise");
        
        bool isAtoB = tokenIn == pool.tokenA;
        uint256 amountInWithFee = amountIn * 997 / 1000;
        
        if (isAtoB) {
            uint256 newReserveA = pool.reserveA + amountInWithFee;
            uint256 newReserveB = pool.k / newReserveA;
            amountOut = pool.reserveB - newReserveB;
        } else {
            uint256 newReserveB = pool.reserveB + amountInWithFee;
            uint256 newReserveA = pool.k / newReserveB;
            amountOut = pool.reserveA - newReserveA;
        }
    }
}
