// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {VestingWallet} from "../src/VestingWallet.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract MockERC20 is ERC20 {
    constructor(string memory name, string memory symbol) ERC20(name, symbol) {}

    function mint(address to, uint256 amount) external {
        _mint(to, amount);
    }
}

contract VestingWalletTest is Test {
    VestingWallet public vestingWallet;
    MockERC20 public mockToken;
    address public owner;
    address public beneficiary;

    function setUp() public {
        owner = address(1);
        beneficiary = address(2);

        // Déployer le MockERC20
        mockToken = new MockERC20("Mock Token", "MTK");
        mockToken.mint(owner, 1_000_000 ether);

        // Déployer le VestingWallet
        vm.prank(owner);
        vestingWallet = new VestingWallet(address(mockToken));
        mockToken.mint(address(vestingWallet), 1_000_000 ether);

        // Transférer des tokens au VestingWallet pour le vesting
        vm.prank(owner);
        mockToken.transfer(address(vestingWallet), 500_000 ether);
    }

    function test_CreateVestingSchedule() public {
        uint256 cliff = block.timestamp + 60; // 1 minute
        uint256 duration = 300; // 5 minutes
        uint256 totalAmount = 100_000 ether;

        vm.prank(owner);
        vestingWallet.createVestingSchedule(beneficiary, totalAmount, cliff, duration);

        (address ben, uint256 c, uint256 d, uint256 tAmount, uint256 rAmount, uint256 r) = vestingWallet.vestingSchedules(beneficiary);
        assertEq(ben, beneficiary);
        assertEq(c, cliff);
        assertEq(d, duration);
        assertEq(tAmount, totalAmount);
        assertEq(rAmount, 0);
    }

    function test_ClaimBeforeCliff_ShouldRevert() public {
        uint256 cliff = block.timestamp + 60; // 1 minute
        uint256 duration = 300; // 5 minutes
        uint256 totalAmount = 100_000 ether;

        vm.prank(owner);
        vestingWallet.createVestingSchedule(beneficiary, totalAmount, cliff, duration);

        vm.prank(beneficiary);
        vm.expectRevert("Nothing to claim");

        vestingWallet.claimVestedTokens();
    }

    function test_ClaimDuringVesting() public {
        uint256 cliff = block.timestamp + 60;
        uint256 duration = 300;
        uint256 totalAmount = 100_000 ether;

        vm.prank(owner);
        vestingWallet.createVestingSchedule(beneficiary, totalAmount, cliff, duration);

        vm.warp(cliff + 120);

        vm.prank(beneficiary);
        vestingWallet.claimVestedTokens();

        uint256 expectedAmount = (totalAmount * 120) / duration;

        assertEq(
            mockToken.balanceOf(beneficiary),
            expectedAmount
        );

        vm.prank(beneficiary);
        vm.expectRevert("Nothing to claim");
        vestingWallet.claimVestedTokens();
    }

    function test_ClaimAfterVesting() public {
        uint256 cliff = block.timestamp + 60; // 1 minute
        uint256 duration = 300; // 5 minutes
        uint256 totalAmount = 100_000 ether;

        vm.prank(owner);
        vestingWallet.createVestingSchedule(beneficiary, totalAmount, cliff, duration);

        // Avancer le temps au-delà de la fin de la durée
        vm.warp(cliff + duration + 1); // Juste après la fin de la durée

        vm.prank(beneficiary);
        vestingWallet.claimVestedTokens();

        uint256 vestedAmount = vestingWallet.getVestedAmount(beneficiary);

        assertEq(vestedAmount, totalAmount);
        assertEq(mockToken.balanceOf(beneficiary), totalAmount);

        assertEq(
            mockToken.balanceOf(beneficiary),
            totalAmount
        );
    }
}