// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import {BountyClaim} from "../../src/secure/BountyClaim.sol";

contract FrontRunningSecureTest is Test {
    BountyClaim claimC;

    address company = makeAddr("company");
    address alice = makeAddr("alice");
    address attacker = makeAddr("attacker");

    bytes32 finding = keccak256("SQL injection on /login");
    bytes32 salt = keccak256("alice-secret-salt");
    bytes32 commitment;

    function setUp() public {
        claimC = new BountyClaim();
        vm.deal(company, 10 ether);
        vm.prank(company);
        claimC.fund{value: 5 ether}();

        commitment = keccak256(abi.encode(finding, salt, alice));
    }

    // Le parcours normal fonctionne
    function test_honestHunterIsPaid() public {
        vm.prank(alice);
        claimC.commit(commitment);

        vm.roll(block.number + 1);

        vm.prank(alice);
        claimC.reveal(finding, salt);

        assertEq(alice.balance, 1 ether);
        assertEq(claimC.finderOf(finding), alice);
    }

    // L'attaquant voit le reveal d'Alice dans le mempool et le copie : echec
    function test_frontRunningRevealFails() public {
        vm.prank(alice);
        claimC.commit(commitment);
        vm.roll(block.number + 1);

        vm.prank(attacker);
        vm.expectRevert("No commit");
        claimC.reveal(finding, salt);

        // Alice est toujours payee
        vm.prank(alice);
        claimC.reveal(finding, salt);
        assertEq(alice.balance, 1 ether);
        assertEq(attacker.balance, 0);
    }

    // L'attaquant copie aussi l'empreinte : elle est liee a l'adresse d'Alice
    function test_copiedCommitmentIsUseless() public {
        vm.prank(alice);
        claimC.commit(commitment);

        vm.prank(attacker);
        claimC.commit(commitment); // copie de l'empreinte d'Alice

        vm.roll(block.number + 1);

        vm.prank(attacker);
        vm.expectRevert("No commit");
        claimC.reveal(finding, salt);
    }

    // On ne peut pas commit et reveal dans le meme bloc
    function test_revealInSameBlockFails() public {
        vm.prank(alice);
        claimC.commit(commitment);

        vm.prank(alice);
        vm.expectRevert("Too early");
        claimC.reveal(finding, salt);
    }
}

