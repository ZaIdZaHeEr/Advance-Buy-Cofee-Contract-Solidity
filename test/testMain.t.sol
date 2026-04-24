// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Test} from "lib/forge-std/src/Test.sol";
import {AdvanceBuyCoffee} from "src/main.sol";

contract AdvanceBuyCoffeeTest is Test {
    AdvanceBuyCoffee coffee;

    address owner;
    address alice;
    address bob;
    address carol;

    function setUp() public {
        coffee = new AdvanceBuyCoffee();

        owner = makeAddr("OWNER");
        alice = makeAddr("ALICE");
        bob = makeAddr("BOB");
        carol = makeAddr("CAROL");
    }

    // 1. Single tip test

    function testTipEthSingleUser() public {
        vm.deal(alice, 10 ether);

        vm.prank(alice);
        coffee.tipEth{value: 1 ether}(bob);

        assertEq(coffee.getAllTimeEthAmount(), 1 ether);

        vm.prank(bob);
        assertEq(coffee.getTotalTipsForMe(), 1 ether);
    }

    // 2. Withdraw test
    function testWithdrawTips() public {
        vm.deal(alice, 5 ether);

        vm.prank(alice);
        coffee.tipEth{value: 2 ether}(bob);

        vm.deal(bob, 0);

        vm.prank(bob);
        coffee.withdrawMyTips();

        assertEq(coffee.getTotalTipsForMe(), 0);
    }

    // 3. Bulk tipping test
    function testBulkTip() public {
        vm.deal(alice, 9 ether);

        address[] memory recipients = new address[](3);
        recipients[0] = bob;
        recipients[1] = carol;
        recipients[2] = owner;

        vm.prank(alice);
        coffee.tipEthToMultipleAddresses{value: 9 ether}(recipients);

        vm.prank(owner);
        assertGt(coffee.getTotalTipsForMe(), 0);

        vm.prank(bob);
        assertGt(coffee.getTotalTipsForMe(), 0);

        vm.prank(carol);
        assertGt(coffee.getTotalTipsForMe(), 0);
    }

    //
    // 4. Revert test: zero address
    function testRevertZeroAddress() public {
        vm.deal(alice, 1 ether);

        vm.prank(alice);
        vm.expectRevert();
        coffee.tipEth(address(0));
    }

    // 5. Remainder sanity check
    function testBulkRemainderHandled() public {
        vm.deal(alice, 10 ether);

        address[] memory recipients = new address[](3);
        recipients[0] = bob;
        recipients[1] = carol;
        recipients[2] = owner;

        vm.prank(alice);
        coffee.tipEthToMultipleAddresses{value: 10 ether}(recipients);

        vm.prank(bob);
        uint256 a = coffee.getTotalTipsForMe();
        vm.prank(carol);
        uint256 b = coffee.getTotalTipsForMe();
        vm.prank(owner);
        uint256 c = coffee.getTotalTipsForMe();
        uint256 totalDistributed = a + b + c;

        assertTrue(totalDistributed > 0);
    }
}
