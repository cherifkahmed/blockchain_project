// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract BountyBatchPayout {
    address[] public hunters;
    mapping(address => uint256) public rewards;

    // L'entreprise depose la recompense d'un hacker
    function depositReward(address hunter) external payable {
        require(msg.value > 0, "Deposit required");
        if (rewards[hunter] == 0) {
            hunters.push(hunter);
        }
        rewards[hunter] += msg.value;
    }

    // VULNERABLE : paiement "push" de tous les hackers dans une boucle
    function payAll() external {
        for (uint256 i = 0; i < hunters.length; i++) {
            address hunter = hunters[i];
            uint256 amount = rewards[hunter];
            rewards[hunter] = 0;

            (bool ok, ) = hunter.call{value: amount}("");
            require(ok, "Payment failed"); // un seul echec annule TOUT
        }
    }
}

