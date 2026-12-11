
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/MultiSigWallet.sol";

contract MultiSigWalletTest is Test {
    MultiSigWallet wallet;

    address owner1 = address(0x1);
    address owner2 = address(0x2);
    address owner3 = address(0x3);
    address nonOwner = address(0x4);

    function setUp() public {
        address[] memory list = new address[](3);
        list[0] = owner1;
        list[1] = owner2;
        list[2] = owner3;

        wallet = new MultiSigWallet(list, 2);
    }

    function testOwners() public view {
        assertEq(wallet.owners(0), owner1);
        assertEq(wallet.owners(1), owner2);
        assertEq(wallet.owners(2), owner3);
    }

    function testRequiredApprovals() public view {
        assertEq(wallet.requiredApprovals(), 2);
    }

    function testOwnerVerification() public view {
        assertTrue(wallet.isOwner(owner1));
        assertFalse(wallet.isOwner(nonOwner));
    }

    function testDuplicateOwner() public {
        address[] memory list = new address[](2);
        list[0] = owner1;
        list[1] = owner1;

        vm.expectRevert(bytes("Duplicate owner"));
        new MultiSigWallet(list, 1);
    }

    function testInvalidApprovals() public {
        address[] memory list = new address[](2);
        list[0] = owner1;
        list[1] = owner2;

        vm.expectRevert(bytes("Invalid approvals"));
        new MultiSigWallet(list, 3);
    }

    function testZeroAddress() public {
        address[] memory list = new address[](1);
        list[0] = address(0);

        vm.expectRevert(bytes("Invalid address"));
        new MultiSigWallet(list, 1);
    }

    function testNoOwners() public {
        address[] memory list = new address[](0);

        vm.expectRevert(bytes("Owners required"));
        new MultiSigWallet(list, 1);
    }

    function testDeposit() public {
        vm.deal(owner1, 1 ether);

        vm.prank(owner1);
        (bool success,) = address(wallet).call{value: 0.5 ether}("");

        assertTrue(success);
        assertEq(address(wallet).balance, 0.5 ether);
    }

    function testSubmitTransaction() public {
        vm.prank(owner1);
        wallet.submitTransaction(payable(owner3), 0.5 ether, "");

        assertEq(wallet.getTransactionCount(), 1);
    }

    function testNonOwnerCannotSubmit() public {
        vm.prank(nonOwner);
        vm.expectRevert(bytes("Not owner"));

        wallet.submitTransaction(payable(owner3), 0, "");
    }

    function testConfirmTransaction() public {
        vm.prank(owner1);
        wallet.submitTransaction(payable(owner3), 0, "");

        vm.prank(owner1);
        wallet.confirmTransaction(0);

        vm.prank(owner2);
        wallet.confirmTransaction(0);

        (,,,, uint confirmations) = wallet.getTransaction(0);
        assertEq(confirmations, 2);
    }

    function testCannotConfirmTwice() public {
        vm.prank(owner1);
        wallet.submitTransaction(payable(owner3), 0, "");

        vm.prank(owner1);
        wallet.confirmTransaction(0);

        vm.prank(owner1);
        vm.expectRevert(bytes("Already confirmed"));
        wallet.confirmTransaction(0);
    }

    function testRevokeConfirmation() public {
        vm.prank(owner1);
        wallet.submitTransaction(payable(owner3), 0, "");

        vm.prank(owner1);
        wallet.confirmTransaction(0);

        vm.prank(owner1);
        wallet.revokeConfirmation(0);

        assertFalse(wallet.isConfirmed(0, owner1));
    }

    function testExecuteTransaction() public {
        vm.deal(address(wallet), 1 ether);

        vm.prank(owner1);
        wallet.submitTransaction(payable(owner3), 0.5 ether, "");

        vm.prank(owner1);
        wallet.confirmTransaction(0);

        vm.prank(owner2);
        wallet.confirmTransaction(0);

        vm.prank(owner1);
        wallet.executeTransaction(0);

        assertEq(owner3.balance, 0.5 ether);

        (,,, bool executed,) = wallet.getTransaction(0);
        assertTrue(executed);
    }

    function testCannotExecuteWithoutApprovals() public {
        vm.prank(owner1);
        wallet.submitTransaction(payable(owner3), 0, "");

        vm.prank(owner1);
        vm.expectRevert(bytes("Insufficient confirmations"));
        wallet.executeTransaction(0);
    }

    function testCannotExecuteTwice() public {
        vm.prank(owner1);
        wallet.submitTransaction(payable(owner3), 0, "");

        vm.prank(owner1);
        wallet.confirmTransaction(0);

        vm.prank(owner2);
        wallet.confirmTransaction(0);

        vm.prank(owner1);
        wallet.executeTransaction(0);

        vm.prank(owner1);
        vm.expectRevert(bytes("Already executed"));
        wallet.executeTransaction(0);
    }
}
