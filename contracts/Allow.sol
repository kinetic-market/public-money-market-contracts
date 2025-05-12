// SPDX-License-Identifier: MIT
pragma solidity ^0.8;

import "./Tokenomics/IAllowlist.sol";

contract Allow is IAllowList{
    /**
     * @notice Check if a address is allowed
     */
    function allowed(address /*address_*/) external pure returns (bool) {
        return true;
    }
}