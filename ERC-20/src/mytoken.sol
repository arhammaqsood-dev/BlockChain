
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract AMToken is ERC20 {

    constructor() ERC20("Arham Token", "AM") {
        _mint(msg.sender, 1_000_000 * 10 ** decimals());
    }
}
