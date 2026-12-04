// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import {BountyPayout} from "../../src/secure/BountyPayout.sol";

contract ReentrancyAttackerSecure {
    BountyPayout public payout;

    constructor(address _payout) {
        payout = BountyPayout(_payout);
    }

    function attack() external {
        payout.withdrawReward();
    }

    receive() external payable {
        if (address(payout).balance >= 1 ether) {
            payout.withdrawReward();
        }
    }
}

contract ReentrancySecureTest is Test {
    BountyPayout payout;
    ReentrancyAttackerSecure attackerContract;

    address company = makeAddr("company");
    address honestHunter = makeAddr("honestHunter");

    function setUp() public {
        payout = new BountyPayout();
        attackerContract = new ReentrancyAttackerSecure(address(payout));

        vm.deal(company, 10 ether);
        vm.startPrank(company);
        payout.depositReward{value: 5 ether}(honestHunter);
        payout.depositReward{value: 1 ether}(address(attackerContract));
        vm.stopPrank();
    }

    // La meme attaque echoue
    function test_reentrancyIsBlocked() public {
        vm.expectRevert();
        attackerContract.attack();

        // Aucun ETH n'a ete vole
        assertEq(address(payout).balance, 6 ether);
        assertEq(address(attackerContract).balance, 0);
    }

    // Le hacker honnete peut toujours retirer sa recompense
    function test_honestHunterCanWithdraw() public {
        vm.prank(honestHunter);
        payout.withdrawReward();

        assertEq(honestHunter.balance, 5 ether);
        assertEq(payout.rewards(honestHunter), 0);
    }
}


