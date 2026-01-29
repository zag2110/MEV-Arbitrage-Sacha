// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/MockUSDC.sol";
import "../src/MockDAI.sol";
import "../src/SimpleDEX.sol";
import "../src/ArbitrageBot.sol";

/**
 * @title ArbitrageTest
 * @notice Tests complets pour le système d'arbitrage MEV
 */
contract ArbitrageTest is Test {
    MockUSDC public usdc;
    MockDAI public dai;
    SimpleDEX public dex;
    ArbitrageBot public bot;
    
    address public deployer;
    address public user;
    
    function setUp() public {
        deployer = address(this);
        user = address(0x1234);
        
        // Déployer les tokens
        usdc = new MockUSDC();
        dai = new MockDAI();
        
        // Déployer le DEX
        dex = new SimpleDEX();
        
        // Approuver le DEX
        dai.approve(address(dex), type(uint256).max);
        usdc.approve(address(dex), type(uint256).max);
        
        // Initialiser Pool 1 (ratio 1:1)
        uint256 pool1DAI = 10_000 * 10**18;
        uint256 pool1USDC = 10_000 * 10**6;
        dex.initializePool1(address(dai), address(usdc), pool1DAI, pool1USDC);
        
        // Initialiser Pool 2 (ratio 1:1.05)
        uint256 pool2DAI = 10_000 * 10**18;
        uint256 pool2USDC = 10_500 * 10**6;
        dex.initializePool2(address(dai), address(usdc), pool2DAI, pool2USDC);
        
        // Déployer le bot
        bot = new ArbitrageBot(address(dex), address(dai), address(usdc));
        
        // Approvisionner le bot
        usdc.transfer(address(bot), 1_000 * 10**6);
    }
    
    // ==================== TESTS DES TOKENS ====================
    
    function testTokensDeployed() public {
        assertEq(usdc.name(), "Mock USDC");
        assertEq(dai.name(), "Mock DAI");
        assertEq(usdc.decimals(), 6);
        assertEq(dai.decimals(), 18);
    }
    
    function testTokensInitialSupply() public {
        assertEq(usdc.totalSupply(), 1_000_000 * 10**6);
        assertEq(dai.totalSupply(), 1_000_000 * 10**18);
    }
    
    // ==================== TESTS DU DEX ====================
    
    function testPoolsInitialized() public {
        (address tokenA1, address tokenB1, uint256 reserveA1, uint256 reserveB1, uint256 k1) = dex.pool1();
        assertEq(reserveA1, 10_000 * 10**18);
        assertEq(reserveB1, 10_000 * 10**6);
        
        (address tokenA2, address tokenB2, uint256 reserveA2, uint256 reserveB2, uint256 k2) = dex.pool2();
        assertEq(reserveA2, 10_000 * 10**18);
        assertEq(reserveB2, 10_500 * 10**6);
    }
    
    function testPriceSpread() public {
        uint256 spread = dex.getPriceSpread();
        // Spread initial devrait être d'environ 500 basis points (5%)
        assertGt(spread, 450);
        assertLt(spread, 550);
    }
    
    function testSwapPool1() public {
        uint256 amountIn = 100 * 10**6; // 100 USDC
        
        uint256 daiBalanceBefore = dai.balanceOf(deployer);
        
        dex.swapPool1(address(usdc), amountIn);
        
        uint256 daiBalanceAfter = dai.balanceOf(deployer);
        uint256 daiReceived = daiBalanceAfter - daiBalanceBefore;
        
        // Devrait recevoir environ 98.7 DAI (avec fees 0.3% et impact de prix)
        assertGt(daiReceived, 98 * 10**18);
        assertLt(daiReceived, 100 * 10**18);
    }
    
    // ==================== TESTS DU BOT ====================
    
    function testBotHasFunds() public {
        (uint256 balanceA, uint256 balanceB) = bot.getBalances();
        assertEq(balanceB, 1_000 * 10**6); // 1000 USDC
        assertEq(balanceA, 0); // 0 DAI
    }
    
    function testSimulateArbitrage() public {
        uint256 testAmount = 100 * 10**6; // 100 USDC
        
        (bool profitable, uint256 estimatedProfit) = bot.simulateArbitrage(testAmount);
        
        assertTrue(profitable);
        assertGt(estimatedProfit, 0);
        
        // Profit devrait être d'environ 1-2 USDC
        assertGt(estimatedProfit, 1 * 10**6);
        assertLt(estimatedProfit, 5 * 10**6);
    }
    
    function testExecuteArbitrageProfitable() public {
        uint256 testAmount = 100 * 10**6; // 100 USDC
        
        (, uint256 balanceBefore) = bot.getBalances();
        
        uint256 profit = bot.executeArbitrage(testAmount);
        
        (, uint256 balanceAfter) = bot.getBalances();
        
        // Le bot devrait avoir plus d'USDC qu'avant
        assertGt(balanceAfter, balanceBefore);
        
        // Le profit devrait être positif
        assertGt(profit, 0);
        
        // La différence de balance devrait correspondre au profit
        assertEq(balanceAfter - balanceBefore, profit);
    }
    
    function testArbitrageReducesSpread() public {
        uint256 spreadBefore = dex.getPriceSpread();
        
        uint256 testAmount = 100 * 10**6;
        bot.executeArbitrage(testAmount);
        
        uint256 spreadAfter = dex.getPriceSpread();
        
        // Le spread devrait être réduit après l'arbitrage
        assertLt(spreadAfter, spreadBefore);
    }
    
    function testArbitrageWithSmallAmount() public {
        uint256 testAmount = 10 * 10**6; // 10 USDC
        
        (bool profitable, uint256 estimatedProfit) = bot.simulateArbitrage(testAmount);
        
        // Même avec un petit montant, devrait être profitable
        assertTrue(profitable);
        assertGt(estimatedProfit, 0);
    }
    
    function testArbitrageWithLargeAmount() public {
        uint256 testAmount = 500 * 10**6; // 500 USDC
        
        (bool profitable, uint256 estimatedProfit) = bot.simulateArbitrage(testAmount);
        
        // Un montant trop important pourrait ne pas être profitable à cause du slippage
        // On teste juste que ça ne revert pas
        if (profitable) {
            assertGt(estimatedProfit, 0);
        }
    }
    
    function testCannotArbitrageWithoutFunds() public {
        // Créer un nouveau bot sans fonds
        ArbitrageBot emptyBot = new ArbitrageBot(address(dex), address(dai), address(usdc));
        
        uint256 testAmount = 100 * 10**6;
        
        // Devrait revert car pas assez de fonds
        vm.expectRevert();
        emptyBot.executeArbitrage(testAmount);
    }
    
    function testMultipleArbitrages() public {
        uint256 testAmount = 50 * 10**6; // 50 USDC
        
        // Premier arbitrage
        uint256 profit1 = bot.executeArbitrage(testAmount);
        assertGt(profit1, 0);
        
        // Le spread devrait être réduit, donc le deuxième arbitrage moins profitable
        uint256 profit2 = bot.executeArbitrage(testAmount);
        
        // Le deuxième profit devrait être inférieur au premier
        assertLt(profit2, profit1);
    }
    
    // ==================== TESTS DE SÉCURITÉ ====================
    
    function testCannotInitializePoolTwice() public {
        vm.expectRevert();
        dex.initializePool1(address(dai), address(usdc), 1000, 1000);
    }
    
    function testCannotSwapWithZeroAmount() public {
        vm.expectRevert();
        dex.swapPool1(address(usdc), 0);
    }
}
