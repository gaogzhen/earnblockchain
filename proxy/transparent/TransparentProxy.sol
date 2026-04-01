// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

library StorageSlot {
    struct AddressSlot {
        address value;
    }

    function getAddressSlot(bytes32 slot) internal pure returns(AddressSlot storage r) {
        assembly {
            r.slot := slot
        }
    }
}

contract TransparentProxy {
    bytes32 private constant IMPLEMENTATION_SLOT = bytes32(uint256(keccak256("eip1967.proxy.implementation"))-1);
    bytes32 private constant ADMIN_SLOT = bytes32(uint256(keccak256("eip1967.proxy.admin"))-1);

    constructor(address _implementation, address _admin) {
        _setImplementation(_implementation);
        _setAdmin(_admin);
    }

    function _delegate(address _implementation) internal virtual {
        assembly {
            calldatacopy(0, 0, calldatasize())
            let result := delegatecall(gas(), _implementation, 0, calldatasize(), 0, 0)
            returndatacopy(0, 0, returndatasize())

            switch result
            case 0 {
                revert(0, returndatasize())
            }
            default {
                return(0, returndatasize())
            }
        }
    }

    // falback: 关键的身份检查逻辑
    fallback() external payable {
        if (msg.sender == _getAdmin()) {
            // 管理员调用：在fallback中处理管理操作
            // 注意：代理合约不能有显示的管理函数，否则会产生函数选择器冲突
            bytes4 selector = bytes4(msg.data);

            // upgradeTo(address)
            if(selector == 0x3659cfe6) {
                address newImplementation = abi.decode(msg.data[4:], (address));
                _setImplementation(newImplementation);
                return;
            }

            // changeAdmin(address)
            else if (selector == 0x8f283970) {
                address newAdmin = abi.decode(msg.data[4:], (address));
                _setAdmin(newAdmin);
                return;
            }

            // 其他调用：管理员不能访问实现合约
            else {
                revert("Admin cannot call implementation");
            }

        } else {
            // 普通用户：转发到实现合约
            _delegate(_getImplementation());
        }
    }

    receive() external payable {
        if (msg.sender == _getAdmin()) {
            revert("Admin cannot call implementation");
        } else {
            _delegate(_getImplementation());
        }
    }

    // 读取实现合约地址
    function _getImplementation() private view returns (address)  {
        return StorageSlot.getAddressSlot(IMPLEMENTATION_SLOT).value;
    }

    // 读取管理员地址
    function _getAdmin() private view returns (address) {
        return StorageSlot.getAddressSlot(ADMIN_SLOT).value;
    }

    // 设置实现合约地址
    function _setImplementation(address _implementation) private {
        require(_implementation.code.length > 0, "Implementation is not a contract");
        StorageSlot.getAddressSlot(IMPLEMENTATION_SLOT).value = _implementation;
    }

    // 设置管理员地址
    function _setAdmin(address _admin) private {
        require(_admin != address(0), "Admin cannot be zero address");
        StorageSlot.getAddressSlot(ADMIN_SLOT).value = _admin;
    }
    
}
