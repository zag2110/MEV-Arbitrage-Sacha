// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title MockUSDC
 * @notice Token ERC20 simulant l'USDC pour les tests sur Sepolia
 * @dev Utilise 6 decimals comme le vrai USDC
 */
contract MockUSDC is ERC20, Ownable {
    
    /**
     * @notice Constructeur - Mint 1 million de tokens au déployeur
     */
    constructor() ERC20("Mock USDC", "mUSDC") Ownable(msg.sender) {
        // Mint 1,000,000 USDC au déployeur
        // 1,000,000 * 10^6 (car 6 decimals)
        _mint(msg.sender, 1_000_000 * 10**decimals());
    }
    
    /**
     * @notice Override decimals pour correspondre au vrai USDC (6 decimals)
     * @dev Le vrai USDC utilise 6 decimals, pas 18
     */
    function decimals() public pure override returns (uint8) {
        return 6;
    }
    
    /**
     * @notice Mint de nouveaux tokens (utile pour les tests)
     * @param to Adresse qui recevra les tokens
     * @param amount Montant à mint (en unités de base, pas en tokens entiers)
     */
    function mint(address to, uint256 amount) external onlyOwner {
        _mint(to, amount);
    }
    
    /**
     * @notice Mint une quantité en tokens "lisibles" (avec decimals)
     * @param to Adresse qui recevra les tokens
     * @param amount Montant en tokens entiers (ex: 1000 = 1000 USDC)
     */
    function mintTokens(address to, uint256 amount) external onlyOwner {
        _mint(to, amount * 10**decimals());
    }
}
