// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Script, console} from "forge-std/Script.sol";
import {OnchainNFT} from "src/OnchainNFT.sol";
import {Base64} from "@openzeppelin/contracts/utils/Base64.sol";

contract LoadNFT is Script {
  OnchainNFT sMoodNft;

  function run() external returns (OnchainNFT) {
    string memory goldenTiger = vm.readFile("./svgs/happy.svg");
    string memory mafiaTiger = vm.readFile("./svgs/sad.svg");

    vm.startBroadcast();
    sMoodNft = new OnchainNFT(
      svgToImageUri(goldenTiger),
      svgToImageUri(mafiaTiger)
    );
    vm.stopBroadcast();
    
    console.log
    return sMoodNft;
  }

  function svgToImageUri(string memory svg) public pure returns (string memory) {
    string memory baseUrl = "data:image/svg+xml;base64,";
    string memory svgBase64Encoded = Base64.encode(bytes(string(abi.encodePacked(svg))));
    return string(abi.encodePacked(baseUrl, svgBase64Encoded));
  }
}