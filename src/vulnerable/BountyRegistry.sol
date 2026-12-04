// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract BountyRegistry {
    struct Program {
        address owner;   // l'entreprise qui a cree le programme
        uint256 reward;  // recompense en wei
        bool active;     // programme ouvert ou ferme
    }

    uint256 public programCount;
    mapping(uint256 => Program) public programs;

    event ProgramCreated(uint256 indexed id, address indexed owner, uint256 reward);

    // L'entreprise cree un programme et depose des ETH
    function createProgram() external payable returns (uint256 id) {
        require(msg.value > 0, "Deposit required");
        id = ++programCount;
        programs[id] = Program(msg.sender, msg.value, true);
        emit ProgramCreated(id, msg.sender, msg.value);
    }

    // VULNERABLE : aucun controle d'acces
    function setReward(uint256 id, uint256 newReward) external {
        programs[id].reward = newReward;
    }

    // VULNERABLE : n'importe qui peut fermer le programme
    function closeProgram(uint256 id) external {
        programs[id].active = false;
    }
}