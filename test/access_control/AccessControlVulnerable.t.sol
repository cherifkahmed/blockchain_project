// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import {BountyRegistry} from "../../src/vulnerable/BountyRegistry.sol";

contract AccessControlVulnerableTest is Test {
    BountyRegistry reg;
    address company = makeAddr("company");
    address attacker = makeAddr("attacker");

    function setUp() public {
        reg = new BountyRegistry();
        vm.deal(company, 10 ether);          // ETH fictifs pour l'entreprise
        vm.prank(company);
        reg.createProgram{value: 5 ether}(); // programme n°1, 5 ETH
    }

    function test_attackerCanCloseProgram() public {
        vm.prank(attacker);                  // l'attaquant appelle
        reg.closeProgram(1);

        (, , bool active) = reg.programs(1);
        assertFalse(active);                 // le programme est ferme : faille prouvee
    }

    function test_attackerCanChangeReward() public {
        vm.prank(attacker);
        reg.setReward(1, 0);

        (, uint256 reward, ) = reg.programs(1);
        assertEq(reward, 0);                 // la recompense est a 0 : faille prouvee
    }
}