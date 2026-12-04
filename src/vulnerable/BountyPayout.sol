// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract BountyPayout {
    // recompense due a chaque hacker (en wei)
    mapping(address => uint256) public rewards;

    // L'entreprise depose la recompense d'un hacker
    function depositReward(address hunter) external payable {
        require(msg.value > 0, "Deposit required");
        rewards[hunter] += msg.value;
    }

    // VULNERABLE : on envoie l'argent AVANT de mettre le solde a 0
    function withdrawReward() external {
        uint256 amount = rewards[msg.sender];
        require(amount > 0, "No reward");

        (bool ok, ) = msg.sender.call{value: amount}(""); // 1. interaction
        require(ok, "Transfer failed");

        rewards[msg.sender] = 0;                          // 2. effet (trop tard)
    }
}

