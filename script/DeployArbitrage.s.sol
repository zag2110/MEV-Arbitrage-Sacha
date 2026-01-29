// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/SimpleDEX.sol";
import "../src/ArbitrageBot.sol";
import "../src/MockUSDC.sol";
import "../src/MockDAI.sol";

/**
 * @title DeployArbitrage
 * @notice Deploie le systeme complet d'arbitrage MEV
 */
contract DeployArbitrage is Script {
    
    // Adresses des tokens deployes
    address constant MOCK_USDC = 0xC75b20E45b9b2B06eE297E8568eE625D5B3cF9BC;
    address constant MOCK_DAI = 0xAd6185a9e91C5f5d9088D9AF83af771df3E0D4A9;
    
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);
        
        vm.startBroadcast(deployerPrivateKey);
        
        console.log("=== Deploiement du systeme d'arbitrage ===");
        console.log("Deployer:", deployer);
        
        // 1. Deployer le SimpleDEX
        console.log("\n1. Deploiement du SimpleDEX...");
        SimpleDEX dex = new SimpleDEX();
        console.log("SimpleDEX deploye a:", address(dex));
        
        // 2. Initialiser les tokens
        MockUSDC usdc = MockUSDC(MOCK_USDC);
        MockDAI dai = MockDAI(MOCK_DAI);
        
        // 3. Approuver le DEX
        console.log("\n2. Approbation des tokens...");
        dai.approve(address(dex), type(uint256).max);
        usdc.approve(address(dex), type(uint256).max);
        
        // 4. Initialiser Pool 1 (ratio 1:1)
        console.log("\n3. Initialisation du Pool 1 (ratio 1:1)...");
        uint256 pool1DAI = 10_000 * 10**18;    // 10,000 DAI
        uint256 pool1USDC = 10_000 * 10**6;    // 10,000 USDC
        dex.initializePool1(MOCK_DAI, MOCK_USDC, pool1DAI, pool1USDC);
        console.log("Pool 1 : 10,000 DAI + 10,000 USDC");
        console.log("Prix Pool 1 : 1 DAI = 1.00 USDC");
        
        // 5. Initialiser Pool 2 (ratio 1:1.05 pour creer un ecart)
        console.log("\n4. Initialisation du Pool 2 (ratio 1:1.05)...");
        uint256 pool2DAI = 10_000 * 10**18;    // 10,000 DAI
        uint256 pool2USDC = 10_500 * 10**6;    // 10,500 USDC (5% plus cher)
        dex.initializePool2(MOCK_DAI, MOCK_USDC, pool2DAI, pool2USDC);
        console.log("Pool 2 : 10,000 DAI + 10,500 USDC");
        console.log("Prix Pool 2 : 1 DAI = 1.05 USDC");
        
        // 6. Afficher les prix
        console.log("\n=== Verification des prix ===");
        uint256 price1 = dex.getPrice1();
        uint256 price2 = dex.getPrice2();
        uint256 spread = dex.getPriceSpread();
        
        console.log("Prix Pool 1:", price1 / 1e12, "USDC pour 1 DAI (scaled)");
        console.log("Prix Pool 2:", price2 / 1e12, "USDC pour 1 DAI (scaled)");
        //console.log("Spread:", spread, "basis points (", spread / 100, "%)");
        console.log("Spread:", spread, "basis points");
        console.log("Spread en %:", spread / 100);
        
        // 7. Deployer l'ArbitrageBot
        console.log("\n5. Deploiement de l'ArbitrageBot...");
        ArbitrageBot bot = new ArbitrageBot(address(dex), MOCK_DAI, MOCK_USDC);
        console.log("ArbitrageBot deploye a:", address(bot));
        
        // 8. Approvisionner le bot avec des USDC pour l'arbitrage
        console.log("\n6. Approvisionnement du bot...");
        uint256 botFunds = 1_000 * 10**6; // 1,000 USDC
        usdc.transfer(address(bot), botFunds);
        console.log("Bot approvisionne avec:", botFunds / 10**6, "USDC");
        
        // 9. Simuler un arbitrage
        console.log("\n7. Simulation d'un arbitrage...");
        uint256 testAmount = 100 * 10**6; // 100 USDC
        (bool profitable, uint256 estimatedProfit) = bot.simulateArbitrage(testAmount);
        
        if (profitable) {
            console.log("Arbitrage PROFITABLE !");
            console.log("Montant test:", testAmount / 10**6, "USDC");
            console.log("Profit estime:", estimatedProfit / 10**6, "USDC");
        } else {
            console.log("Arbitrage pas profitable avec ce montant");
        }
        
        vm.stopBroadcast();
        
        // 10. Recapitulatif
        console.log("\n=== DEPLOIEMENT TERMINE ===");
        console.log("SimpleDEX:", address(dex));
        console.log("ArbitrageBot:", address(bot));
        console.log("\nPool 1 prix: 1.00 USDC/DAI");
        console.log("Pool 2 prix: 1.05 USDC/DAI");
        console.log("Spread:", spread / 100, "%");
        console.log("\n>>> Pret pour l'arbitrage MEV ! <<<");
    }
}
