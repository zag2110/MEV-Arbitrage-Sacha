// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/MockUSDC.sol";
import "../src/MockDAI.sol";

contract DeployTokens is Script {
    
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        
        vm.startBroadcast(deployerPrivateKey);
        
        console.log("=== Deploiement des tokens sur Sepolia ===");
        console.log("Deployer:", vm.addr(deployerPrivateKey));
        
        console.log("\n1. Deploiement de MockUSDC...");
        MockUSDC usdc = new MockUSDC();
        console.log("MockUSDC deploye a:", address(usdc));
        console.log("Supply initial:", usdc.totalSupply() / 10**usdc.decimals(), "USDC");
        
        console.log("\n2. Deploiement de MockDAI...");
        MockDAI dai = new MockDAI();
        console.log("MockDAI deploye a:", address(dai));
        console.log("Supply initial:", dai.totalSupply() / 10**dai.decimals(), "DAI");
        
        vm.stopBroadcast();
        
        console.log("\n=== Deploiement termine ! ===");
        console.log("MockUSDC:", address(usdc));
        console.log("MockDAI:", address(dai));
        console.log("\n>>> SAUVEGARDE CES ADRESSES <<<");
    }
}
