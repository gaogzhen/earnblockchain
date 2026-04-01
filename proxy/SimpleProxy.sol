// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// 实现合约：包含业务逻辑
contract Logic {
    address public implementation;  // 占位，防止存储冲突
    uint256 public count;

    function increment() public {
        count += 1;
    }

    function getCount() public view returns (uint256) {
        return count;
    }
}

// 实现合约：V1升级
contract LogicV1 {
    uint256 public count;
    address public implementation;  // 占位，防止存储冲突

    function increment() public {
        count += 2;
    }

    function getCount() public view returns (uint256) {
        return count;
    }
}

// 代理合约：存储数据 + 转发调用
contract Proxy {
    address public implementation;  // 实现合约地址
    uint256 public count;           // 与 Logic 的存储布局一致

    constructor(address _implementation) {
        implementation = _implementation;
    }

    // 升级函数
    function upgradeTo(address newImplementation) public {
        implementation = newImplementation;
    }

    // fallback：转发所有调用
    fallback() external payable {
        address impl = implementation;
        assembly {
            // 复制 calldata
            calldatacopy(0, 0, calldatasize())

            // 使用 delegatecall 调用实现合约
            let result := delegatecall(gas(), impl, 0, calldatasize(), 0, 0)

            // 复制返回数据
            returndatacopy(0, 0, returndatasize())

            // 返回或 revert
            switch result
            case 0 { revert(0, returndatasize()) }
            default { return(0, returndatasize()) }
        }
    }

    receive() external payable {}
}
