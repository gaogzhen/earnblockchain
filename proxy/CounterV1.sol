// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

// 实现合约 V1
contract CounterV1 {
    // 业务状态变量（从 slot 0 开始）
    uint public count;

    function increment() public {
        count += 1;
    }

    function getCount() public view returns (uint) {
        return count;
    }
}
