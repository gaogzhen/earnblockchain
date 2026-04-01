// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

// 升级后的实现合约 V2
contract CounterV2 {
    // 存储布局必须与 V1 保持一致
    uint public count;  // slot 0 - 保持不变

    // V1 的功能
    function increment() public {
        count += 1;
    }

    function getCount() public view returns (uint) {
        return count;
    }

    // V2 新增功能：减少计数
    function decrement() public {
        require(count > 0, "Count is already zero");
        count -= 1;
    }

    // V2 新增功能：重置计数
    function reset() public {
        count = 0;
    }
}
