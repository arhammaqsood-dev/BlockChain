
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {AMToken} from "../src/mytoken.sol";

contract DeployAMToken is Script {
    function run() external returns (AMToken) {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(deployerPrivateKey);

        AMToken token = new AMToken();

        vm.stopBroadcast();

        return token;
    }
}
