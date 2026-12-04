// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import {BountySubmissions} from "../../src/secure/BountySubmissions.sol";

contract TxOriginPhishingSecure {
    BountySubmissions public target;
    uint256 public reportId;

    constructor(address _target, uint256 _reportId) {
        target = BountySubmissions(_target);
        reportId = _reportId;
    }

    function claimGift() external {
        target.approveReport(reportId);
    }
}

contract TxOriginSecureTest is Test {
    BountySubmissions submissions;
    TxOriginPhishingSecure phishing;

    address admin = makeAddr("admin");
    address attacker = makeAddr("attacker");
    uint256 fakeReportId;

    function setUp() public {
        vm.prank(admin);
        submissions = new BountySubmissions();

        vm.prank(attacker);
        fakeReportId = submissions.submitReport(1);

        phishing = new TxOriginPhishingSecure(address(submissions), fakeReportId);
    }

    // La meme attaque de phishing echoue
    function test_phishingIsBlocked() public {
        vm.prank(admin, admin);
        vm.expectRevert("Not admin");
        phishing.claimGift();

        (,, bool approved) = submissions.reports(fakeReportId);
        assertFalse(approved);
    }

    // L'admin legitime peut toujours valider directement
    function test_adminCanApprove() public {
        vm.prank(admin);
        submissions.approveReport(fakeReportId);

        (,, bool approved) = submissions.reports(fakeReportId);
        assertTrue(approved);
    }
}

