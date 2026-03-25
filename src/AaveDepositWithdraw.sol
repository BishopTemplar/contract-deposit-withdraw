// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import {IPool} from "@aave/v3-core/contracts/interfaces/IPool.sol";

/// @title AaveDepositWithdraw
/// @notice Deposits and withdraws USDC via Aave V3 on Arbitrum.
contract AaveDepositWithdraw is ReentrancyGuard {
    using SafeERC20 for IERC20;

    IERC20 public constant USDC = IERC20(0xaf88d065e77c8cC2239327C5EDb3A432268e5831);
    IPool public constant AAVE_POOL = IPool(0x794a61358D6845594F94dc1DB02A252b5b4814aD);

    mapping(address => uint256) public userDeposits;

    event Deposited(address indexed user, uint256 amount);
    event Withdrawn(address indexed user, uint256 amount);

    /// @notice Deposits USDC into Aave V3. The contract holds the aTokens.
    /// @param amount The amount of USDC to deposit (6 decimals).
    function deposit(uint256 amount) external nonReentrant {
        require(amount > 0, "Amount must be > 0");

        // Effects
        userDeposits[msg.sender] += amount;
        emit Deposited(msg.sender, amount);

        // Interactions
        USDC.safeTransferFrom(msg.sender, address(this), amount);
        USDC.forceApprove(address(AAVE_POOL), amount);
        AAVE_POOL.supply(address(USDC), amount, address(this), 0);
    }

    /// @notice Withdraws USDC from Aave V3 back to the caller.
    /// @param amount The amount of USDC to withdraw (6 decimals).
    function withdraw(uint256 amount) external nonReentrant {
        require(amount > 0, "Amount must be > 0");
        require(userDeposits[msg.sender] >= amount, "Insufficient balance");

        // Effects
        userDeposits[msg.sender] -= amount;
        emit Withdrawn(msg.sender, amount);

        // Interactions
        AAVE_POOL.withdraw(address(USDC), amount, msg.sender);
    }
}
