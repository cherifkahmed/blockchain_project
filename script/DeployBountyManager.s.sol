// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import {BountyManager} from "../src/secure/BountyManager.sol";

contract DeployBountyManager is Script {
    function run() external returns (BountyManager manager) {
        address admin = vm.envAddress("ADMIN");

        vm.startBroadcast();
        manager = new BountyManager(admin);
        vm.stopBroadcast();

        console.log("BountyManager deploye a :", address(manager));
        console.log("Admin de la plateforme  :", admin);
    }
}