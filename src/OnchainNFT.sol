// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {Base64} from "@openzeppelin/contracts/utils/Base64.sol";

contract OnchainNFT is ERC721 {
    uint256 public sTokenCounter;
    string private happySvgUri;
    string private sadSvgUri;
    mapping (uint id => string uri) idToUri;

    constructor(string memory _happySvgUri, string memory _sadSvgUri) ERC721("VaultNFT", "vNFT") {
        sTokenCounter = 0;

        happySvgUri = _happySvgUri;
        sadSvgUri = _sadSvgUri;
    }

    function mintNft(address to) public returns (uint tokenIdMinted) {
        _safeMint(to, sTokenCounter);
        tokenIdMinted = sTokenCounter;
        idToUri[sTokenCounter] = getUri(sTokenCounter);
        sTokenCounter++;
    }

    function tokenURI(uint256 tokenId) public view override returns (string memory) {
        string memory imageUri = getUri(tokenId);
        return imageUri;
        // return string(string.concat(_baseURI(), Base64.encode(bytes(abi.encodePacked(imageUri)))));
    }

    function _baseURI() internal pure override returns (string memory) {
        return "data:image/svg+xml;base64,";
    }

    function baseURI() public pure returns (string memory) {
        return _baseURI();
    }

    function getImageUri(uint256 tokenId) external view returns (string memory) {
        return idToUri[tokenId];
    }

    function getUri(uint tokenId) internal view returns (string memory) {
        return (tokenId % 2 == 0) ? happySvgUri : sadSvgUri;
    }
}
