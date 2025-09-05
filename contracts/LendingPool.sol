// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "./PositionNFT.sol";

contract LendingPool is Ownable {
    IERC20 public collateralToken;
    IERC20 public borrowToken;
    PositionNFT public positionNFT;

    struct Position {
        uint256 collateralAmount;
        uint256 debtAmount;
    }

    mapping(address => Position) public positions;

    uint256 public constant LTV = 60; // loan-to-value ratio
    uint256 public constant LIQ_THRESHOLD = 75;

    constructor(address _collateral, address _borrow, address _nft) Ownable(msg.sender) {
        collateralToken = IERC20(_collateral);
        borrowToken = IERC20(_borrow);
        positionNFT = PositionNFT(_nft);
    }

    function deposit(uint256 amount) external {
        require(amount > 0, "amount=0");
        collateralToken.transferFrom(msg.sender, address(this), amount);
        positions[msg.sender].collateralAmount += amount;

        if (positions[msg.sender].collateralAmount == amount) {
            positionNFT.mintPosition(msg.sender, "ipfs://position-metadata");
        }
    }

    function borrow(uint256 amount) external {
        Position storage pos = positions[msg.sender];
        require(pos.collateralAmount > 0, "no collateral");

        uint256 maxBorrow = (pos.collateralAmount * LTV) / 100;
        require(pos.debtAmount + amount <= maxBorrow, "exceeds LTV");

        pos.debtAmount += amount;
        borrowToken.transfer(msg.sender, amount);
    }

    function repay(uint256 amount) external {
        borrowToken.transferFrom(msg.sender, address(this), amount);
        positions[msg.sender].debtAmount -= amount;
    }

    function healthFactor(address user) public view returns (uint256) {
        Position memory pos = positions[user];
        if (pos.debtAmount == 0) return type(uint256).max;
        return (pos.collateralAmount * LIQ_THRESHOLD) / pos.debtAmount;
    }
}
