// SPDX-License-Identifier: MIT
pragma solidity 0.8.20;

import {Script} from "forge-std/Script.sol";
import {FundMe} from "../src/FundMe.sol";
import {HelperConfig} from "./HelperConfig.s.sol";

contract DeployFundMe is Script {
    // function run() external returns(FundMe) {
    //     // vm.startBroadcast() 和 vm.stopBroadcast() 之间的所有交易
    //     // 都会被真实地发送到链上
    //     vm.startBroadcast();
    //     FundMe fundMe = new FundMe(0x694AA1769357215DE4FAC081bf1f309aDC325306); // 部署 FundMe 合约
    //     vm.stopBroadcast();
    //     return fundMe;
    // }  
    function run() external returns (FundMe) {
        // 1. 在广播之前：创建配置对象
        // 这部分逻辑不需要发交易上链，所以放在 startBroadcast 外面
        HelperConfig helperConfig = new HelperConfig();
        
        // 获取当前网络对应的 priceFeed 地址
        // (如果是本地，这里拿到的就是 Mock 地址；如果是 Sepolia，就是真实地址)
        address ethUsdPriceFeed = helperConfig.activeNetworkConfig();

        // 2. 开始广播：真正的部署交易
        vm.startBroadcast();
        
        // 传入刚才获取到的动态地址
        FundMe fundMe = new FundMe(ethUsdPriceFeed);
        
        vm.stopBroadcast();
        return fundMe;
    }
}