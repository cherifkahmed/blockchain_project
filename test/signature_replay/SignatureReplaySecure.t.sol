// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import {BountyVoucherPayout} from "../../src/secure/BountyVoucherPayout.sol";

contract SignatureReplaySecureTest is Test {
    BountyVoucherPayout payout;

    uint256 companyKey = 0xA11CE;
    address company;
    address alice = makeAddr("alice");

    uint256 constant NONCE = 1;
    uint256 deadline;

    function setUp() public {
        company = vm.addr(companyKey);
        payout = new BountyVoucherPayout(company);
        deadline = block.timestamp + 1 days;

        vm.deal(company, 10 ether);
        vm.prank(company);
        payout.fund{value: 5 ether}();
    }

    function _sign(BountyVoucherPayout target, address hunter, uint256 amount, uint256 nonce, uint256 dl)
        internal
        view
        returns (uint8 v, bytes32 r, bytes32 s)
    {
        bytes32 digest = target.voucherDigest(hunter, amount, nonce, dl);
        (v, r, s) = vm.sign(companyKey, digest);
    }

    // Le parcours normal fonctionne
    function test_validVoucherPaysOnce() public {
        (uint8 v, bytes32 r, bytes32 s) = _sign(payout, alice, 1 ether, NONCE, deadline);

        payout.claim(alice, 1 ether, NONCE, deadline, v, r, s);

        assertEq(alice.balance, 1 ether);
        assertTrue(payout.usedNonces(NONCE));
    }

    // Le rejeu de la meme signature echoue (nonce)
    function test_replayFails() public {
        (uint8 v, bytes32 r, bytes32 s) = _sign(payout, alice, 1 ether, NONCE, deadline);

        payout.claim(alice, 1 ether, NONCE, deadline, v, r, s);

        vm.expectRevert("Nonce already used");
        payout.claim(alice, 1 ether, NONCE, deadline, v, r, s);

        assertEq(alice.balance, 1 ether);
        assertEq(address(payout).balance, 4 ether);
    }

    // Un bon expire est refuse (expiration)
    function test_expiredVoucherFails() public {
        (uint8 v, bytes32 r, bytes32 s) = _sign(payout, alice, 1 ether, NONCE, deadline);

        vm.warp(deadline + 1);

        vm.expectRevert("Voucher expired");
        payout.claim(alice, 1 ether, NONCE, deadline, v, r, s);
    }

    // Une signature pour ce contrat ne marche pas sur un autre (separation de domaine)
    function test_crossContractReplayFails() public {
        BountyVoucherPayout other = new BountyVoucherPayout(company);
        vm.deal(address(this), 5 ether);
        other.fund{value: 5 ether}();

        (uint8 v, bytes32 r, bytes32 s) = _sign(payout, alice, 1 ether, NONCE, deadline);

        vm.expectRevert("Invalid signature");
        other.claim(alice, 1 ether, NONCE, deadline, v, r, s);
    }

    // On ne peut pas modifier le montant d'un bon signe
    function test_tamperedAmountFails() public {
        (uint8 v, bytes32 r, bytes32 s) = _sign(payout, alice, 1 ether, NONCE, deadline);

        vm.expectRevert("Invalid signature");
        payout.claim(alice, 5 ether, NONCE, deadline, v, r, s);
    }
}

