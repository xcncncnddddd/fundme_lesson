// SPDX-License-Identifier: MIT
pragma solidity 0.8.20; // 注意版本号跟你项目一致

import {Script} from "forge-std/Script.sol";
import {MockV3Aggregator} from "../test/MockV3Aggregator.sol";

contract HelperConfig is Script {
    
    // 如果我们在本地 Anvil，我们部署 Mock
    // 否则，我们就从实时网络中获取现有地址
    
    struct NetworkConfig {
        address priceFeed; // ETH/USD 价格预言机地址
    }

    NetworkConfig public activeNetworkConfig;

    constructor() {
        // Sepolia 的 Chain ID 是 11155111
        if (block.chainid == 11155111) {
            activeNetworkConfig = getSepoliaEthConfig();
        } else {
            activeNetworkConfig = getAnvilEthConfig();
        }
    }

    // 配置 Sepolia 的参数
    function getSepoliaEthConfig() public pure returns (NetworkConfig memory) {
        NetworkConfig memory sepoliaConfig = NetworkConfig({
            priceFeed: 0x694AA1769357215DE4FAC081bf1f309aDC325306
        });
        return sepoliaConfig;
    }

    // 定义两个常量：8位小数，初始价格 2000 美元
    uint8 public constant DECIMALS = 8;
    int256 public constant INITIAL_PRICE = 2000e8;

    function getAnvilEthConfig() public returns (NetworkConfig memory) {
        // 1. 如果已经部署过了，直接返回，不要重复部署
        if (activeNetworkConfig.priceFeed != address(0)) {
            return activeNetworkConfig;
        }

        // 2. 部署 Mock 合约
        vm.startBroadcast();
        MockV3Aggregator mockPriceFeed = new MockV3Aggregator(
            DECIMALS, 
            INITIAL_PRICE
        );
        vm.stopBroadcast();

        // 3. 返回 Mock 的地址
        NetworkConfig memory anvilConfig = NetworkConfig({
            priceFeed: address(mockPriceFeed)
        });
        return anvilConfig;
    }
}