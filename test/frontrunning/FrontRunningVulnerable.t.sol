// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import {BountyClaim} from "../../src/vulnerable/BountyClaim.sol";

contract FrontRunningVulnerableTest is Test {
    BountyClaim claimC;

    address company = makeAddr("company");
    address alice = makeAddr("alice");       // hacker honnete
    address attacker = makeAddr("attacker"); // copie la transaction d'Alice

    bytes32 finding = keccak256("SQL injection on /login");

    function setUp() public {
        claimC = new BountyClaim();
        vm.deal(company, 10 ether);
        vm.prank(company);
        claimC.fund{value: 5 ether}();
    }

    function test_attackerFrontRunsAlice() public {
        // 1. Alice envoie claim(finding) : elle est dans le mempool, pas encore executee.
        // 2. L'attaquant lit le hash et envoie la MEME transaction avec plus de gas.
        //    Il est execute en premier :
        vm.prank(attacker);
        claimC.claim(finding);

        // 3. La transaction d'Alice est executee ensuite et echoue
        vm.prank(alice);
        vm.expectRevert("Already claimed");
        claimC.claim(finding);

        // Resultat : l'attaquant touche la prime, Alice rien
        assertEq(claimC.finderOf(finding), attacker);
        assertEq(attacker.balance, 1 ether);
        assertEq(alice.balance, 0);
    }
}