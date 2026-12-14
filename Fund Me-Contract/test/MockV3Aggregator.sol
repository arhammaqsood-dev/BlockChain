
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract MockV3Aggregator {
    uint8 public immutable decimals;
    int256 public answer;

    uint80 public roundId = 1;
    uint256 public startedAt;
    uint256 public updatedAt;
    uint80 public answeredInRound = 1;

    constructor(uint8 _decimals, int256 _initialAnswer) {
        decimals = _decimals;
        answer = _initialAnswer;

        startedAt = block.timestamp;
        updatedAt = block.timestamp;
    }

    function updateAnswer(int256 newAnswer) external {
        answer = newAnswer;
    }

    function updateTimestamp(uint256 newTimestamp) external {
        updatedAt = newTimestamp;
    }

    function updateRound(
        uint80 newRoundId,
        uint80 newAnsweredInRound
    ) external {
        roundId = newRoundId;
        answeredInRound = newAnsweredInRound;
    }

    function latestRoundData()
        external
        view
        returns (
            uint80,
            int256,
            uint256,
            uint256,
            uint80
        )
    {
        return (
            roundId,
            answer,
            startedAt,
            updatedAt,
            answeredInRound
        );
    }
}
