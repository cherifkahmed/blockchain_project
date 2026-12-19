// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract BountyClaim {
    uint256 public constant REWARD = 1 ether;

    // hash de la faille => hacker qui l'a declaree en premier
    mapping(bytes32 => address) public finderOf;

    // L'entreprise alimente la cagnotte
    function fund() external payable {}

    // VULNERABLE : le premier a declarer le hash gagne, et le hash est visible dans le mempool
    function claim(bytes32 findingHash) external {
        require(finderOf[findingHash] == address(0), "Already claimed");
        finderOf[findingHash] = msg.sender;

        (bool ok, ) = msg.sender.call{value: REWARD}("");
        require(ok, "Payment failed");
    }
}