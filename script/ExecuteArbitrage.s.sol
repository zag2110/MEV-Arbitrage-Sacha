// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/ArbitrageBot.sol";
import "../src/SimpleDEX.sol";

contract ExecuteArbitrage is Script {
    
    address constant SIMPLE_DEX = 0xB178C387Cdc36363B1912e6e75C5305c4cf5bD0d;
    address constant ARBITRAGE_BOT = 0x3fDe46D729B5D1a088aB84D5Ea44f4b3c1C92ACc;
    
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        
        vm.startBroadcast(deployerPrivateKey);
        
        console.log("=== EXECUTION DE L'ARBITRAGE MEV ===");
        
        SimpleDEX dex = SimpleDEX(SIMPLE_DEX);
        ArbitrageBot bot = ArbitrageBot(ARBITRAGE_BOT);
        
        // 1. Etat avant arbitrage
        console.log("\n--- AVANT ARBITRAGE ---");
        uint256 priceBefore1 = dex.getPrice1();
        uint256 priceBefore2 = dex.getPrice2();
        uint256 spreadBefore = dex.getPriceSpread();
        
        console.log("Prix Pool 1:", priceBefore1 / 1e12);
        console.log("Prix Pool 2:", priceBefore2 / 1e12);
        console.log("Spread (bp):", spreadBefore);
        console.log("Spread (%):", spreadBefore / 100);
        
        (uint256 balanceABefore, uint256 balanceBBefore) = bot.getBalances();
        console.log("Balance bot USDC:", balanceBBefore / 1e6);
        console.log("Balance bot DAI:", balanceABefore / 1e18);
        
        // 2. Executer l'arbitrage
        console.log("\n--- EXECUTION DE L'ARBITRAGE ---");
        uint256 amountToArbitrage = 100 * 10**6;
        console.log("Montant arbitrage:", amountToArbitrage / 1e6, "USDC");
        
        try bot.executeArbitrage(amountToArbitrage) returns (uint256 profit) {
            console.log("SUCCES ! Profit:", profit / 1e6, "USDC");
        } catch Error(string memory reason) {
            console.log("ECHEC:", reason);
        }
        
        // 3. Etat apres arbitrage
        console.log("\n--- APRES ARBITRAGE ---");
        uint256 priceAfter1 = dex.getPrice1();
        uint256 priceAfter2 = dex.getPrice2();
        uint256 spreadAfter = dex.getPriceSpread();
        
        console.log("Prix Pool 1:", priceAfter1 / 1e12);
        console.log("Prix Pool 2:", priceAfter2 / 1e12);
        console.log("Spread (bp):", spreadAfter);
        console.log("Spread (%):", spreadAfter / 100);
        
        (uint256 balanceAAfter, uint256 balanceBAfter) = bot.getBalances();
        console.log("Balance bot USDC:", balanceBAfter / 1e6);
        console.log("Balance bot DAI:", balanceAAfter / 1e18);
        
        // 4. Profit realise
        console.log("\n--- PROFIT REALISE ---");
        if (balanceBAfter > balanceBBefore) {
            uint256 profitUSDC = balanceBAfter - balanceBBefore;
            console.log("Profit USDC:", profitUSDC / 1e6);
            console.log("ROI (%):", (profitUSDC * 100) / amountToArbitrage);
        }
        
        if (balanceAAfter > balanceABefore) {
            uint256 profitDAI = balanceAAfter - balanceABefore;
            console.log("Profit DAI:", profitDAI / 1e18);
        }
        
        vm.stopBroadcast();
        
        console.log("\n=== ARBITRAGE MEV TERMINE ! ===");
    }
}
