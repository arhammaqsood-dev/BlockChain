
 // SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract SimpleStorage {
    uint256 public value;

    event ValueUpdated(uint256 oldValue, uint256 newValue);

    function updateValue(uint256 _newValue) public {
        uint256 oldValue = value;

        value = _newValue;

        emit ValueUpdated(oldValue, _newValue);
    }

    function getValue() public view returns (uint256) {
        return value;
    }
}
