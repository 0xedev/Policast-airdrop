// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract SecureFaucet is Ownable {
    IERC20 public immutable token;
    uint256 public claimAmount;
    mapping(address => bool) public hasClaimed; 

    event Claimed(address indexed user, uint256 amount);
    event Deposit(address indexed from, uint256 amount);

    constructor(address _token, uint256 _claimAmount) {
        token = IERC20(_token);
        claimAmount = _claimAmount;
    }

    function deposit(uint256 amount) external onlyOwner {
        require(token.transferFrom(msg.sender, address(this), amount), "Deposit failed");
        emit Deposit(msg.sender, amount);
    }

    function setClaimAmount(uint256 amount) external onlyOwner {
        claimAmount = amount;
    }

    function claim() external {
        require(!hasClaimed[msg.sender], "Already claimed");
        require(token.balanceOf(address(this)) >= claimAmount, "Faucet empty");
        hasClaimed[msg.sender] = true;
        require(token.transfer(msg.sender, claimAmount), "Transfer failed");
        emit Claimed(msg.sender, claimAmount);
    }
}