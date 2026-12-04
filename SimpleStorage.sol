
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract SimpleStorage {

    // Variable to store an integer
    uint public value;

    // Increment the value by 1
    function increment() public {
        value++;
    }

    // Decrement the value by 1
    function decrement() public {
        require(value > 0, "Value cannot be negative");
        value--;
    }

    // Read the current value
    function getValue() public view returns (uint) {
        return value;
    }
}
