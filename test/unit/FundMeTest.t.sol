//SPDX-License-Identifier:MIT
pragma solidity ^0.8.18;

import {Test, console} from "lib/forge-std/src/Test.sol";
import {FundMe} from  "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";


contract FundMeTest is Test {
    FundMe fundMe;
    address USER = makeAddr("user");
    uint256 constant SEND_VALUE = 0.1 ether;   //100000000000000
    uint256 constant STARTING_BALANCE =10 ether;
    uint256 constant GAS_PRICE = 1;
    


    function setUp() external {
        // Fork Sepolia using Alchemy
//vm.createSelectFork(vm.envString("SEPOLIA_RPC_URL"));
    DeployFundMe deployFundMe = new DeployFundMe();
    fundMe = deployFundMe.run();
    vm.deal(USER,STARTING_BALANCE);


    }

    function testFund() public {
    // Give USER some ETH
    vm.deal(USER, 1 ether);
    // Next call comes from USER
    vm.prank(USER);
    // Fund the contract
    fundMe.fund{value: SEND_VALUE}();
    // Assert mapping updated
    assertEq(fundMe.s_addressToAmountFunded(USER), SEND_VALUE);
}


    function testMinimumUsdIsFive() view public {
        assertEq(fundMe.MINIMUM_USD(), 5e18);
    }

     function testOwnerIsSender() view public {
      assertEq(fundMe.getOwner(), msg.sender);
  } 
    function fundContract() internal {
    vm.deal(USER, 1 ether); // give USER ETH
    vm.prank(USER);         // next call from USER
    fundMe.fund{value: SEND_VALUE}();
}
function testCheaperWithdrawOnlyOwner() public {
    vm.prank(USER);
    vm.expectRevert(FundMe.FundMe__NotOwner.selector);
    fundMe.cheaperWithdraw();
}
function testPriceFeedVersionIsAccurate() view public {
    uint256 version = fundMe.getVersion();
    assertEq(version, 4);
}
function testFundfailswithoutEnoughEth() public {
    vm.expectRevert();//the next line should revert
    //assert (this tx fail/revertS)
    fundMe.fund(); //zero value sent
}
function testFundUpdatesFunDataStructure() public {
    vm.prank(USER);//Tthe next tx will be sent by user
    fundMe.fund{value: SEND_VALUE}();
    uint256 amountfunded = fundMe.getAddressToAmountFunded(USER);
    assertEq(amountfunded, SEND_VALUE);
} 

function testAddsFunderToArrayofFunders() public{
    vm.prank(USER);
    fundMe.fund{value: SEND_VALUE}();
    address funder = fundMe.getFunder(0);
    assertEq(funder,USER);
}
modifier funded() {
    vm.prank(USER);
    fundMe.fund{value:SEND_VALUE }();
    _;
}

function testOnlyOwnerCanWithdraw() public funded {
    vm.expectRevert();
    vm.prank(USER);
    fundMe.withdraw();

}
function testWithdrawASingleFunder() public funded {
    // Arrange
    uint256 startingFundMeBalance = address(fundMe).balance;
    uint256 startingOwnerBalance = fundMe.getOwner().balance;
    
    // Act
    vm.prank(fundMe.getOwner());
    fundMe.withdraw();
    //Assert
    uint256 endingOwnerBalance = fundMe.getOwner().balance;
    uint256 endingFundMeBalance = address(fundMe).balance;
    assertEq(endingFundMeBalance, 0);
    assertEq(startingFundMeBalance + startingOwnerBalance, endingOwnerBalance);
}
function testWithdrawFromMultipleFunder() public funded {
    //Arrange
    uint160 numberofFunders = 10;
    uint160 startingFunderIndex = 1;
    for(uint160 i = startingFunderIndex; i < numberofFunders; i++  ){
    hoax(address(i), SEND_VALUE);
    fundMe.fund{value: SEND_VALUE}();
} 
    uint256 startingOwnerBalance = fundMe.getOwner().balance;
    uint256 startingFundMeBalance = address(fundMe).balance;
    
    
    //act
    vm.prank(fundMe.getOwner() );  
    fundMe.withdraw();
    
    //Assert
    assert(address(fundMe).balance == 0);
    assert(startingFundMeBalance + startingOwnerBalance == fundMe.getOwner().balance);
     }

     //  CHEAPER WITHDRAW
     function testWithdrawFromMultipleFunderCheaper() public funded {
    //Arrange
    uint160 numberofFunders = 10;
    uint160 startingFunderIndex = 1;
    for(uint160 i = startingFunderIndex; i < numberofFunders; i++  ){
    hoax(address(i), SEND_VALUE);
    fundMe.fund{value: SEND_VALUE}();
} 
    uint256 startingOwnerBalance = fundMe.getOwner().balance;
    uint256 startingFundMeBalance = address(fundMe).balance;
    
    
    //act
    vm.prank(fundMe.getOwner() );  
    fundMe.cheaperWithdraw();
    
    //Assert
    assert(address(fundMe).balance == 0);
    assert(startingFundMeBalance + startingOwnerBalance == fundMe.getOwner().balance);
     }
}
