// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.0;

import {Vault} from "src/Vault.sol";

library HelperFunctions {
  function getVaultBytecode(address erc20Address) public pure returns (bytes memory) {
    bytes memory initcode = type(Vault).creationCode;
    bytes memory bytecode = abi.encodePacked(initcode, abi.encode(erc20Address));

    return bytecode;
  }

  function getPrecomputedAddress(address erc20Address, uint256 _salt) public view returns (address) {
    bytes memory bytecode = getVaultBytecode(erc20Address);

    bytes32 hash = keccak256(
      abi.encodePacked(
        bytes1(0xff),
        address(this),
        _salt,
        keccak256(bytecode)
      )
    );

    return address(uint160(uint256(hash)));
  }

  function deployVaultContractCreate2(address erc20Address, uint256 _salt) public returns (address) {
    address deployedAddress;

    bytes memory bytecode = getVaultBytecode(erc20Address);

    assembly {
      deployedAddress := create2(
        callvalue(),  // msg.value
        add(bytecode, 0x20),  // Truncate the first 32 bytes (which is just the length; actual code starts after)
        mload(bytecode),  // load the size of the first 32 bytes into memory (create memory space)
        _salt
      )

      if iszero(extcodesize(deployedAddress)) { revert(0, 0) }  // address(0) sanity check
    }

    return deployedAddress;
  }

    function deploy(address erc20Address, bytes32 _salt) public returns (address) {
      address result = address(new Vault{salt: _salt}(erc20Address));

      return result;    
  }
}