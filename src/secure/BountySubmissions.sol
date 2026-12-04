// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract BountySubmissions {
    struct Report {
        address hunter;
        uint256 programId;
        bool approved;
    }

    address public admin;
    uint256 public reportCount;
    mapping(uint256 => Report) public reports;

    constructor() {
        admin = msg.sender;
    }

    function submitReport(uint256 programId) external returns (uint256 id) {
        id = ++reportCount;
        reports[id] = Report(msg.sender, programId, false);
    }

    // CORRIGE : on verifie l'appelant direct (msg.sender)
    function approveReport(uint256 id) external {
        require(msg.sender == admin, "Not admin");
        reports[id].approved = true;
    }
}

