// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import {BountyManager} from "../../src/secure/BountyManager.sol";

contract BountyManagerFixesTest is Test {
    BountyManager manager;
    address admin = makeAddr("admin");
    address company = makeAddr("company");
    address hunter = makeAddr("hunter");
    address hunter2 = makeAddr("hunter2");

    function setUp() public {
        manager = new BountyManager(admin);
        vm.deal(company, 20 ether);
    }

    // ---------- helpers ----------

    function _createProgram(uint256 pool, uint256 rewardPerReport) internal returns (uint256) {
        vm.prank(company);
        return manager.createProgram{value: pool}(rewardPerReport);
    }

    function _approvedReport(uint256 programId, address who) internal returns (uint256 reportId) {
        vm.prank(who);
        reportId = manager.submitReport(programId);
        vm.prank(admin);
        manager.approveReport(reportId);
    }

    function _commit(uint256 reportId, address who, bytes32 finding, bytes32 salt) internal {
        bytes32 commitment = keccak256(abi.encode(finding, salt, who));
        vm.prank(who);
        manager.commit(reportId, commitment);
    }

    // ---------- correction 1 : ETH plus bloque ----------

    function test_hunterPaidAfterProgramClosed() public {
        uint256 programId = _createProgram(5 ether, 1 ether);
        uint256 reportId = _approvedReport(programId, hunter);

        bytes32 finding = keccak256("finding");
        bytes32 salt = keccak256("salt");
        _commit(reportId, hunter, finding, salt);
        vm.roll(block.number + 1);

        vm.prank(company);
        manager.closeProgram(programId);

        vm.prank(hunter);
        manager.reveal(reportId, finding, salt);
        vm.prank(hunter);
        manager.withdrawReward();

        assertEq(hunter.balance, 1 ether);
    }

    function test_ownerRecoversUnusedPoolAfterClose() public {
        uint256 programId = _createProgram(5 ether, 1 ether);
        _approvedReport(programId, hunter); // 1 ETH reserve

        vm.prank(company);
        manager.closeProgram(programId);

        vm.prank(company);
        manager.withdrawUnusedPool(programId);

        assertEq(company.balance, 19 ether); // 20 - 5 + 4 recuperes

        (, uint256 pool, , uint256 reserved, ) = manager.programs(programId);
        assertEq(pool, 1 ether);
        assertEq(reserved, 1 ether);
        assertEq(address(manager).balance, 1 ether);
    }

    function test_cannotWithdrawPoolWhileActive() public {
        uint256 programId = _createProgram(5 ether, 1 ether);

        vm.prank(company);
        vm.expectRevert(BountyManager.ProgramStillActive.selector);
        manager.withdrawUnusedPool(programId);
    }

    function test_notOwnerCannotWithdrawPool() public {
        uint256 programId = _createProgram(5 ether, 1 ether);
        vm.prank(company);
        manager.closeProgram(programId);

        address attacker = makeAddr("attacker");
        vm.prank(attacker);
        vm.expectRevert(BountyManager.NotOwner.selector);
        manager.withdrawUnusedPool(programId);
    }

    // ---------- correction 2 : pas de sur-engagement ----------

    function test_adminCannotOverApprove() public {
        uint256 programId = _createProgram(2 ether, 1 ether);
        _approvedReport(programId, hunter);
        _approvedReport(programId, hunter2);

        vm.prank(hunter);
        uint256 reportId3 = manager.submitReport(programId);

        vm.prank(admin);
        vm.expectRevert(BountyManager.InsufficientRewardPool.selector);
        manager.approveReport(reportId3);
    }

    // ---------- correction 3 : unicite par programme ----------

    function test_sameFindingAllowedInTwoPrograms() public {
        uint256 p1 = _createProgram(5 ether, 1 ether);
        uint256 p2 = _createProgram(5 ether, 1 ether);
        uint256 r1 = _approvedReport(p1, hunter);
        uint256 r2 = _approvedReport(p2, hunter2);

        bytes32 finding = keccak256("SQL injection");
        bytes32 salt1 = keccak256("salt1");
        bytes32 salt2 = keccak256("salt2");
        _commit(r1, hunter, finding, salt1);
        _commit(r2, hunter2, finding, salt2);
        vm.roll(block.number + 1);

        vm.prank(hunter);
        manager.reveal(r1, finding, salt1);
        vm.prank(hunter2);
        manager.reveal(r2, finding, salt2);

        assertEq(manager.rewards(hunter), 1 ether);
        assertEq(manager.rewards(hunter2), 1 ether);
    }

    function test_sameFindingBlockedInSameProgram() public {
        uint256 p = _createProgram(5 ether, 1 ether);
        uint256 r1 = _approvedReport(p, hunter);
        uint256 r2 = _approvedReport(p, hunter2);

        bytes32 finding = keccak256("SQL injection");
        bytes32 salt1 = keccak256("salt1");
        bytes32 salt2 = keccak256("salt2");
        _commit(r1, hunter, finding, salt1);
        _commit(r2, hunter2, finding, salt2);
        vm.roll(block.number + 1);

        vm.prank(hunter);
        manager.reveal(r1, finding, salt1);

        vm.prank(hunter2);
        vm.expectRevert(BountyManager.FindingAlreadyPaid.selector);
        manager.reveal(r2, finding, salt2);
    }
}