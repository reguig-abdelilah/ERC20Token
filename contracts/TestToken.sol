// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/Pausable.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol";

/**
 * @title TestToken
 * @dev ERC20 token for testing DEX and staking platforms
 * Features:
 * - Mintable by owner (for faucet functionality)
 * - Burnable (users can burn their tokens)
 * - Pausable (emergency stop functionality)
 * - Initial supply minted to deployer
 */
contract TestToken is ERC20, Ownable, Pausable, ERC20Burnable {
    
    // Maximum supply limit (optional safety feature)
    uint256 public constant MAX_SUPPLY = 100_000_000 * 10**18; // 100 million tokens
    
    // Events
    event TokensMinted(address indexed to, uint256 amount);
    event MaxSupplyUpdated(uint256 newMaxSupply);
    
    /**
     * @dev Constructor that gives msg.sender all of initial supply
     * @param name The name of the token
     * @param symbol The symbol of the token
     */
    constructor( string memory name, string memory symbol) ERC20(name, symbol) Ownable(msg.sender) {
        // Mint initial supply to deployer (1 million tokens)
        uint256 initialSupply = 1_000_000 * 10**decimals();
        _mint(msg.sender, initialSupply);
    }
    
    /**
     * @dev Creates `amount` new tokens for `to`
     * Requirements:
     * - the caller must be the owner
     * - the contract must not be paused
     * - total supply after minting must not exceed MAX_SUPPLY
     * @param to The address that will receive the minted tokens
     * @param amount The amount of tokens to mint
     */
    function mint(address to, uint256 amount) public onlyOwner whenNotPaused {
        require(to != address(0), "mint to zero address");
        //require(to != address(0), string.concat(name(), ": mint to zero address"));
        require(amount > 0, "mint amount must be greater than 0");
        require(
            totalSupply() + amount <= MAX_SUPPLY,
            "minting would exceed max supply"
        );
        
        _mint(to, amount);
        emit TokensMinted(to, amount);
    }
    
    /**
     * @dev Batch mint to multiple addresses
     * @param recipients Array of addresses to mint tokens to
     * @param amounts Array of amounts to mint to each address
     */
    function batchMint(
        address[] calldata recipients,
        uint256[] calldata amounts
    ) external onlyOwner whenNotPaused {
        require(
            recipients.length == amounts.length,
            "recipients and amounts length mismatch"
        );
        require(recipients.length <= 100, "too many recipients. Max is 100 recipients");
        
        uint256 totalAmount = 0;
        for (uint256 i = 0; i < amounts.length; i++) {
            totalAmount += amounts[i];
        }
        
        require(
            totalSupply() + totalAmount <= MAX_SUPPLY,
            "batch minting would exceed max supply"
        );
        
        for (uint256 i = 0; i < recipients.length; i++) {
            require(recipients[i] != address(0), "mint to zero address");
            require(amounts[i] > 0, "mint amount must be greater than 0");
            _mint(recipients[i], amounts[i]);
            emit TokensMinted(recipients[i], amounts[i]);
        }
    }
    
    /**
     * @dev Pauses all token transfers
     * Requirements: caller must be the owner
     */
    function pause() public onlyOwner {
        _pause();
    }
    
    /**
     * @dev Unpauses all token transfers
     * Requirements: caller must be the owner
     */
    function unpause() public onlyOwner {
        _unpause();
    }
    
    /**
     * @dev Returns the number of decimals used to get its user representation
     * For example, if `decimals` equals `2`, a balance of `505` tokens should
     * be displayed to a user as `5.05` (`505 / 10 ** 2`)
     */
    function decimals() public pure override returns (uint8) {
        return 18;
    }
    
    /**
     * @dev Hook that is called before any transfer of tokens
     * This includes minting and burning
     */
    function _update(
        address from,
        address to,
        uint256 amount
    ) internal override whenNotPaused {
        super._update(from, to, amount);
    }
    
    /**
     * @dev Emergency function to recover any ERC20 tokens sent to this contract
     * @param token The token contract address
     * @param amount The amount to recover
     */
    function recoverERC20(address token, uint256 amount) external onlyOwner {
        require(token != address(0), "token address cannot be zero");
        require(token != address(this), "cannot recover own tokens");
        
        IERC20(token).transfer(owner(), amount);
    }
    
    /**
     * @dev Emergency function to recover ETH sent to this contract
     */
    function recoverETH() external onlyOwner {
        uint256 balance = address(this).balance;
        require(balance > 0, "no ETH to recover");
        
        (bool success, ) = payable(owner()).call{value: balance}("");
        require(success, "ETH recovery failed");
    }
    
    /**
     * @dev Get basic token information
     * @return tokenName The name of the token
     * @return tokenSymbol The symbol of the token
     * @return tokenDecimals The number of decimals
     * @return tokenTotalSupply The total supply
     * @return tokenMaxSupply The maximum supply
     */
    function getTokenInfo() 
        external 
        view 
        returns (
            string memory tokenName,
            string memory tokenSymbol,
            uint8 tokenDecimals,
            uint256 tokenTotalSupply,
            uint256 tokenMaxSupply
        ) 
    {
        return (
            name(),
            symbol(),
            decimals(),
            totalSupply(),
            MAX_SUPPLY
        );
    }
}