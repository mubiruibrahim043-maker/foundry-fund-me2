//SPDX-License-Identifier: MIT
//1 deploy mocks when on local anvail chain 
//2 keep track contract addresses across different chains
//sepolia Eth/USD
//mainet  Eth/USD

pragma solidity ^0.8.18;

import {Script} from "forge-std/Script.sol";
import {MockV3Aggregator} from "../test/mocks/MockV3Aggregator.sol";
contract HelperConfig is Script {
    // if we are on local anvil, we deploy mocks
    // otherwise, grab the existing address from the live 
    //NetworkConfig public activeNetworkConfig;

    uint8 public constant DECIMALS = 8;
    int256 public constant INITIAL_PRICE =2000e8;
    struct NetworkConfig{
        address priceFeed; //ETH/USD price feed address
    }

    NetworkConfig public activeNetworkConfig;

    constructor() {
        if (block.chainid == 11155111){
            activeNetworkConfig = getSepoliaEthConfig();

        }
        else if (block.chainid == 1){
            activeNetworkConfig =  getMainnetEthConfig();

        }
         else {
            activeNetworkConfig = getOrCreateAnvilEthConfig();
        }
    }
     function getSepoliaEthConfig() public pure returns (NetworkConfig memory) {
        return NetworkConfig({
            priceFeed: 0x694AA1769357215DE4FAC081bf1f309aDC325306
        });
    }

    function getMainnetEthConfig() public pure  returns (NetworkConfig memory ){
        //price feed address
         // for local anvil, you usually deploy a mock
        return NetworkConfig({
            priceFeed:0x5f4eC3Df9cbd43714FE2740f5E3616155c5b8419// or mock address if you deploy one
        });
    }
    function getOrCreateAnvilEthConfig() public returns (NetworkConfig memory) { 
      if (activeNetworkConfig.priceFeed  != address(0)) {
          return activeNetworkConfig;
      } 
        

        vm.startBroadcast();
        MockV3Aggregator mockPriceFeed = new MockV3Aggregator(
            DECIMALS,
            INITIAL_PRICE
            );
        vm.stopBroadcast();

        NetworkConfig memory  anvilConfig = NetworkConfig({
            priceFeed: address(mockPriceFeed)
            });
            return anvilConfig;
    }
    function getPriceFeed() public view returns (address) {
        return activeNetworkConfig.priceFeed;
    }
    
}