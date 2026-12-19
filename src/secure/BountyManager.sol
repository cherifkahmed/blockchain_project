// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract BountyManager {
    enum ReportState { Pending, Approved, Paid, Rejected }

    struct Program {
        address owner;
        uint256 rewardPool;       // ETH encore detenus pour ce programme
        uint256 rewardPerReport;
        uint256 reserved;         // ETH promis a des rapports approuves, pas encore payes
        bool active;
    }

    struct Report {
        address hunter;
        uint256 programId;
        uint256 approvedReward;
        ReportState state;
    }

    address public immutable admin;
    uint256 public programCount;
    uint256 public reportCount;

    mapping(uint256 => Program) public programs;
    mapping(uint256 => Report) public reports;
    mapping(address => mapping(bytes32 => uint256)) public commitBlock;
    // CORRECTION 3 : unicite de la faille PAR programme (et non globale)
    mapping(uint256 => mapping(bytes32 => address)) public finderOf;
    mapping(address => uint256) public rewards;

    event ProgramCreated(uint256 indexed programId, address indexed owner, uint256 rewardPool, uint256 rewardPerReport);
    event ProgramClosed(uint256 indexed programId);
    event PoolWithdrawn(uint256 indexed programId, address indexed owner, uint256 amount);
    event RewardUpdated(uint256 indexed programId, uint256 rewardPerReport);
    event ReportSubmitted(uint256 indexed reportId, uint256 indexed programId, address indexed hunter);
    event ReportApproved(uint256 indexed reportId, uint256 approvedReward);
    event ReportRejected(uint256 indexed reportId);
    event FindingCommitted(uint256 indexed reportId, address indexed hunter, bytes32 commitment);
    event FindingPaid(uint256 indexed reportId, bytes32 indexed findingHash, address indexed hunter, uint256 reward);
    event RewardWithdrawn(address indexed hunter, uint256 amount);

    error InvalidAdmin();
    error NotAdmin();
    error NotOwner();
    error ProgramNotActive();
    error ProgramStillActive();
    error InvalidReport();
    error InvalidReward();
    error AlreadyCommitted();
    error TooEarly();
    error NoCommitment();
    error FindingAlreadyPaid();
    error InsufficientRewardPool();
    error NoReward();
    error TransferFailed();

    constructor(address _admin) {
        if (_admin == address(0)) revert InvalidAdmin();
        admin = _admin;
    }

    modifier onlyAdmin() {
        if (msg.sender != admin) revert NotAdmin();
        _;
    }

    modifier onlyProgramOwner(uint256 programId) {
        if (msg.sender != programs[programId].owner) revert NotOwner();
        _;
    }

    function createProgram(uint256 rewardPerReport) external payable returns (uint256 programId) {
        if (msg.value == 0) revert InvalidReward();
        if (rewardPerReport == 0 || rewardPerReport > msg.value) revert InvalidReward();

        programId = ++programCount;
        programs[programId] = Program(msg.sender, msg.value, rewardPerReport, 0, true);
        emit ProgramCreated(programId, msg.sender, msg.value, rewardPerReport);
    }

    function setReward(uint256 programId, uint256 rewardPerReport)
        external
        onlyProgramOwner(programId)
    {
        if (!programs[programId].active) revert ProgramNotActive();
        if (rewardPerReport == 0 || rewardPerReport > programs[programId].rewardPool) {
            revert InvalidReward();
        }
        programs[programId].rewardPerReport = rewardPerReport;
        emit RewardUpdated(programId, rewardPerReport);
    }

    function closeProgram(uint256 programId) external onlyProgramOwner(programId) {
        if (!programs[programId].active) revert ProgramNotActive();
        programs[programId].active = false;
        emit ProgramClosed(programId);
    }

    // CORRECTION 1 : l'entreprise recupere ce qui n'est pas promis a des hackers
    function withdrawUnusedPool(uint256 programId) external onlyProgramOwner(programId) {
        Program storage program = programs[programId];
        if (program.active) revert ProgramStillActive();

        uint256 amount = program.rewardPool - program.reserved;
        if (amount == 0) revert NoReward();

        program.rewardPool -= amount; // effet avant interaction

        (bool ok,) = msg.sender.call{value: amount}("");
        if (!ok) revert TransferFailed();

        emit PoolWithdrawn(programId, msg.sender, amount);
    }

    function submitReport(uint256 programId) external returns (uint256 reportId) {
        if (!programs[programId].active) revert ProgramNotActive();

        reportId = ++reportCount;
        reports[reportId] = Report(msg.sender, programId, 0, ReportState.Pending);
        emit ReportSubmitted(reportId, programId, msg.sender);
    }

    function approveReport(uint256 reportId) external onlyAdmin {
        Report storage report = reports[reportId];
        if (report.hunter == address(0)) revert InvalidReport();
        if (report.state != ReportState.Pending) revert InvalidReport();

        Program storage program = programs[report.programId];
        if (!program.active) revert ProgramNotActive();

        // CORRECTION 2 : on ne promet jamais plus que ce que le pool peut payer
        if (program.rewardPool - program.reserved < program.rewardPerReport) {
            revert InsufficientRewardPool();
        }

        program.reserved += program.rewardPerReport;
        report.approvedReward = program.rewardPerReport;
        report.state = ReportState.Approved;
        emit ReportApproved(reportId, report.approvedReward);
    }

    function rejectReport(uint256 reportId) external onlyAdmin {
        Report storage report = reports[reportId];
        if (report.hunter == address(0)) revert InvalidReport();
        if (report.state != ReportState.Pending) revert InvalidReport();

        report.state = ReportState.Rejected;
        emit ReportRejected(reportId);
    }

    function commit(uint256 reportId, bytes32 commitment) external {
        Report storage report = reports[reportId];
        if (report.hunter != msg.sender) revert InvalidReport();
        if (report.state != ReportState.Approved) revert InvalidReport();
        if (commitBlock[msg.sender][commitment] != 0) revert AlreadyCommitted();

        commitBlock[msg.sender][commitment] = block.number;
        emit FindingCommitted(reportId, msg.sender, commitment);
    }

    function reveal(uint256 reportId, bytes32 findingHash, bytes32 salt) external {
        Report storage report = reports[reportId];
        if (report.hunter != msg.sender) revert InvalidReport();
        if (report.state != ReportState.Approved) revert InvalidReport();
        if (finderOf[report.programId][findingHash] != address(0)) revert FindingAlreadyPaid();

        bytes32 commitment = keccak256(abi.encode(findingHash, salt, msg.sender));
        uint256 committedAt = commitBlock[msg.sender][commitment];
        if (committedAt == 0) revert NoCommitment();
        if (block.number <= committedAt) revert TooEarly();

        Program storage program = programs[report.programId];
        uint256 reward = report.approvedReward;
        if (reward == 0) revert InvalidReward();

        // Un rapport approuve reste payable meme si le programme est ferme
        delete commitBlock[msg.sender][commitment];
        report.state = ReportState.Paid;
        finderOf[report.programId][findingHash] = msg.sender;
        program.reserved -= reward;
        program.rewardPool -= reward;
        rewards[msg.sender] += reward;

        emit FindingPaid(reportId, findingHash, msg.sender, reward);
    }

    function withdrawReward() external {
        uint256 amount = rewards[msg.sender];
        if (amount == 0) revert NoReward();

        rewards[msg.sender] = 0; // CORRECTION 4 : un revert annule deja tout, plus de ligne de restauration

        (bool ok,) = msg.sender.call{value: amount}("");
        if (!ok) revert TransferFailed();

        emit RewardWithdrawn(msg.sender, amount);
    }
}