// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.0;

import { IERC20 } from "src/IERC20.sol";

contract Vault {
  // Events
  event Vault__LiquidityAdded(address tokenAddress, address indexed depositor, uint amount);
  event Vault__LiquidityRemoved(address tokenAddress, address indexed depositor, uint amount);

  // Error
  error Vault__TokenTransferFailed();
  error Vault_ZeroAddress();
  error Vault__ZeroAmount();
  error Vault_InsufficientBalance();

  IERC20 immutable token;
  mapping(address => uint ) private balances;
  uint private liquidity;

  constructor(address _tokenAddress) {
    token = IERC20(_tokenAddress);
  }

  function addLiquidity(address depositor, uint amount) public {
    bool success = token.transferFrom(msg.sender, address(this), amount);
    if (!success) revert Vault__TokenTransferFailed();

    liquidity = liquidity + amount;
    balances[depositor] = balances[depositor] + amount;

    emit Vault__LiquidityAdded(address(token), depositor, amount);
  }

  function removeLiquidity(address withdrawer, uint amount) public {
    if (amount == 0) revert Vault__ZeroAmount();
    if (withdrawer == address(0)) revert Vault_ZeroAddress();

    if (balances[withdrawer] < amount) revert Vault_InsufficientBalance();


    bool success = token.transfer(withdrawer, amount);
    if (!success) revert Vault__TokenTransferFailed();

    liquidity = liquidity - amount;
    balances[withdrawer] = balances[withdrawer] - amount;

    emit Vault__LiquidityRemoved(address(token), withdrawer, amount);
  }

  function getBalanceOf(address depositor) external view returns (uint) {
    return balances[depositor];
  }

  function getTokenAddress() external view returns (address) {
    return address(token);
  }

  function getLiquidity() external view returns (uint) {
    return liquidity;
  }
}