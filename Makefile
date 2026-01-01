.PHONY: deploy-sepolia build
-include .env

# 定义一个变量来简化命令
NETWORK_ARGS := --rpc-url $(SEPOLIA_RPC_URL) --private-key $(PRIVATE_KEY) --broadcast --verify --etherscan-api-key $(ETHERSCAN_API_KEY) -vvvv

deploy-sepolia:
	forge script script/DeployFundMe.s.sol:DeployFundMe $(NETWORK_ARGS)

build:
	forge build