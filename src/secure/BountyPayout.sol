// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract BountyPayout {
    mapping(address => uint256) public rewards;

    function depositReward(address hunter) external payable {
        require(msg.value > 0, "Deposit required");
        rewards[hunter] += msg.value;
    }

    // CORRIGE : pattern Checks-Effects-Interactions
    function withdrawReward() external {
        uint256 amount = rewards[msg.sender];
        require(amount > 0, "No reward");        // 1. Checks

        rewards[msg.sender] = 0;                 // 2. Effects : solde a 0 AVANT l'envoi

        (bool ok, ) = msg.sender.call{value: amount}(""); // 3. Interactions
        require(ok, "Transfer failed");
    }
}


