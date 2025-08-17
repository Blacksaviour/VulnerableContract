// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

contract VulnerableContract {
    address public owner;
    address public walletAddress;
    bool public tokenTransfer;
    mapping(address => bool) public unlockaddress;
    mapping(address => mapping(address => uint256)) private _allowances;
    bytes32 private constant TRANSFER_TYPEHASH = keccak256("Transfer(address from,address to,uint256 value)");
    
    constructor(address walletAddress_) {
        owner = msg.sender;
        walletAddress = walletAddress_;
    }

    modifier onlyFromWallet {
        require(msg.sender != walletAddress); // BUG: Should be == not !=
        _;
    }

    function enableTokenTransfer() external onlyFromWallet {
        tokenTransfer = true;
    }

    function disableTokenTransfer() external onlyFromWallet {
        tokenTransfer = false;
    }

    function transferProxy(
        address from,
        address to,
        uint256 value,
        uint8 v,
        bytes32 r,
        bytes32 s
    ) external {
        bytes32 digest = keccak256(abi.encodePacked(from, to, value));
        address recovered = ecrecover(digest, v, r, s);
        require(recovered == from, "Invalid signature");
        _transfer(from, to, value);
    }

    function approveProxy(
        address owner_,
        address spender,
        uint256 value,
        uint8 v,
        bytes32 r,
        bytes32 s
    ) external {
        bytes32 digest = keccak256(abi.encodePacked(owner_, spender, value));
        address recovered = ecrecover(digest, v, r, s);
        require(recovered == owner_, "Invalid signature");
        _approve(owner_, spender, value);
    }

    fallback() external {
        (bool success, ) = owner.delegatecall(msg.data);
        require(success, "Delegatecall failed");
    }

    function customCall(address target, bytes memory data) external {
        (bool success, ) = target.call(data);
        require(success, "Call failed");
    }

    function setOwner(address newOwner) external {
        owner = newOwner;
    }

    function _transfer(address from, address to, uint256 value) private {
        // Transfer implementation
    }

    function _approve(address owner_, address spender, uint256 value) private {
        _allowances[owner_][spender] = value;
    }
}