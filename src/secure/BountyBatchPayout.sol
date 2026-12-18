
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract BountyBatchPayout {
    mapping(address => uint256) public rewards;

    function depositReward(address hunter) external payable {
        require(msg.value > 0, "Deposit required");
        rewards[hunter] += msg.value;
    }

    // CORRIGE : pattern "pull payment", chaque hacker retire SA recompense
    function withdrawReward() external {
        uint256 amount = rewards[msg.sender];
        require(amount > 0, "No reward");

        rewards[msg.sender] = 0; // effet avant interaction

        (bool ok, ) = msg.sender.call{value: amount}("");
        require(ok, "Transfer failed");
    }
}
