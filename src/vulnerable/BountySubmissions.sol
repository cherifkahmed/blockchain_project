// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract BountySubmissions {
    struct Report {
        address hunter; // le hacker qui a soumis
        uint256 programId; // le programme concerne
        bool approved; // valide par la plateforme ou non
    }

    address public admin;
    uint256 public reportCount;
    mapping(uint256 => Report) public reports;

    constructor() {
        admin = msg.sender;
    }

    // Un hacker soumet un rapport
    function submitReport(uint256 programId) external returns (uint256 id) {
        id = ++reportCount;
        reports[id] = Report(msg.sender, programId, false);
    }

    // VULNERABLE : authentification basee sur tx.origin
    function approveReport(uint256 id) external {
        require(tx.origin == admin, "Not admin");
        reports[id].approved = true;
    }
}

