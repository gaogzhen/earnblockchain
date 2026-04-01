// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";

contract CounterV3 is UUPSUpgradeable {
    uint256 public count;

    function increment() public {
        count += 1;
    }

    // 只需实现这个函数来控制谁可以升级
    function _authorizeUpgrade(address newImplementation) internal override onlyOwner {}
}  