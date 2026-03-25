// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {AaveDepositWithdraw} from "../src/AaveDepositWithdraw.sol";
import {IPool} from "@aave/v3-core/contracts/interfaces/IPool.sol";

contract AaveDepositWithdrawTest is Test {
    AaveDepositWithdraw public vault;
    IERC20 public constant USDC = IERC20(0xaf88d065e77c8cC2239327C5EDb3A432268e5831);
    IPool public constant AAVE_POOL = IPool(0x794a61358D6845594F94dc1DB02A252b5b4814aD);

    address public user = makeAddr("user");
    uint256 public constant DEPOSIT_AMOUNT = 1000e6; // 1000 USDC

    function setUp() public {
        vm.createSelectFork(vm.envOr("ARBITRUM_RPC_URL", string("https://arb1.arbitrum.io/rpc")));
        vault = new AaveDepositWithdraw();
        deal(address(USDC), user, DEPOSIT_AMOUNT * 10);
    }

    function test_deposit() public {
        vm.startPrank(user);
        USDC.approve(address(vault), DEPOSIT_AMOUNT);

        vm.expectEmit(true, false, false, true);
        emit AaveDepositWithdraw.Deposited(user, DEPOSIT_AMOUNT);

        vault.deposit(DEPOSIT_AMOUNT);
        vm.stopPrank();

        assertEq(USDC.balanceOf(user), DEPOSIT_AMOUNT * 10 - DEPOSIT_AMOUNT);
        assertEq(vault.userDeposits(user), DEPOSIT_AMOUNT);

        // Contract should hold aTokens (may differ by 1 wei due to Aave rounding)
        address aUSDC = AAVE_POOL.getReserveData(address(USDC)).aTokenAddress;
        assertApproxEqAbs(IERC20(aUSDC).balanceOf(address(vault)), DEPOSIT_AMOUNT, 1);
    }

    function test_withdraw() public {
        vm.startPrank(user);
        USDC.approve(address(vault), DEPOSIT_AMOUNT);
        vault.deposit(DEPOSIT_AMOUNT);

        // Withdraw slightly less to account for Aave aToken rounding
        uint256 withdrawAmount = DEPOSIT_AMOUNT - 2;
        uint256 balanceBefore = USDC.balanceOf(user);

        vm.expectEmit(true, false, false, true);
        emit AaveDepositWithdraw.Withdrawn(user, withdrawAmount);

        vault.withdraw(withdrawAmount);
        vm.stopPrank();

        assertGe(USDC.balanceOf(user), balanceBefore + withdrawAmount - 1);
        assertEq(vault.userDeposits(user), DEPOSIT_AMOUNT - withdrawAmount);
    }

    function test_withdrawInsufficientBalance() public {
        vm.prank(user);
        vm.expectRevert("Insufficient balance");
        vault.withdraw(DEPOSIT_AMOUNT);
    }

    function test_depositZeroReverts() public {
        vm.prank(user);
        vm.expectRevert("Amount must be > 0");
        vault.deposit(0);
    }

    function test_withdrawZeroReverts() public {
        vm.prank(user);
        vm.expectRevert("Amount must be > 0");
        vault.withdraw(0);
    }
}
