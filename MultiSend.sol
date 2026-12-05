
 // SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract MultiSend {

    bool private locked;

    // Distribute Ether equally among recipients
    function multiSend(address[] calldata recipients)
        public
        payable
    {
        require(!locked, "Transaction in progress");
        require(recipients.length > 0, "No recipients");
        require(msg.value > 0, "Send some Ether");
        require(
            msg.value % recipients.length == 0,
            "Amount must divide equally"
        );

        locked = true;

        uint amount = msg.value / recipients.length;

        for (uint i = 0; i < recipients.length; i++) {

            require(
                recipients[i] != address(0),
                "Invalid recipient address"
            );

            (bool success, ) = payable(recipients[i]).call{
                value: amount
            }("");

            require(success, "Ether transfer failed");
        }

        locked = false;
    }
}
