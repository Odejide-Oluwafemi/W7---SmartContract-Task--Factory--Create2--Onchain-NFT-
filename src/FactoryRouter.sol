// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.0;

import {Vault} from "src/Vault.sol";
import {IERC20} from "src/IERC20.sol";
import {HelperFunctions} from "src/HelperFunctions.sol";
import {OnchainNFT} from "src/OnchainNFT.sol";

contract FactoryRouter {
    // Error
    error FactoryRouter__NotAddressZero();
    error FactoryRouter__InvalidTokenAddress();
    error FactoryRouter__VaultAlreadyExists();
    error FactoryRouter__VaultDoesNotExist();
    error FactoryRouter__VaultCreationFailed();

    // State Variables
    OnchainNFT private immutable nft;
    mapping(address => address) private tokenVaultAddresses;
    mapping(address => uint) private tokenVaultNftId;

    // Constructor
    constructor(address nftAddress) {
        nft = OnchainNFT(nftAddress);
    }

    // Modifiers
    modifier notAddressZero(address addr) {
        if (addr == address(0)) revert FactoryRouter__NotAddressZero();
        _;
    }

    modifier isValidERC20Address(address erc20Address) {
        if (address(IERC20(erc20Address)) == address(0)) revert FactoryRouter__InvalidTokenAddress();
        _;
    }

    modifier ensureVaultDoesntExist(address erc20Address) {
        if (tokenVaultAddresses[erc20Address] != address(0)) revert FactoryRouter__VaultAlreadyExists();
        _;
    }

    // State Functions
    function deposit(address erc20Address, uint256 amount)
        external
        notAddressZero(erc20Address)
        isValidERC20Address(erc20Address)
    {
        Vault vault;

        if (tokenVaultAddresses[erc20Address] == address(0)) {
            vault = Vault(createVault(erc20Address, 1 /* block.timestamp */));

            if (address(vault) == address(0)) revert FactoryRouter__VaultCreationFailed();
        }
        else {
            vault = Vault(tokenVaultAddresses[erc20Address]);
        }
        IERC20(erc20Address).transferFrom(msg.sender, address(this), amount);

        IERC20(erc20Address).approve(address(vault), amount);
        vault.addLiquidity(msg.sender, amount);
    }

    function createVault(address erc20Address, uint salt)
        public
        notAddressZero(erc20Address)
        isValidERC20Address(erc20Address)
        ensureVaultDoesntExist(erc20Address)
        returns (address)
    {
        address vaultAddress = HelperFunctions.deployVaultContractCreate2(erc20Address, salt);

        tokenVaultAddresses[erc20Address] = vaultAddress;

        tokenVaultNftId[vaultAddress] = nft.mintNft(msg.sender);

        return vaultAddress;
    }

    // Getters
    function getNftContractAddress() external view returns (address) {
        return address(nft);
    }

    function getTokenVault(address erc20Address)
        external
        view
        notAddressZero(erc20Address)
        isValidERC20Address(erc20Address)
        returns (Vault)
    {
        return Vault(tokenVaultAddresses[erc20Address]);
    }

    function getNftDetail(address erc20Address) public isValidERC20Address(erc20Address) view returns (uint id, address owner) {
        id = tokenVaultNftId[erc20Address];
        owner = nft.ownerOf(id);
    }
}
