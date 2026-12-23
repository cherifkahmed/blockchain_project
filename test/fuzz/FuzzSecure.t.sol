// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import {BountyRegistry} from "../../src/secure/BountyRegistry.sol";
import {BountyPayout} from "../../src/secure/BountyPayout.sol";
import {BountyVoucherPayout} from "../../src/secure/BountyVoucherPayout.sol";

// Hunter malveillant : tente de rappeler withdrawReward() pendant qu'il recoit l'ETH
contract FuzzAttacker {
    BountyPayout public immutable target;
    uint256 public immutable maxDepth;
    uint256 public depth;

    constructor(BountyPayout _target, uint256 _maxDepth) {
        target = _target;
        maxDepth = _maxDepth;
    }

    function attack() external {
        target.withdrawReward();
    }

    receive() external payable {
        if (depth < maxDepth) {
            depth++;
            try target.withdrawReward() {} catch {}
        }
    }
}

contract FuzzSecureTest is Test {
    BountyRegistry reg;
    BountyPayout payout;
    BountyVoucherPayout voucher;

    uint256 companyKey = 0xA11CE; // cle de TEST sans valeur
    address company;
    address alice = makeAddr("alice");

    function setUp() public {
        company = vm.addr(companyKey);
        vm.deal(company, 100 ether);

        reg = new BountyRegistry();
        payout = new BountyPayout();
        voucher = new BountyVoucherPayout(company);

        vm.startPrank(company);
        reg.createProgram{value: 5 ether}();
        voucher.fund{value: 5 ether}();
        vm.stopPrank();
    }

    // ---------- Access Control ----------

    // Aucune adresse autre que l'entreprise ne peut fermer le programme
    function testFuzz_onlyOwnerCanCloseProgram(address caller) public {
        vm.assume(caller != company);

        vm.prank(caller);
        vm.expectRevert(BountyRegistry.NotOwner.selector);
        reg.closeProgram(1);
    }

    // Aucune adresse autre que l'entreprise ne peut modifier la recompense
    function testFuzz_onlyOwnerCanSetReward(address caller, uint256 newReward) public {
        vm.assume(caller != company);

        vm.prank(caller);
        vm.expectRevert(BountyRegistry.NotOwner.selector);
        reg.setReward(1, newReward);
    }

    // ---------- Retrait : montant exact ----------

    // Pour n'importe quel montant, le hacker recoit exactement son du et le contrat se vide
    function testFuzz_withdrawPaysExactAmount(uint256 amount) public {
        amount = bound(amount, 1, 50 ether);

        vm.prank(company);
        payout.depositReward{value: amount}(alice);

        vm.prank(alice);
        payout.withdrawReward();

        assertEq(alice.balance, amount);
        assertEq(address(payout).balance, 0);
        assertEq(payout.rewards(alice), 0);
    }

    // ---------- Reentrancy ----------

    // Quel que soit le montant et le nombre de rappels, l'attaquant ne recoit que son du
    function testFuzz_reentrancyCannotStealFunds(uint256 amount, uint256 depthSeed) public {
        amount = bound(amount, 1, 10 ether);
        uint256 maxDepth = bound(depthSeed, 1, 5);

        FuzzAttacker attacker = new FuzzAttacker(payout, maxDepth);

        vm.startPrank(company);
        payout.depositReward{value: amount}(address(attacker));
        payout.depositReward{value: amount}(alice); // fonds a proteger
        vm.stopPrank();

        attacker.attack();

        assertEq(address(attacker).balance, amount);
        assertEq(address(payout).balance, amount);
        assertEq(payout.rewards(address(attacker)), 0);
    }

    // ---------- Signature Replay ----------

    // Un bon valide ne peut jamais etre utilise deux fois, quels que soient montant et nonce
    function testFuzz_voucherCannotBeReplayed(uint256 amount, uint256 nonce) public {
        amount = bound(amount, 1, 5 ether);
        uint256 deadline = block.timestamp + 1 days;

        bytes32 digest = voucher.voucherDigest(alice, amount, nonce, deadline);
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(companyKey, digest);

        voucher.claim(alice, amount, nonce, deadline, v, r, s);
        assertEq(alice.balance, amount);

        vm.expectRevert("Nonce already used");
        voucher.claim(alice, amount, nonce, deadline, v, r, s);

        assertEq(alice.balance, amount);
    }

    // Modifier le montant d'un bon signe invalide toujours la signature
    function testFuzz_tamperedAmountAlwaysFails(uint256 signedAmount, uint256 claimedAmount) public {
        signedAmount = bound(signedAmount, 1, 5 ether);
        claimedAmount = bound(claimedAmount, 1, 5 ether);
        vm.assume(signedAmount != claimedAmount);

        uint256 deadline = block.timestamp + 1 days;
        bytes32 digest = voucher.voucherDigest(alice, signedAmount, 1, deadline);
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(companyKey, digest);

        vm.expectRevert("Invalid signature");
        voucher.claim(alice, claimedAmount, 1, deadline, v, r, s);
    }
}

