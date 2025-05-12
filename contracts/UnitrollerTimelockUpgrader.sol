// SPDX-License-Identifier: MIT
pragma solidity ^0.8;

import "@openzeppelin/contracts/governance/TimelockController.sol";

interface IPriceOracle {
  function isPriceOracle() external returns (bool);
}

interface IComptrollerV2 {   
  function _acceptAdmin() external returns (uint);
  function _setPriceOracle(address newOracle) external returns (uint);
  function _setCollateralFactor(address cToken, uint newCollateralFactorMantissa) external returns (uint);
  function _setRewardSpeed(uint8 rewardType, address cToken, uint supplyRewardSpeed, uint borrowRewardSpeed) external;
  function _supportMarket(address cToken) external returns (uint);
  function _setMintPaused(address market, bool state) external;
  function _setBorrowPaused(address market, bool state) external;
  function _setTransferPaused(bool state) external;
  function _setSeizePaused(bool state) external;
}

contract UnitrollerTimelockUpgrader is
    TimelockController,
    IComptrollerV2
{
    constructor(
        uint256 minDelay,
        address[] memory proposers,
        address[] memory executors,
        address[] memory noDelayers,
        address _priceOracleUpgrader
    ) TimelockController(minDelay, proposers, executors, address(0)) {
     
      require(minDelay == 3 days, "Invalid min delay");
      require(TimelockController(payable(_priceOracleUpgrader)).getMinDelay() == minDelay, "Invalid price oracle min delay");

      priceOracleUpgrader = _priceOracleUpgrader;

       _setRoleAdmin(NO_DELAY_ROLE, TIMELOCK_ADMIN_ROLE);

      for (uint256 i = 0; i < noDelayers.length; ++i) {
          _setupRole(NO_DELAY_ROLE, noDelayers[i]);
      }
    }

    bytes32 constant public NO_DELAY_ROLE = keccak256("NO_DELAY_ROLE");
    IComptrollerV2 constant public unitroller = IComptrollerV2(0x8041680Fb73E1Fe5F851e76233DCDfA0f2D2D7c8);
    address immutable public priceOracleUpgrader;

    function _setPriceOracle(address newOracle) external returns (uint){
      require(msg.sender == priceOracleUpgrader, "Unauthorized");
      
      require(IPriceOracle(newOracle).isPriceOracle(), "Invalid oracle");

      return unitroller._setPriceOracle(newOracle);
    }

    function _acceptAdmin() external onlyRole(NO_DELAY_ROLE) returns (uint) {
      return unitroller._acceptAdmin();
    }
    
    function _setCollateralFactor(
        address cToken,
        uint newCollateralFactorMantissa
    ) external onlyRole(NO_DELAY_ROLE) returns (uint) {
      return unitroller._setCollateralFactor(cToken, newCollateralFactorMantissa);
    }

    function _setRewardSpeed(
        uint8 rewardType,
        address cToken,
        uint supplyRewardSpeed,
        uint borrowRewardSpeed
    ) external onlyRole(NO_DELAY_ROLE) {
      unitroller._setRewardSpeed(rewardType, cToken, supplyRewardSpeed, borrowRewardSpeed);
    }

    function _supportMarket(address cToken) external onlyRole(NO_DELAY_ROLE) returns (uint) {
      return unitroller._supportMarket(cToken);
    }

    function _setMintPaused(address market, bool state) external onlyRole(NO_DELAY_ROLE){
      unitroller._setMintPaused(market, state);
    }

    function _setBorrowPaused(address market, bool state) external onlyRole(NO_DELAY_ROLE){
      unitroller._setBorrowPaused(market, state);
    }

    function _setTransferPaused(bool state) external onlyRole(NO_DELAY_ROLE){
      unitroller._setTransferPaused(state);
    }

    function _setSeizePaused(bool state) external onlyRole(NO_DELAY_ROLE){
      unitroller._setSeizePaused(state);
    }

    function pauseMintingAndBorrowingForMarket(address market, bool state) external onlyRole(NO_DELAY_ROLE) {
      unitroller._setMintPaused(market, state);
      unitroller._setBorrowPaused(market, state);
    }
}