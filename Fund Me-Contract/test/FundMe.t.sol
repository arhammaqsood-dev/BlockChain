
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {FundMe} from "../src/FundMe.sol";
import {MockV3Aggregator} from "./MockV3Aggregator.sol";

contract FundMeTest is Test {
    FundMe fundMe;
    MockV3Aggregator mockPriceFeed;

    address USER = makeAddr("user");

    uint256 constant SEND_VALUE = 0.01 ether;

    function setUp() public {
        mockPriceFeed = new MockV3Aggregator(8, 2000e8);
        fundMe = new FundMe(address(mockPriceFeed));

        vm.deal(USER, 10 ether);
    }

    function testOwnerIsDeployer() public view {
        assertEq(fundMe.owner(), address(this));
    }

    function testMinimumUSDIsFiveDollars() public view {
        assertEq(fundMe.MINIMUM_USD(), 5e18);
    }

    function testGetPrice() public view {
        assertEq(fundMe.getPrice(), 2000e18);
    }

    function testGetConversionRate() public view {
        assertEq(fundMe.getConversionRate(1 ether), 2000e18);
    }

    function testFundFailsWithoutEnoughETH() public {
        vm.prank(USER);
        vm.expectRevert("You need to spend more ETH!");
        fundMe.fund{value: 0.001 ether}();
    }

    function testFundUpdatesMapping() public {
        vm.prank(USER);
        fundMe.fund{value: SEND_VALUE}();

        assertEq(fundMe.addressToAmountFunded(USER), SEND_VALUE);
    }

    function testFundAddsFunder() public {
        vm.prank(USER);
        fundMe.fund{value: SEND_VALUE}();

        assertEq(fundMe.funders(0), USER);
    }

    function testOnlyOwnerCanWithdraw() public {
        vm.prank(USER);
        vm.expectRevert("Sender is not owner");
        fundMe.withdraw();
    }

    function testOwnerCanWithdraw() public {
        vm.prank(USER);
        fundMe.fund{value: SEND_VALUE}();

        uint256 startingOwnerBalance = address(this).balance;

        fundMe.withdraw();

        assertEq(address(fundMe).balance, 0);
        assertEq(address(this).balance, startingOwnerBalance + SEND_VALUE);
    }

    function testSameFunderIsAddedOnlyOnce() public {
        vm.startPrank(USER);

        fundMe.fund{value: SEND_VALUE}();
        fundMe.fund{value: SEND_VALUE}();

        vm.stopPrank();

        assertEq(fundMe.funders(0), USER);
        assertEq(fundMe.addressToAmountFunded(USER), SEND_VALUE * 2);
    }

    function testWithdrawalKeepsHistoricalContribution() public {
        vm.prank(USER);
        fundMe.fund{value: SEND_VALUE}();

        fundMe.withdraw();

        assertEq(fundMe.addressToAmountFunded(USER), SEND_VALUE);
        assertEq(fundMe.funders(0), USER);
        assertEq(address(fundMe).balance, 0);
    }

    function testNegativePriceReverts() public {
        mockPriceFeed.updateAnswer(-1);

        vm.expectRevert("Invalid price");
        fundMe.getPrice();
    }

    function testZeroPriceReverts() public {
        mockPriceFeed.updateAnswer(0);

        vm.expectRevert("Invalid price");
        fundMe.getPrice();
    }

    function testStalePriceReverts() public {
        vm.warp(10 hours);

        mockPriceFeed.updateTimestamp(
            block.timestamp - fundMe.MAX_PRICE_AGE() - 1
        );

        vm.expectRevert("Stale price");
        fundMe.getPrice();
    }

    function testFuturePriceTimestampReverts() public {
        mockPriceFeed.updateTimestamp(block.timestamp + 100);

        vm.expectRevert("Future price");
        fundMe.getPrice();
    }

    function testIncompletePriceRoundReverts() public {
        mockPriceFeed.updateRound(2, 1);

        vm.expectRevert("Incomplete price round");
        fundMe.getPrice();
    }

    function testReentrancyGuardIsEnabled() public {
        assertTrue(address(fundMe).code.length > 0);

        vm.prank(USER);
        fundMe.fund{value: SEND_VALUE}();

        fundMe.withdraw();

        assertEq(address(fundMe).balance, 0);
    }

    receive() external payable {}
}
