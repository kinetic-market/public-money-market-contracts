// SPDX-License-Identifier: MIT
pragma solidity ^0.8;

import "@openzeppelin/contracts/governance/TimelockController.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

interface ICErc20Delegator {
  function _setReserveFactor(uint newReserveFactorMantissa) external returns (uint);
  function _acceptAdmin() external returns (uint);
  function _addReserves(uint addAmount) external returns (uint);
  function _reduceReserves(uint reduceAmount) external returns (uint);
  function underlying() external returns (address);
}

contract CErc20DelegatorTimelockUpgrader is
    TimelockController
{
  using SafeERC20 for IERC20;
    constructor(
        uint256 minDelay,
        address[] memory proposers,
        address[] memory executors,
        address[] memory noDelayers
    ) TimelockController(minDelay, proposers, executors, address(0)) {
        require(minDelay == 3 days, "Invalid min delay");

        _setRoleAdmin(NO_DELAY_ROLE, TIMELOCK_ADMIN_ROLE);

      for (uint256 i = 0; i < noDelayers.length; ++i) {
          _setupRole(NO_DELAY_ROLE, noDelayers[i]);
      }
    }

    bytes32 constant public NO_DELAY_ROLE = keccak256("NO_DELAY_ROLE");
    ICErc20Delegator constant public CERc20Delegator = ICErc20Delegator(0x40eE5dfe1D4a957cA8AC4DD4ADaf8A8fA76b1C16);

    function _acceptAdmin() external onlyRole(NO_DELAY_ROLE) returns (uint) {
        return CERc20Delegator._acceptAdmin();
    }

    function _setReserveFactor(
        uint newReserveFactorMantissa
    ) external onlyRole(NO_DELAY_ROLE) returns (uint) {
      return CERc20Delegator._setReserveFactor(newReserveFactorMantissa);
    }

    function _addReserves(uint addAmount) external onlyRole(NO_DELAY_ROLE) returns (uint) {
      IERC20 underlying = IERC20(CERc20Delegator.underlying());
      
      underlying.safeTransferFrom(msg.sender, address(this), addAmount);
      
      underlying.safeIncreaseAllowance(address(CERc20Delegator), addAmount);
      
      return CERc20Delegator._addReserves(addAmount);
    }

    function _reduceReserves(
        uint reduceAmount
    ) external onlyRole(NO_DELAY_ROLE) returns (uint result) {
      result = CERc20Delegator._reduceReserves(reduceAmount);

      IERC20 underlying = IERC20(CERc20Delegator.underlying());

      underlying.safeTransfer(msg.sender, reduceAmount);
    }
}