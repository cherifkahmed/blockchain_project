
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import {BountyBatchPayout} from "../../src/secure/BountyBatchPayout.sol";

contract RevertingHunterSecure {
    receive() external payable {
        revert("I refuse your ETH");
    }
}

contract DenialOfServiceSecureTest is Test {
    BountyBatchPayout payout;
    RevertingHunterSecure attacker;

    address company = makeAddr("company");
    address alice = makeAddr("alice");
    address bob = makeAddr("bob");

    function setUp() public {
        payout = new BountyBatchPayout();
        attacker = new RevertingHunterSecure();

        vm.deal(company, 10 ether);
        vm.startPrank(company);
        payout.depositReward{value: 1 ether}(alice);
        payout.depositReward{value: 1 ether}(address(attacker));
        payout.depositReward{value: 1 ether}(bob);
        vm.stopPrank();
    }

    // L'attaquant ne bloque que lui-meme
    function test_attackerOnlyBlocksHimself() public {
        vm.prank(address(attacker));
        vm.expectRevert("Transfer failed");
        payout.withdrawReward();
    }

    // Les hackers honnetes sont payes normalement
    function test_honestHuntersAreStillPaid() public {
        vm.prank(alice);
        payout.withdrawReward();
        assertEq(alice.balance, 1 ether);

        vm.prank(bob);
        payout.withdrawReward();
        assertEq(bob.balance, 1 ether);
    }
}
