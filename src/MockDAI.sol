// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

//import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title MockDAI
 * @notice Token ERC20 simulant le DAI pour les tests sur Sepolia
 * @dev Utilise 18 decimals comme le vrai DAI (et ETH)
 */
contract MockDAI is ERC20, Ownable {
    
    /**
     * @notice Constructeur - Mint 1 million de tokens au déployeur
     */
    constructor() ERC20("Mock DAI", "mDAI") Ownable(msg.sender) {
        // Mint 1,000,000 DAI au déployeur
        // 1,000,000 * 10^18 (car 18 decimals comme ETH)
        _mint(msg.sender, 1_000_000 * 10**decimals());
    }
    
    /**
     * @notice Pas besoin d'override decimals() car ERC20 utilise 18 par défaut
     * @dev Le vrai DAI utilise 18 decimals
     */
    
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
     * @param amount Montant en tokens entiers (ex: 1000 = 1000 DAI)
     */
    function mintTokens(address to, uint256 amount) external onlyOwner {
        _mint(to, amount * 10**decimals());
    }
}
