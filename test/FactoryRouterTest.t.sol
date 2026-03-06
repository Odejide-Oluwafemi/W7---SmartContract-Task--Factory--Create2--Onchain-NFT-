// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.0;

import {Test, console2} from "forge-std/Test.sol";
import {IERC20} from "src/IERC20.sol";
import {FactoryRouter} from "src/FactoryRouter.sol";
import {HelperFunctions} from "src/HelperFunctions.sol";
import {Vault} from "src/Vault.sol";
import {OnchainNFT} from "src/OnchainNFT.sol";

contract FactoryRouterTest is Test {
    event Vault__LiquidityAdded(address tokenAddress, address indexed depositor, uint amount);

    string constant public HAPPY_SVG_BASE64 = "PHN2ZyB2aWV3Qm94PSIwIDAgMjAwIDIwMCIgd2lkdGg9IjQwMCIgIGhlaWdodD0iNDAwIiB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciPgogIDxjaXJjbGUgY3g9IjEwMCIgY3k9IjEwMCIgZmlsbD0ieWVsbG93IiByPSI3OCIgc3Ryb2tlPSJibGFjayIgc3Ryb2tlLXdpZHRoPSIzIi8+CiAgPGcgY2xhc3M9ImV5ZXMiPgogICAgPGNpcmNsZSBjeD0iNzAiIGN5PSI4MiIgcj0iMTIiLz4KICAgIDxjaXJjbGUgY3g9IjEyNyIgY3k9IjgyIiByPSIxMiIvPgogIDwvZz4KICA8cGF0aCBkPSJtMTM2LjgxIDExNi41M2MuNjkgMjYuMTctNjQuMTEgNDItODEuNTItLjczIiBzdHlsZT0iZmlsbDpub25lOyBzdHJva2U6IGJsYWNrOyBzdHJva2Utd2lkdGg6IDM7Ii8+Cjwvc3ZnPgo=";

    string constant public SAD_SVG_BASE64 = "PHN2ZyB3aWR0aD0iMTAyNHB4IiBoZWlnaHQ9IjEwMjRweCIgdmlld0JveD0iMCAwIDEwMjQgMTAyNCIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIj48cGF0aCBmaWxsPSIjMzMzIiBkPSJNNTEyIDY0QzI2NC42IDY0IDY0IDI2NC42IDY0IDUxMnMyMDAuNiA0NDggNDQ4IDQ0OCA0NDgtMjAwLjYgNDQ4LTQ0OFM3NTkuNCA2NCA1MTIgNjR6bTAgODIwYy0yMDUuNCAwLTM3Mi0xNjYuNi0zNzItMzcyczE2Ni42LTM3MiAzNzItMzcyIDM3MiAxNjYuNiAzNzIgMzcyLTE2Ni42IDM3Mi0zNzIgMzcyeiIvPjxwYXRoIGZpbGw9IiNFNkU2RTYiIGQ9Ik01MTIgMTQwYy0yMDUuNCAwLTM3MiAxNjYuNi0zNzIgMzcyczE2Ni42IDM3MiAzNzIgMzcyIDM3Mi0xNjYuNiAzNzItMzcyLTE2Ni42LTM3Mi0zNzItMzcyek0yODggNDIxYTQ4LjAxIDQ4LjAxIDAgMCAxIDk2IDAgNDguMDEgNDguMDEgMCAwIDEtOTYgMHptMzc2IDI3MmgtNDguMWMtNC4yIDAtNy44LTMuMi04LjEtNy40QzYwNCA2MzYuMSA1NjIuNSA1OTcgNTEyIDU5N3MtOTIuMSAzOS4xLTk1LjggODguNmMtLjMgNC4yLTMuOSA3LjQtOC4xIDcuNEgzNjBhOCA4IDAgMCAxLTgtOC40YzQuNC04NC4zIDc0LjUtMTUxLjYgMTYwLTE1MS42czE1NS42IDY3LjMgMTYwIDE1MS42YTggOCAwIDAgMS04IDguNHptMjQtMjI0YTQ4LjAxIDQ4LjAxIDAgMCAxIDAtOTYgNDguMDEgNDguMDEgMCAwIDEgMCA5NnoiLz48cGF0aCBmaWxsPSIjMzMzIiBkPSJNMjg4IDQyMWE0OCA0OCAwIDEgMCA5NiAwIDQ4IDQ4IDAgMSAwLTk2IDB6bTIyNCAxMTJjLTg1LjUgMC0xNTUuNiA2Ny4zLTE2MCAxNTEuNmE4IDggMCAwIDAgOCA4LjRoNDguMWM0LjIgMCA3LjgtMy4yIDguMS03LjQgMy43LTQ5LjUgNDUuMy04OC42IDk1LjgtODguNnM5MiAzOS4xIDk1LjggODguNmMuMyA0LjIgMy45IDcuNCA4LjEgNy40SDY2NGE4IDggMCAwIDAgOC04LjRDNjY3LjYgNjAwLjMgNTk3LjUgNTMzIDUxMiA1MzN6bTEyOC0xMTJhNDggNDggMCAxIDAgOTYgMCA0OCA0OCAwIDEgMC05NiAweiIvPjwvc3ZnPg==";


    OnchainNFT nft;
    FactoryRouter f_router;

    address constant USDC = 0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48;
    address constant DAI = 0x6B175474E89094C44Da98b954EedeAC495271d0F;
    address constant HOLDER = 0x8c8461b20a3F72F978Ff3C5863ffB180587ad98f;
    address constant DAI_HOLDER = 0xEdD91797204D3537fBaBDe0E0E42AaE99975f2Bb;
    uint salt = 1;

    function setUp() public {
        nft = new OnchainNFT(HAPPY_SVG_BASE64, SAD_SVG_BASE64);
        
        f_router = new FactoryRouter(address(nft));
    }

    function testFactoryRouterDeploys() public view {
        assert(address(f_router) != address(0));
    }

    function testNFTContractDeploys() public view {
        assert(f_router.getNftContractAddress() == address(nft));
    }

    function testCreatesVaultAndMints() public {
        vm.prank(HOLDER);
        address addr = f_router.createVault(USDC, salt);

        assert(Vault(addr).getTokenAddress() == USDC);
        
        (uint id, address owner) = f_router.getNftDetail(USDC);
        
        assert(nft.ownerOf(id) == HOLDER && HOLDER == owner);

        console2.log(string.concat(nft.baseURI(), nft.getImageUri(id)));
    }

    function testAddLiquidityEvenIfVaultDoesntExistYet() public {
        
        vm.startPrank(HOLDER);

        // Allowance
        uint256 amount = 1000e6;
        IERC20(USDC).approve(address(f_router), 2 * amount);

        // Depositing into a non-existent Vault
        f_router.deposit(USDC, amount);

        Vault vault = f_router.getTokenVault(USDC);

        vm.assertEq(vault.getLiquidity(), amount);
        vm.assertEq(vault.getBalanceOf(HOLDER), amount);
        vm.assertEq(IERC20(vault.getTokenAddress()).balanceOf(address(vault)), amount);
        
        // Depositing into existing Vault
        f_router.deposit(USDC, amount);

        vm.assertEq(vault.getLiquidity(), 2 * amount);
        vm.assertEq(vault.getBalanceOf(HOLDER), 2 * amount);

        vm.stopPrank();
    }

    function testRemoveLiquidity() public {
        vm.startPrank(HOLDER);

        // Allowance
        uint256 amount = 1000e6;
        IERC20(USDC).approve(address(f_router), amount);

        // Depositing into a non-existent Vault
        f_router.deposit(USDC, amount);

        Vault vault = f_router.getTokenVault(USDC);

        vm.assertEq(vault.getLiquidity(), amount);
        vm.assertEq(vault.getBalanceOf(HOLDER), amount);

        vault.removeLiquidity(HOLDER, amount);

        vm.assertEq(vault.getLiquidity(), 0);
        vm.assertEq(vault.getBalanceOf(HOLDER), 0);

        vm.stopPrank();
    }

    function testCreatesMultipleVaults() public {
        vm.startPrank(DAI_HOLDER);

        // DAI Vault Deposit
        uint256 daiAmount = 1;
        IERC20(DAI).approve(address(f_router), daiAmount);

        f_router.deposit(DAI, daiAmount);

        Vault daiVault = f_router.getTokenVault(DAI);

        vm.assertEq(daiVault.getLiquidity(), daiAmount);
        vm.assertEq(daiVault.getBalanceOf(DAI_HOLDER), daiAmount);

        vm.stopPrank();

        
        // USDC Vault Deposit
        vm.startPrank(HOLDER);
        uint256 usdcAmount = 1;
        IERC20(USDC).approve(address(f_router), usdcAmount);

        f_router.deposit(USDC, usdcAmount);

        Vault usdcVault = f_router.getTokenVault(USDC);

        vm.assertEq(usdcVault.getLiquidity(), usdcAmount);
        vm.assertEq(usdcVault.getBalanceOf(HOLDER), usdcAmount);

        vm.stopPrank();
    }
}

