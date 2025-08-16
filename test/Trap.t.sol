// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import {Trap, IMockResponse} from "../src/Trap.sol";

contract TrapTest is Test {
    Trap public trap;
    address public constant RESPONSE_CONTRACT = 0x25E2CeF36020A736CF8a4D2cAdD2EBE3940F4608;

    function setUp() public {
        trap = new Trap();
    }

    function test_Collect_ReturnsCorrectActivity() public {
        // Arrange: Mock the isActive() call to return true
        vm.mockCall(
            RESPONSE_CONTRACT,
            abi.encodeWithSelector(IMockResponse.isActive.selector),
            abi.encode(true)
        );

        // Act: Call the collect function
        bytes memory data = trap.collect();
        (bool active, string memory discordName) = abi.decode(data, (bool, string));

        // Assert: The collected activity should be true
        assertTrue(active, "Collected activity should be true");
        assertEq(discordName, "maskedwolf2256", "Discord name should match");

        // Arrange: Mock the isActive() call to return false
        vm.mockCall(
            RESPONSE_CONTRACT,
            abi.encodeWithSelector(IMockResponse.isActive.selector),
            abi.encode(false)
        );

        // Act: Call the collect function again
        data = trap.collect();
        (active, ) = abi.decode(data, (bool, string));

        // Assert: The collected activity should be false
        assertFalse(active, "Collected activity should be false");
    }

    function test_ShouldRespond_ReturnsTrue_WhenActive() public {
        // Arrange: Mock the isActive() call to return true
        vm.mockCall(
            RESPONSE_CONTRACT,
            abi.encodeWithSelector(IMockResponse.isActive.selector),
            abi.encode(true)
        );
        bytes memory collectedData = trap.collect();
        bytes[] memory dataPoints = new bytes[](1);
        dataPoints[0] = collectedData;

        // Act: Check if the trap should respond
        (bool should, bytes memory responseData) = trap.shouldRespond(dataPoints);
        string memory discordName = abi.decode(responseData, (string));

        // Assert: The trap SHOULD be triggered and return the correct data
        assertTrue(should, "Should respond when active");
        assertEq(discordName, "maskedwolf2256", "Response data should contain the discord name");
    }

    function test_ShouldRespond_ReturnsFalse_WhenInactive() public {
        // Arrange: Mock the isActive() call to return false
        vm.mockCall(
            RESPONSE_CONTRACT,
            abi.encodeWithSelector(IMockResponse.isActive.selector),
            abi.encode(false)
        );
        bytes memory collectedData = trap.collect();
        bytes[] memory dataPoints = new bytes[](1);
        dataPoints[0] = collectedData;

        // Act: Check if the trap should respond
        (bool should, ) = trap.shouldRespond(dataPoints);

        // Assert: The trap should NOT be triggered
        assertFalse(should, "Should not respond when inactive");
    }
}