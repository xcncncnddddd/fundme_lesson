// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// 1. 导入 Foundry 的标准测试库
import {Test, console} from "forge-std/Test.sol";
// 2. 导入我们要测试的合约
import {FundMe} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";


uint256 constant GAS_PRICE = 1;
// 3. 继承 Test 合约
contract FundMeTest is Test {
    // 声明 FundMe 类型的变量
    FundMe fundMe;
    address alice = makeAddr("alice");
    uint256 constant SEND_VALUE = 0.1 ether;
    uint256 constant STARTING_BALANCE = 10 ether;
    // setUp 函数：在每个测试运行之前都会先运行这个函数
    // 这里通常用来部署合约或初始化状态
    function setUp() external {
        // fundMe = new FundMe();
        DeployFundMe deployFundMe = new DeployFundMe();
        fundMe = deployFundMe.run();
        vm.deal(alice, STARTING_BALANCE);
    }

    // 测试函数必须以 "test" 开头
    function testMinimumDollarIsFive() public {
        // assertEq 是 Foundry 提供的断言函数，判断两个值是否相等
        assertEq(fundMe.MINIMUM_USD(), 5e18);
    }

    function testOwnerIsMsgSender() public {
        console.log("Owner:", fundMe.i_owner());
        console.log("msg.sender", address(this));
        assertEq(fundMe.i_owner(),msg.sender);
    }

    function testPriceFeedVersionIsAccurate() public {
    uint256 version = fundMe.getVersion();
    assertEq(version, 4);

    }

    function testFundFailsWithoutEnoughETH() public {
        vm.expectRevert();
        fundMe.fund();
    }

    function testFundUpdatesFundDataStructure() public {
        vm.prank(alice);
        fundMe.fund{value: SEND_VALUE}();
        uint256 amountFunded = fundMe.getAddressToAmountFunded(alice);
        assertEq(amountFunded, SEND_VALUE);
    }

    function testAddsFunderToArrayOfFunders() public {
        // 1. 假装是 Alice
        vm.prank(alice);
        // 2. Alice 捐钱
        fundMe.fund{value: SEND_VALUE}();
        
        // 3. 查一下数组第 0 个是不是 Alice
        address funder = fundMe.getFunder(0);
        assertEq(funder, alice);
    }

     modifier funded() {
        vm.prank(alice);
        fundMe.fund{value: SEND_VALUE}();
        _;
    }
    
    function testOnlyOwnerCanWithdraw() public funded{
        // 1. 先让 Alice 捐点钱 (不然合约是空的没法取)
      //  vm.prank(alice);
        // fundMe.fund{value: SEND_VALUE}();

        // 2. 预测下一行会报错 (因为 Alice 不是 Owner)
        vm.expectRevert();

        // 3. 再次伪装成 Alice 试图取钱
        // 注意：vm.expectRevert 只对紧接着的下一次非作弊码调用生效
        vm.prank(alice); 
        fundMe.cheaperWithdraw(); 
    }

   
    

    function testWithdrawWithASingleFunder() public funded {
        // 1. Arrange (准备数据)
        // 记录取款前的余额
        uint256 startingOwnerBalance = fundMe.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;
        vm.txGasPrice(GAS_PRICE);
        uint256 gasStart = gasleft();
        
        
        // 2. Act (执行动作)
        // 伪装成 Owner
        vm.prank(fundMe.getOwner());
        fundMe.cheaperWithdraw();

        uint256 gasEnd = gasleft();
        uint256 gasUsed= (gasStart - gasEnd)* tx.gasprice;
        console.log(unicode"消耗 %d gas", gasUsed);

        // 3. Assert (验证结果)
        uint256 endingOwnerBalance = fundMe.getOwner().balance;
        uint256 endingFundMeBalance = address(fundMe).balance;

        // 合约里的钱应该被取光了 (变成 0)
        assertEq(endingFundMeBalance, 0);
        // Owner 现在的钱 = 原来的钱 + 取出来的钱
        assertEq(startingOwnerBalance + startingFundMeBalance, endingOwnerBalance);
    }

    function testWithdrawFromMultipleFunders() public funded {
        // 1. Arrange
        uint160 numberOfFunders = 10;
        uint160 startingFunderIndex = 1; // 哪怕是测试，也不要用 0 地址

        // 循环创建 10 个用户并捐款
        for (uint160 i = startingFunderIndex; i < numberOfFunders + startingFunderIndex; i++) {
            // hoax = vm.prank + vm.deal (伪装成 address(i) 并且给它钱)
            hoax(address(i), SEND_VALUE);
            fundMe.fund{value: SEND_VALUE}();
        }

        uint256 startingOwnerBalance = fundMe.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;

        // 2. Act
        // startPrank 和 prank 的区别：startPrank 对后面所有调用都有效，直到 stopPrank
        vm.startPrank(fundMe.getOwner());
        fundMe.cheaperWithdraw();
        vm.stopPrank();

        // 3. Assert
        assert(address(fundMe).balance == 0);
        assert(startingFundMeBalance + startingOwnerBalance == fundMe.getOwner().balance);
    }

    function testPrintStorageData() public {
    for (uint256 i = 0; i < 3; i++) {
        // vm.load(合约地址, 插槽编号)
        bytes32 value = vm.load(address(fundMe), bytes32(i));
        console.log(unicode"插槽位置", i, ":");
        console.logBytes32(value);
    }
    console.log(unicode"PriceFeed 真实地址:", address(fundMe.getPriceFeed()));
    }
}
