// // forge test --match-test testFundUpdateFundeDataStructure -vvv

// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Test, console} from "forge-std/Test.sol";
import {FundMe, FundMe__NotOwner} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";
import {MockV3Aggregator} from ".././mock/MockV3Aggregator.sol";

contract FundMeTest is Test {
    uint8 public constant DECIMALS = 8;
    int256 public constant INITIA_PRICE = 2000e8;

    address USER = makeAddr("user");

    FundMe fundMe;

    function setUp() external {
        MockV3Aggregator mockPriceFeed = new MockV3Aggregator(
            DECIMALS,
            INITIA_PRICE
        );
        fundMe = new FundMe(address(mockPriceFeed));
    }

    function testMinimumDollarIsFive() public view {
        assertEq(fundMe.MINIMUM_USD(), 5e18);
    }

    function testOwnerIsMsgSender() public view {
        assertEq(fundMe.getOwner(), address(this));
    }

    function testPriceFeedAddreAcc() public view {
        assertEq(fundMe.getVersion(), 4);
    }

    function testFundUpdateFundeDataStructure() public {
        vm.deal(USER, 10 ether);
        vm.prank(USER);
        fundMe.fund{value: 10e18}();

        uint256 amoutFunded = fundMe.getAddressToAmountFunded(USER);

        assertEq(amoutFunded, 10e18);
    }

    function testAddsFunderToArrayOfFunders() public {
        vm.deal(USER, 10 ether);
        vm.prank(USER);
        fundMe.fund{value: 10e18}();

        address funder = fundMe.getFunder(0);
        assertEq(funder, USER);
    }

    function testOnlyOwnerCanWithdraw() public {
        vm.deal(USER, 100 ether);
        vm.prank(USER);
        fundMe.fund{value: 10e18}();

        vm.prank(USER);
        vm.expectRevert(FundMe__NotOwner.selector);
        fundMe.withdraw();
    }

    receive() external payable {}

    function testWithdrawWithSingle() public {
        vm.deal(USER, 1 ether);
        vm.prank(USER);
        fundMe.fund{value: 1e18}();

        uint256 startingOwnerBalance = fundMe.getOwner().balance;
        uint256 startiongFundBalance = address(fundMe).balance;

        console.log(startingOwnerBalance);
        console.log(startiongFundBalance);

        vm.prank(fundMe.getOwner());
        fundMe.withdraw();

        uint256 endingOwnerBalance = fundMe.getOwner().balance;
        uint256 endingFundBalance = address(fundMe).balance;

        console.log(endingOwnerBalance);
        console.log(endingFundBalance);

        assertEq(
            startiongFundBalance + startingOwnerBalance,
            endingOwnerBalance
        );
    }

    function testWithdrawFromMultipleFund() public {
        vm.deal(USER, 10 ether);
        vm.prank(USER);
        fundMe.fund{value: 1e18}();

        uint160 numberOfFunders = 10;
        uint160 startingFunderIndex = 1;

        for (uint160 i = startingFunderIndex; i < numberOfFunders; i++) {
            hoax(address(i), 1e18);
            fundMe.fund{value: 1e18}();
        }

        uint256 startingOwnerrBalance = fundMe.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;

        vm.startPrank(fundMe.getOwner());
        fundMe.withdraw();
        vm.stopPrank();

        assertEq(address(fundMe).balance, 0);
        assertEq(
            startingFundMeBalance + startingOwnerrBalance,
            fundMe.getOwner().balance
        );
    }
}
