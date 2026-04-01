// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

contract CounterV1 {
    bytes32 private constant IMPLEMENTATION_SLOT = 0x360894a13ba1a3210667c828492db98dca3e2076cc3735a920a3ca505d382bbc;
    bytes32 private constant ADMIN_SLOT = 0xb53127684a568b3173ae13b9f8a6016e243e63b6eb8ee141579563b1e0cad5ff;

    uint256 public count;

    modifier onlyAdmin() {
        require(msg.sender == _getAdmin(), "Only Admin");
        _;
    }

    function increment() public  {
        count += 1;
    }

    function getCount() public view returns (uint256) {
        return count;
    }

    // UUPS 升级函数
    function upgradeTo(address newImplementation) external onlyAdmin {
        _setImplementation(newImplementation);
    }

    // 获取实现合约
    function _getImplementation() private view returns (address impl) {
        assembly {
            impl := sload(IMPLEMENTATION_SLOT)
        }
    }

    // 设置实现合约地址
    function _setImplementation(address newImplementation) private  {
        assembly {
            sstore(IMPLEMENTATION_SLOT, newImplementation)
        }
    }

    // 获取管理员地址
    function _getAdmin() private view returns (address adm) {
        assembly {
            adm := sload(ADMIN_SLOT)
        }
    }

}
