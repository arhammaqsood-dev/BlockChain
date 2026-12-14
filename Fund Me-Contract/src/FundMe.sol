
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {AggregatorV3Interface} from
    "chainlink-brownie-contracts/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";

import {ReentrancyGuard} from
    "openzeppelin-contracts/contracts/utils/ReentrancyGuard.sol";

contract FundMe is ReentrancyGuard {
    uint256 public constant MINIMUM_USD = 5e18;
    uint256 public constant MAX_PRICE_AGE = 1 hours;

    address public immutable owner;
    AggregatorV3Interface public immutable priceFeed;

    address[] public funders;

    mapping(address => uint256) public addressToAmountFunded;
    mapping(address => bool) public hasFunded;

    constructor(address priceFeedAddress) {
        require(priceFeedAddress != address(0), "Invalid feed address");
        require(priceFeedAddress.code.length > 0, "Feed is not a contract");

        owner = msg.sender;
        priceFeed = AggregatorV3Interface(priceFeedAddress);
    }

    function fund() public payable {
        require(
            getConversionRate(msg.value) >= MINIMUM_USD,
            "You need to spend more ETH!"
        );

        if (!hasFunded[msg.sender]) {
            funders.push(msg.sender);
            hasFunded[msg.sender] = true;
        }

        addressToAmountFunded[msg.sender] += msg.value;
    }

    function getPrice() public view returns (uint256) {
        (
            uint80 roundId,
            int256 answer,
            uint256 startedAt,
            uint256 updatedAt,
            uint80 answeredInRound
        ) = priceFeed.latestRoundData();

        require(answer > 0, "Invalid price");
        require(startedAt > 0, "Round not started");
        require(updatedAt > 0, "Price not updated");
        require(updatedAt <= block.timestamp, "Future price");

        require(
            block.timestamp - updatedAt <= MAX_PRICE_AGE,
            "Stale price"
        );

        require(
            answeredInRound >= roundId,
            "Incomplete price round"
        );

        uint8 feedDecimals = priceFeed.decimals();
        require(feedDecimals <= 18, "Unsupported feed decimals");

        // forge-lint: disable-next-line(unsafe-typecast)
        return uint256(answer) * (10 ** (18 - feedDecimals));
    }

    function getConversionRate(
        uint256 ethAmount
    ) public view returns (uint256) {
        return (getPrice() * ethAmount) / 1e18;
    }

    function withdraw() public nonReentrant onlyOwner {
        uint256 amount = address(this).balance;

        (bool success,) = payable(owner).call{value: amount}("");

        require(success, "Withdrawal failed");
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Sender is not owner");
        _;
    }

    receive() external payable {
        fund();
    }
}
