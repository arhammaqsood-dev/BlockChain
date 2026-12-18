// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {SimpleStorage} from "../src/SimpleStorage.sol";

contract SimpleStorageTest is Test {
    SimpleStorage simpleStorage;

    function setUp() public {
        simpleStorage = new SimpleStorage();
    }

    function testUpdateValue() public {
        simpleStorage.updateValue(100);

        assertEq(simpleStorage.getValue(), 100);
    }

    function testEventEmitted() public {
        vm.expectEmit(false, false, false, true);

        emit SimpleStorage.ValueUpdated(0, 100);

        simpleStorage.updateValue(100);
    }

    function testInitialValue() public view {
        assertEq(simpleStorage.getValue(), 0);
    }
}