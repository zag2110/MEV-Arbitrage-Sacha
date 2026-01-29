// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

interface ISimpleDEX {
    function swapPool1(address tokenIn, uint256 amountIn) external returns (uint256);
    function swapPool2(address tokenIn, uint256 amountIn) external returns (uint256);
    function getAmountOut(uint256 poolId, address tokenIn, uint256 amountIn) external view returns (uint256);
    function getPrice1() external view returns (uint256);
    function getPrice2() external view returns (uint256);
    function getPriceSpread() external view returns (uint256);
}

/**
 * @title ArbitrageBot
 * @notice Bot MEV qui exploite les differences de prix entre 2 pools
 * @dev Execute un arbitrage atomique : acheter sur pool bon marche, vendre sur pool cher
 */
contract ArbitrageBot {
    
    address public immutable dex;
    address public immutable tokenA; // DAI
    address public immutable tokenB; // USDC
    address public owner;
    
    // Events
    event ArbitrageExecuted(
        uint256 profitA,
        uint256 profitB,
        uint256 spreadBefore,
        uint256 spreadAfter
    );
    
    constructor(address _dex, address _tokenA, address _tokenB) {
        dex = _dex;
        tokenA = _tokenA;
        tokenB = _tokenB;
        owner = msg.sender;
    }
    
    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }
    

    function executeArbitrage(uint256 amountIn) external onlyOwner returns (uint256 profit) {
        ISimpleDEX simpleDex = ISimpleDEX(dex);

        uint256 spreadBefore = simpleDex.getPriceSpread();
        require(spreadBefore > 30, "Spread trop faible (<0.3%)"); // Minimum 0.3% spread
        
        //Arbitrage
        uint256 price1 = simpleDex.getPrice1(); // Pool 1 price
        uint256 price2 = simpleDex.getPrice2(); // Pool 2 price
        
        uint256 balanceABefore = IERC20(tokenA).balanceOf(address(this));
        uint256 balanceBBefore = IERC20(tokenB).balanceOf(address(this));
        
        //pool prices :
        if (price1 < price2) {
           
            profit = _arbitrageAtoB(simpleDex, amountIn);
        } else {
            profit = _arbitrageBtoA(simpleDex, amountIn);
        }
        
        uint256 balanceAAfter = IERC20(tokenA).balanceOf(address(this));
        uint256 balanceBAfter = IERC20(tokenB).balanceOf(address(this));
        
        uint256 profitA = balanceAAfter > balanceABefore ? balanceAAfter - balanceABefore : 0;
        uint256 profitB = balanceBAfter > balanceBBefore ? balanceBAfter - balanceBBefore : 0;
        
        require(profitA > 0 || profitB > 0, "Pas de profit !");
        
        uint256 spreadAfter = simpleDex.getPriceSpread();
        
        emit ArbitrageExecuted(profitA, profitB, spreadBefore, spreadAfter);
        
        return profit;
    }
    
  
    function _arbitrageAtoB(ISimpleDEX simpleDex, uint256 amountB) internal returns (uint256) {
        // Etape 1 : Acheter tokenA sur pool1 (moins cher) avec tokenB
        IERC20(tokenB).approve(dex, amountB);
        uint256 amountA = simpleDex.swapPool1(tokenB, amountB);
        
        // Etape 2 : Vendre tokenA sur pool2 (plus cher) pour tokenB
        IERC20(tokenA).approve(dex, amountA);
        uint256 amountBOut = simpleDex.swapPool2(tokenA, amountA);
        
        // Profit = amountBOut - amountB
        require(amountBOut > amountB, "Perte !");
        return amountBOut - amountB;
    }
    
    /**
     * @notice Arbitrage tokenA -> tokenB -> tokenA
     * @dev Achete A sur le pool moins cher, revend sur le pool cher
     */
    function _arbitrageBtoA(ISimpleDEX simpleDex, uint256 amountB) internal returns (uint256) {
        // Etape 1 : Acheter tokenA sur pool2 (moins cher) avec tokenB
        IERC20(tokenB).approve(dex, amountB);
        uint256 amountA = simpleDex.swapPool2(tokenB, amountB);
        
        // Etape 2 : Vendre tokenA sur pool1 (plus cher) pour tokenB
        IERC20(tokenA).approve(dex, amountA);
        uint256 amountBOut = simpleDex.swapPool1(tokenA, amountA);
        
        // Profit
        require(amountBOut > amountB, "Perte !");
        return amountBOut - amountB;
    }
    
    /**
     * @notice Simuler un arbitrage sans l'executer
     * @param amountIn Montant a tester
     * @return profitable Est-ce profitable ?
     * @return estimatedProfit Profit estime
     */
    function simulateArbitrage(uint256 amountIn) 
        external view returns (bool profitable, uint256 estimatedProfit) 
    {
        ISimpleDEX simpleDex = ISimpleDEX(dex);
        
        uint256 price1 = simpleDex.getPrice1();
        uint256 price2 = simpleDex.getPrice2();
        
        if (price1 < price2) {
            // Simuler : B -> A (pool1) -> B (pool2)
            uint256 amountA = simpleDex.getAmountOut(1, tokenB, amountIn);
            uint256 amountBOut = simpleDex.getAmountOut(2, tokenA, amountA);
            
            if (amountBOut > amountIn) {
                return (true, amountBOut - amountIn);
            }
        } else {
            // Simuler : B -> A (pool2) -> B (pool1)
            uint256 amountA = simpleDex.getAmountOut(2, tokenB, amountIn);
            uint256 amountBOut = simpleDex.getAmountOut(1, tokenA, amountA);
            
            if (amountBOut > amountIn) {
                return (true, amountBOut - amountIn);
            }
        }
        
        return (false, 0);
    }
    
    /**
     * @notice Deposer des tokens dans le bot pour l'arbitrage
     */
    function deposit(address token, uint256 amount) external onlyOwner {
        IERC20(token).transferFrom(msg.sender, address(this), amount);
    }
    
    /**
     * @notice Retirer les profits
     */
    function withdraw(address token) external onlyOwner {
        uint256 balance = IERC20(token).balanceOf(address(this));
        IERC20(token).transfer(owner, balance);
    }
    
    /**
     * @notice Voir les balances du bot
     */
    function getBalances() external view returns (uint256 balanceA, uint256 balanceB) {
        balanceA = IERC20(tokenA).balanceOf(address(this));
        balanceB = IERC20(tokenB).balanceOf(address(this));
    }
}
