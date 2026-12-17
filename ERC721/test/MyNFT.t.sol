// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {MyNFT} from "../src/MyNFT.sol";

contract MyNFTTest is Test {
    MyNFT nft;

    address alice = makeAddr("alice");
    address bob = makeAddr("bob");

    function setUp() public {
        nft = new MyNFT();
    }

    function testMintTwoNFTs() public {
        nft.mint(alice);
        nft.mint(bob);

        assertEq(nft.ownerOf(0), alice);
        assertEq(nft.ownerOf(1), bob);
        assertEq(nft.totalMinted(), 2);
    }

    function testTransferNFT() public {
        nft.mint(alice);

        vm.prank(alice);
        nft.transferFrom(alice, bob, 0);

        assertEq(nft.ownerOf(0), bob);
    }

    function testOnlyOwnerCanMint() public {
        vm.prank(alice);

        vm.expectRevert();
        nft.mint(alice);
    }
}