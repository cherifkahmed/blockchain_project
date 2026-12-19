// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract BountyClaim {
    uint256 public constant REWARD = 1 ether;

    mapping(bytes32 => address) public finderOf;

    // hacker => empreinte => numero de bloc du commit
    mapping(address => mapping(bytes32 => uint256)) public commitBlock;

    function fund() external payable {}

    // ETAPE 1 : on publie seulement une empreinte cachee
    // empreinte = keccak256(abi.encode(findingHash, salt, adresseDuHacker))
    function commit(bytes32 commitment) external {
        require(commitBlock[msg.sender][commitment] == 0, "Already committed");
        commitBlock[msg.sender][commitment] = block.number;
    }

    // ETAPE 2 : on revele la faille, au moins un bloc plus tard
    function reveal(bytes32 findingHash, bytes32 salt) external {
        bytes32 commitment = keccak256(abi.encode(findingHash, salt, msg.sender));
        uint256 committedAt = commitBlock[msg.sender][commitment];

        require(committedAt != 0, "No commit");
        require(block.number > committedAt, "Too early");
        require(finderOf[findingHash] == address(0), "Already claimed");

        delete commitBlock[msg.sender][commitment];
        finderOf[findingHash] = msg.sender;

        (bool ok,) = msg.sender.call{value: REWARD}("");
        require(ok, "Payment failed");
    }
}

