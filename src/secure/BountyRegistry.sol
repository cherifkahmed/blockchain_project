// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract BountyRegistry {
    struct Program {
        address owner;
        uint256 reward;
        bool active;
    }

    uint256 public programCount;
    mapping(uint256 => Program) public programs;

    error NotOwner();

    event ProgramCreated(uint256 indexed id, address indexed owner, uint256 reward);

    // CORRECTION : seul le proprietaire du programme passe
    modifier onlyProgramOwner(uint256 id) {
        if (msg.sender != programs[id].owner) revert NotOwner();
        _;
    }

    function createProgram() external payable returns (uint256 id) {
        require(msg.value > 0, "Deposit required");
        id = ++programCount;
        programs[id] = Program(msg.sender, msg.value, true);
        emit ProgramCreated(id, msg.sender, msg.value);
    }

    function setReward(uint256 id, uint256 newReward) external onlyProgramOwner(id) {
        programs[id].reward = newReward;
    }

    function closeProgram(uint256 id) external onlyProgramOwner(id) {
        programs[id].active = false;
    }
}