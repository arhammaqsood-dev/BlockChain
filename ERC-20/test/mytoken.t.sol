
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {AMToken} from "../src/mytoken.sol";

contract AMTokenTest is Test {
    AMToken public token;

    address public owner = address(1);
    address public user = address(2);

    function setUp() public {
        vm.prank(owner);
        token = new AMToken();
    }

    function testTokenName() public view {
        assertEq(token.name(), "Arham Token");
    }

    function testTokenSymbol() public view {
        assertEq(token.symbol(), "AM");
    }

    function testInitialSupply() public view {
        assertEq(token.totalSupply(), 1_000_000 * 10 ** 18);
    }

    function testOwnerBalance() public view {
        assertEq(token.balanceOf(owner), 1_000_000 * 10 ** 18);
    }

    function testTransfer() public {
        vm.prank(owner);
        token.transfer(user, 100 * 10 ** 18);

        assertEq(token.balanceOf(user), 100 * 10 ** 18);
        assertEq(token.balanceOf(owner), 999_900 * 10 ** 18);
    }

function testApprove() public {
    vm.prank(owner);
    token.approve(user, 200 ether);

    assertEq(token.allowance(owner, user), 200 ether);
}

function testTransferFrom() public {
    vm.prank(owner);
    token.approve(user, 200 ether);

    address receiver = address(3);

    vm.prank(user);
    token.transferFrom(owner, receiver, 100 ether);

    assertEq(token.balanceOf(receiver), 100 ether);
    assertEq(token.balanceOf(owner), 999_900 ether);
    assertEq(token.allowance(owner, user), 100 ether);
}

function testCannotTransferMoreThanAllowance() public {
    vm.prank(owner);
    token.approve(user, 100 ether);

    vm.prank(user);
    vm.expectRevert();
    token.transferFrom(owner, address(3), 150 ether);
}

}
