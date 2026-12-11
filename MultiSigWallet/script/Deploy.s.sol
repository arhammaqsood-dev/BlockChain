
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {console2} from "forge-std/console2.sol";
import "../src/MultiSigWallet.sol";

contract Deploy is Script {

    function run() external returns (MultiSigWallet wallet) {

        uint256 deployerPrivateKey =
            vm.envUint("PRIVATE_KEY");

        address[] memory owners = new address[](3);

        owners[0] = vm.envAddress("OWNER_1");
        owners[1] = vm.envAddress("OWNER_2");
        owners[2] = vm.envAddress("OWNER_3");

        uint256 requiredApprovals =
            vm.envUint("REQUIRED_APPROVALS");

        vm.startBroadcast(deployerPrivateKey);

        wallet = new MultiSigWallet(
            owners,
            requiredApprovals
        );

        vm.stopBroadcast();

        console2.log(
            "Deployed Contract:",
            address(wallet)
        );

        console2.log(
            "Deployer:",
            vm.addr(deployerPrivateKey)
        );
    }
}
