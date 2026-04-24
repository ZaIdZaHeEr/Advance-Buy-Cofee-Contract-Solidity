// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Script} from "lib/forge-std/src/Script.sol";
import {AdvanceBuyCoffee} from "../src/main.sol";

contract DeployAdvanceBuyCoffee is Script {
    AdvanceBuyCoffee coffee;

    function run() public {
        vm.startBroadcast();
        coffee = new AdvanceBuyCoffee();
        vm.stopBroadcast();
    }
}
// Sepolia Address: 0x6E719cA339484749432B6EA2Fc176B452930633D
