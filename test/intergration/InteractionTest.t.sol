//SPDX-License-Identifier:MIT
pragma solidity ^0.8.18;

import {Test, console} from "lib/forge-std/src/Test.sol";
import {FundMe} from  "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";
import {FundFundMe,WithdrawFundMe} from "../../script/Interaction.s.sol";


contract InteractionTest is Test {
    FundMe fundMe;

    address USER = makeAddr("user");
    uint256 constant SEND_VALUE = 0.1 ether;   //100000000000000
    uint256 constant STARTING_BALANCE =10 ether;
    uint256 constant GAS_PRICE = 1;

    function setUp() external {
        DeployFundMe deployFundMe = new DeployFundMe();
        fundMe = deployFundMe.run();
        vm.deal(USER,STARTING_BALANCE);
    }

    function testUserCanFundInteractions() public {
    //FundFundMe fundFundMe = new FundFundMe(); //

    vm.deal(USER,1e18);
    vm.prank(USER);
    fundMe.fund{value: SEND_VALUE}();
   // fundFundMe.fund(address(fundMe));

    address funder = fundMe.getFunder(0);
    assertEq(funder, USER);
}

function testUserCanWithdrawInteraction()  public {
    vm.prank(USER);
    fundMe.fund{value: SEND_VALUE}();
    vm.prank(fundMe.getOwner());
    fundMe.withdraw();

    assertEq(address(fundMe).balance, 0);
}

}