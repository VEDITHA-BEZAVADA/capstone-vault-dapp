// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

contract SecureVault is Ownable, ReentrancyGuard {
    mapping(address => uint256) public balances;
    mapping(address => uint256) public bonusBalances;
    uint256 public totalDeposits;
    bool public paused;

    event Deposited(address indexed user, uint256 amount);
    event Withdrawn(address indexed user, uint256 amount);
    event BonusCredited(uint256 totalBonus);
    event BonusClaimed(address indexed user, uint256 amount);

    constructor() Ownable(msg.sender) {}

    function deposit() external payable {
        require(!paused, "Vault paused");
        require(msg.value > 0, "Zero deposit");
        balances[msg.sender] += msg.value;
        totalDeposits += msg.value;
        emit Deposited(msg.sender, msg.value);
    }

    function withdraw() external nonReentrant {
        require(!paused, "Vault paused");
        uint256 amount = balances[msg.sender];
        require(amount > 0, "Zero balance");

        balances[msg.sender] = 0;
        totalDeposits -= amount;

        (bool ok, ) = msg.sender.call{value: amount}("");
        require(ok, "Transfer failed");
        emit Withdrawn(msg.sender, amount);
    }

    function setPaused(bool _paused) external onlyOwner {
        paused = _paused;
    }

    function creditUserBonus(address user, uint256 amount) external payable onlyOwner {
        require(msg.value == amount, "ETH mismatch");
        bonusBalances[user] += amount;
        emit BonusCredited(amount);
    }

    function claimBonus() external nonReentrant {
        uint256 reward = bonusBalances[msg.sender];
        require(reward > 0, "No bonus available");

        bonusBalances[msg.sender] = 0;
        (bool ok, ) = msg.sender.call{value: reward}("");
        require(ok, "Bonus claim failed");
        emit BonusClaimed(msg.sender, reward);
    }

    function emergencySweep(address payable to) external onlyOwner nonReentrant {
        require(to != address(0), "Zero address");
        uint256 balance = address(this).balance;
        require(balance > 0, "Nothing to sweep");

        (bool ok, ) = to.call{value: balance}("");
        require(ok, "Sweep transfer failed");
    }
}
