
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract CryptoLock {

    // Store deposit amount and unlock time for each user
    mapping(address => uint) public depositAmount;
    mapping(address => uint) public unlockTime;

    // Deposit Ether and set the lock duration
    function deposit(uint _lockDuration) public payable {

        require(msg.value > 0, "Deposit must be greater than zero");
        require(_lockDuration > 0, "Lock duration must be positive");

        // Add deposited Ether to user's balance
        depositAmount[msg.sender] += msg.value;

        // Set unlock time
        uint newUnlockTime = block.timestamp + _lockDuration;

        if (newUnlockTime > unlockTime[msg.sender]) {
            unlockTime[msg.sender] = newUnlockTime;
        }
    }

    // Withdraw Ether after the lock period
    function withdraw() public {

        require(depositAmount[msg.sender] > 0, "No deposit found");
        require(block.timestamp >= unlockTime[msg.sender],
                "Funds are still locked");

        uint amount = depositAmount[msg.sender];

        // Reset balance before transferring Ether
        depositAmount[msg.sender] = 0;
        unlockTime[msg.sender] = 0;

        // Transfer Ether to the user
        (bool success, ) = payable(msg.sender).call{value: amount}("");

        require(success, "Ether transfer failed");
    }
}
