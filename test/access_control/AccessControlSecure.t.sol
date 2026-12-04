// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import {BountyRegistry} from "../../src/secure/BountyRegistry.sol";

contract AccessControlSecureTest is Test {
    BountyRegistry reg;
    address company = makeAddr("company");
    address attacker = makeAddr("attacker");

    function setUp() public {
        reg = new BountyRegistry();
        vm.deal(company, 10 ether);
        vm.prank(company);
        reg.createProgram{value: 5 ether}();
    }

    function test_attackerCannotCloseProgram() public {
        vm.prank(attacker);
        vm.expectRevert(BountyRegistry.NotOwner.selector);
        reg.closeProgram(1);
    }

    function test_attackerCannotChangeReward() public {
        vm.prank(attacker);
        vm.expectRevert(BountyRegistry.NotOwner.selector);
        reg.setReward(1, 0);
    }

    function test_ownerCanCloseProgram() public {
        vm.prank(company);
        reg.closeProgram(1);

        (, , bool active) = reg.programs(1);
        assertFalse(active);
    }
}