// SPDX-License-Identifier: MIT
pragma solidity >=0.8.0 <0.9.0;

contract BayHouseRental {

    // =========================
    // State Variables
    // =========================
    address payable public owner;
    address public currentTenant;

    bool public available;
    uint public ratePerDay;
    uint public bookingEndTime;

    // =========================
    // Events
    // =========================
    event Log(address indexed sender, string message);
    event HouseBooked(address indexed tenant, uint daysBooked, uint amountPaid);
    event OwnershipTransferred(address indexed oldOwner, address indexed newOwner);

    // =========================
    // Constructor
    // =========================
    constructor() {
        owner = payable(msg.sender);
        available = true;
        ratePerDay = 2 ether;
        currentTenant = address(0);
        bookingEndTime = 0;
    }

    // =========================
    // Modifiers
    // =========================
    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner allowed");
        _;
    }

    modifier onlyTenant() {
        require(msg.sender == currentTenant, "Only tenant allowed");
        _;
    }

    modifier isAvailable() {
        require(available == true, "House not available");
        _;
    }

    // =========================
    // Functions
    // =========================

    function bookBayHouse(uint numDay) public payable isAvailable {
        require(numDay > 0, "Invalid number of days");

        uint cost = ratePerDay * numDay;
        require(msg.value >= cost, "Insufficient payment");

        currentTenant = msg.sender;
        available = false;
        bookingEndTime = block.timestamp + (numDay * 1 days);

        (bool sent, ) = owner.call{value: msg.value}("");
        require(sent, "Payment failed");

        emit HouseBooked(msg.sender, numDay, msg.value);
        emit Log(msg.sender, "Booking successful");
    }

    function makeBayHouseAvailable() public onlyOwner {
        available = true;
        currentTenant = address(0);
        bookingEndTime = 0;

        emit Log(msg.sender, "House is now available");
    }

    function updateRate(uint newRate) public onlyOwner {
        ratePerDay = newRate;
        emit Log(msg.sender, "Rate updated");
    }

    function transferOwnership(address payable newOwner) public onlyOwner {
        require(newOwner != address(0), "Invalid address");

        address oldOwner = owner;
        owner = newOwner;

        emit OwnershipTransferred(oldOwner, newOwner);
    }
}
